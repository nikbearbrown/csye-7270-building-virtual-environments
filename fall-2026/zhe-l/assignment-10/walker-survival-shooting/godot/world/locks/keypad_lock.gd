# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name KeypadLock  # Global class name: a code lock with a number keypad and a display
extends Node3D  # Extends Node3D: it is mounted on the door and has a position
## The code lock on the door (this is the logic half; the model is under Visual in the door scene): when a character walks up to the lock, the screen says "F: Show keypad"; pressing F pops up the lock's panel.
## It joins the interactables group; when the body presses F it asks can_interact(), then calls interact(); when the player walks up, the brain asks get_interact_prompt().
## Popping up the panel after F is a matter of the player's own machine screen, done by the player brain (it listens to the body's interacted signal); the lock only provides where the panel camera should be placed (get_panel_view()).
## While looking at the panel, the player clicks keys with the mouse or presses the small numeric keypad: the brain asks get_key_at() which number key was clicked, then asks press_key() to type it in; the typed digits are remembered only here in the lock (_entered).
## Clicking the door handle: the brain asks is_handle_at(), then asks try_open() to turn it: if the code is right the lock opens (opened), if not it clears (entry_rejected).
## While the door is open, the door-closing point in front of the door (door_closer.gd) asks close() to close the door when the player presses F, and when the door closes it locks again (closed).
## The Locke lock (GDD 5.5.3): the lock keeps sending its own code in a loop. When Locke on the tablet captures this lock, it calls capture() through the data entry, and the lock uses LockeSignal to work out a recording and hand it over;
## the code lives only here in the lock (in the game layer, on the host in co-op), and Locke only ever gets the recording. The code, how many seconds each digit is sent, and the valid signal of each digit are decided once when the lock is built and never change afterwards.

# ============================================================
# Constants: values defined once that never change
# ============================================================
const INTERACT_PROMPT := "UI_INTERACT_SHOW_KEYPAD"  # The action written on the interaction prompt (a translation key, "Show keypad" in English, see localization/ui_text.csv)
const KEY_NODE_PATH := "KeypadLock/Key_%d"  # The names of the number keys in the lock model: Key_0 to Key_9, the number being the digit printed on the key
const HANDLE_NODE_PATH := "KeypadLock/HandlePivot"  # The pivot of the door handle in the lock model; the meshes under it (the handle, the anti-slip strips on the handle, the pivot core) together make up the door handle
const DIGIT_KEYS := 10  # How many number keys the keypad has (0 to 9)
const NO_KEY := -1  # The number get_key_at() hands back when no number key was clicked
const DIGIT_MAX := 9  # Each digit of the code is 0 to 9; the largest digit when picking randomly
const MIN_CYCLES := 2  # How many rounds of the code one recording holds at least (design: at least two, so the player can see the period)
const KEY_SAMPLES := "samples"  # In the dictionary capture() hands back, the key for "the recording's sample values" (the same key as in LockeAnalyzer)
const KEY_SAMPLE_RATE := "sample_rate"  # The key for "how many samples per second"
const KEY_DIGIT_COUNT := "digit_count"  # The key for "how many digits the code has"
const LOCKE_GROUP := &"locke_locks"  # All the locks Locke can capture are in this group; the player's Locke data entry (locke_lock_source.gd) finds locks from here

# ============================================================
# Signals: announce "what has already happened", for presentation only (rule 3)
# ============================================================
## Emitted after the typed digits changed (one more digit typed, cleared after a wrong entry, cleared when the panel closes). The display listens to it and draws the digits onto the four digit slots.
signal entered_changed(entered: String)
## Emitted when the code was wrong at the door handle turn and the lock has already cleared the typed digits; wrong_entry is the string just typed wrongly. The display listens to it to make this string flash a few times, and the door's look listens to it to make the door handle "click-clack" and refuse to turn.
signal entry_rejected(wrong_entry: String)
## Emitted when the code was right at the door handle turn and the lock has already opened. The door's look listens to it: first it turns the door handle, then it opens the door.
signal opened
## Emitted when the player presses F to close the door while it is open and the lock has locked again. The door's look listens to it and closes the door.
signal closed

# ============================================================
# Exported variables (@export): things wired up in the inspector
# ============================================================
@export var model: Node3D  # The model of this lock (the lock_model in the door scene); we look for the number keys and the door handle on it, to tell where the mouse clicked
@export var digit_count: int = 4  # How many digits the code has; once this many are typed, clicking more keys does not count. [to be confirmed] later it will be decided by the lock's data
@export var code: String = ""  # The code of this lock; the digits typed at the door handle turn must match it exactly to open. Empty = generate digit_count digits at random when the lock is built (Locke's design); if filled in, the filled-in one is used (decided by the user on 2026-12-20: a lock may have a fixed code, for example a code written on a note in the level; if not written it is random each run)
@export var lock_kind: String = "LOCK_KIND_DOOR"  # Which kind of lock this is (a translation key, "Door lock" in English); when the world is generated, kinds are numbered separately, and Locke shows it as "Door lock 01" (decided by the user on 2026-12-18)
@export_group("Locke signal")  # The ones below decide what the recording Locke captures looks like; the defaults are the same as the Locke debug scene, with difficulty tier C (decided by the user on 2026-12-16). [to be confirmed] later they go into the lock's data
@export var symbol_seconds_min: int = 1  # How many seconds each digit is sent (whole seconds): picked once at random between the minimum and maximum when the lock is built
@export var symbol_seconds_max: int = 3  # How many seconds each digit is sent, at most
@export var tail_seconds: int = 3  # How many more seconds the recording runs after the two rounds ("two rounds + a bit of tail")
@export var amplitude_min: float = 0.8  # The amplitude of each digit's valid signal, minimum
@export var amplitude_max: float = 1.5  # The amplitude of each digit's valid signal, maximum
@export var interference_max: float = 0.5  # Interference is at most what fraction of the valid amplitude (tier C 0.50)
@export var noise_ratio: float = 0.15  # The noise floor is what fraction of the valid amplitude (tier C 0.15)
@export var sample_rate: int = 64  # How many samples per second the recording has
@export_group("")  # The Locke signal group ends here
@export var blocker: CollisionShape3D  # The collision that blocks the character while locked (the collision box of DoorBody in the door scene); as soon as the lock opens we turn it off, and the character can walk through

# ============================================================
# Member variables: state used inside the script
# ============================================================
var _entered := ""  # The digits the player has already typed, in the order typed; changed only by press_key(), clear_entered() and try_open()
var _rng := RandomNumberGenerator.new()  # This lock's own random numbers: the random code, the time per digit, the valid signals, and later the interference and noise of each capture. Used only on the host in co-op
var _symbol_seconds := 0  # How many seconds this lock sends each digit; decided once by _ready() and never changes afterwards
var _carriers: Array[Dictionary] = []  # The valid signal of each digit of this lock (amplitude, phase); decided once by _ready(), so the valid signal of every capture and every round is the same
var _is_open := false  # Whether the lock is open (whether the door is open); changed only by try_open() and close(). While open we cannot look at the panel or type more digits
var _lock_number := 0  # Which number this lock is among locks of the same kind (counting from 1); when the world is generated, the map (world_map.gd) calls set_lock_number() once to hand it out, and it never changes afterwards. 0 = no number handed out yet

# ============================================================
# Node references (@onready): child nodes in the scene we will use
# ============================================================
@onready var _interact_area: Area3D = $InteractArea  # An area in front of the lock: a character's body must be inside it to press F
@onready var _panel_view: Marker3D = $PanelView  # A marker point right in front of the lock: when the panel pops up, the player's camera is placed here, facing the lock

# ============================================================
# Engine callbacks: Godot calls these automatically at certain moments
# ============================================================
## Godot calls this once after the lock enters the scene tree.
## Here we register the lock as "something we can interact with", so the body can find it when pressing F and the brain can find it when looking for an interaction prompt.
## Here we also decide this lock's Locke signal: the code (random if not filled in), how many seconds each digit is sent, and the valid signal of each digit.
func _ready() -> void:
	add_to_group(Humanoid.INTERACTABLE_GROUP)  # Join the group the body uses to find interaction targets
	add_to_group(LOCKE_GROUP)  # Then join the Locke lock group; the player's Locke data entry looks for nearby locks in this group
	_rng.randomize()  # Then make the random numbers different every run
	if code == "":  # If no code was filled in in the inspector,
		code = _random_code()  # we pick a random code of digit_count digits
	_symbol_seconds = _rng.randi_range(symbol_seconds_min, symbol_seconds_max)  # Then we pick how many seconds this lock sends each digit
	_carriers = LockeSignal.make_carriers(code.length(), amplitude_min, amplitude_max, _rng)  # Finally we pick the valid signal of each digit; every later capture uses this same copy

# ============================================================
# Feature functions
# ============================================================
## Called when the body presses F, every physics frame when the player brain looks for an interaction prompt, and when the brain checks, while looking at the panel, whether the player is still in range, to ask the lock "can I interact with you?" (a query point, rule 3).
## Only if the lock is still locked and the character's body is inside the area in front of the lock. It only answers, and changes nothing.
func can_interact(actor: Node3D) -> bool:
	return not _is_open and _interact_area.overlaps_body(actor)  # When the door is open, F closes the door, which belongs to the closing point in front of the door, so the lock cannot be interacted with here; while still locked, the body must be inside the area


## Called after the body has confirmed it can interact and this lock is the nearest one.
## Pressing F only brings the lock's panel in front of our eyes and the lock itself changes nothing, so we change nothing here; popping up the panel is done by the player brain on this machine's screen.
func interact(_actor: Node3D) -> void:
	pass  # The lock's state does not change; typing the code is changed by press_key(), and turning the door handle by try_open()


## Called every physics frame by the player brain (when this lock is the nearest interactable nearby): hands back the action written on the interaction prompt, and the brain builds "F: Show keypad".
## It is only display text and does not decide whether we can interact (that is can_interact()'s job).
func get_interact_prompt(_actor: Node3D) -> String:  # actor is the character walking up; unused here (things on the ground use it to check whether they fit)
	return INTERACT_PROMPT  # Hand back the translation key; the brain uses tr() to turn it into the player's current language


## Called when the player brain pops up this lock's panel: hands back the marker point right in front of the lock, and every frame the brain places the camera at its position and facing, looking straight at this lock.
## It only tells the brain where to put the camera, and changes nothing.
func get_panel_view() -> Node3D:
	return _panel_view  # Hand back the marker point; it is a child of the lock, so wherever the lock is mounted, the camera follows


## A query point: while looking at the panel, the player clicked the mouse; the player brain shoots a line from the camera through the mouse and asks the lock "which number key did this line hit".
## Hands back the digit on the key (0 to 9), or NO_KEY if no number key was hit. It only answers, and changes nothing.
func get_key_at(ray_origin: Vector3, ray_direction: Vector3) -> int:
	for digit in DIGIT_KEYS:  # We look at the ten keys 0 to 9 one by one
		var key := model.get_node(KEY_NODE_PATH % digit) as MeshInstance3D  # Find the key printed with this digit in the lock model
		if _ray_hits_mesh(key, ray_origin, ray_direction):  # If the line passes through this key,
			return digit  # we say this key was hit
	return NO_KEY  # The line passed through none of the ten keys: no number key was hit


## A query point: while looking at the panel, the player clicked the mouse and did not hit a number key; the player brain then asks the lock "did this line hit the door handle".
## The meshes under the door handle pivot all count: passing through any one of them counts as hitting. It only answers, and changes nothing.
func is_handle_at(ray_origin: Vector3, ray_direction: Vector3) -> bool:
	for part in model.get_node(HANDLE_NODE_PATH).get_children():  # We look at the things under the door handle pivot one by one
		if part is MeshInstance3D and _ray_hits_mesh(part, ray_origin, ray_direction):  # If it is a mesh and the line passes through it,
			return true  # we say the door handle was hit
	return false  # The line passed through none of them: the door handle was not hit


## The fixed entry for changing lock state (rule 4): the player brain calls it after the player clicked a number key or pressed the small numeric keypad, asking the lock to type this digit in.
## It does not count when the lock is already open or when digit_count digits are already typed. After typing it emits entered_changed, and the display updates.
func press_key(digit: int) -> void:
	if _is_open or _entered.length() >= digit_count:  # If the lock is already open, or it is already full,
		return  # we take no more, and this press does not count
	_entered += str(digit)  # In other cases, we append this digit after the digits already typed
	entered_changed.emit(_entered)  # Then we announce "the typed digits changed", and the display will draw them


## The fixed entry for changing lock state: the player brain calls it when closing the panel, to clear half-typed digits, so the next time the panel opens we type from the start.
## If it was empty already, we do nothing.
func clear_entered() -> void:
	if _entered == "":  # If no digits were typed anyway,
		return  # we do nothing, and send no signal
	_entered = ""  # In other cases, we clear the typed digits
	entered_changed.emit(_entered)  # Then we announce "the typed digits changed", and the display goes back to four dashes


## The fixed entry for changing lock state: while looking at the panel the player clicked the door handle, and the player brain calls this, asking the lock to "turn the door handle" (this turn is what confirms the code).
## If the typed digits equal the code: the lock opens, turns off the blocking collision, and emits opened. If not (including not full or nothing typed): it clears the typed digits and emits entered_changed and entry_rejected. If the lock is already open it does nothing.
func try_open() -> void:
	if _is_open:  # If the lock is already open,
		return  # we do nothing
	if _entered == code:  # If the typed digits are exactly the code,
		_is_open = true  # we note the lock as open; from now on we cannot interact and cannot type digits
		if blocker != null:  # If a blocking collision was wired up in the inspector,
			blocker.set_deferred(&"disabled", true)  # we turn it off (physics may be in the middle of computing this step, so we wait until this frame is computed before turning it off), and the character can walk through
		opened.emit()  # Then we announce "the lock opened", and the door's look will turn the handle and open the door
		return  # Once opened we go no further
	var wrong_entry := _entered  # In other cases the code is wrong: first we note down the string just typed wrongly, to hand to the display for flashing in a moment
	_entered = ""  # Then we clear the typed digits, and the player has to type again from the start
	entered_changed.emit(_entered)  # Announce "the typed digits changed" (they became empty)
	entry_rejected.emit(wrong_entry)  # Then announce "this string was wrong"; the display makes it flash a few times, and the door handle refuses to turn


## The fixed entry for changing lock state: when the door is open and the player presses F in front of it, the door-closing point (door_closer.gd) calls this to close the door.
## As soon as the door closes it locks again: the blocking collision is turned back on, and next time the code must be typed again. It emits closed, and the door's look closes the door. If the door was already closed it does nothing.
func close() -> void:
	if not _is_open:  # If the door was already closed (locked),
		return  # we do nothing
	_is_open = false  # In other cases, we note the lock as locked; from now on we can look at the panel and type a code again
	if blocker != null:  # If a blocking collision was wired up in the inspector,
		blocker.set_deferred(&"disabled", false)  # we turn it back on (after this frame's physics is computed), and the character cannot get through again
	closed.emit()  # Then we announce "the door closed", and the door's look will swing the door back


## A query point: whether the lock is open (whether the door is open). The player brain asks every physics frame while looking at the panel, and once it is open the panel is closed after a moment; the door-closing point asks it to decide whether the door can be closed. It only answers, and changes nothing.
func is_open() -> bool:
	return _is_open  # Hand back whether the lock is open


## A query point: the digits the player has already typed (in order). Used by the display at the start and by tests. It only answers, and changes nothing.
func get_entered() -> String:
	return _entered  # Hand back the digits already typed


## Called when Locke captures this lock (through the data entry): records a stretch like a tablet microphone and hands back {"samples": sample values, "sample_rate": how many per second, "digit_count": how many digits the code has}.
## The recording starts from the first digit of the code, with length = two rounds + the tail; the valid signal is the same every time, while interference and noise are re-randomised every time (capture again after walking out of range, and the old recording is void).
## If these settings cannot be solved it hands back an empty dictionary, and Locke treats it as a failed capture. It hands out only the recording, never the code, and does not change the lock's state.
func capture() -> Dictionary:
	var total_seconds := _symbol_seconds * code.length() * MIN_CYCLES + tail_seconds  # First we work out how long to record: seconds per round x two rounds, plus the tail
	var samples := LockeSignal.record(code, _carriers, _symbol_seconds, total_seconds, sample_rate, interference_max, noise_ratio, _rng)  # Then, with the lock's code and valid signal, plus new interference and noise, we work out the recording
	if samples.is_empty():  # If these settings cannot be solved (the valid amplitude is too small, no difference can be seen on the pillars)
		return {}  # we hand back an empty one, and Locke shows a failed capture
	return {KEY_SAMPLES: samples, KEY_SAMPLE_RATE: sample_rate, KEY_DIGIT_COUNT: code.length()}  # Hand back the recording; the code is not in it


## A query point: which kind of lock this lock is (a translation key). When the world is generated the map numbers by it separately: door locks count door locks, safes count safes. It only answers, and changes nothing.
func get_lock_kind() -> String:
	return lock_kind  # Hand back the translation key of the kind


## The fixed entry for changing lock state (rule 4): when the world has finished generating, the map (_number_locks() in world_map.gd) hands each lock a number, calling this once.
## Once handed out the number never changes, so in this run the name seen on Locke stays the same.
func set_lock_number(number: int) -> void:
	_lock_number = number  # Note down the number the map gave us; get_lock_name() uses it later when building the name


## A query point: what this lock is called on Locke's search screen. Used when the data entry lists the nearby locks. It only answers, and changes nothing.
## The name = kind + a two-digit number, for example "Door lock 01"; if no number has been handed out yet (this lock is not in a map that hands out numbers, such as a standalone debug scene), only the kind is written.
func get_lock_name() -> String:
	if _lock_number == 0:  # If the map has not given us a number yet,
		return tr(lock_kind)  # we hand back only the kind, for example "Door lock"
	return tr("LOCK_NAME_FORMAT") % [tr(lock_kind), _lock_number]  # In other cases, we build it by the format into "Door lock 01" (translated into the player's current language) and hand it out; Locke shows it as is


## A query point: the player's Locke data entry asks every physics frame whether this lock is within actor's signal range; only when it is in range does Locke's search screen list it.
## For now the signal range is the same area as the one for pressing F (the InteractArea in front of the lock). Locke's range is as big as the F range (decided by the user on 2026-12-20). It only answers, and changes nothing.
## While the door is open Locke ignores this lock: that is decided by the data entry asking is_open() first, not here.
func is_in_signal_range(actor: Node3D) -> bool:
	return _interact_area.overlaps_body(actor)  # It counts if the character's body is inside the area in front of the lock


## A query point: this lock's ID, which Locke uses to recognise the lock (the list buttons, the capture and "the lock opened" all carry it). Called by the data entry. It only answers, and changes nothing.
## It uses the lock's path in the scene tree: every lock in the same scene differs, the host and clients work out the same one in co-op, and it is plain text, not a node.
func get_lock_id() -> String:
	return String(get_path())  # Hand back the path as text, for example "/root/Base/TestDoor/Lock"


## Called by _ready(): pick a random code of digit_count digits, each digit 0-9, and hand back a string (for example "3025").
func _random_code() -> String:
	var new_code := ""  # We start from empty
	for i in digit_count:  # We pick as many times as there are digits
		new_code += str(_rng.randi_range(0, DIGIT_MAX))  # Each time we append one digit 0-9
	return new_code  # Hand it back to be this lock's code


## Called by get_key_at() and is_handle_at(): does the line pass through this mesh's bounding box.
## A mesh knows its own bounding box (in its own coordinates), so we need no extra collider; if the model is replaced, the range we check changes with it.
func _ray_hits_mesh(mesh: MeshInstance3D, ray_origin: Vector3, ray_direction: Vector3) -> bool:
	var to_mesh := mesh.global_transform.affine_inverse()  # A conversion "from the world to this mesh's own frame"
	var local_origin := to_mesh * ray_origin  # Turn the line's start into the mesh's own coordinates
	var local_direction := to_mesh.basis * ray_direction  # Turn the line's direction over too (a direction only rotates, it does not move)
	return mesh.get_aabb().intersects_ray(local_origin, local_direction) != null  # It is true if the line passes through the bounding box
