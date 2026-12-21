# ============================================================
# Class declaration: class name, parent class, what the whole script is for
# ============================================================
class_name PlayerController  # Global class name: player brain
extends Node3D  # Extends Node3D: so the camera hanging under it moves together with the body
## Player brain (code rule 7a): reads keyboard and mouse, turns this machine's camera, packs the input into an intent, and hands it to the body to execute.
## It hangs under the humanoid body (Humanoid), and its parent node is the body it drives.
## The mouse only turns the camera, not the character; which way the character faces is decided by the body from the movement direction.

# ============================================================
# Constants: values defined once and never changed
# ============================================================
const MAP_SELECT_SCENE := preload("res://game/map_select/map_select.tscn")  # Raid selection screen: pops up when we press F at the base tunnel mouth to deploy (Assignment 10)
const PLAYER_GROUP := &"players"  # The bodies of all players join this group (rule 6: do not assume there is only one player)
const THIRD_PERSON_BLEND := 0.0  # View blend value: the camera is fully at the third-person position
const FIRST_PERSON_BLEND := 1.0  # View blend value: the camera is fully at the first-person position

# ============================================================
# Signals: tell others what has already happened
# ============================================================
## The left mouse button hit a tablet screen (both the one-handed tablet at the bottom right and the two-handed tablet in the hands count), and this click has already been handed to the tablet system.
## The tablet sounds (TabletSounds) listen to it to play the key click; it only displays and decides nothing (rule 5).
signal tablet_screen_clicked

# ============================================================
# Exported variables (@export): feel parameters shown in the inspector and adjustable directly
# ============================================================
## Camera feel parameters (code rule 1a): tuned in the inspector, not hard-coded in the script.
@export var mouse_sensitivity: float = 0.0025  # How many radians the view turns for each pixel the mouse moves
@export_range(-89.0, 0.0) var pitch_min_degrees: float = -70.0  # The most degrees we can look down
@export_range(0.0, 89.0) var pitch_max_degrees: float = 60.0  # The most degrees we can look up
@export var tablet_long_press_seconds: float = 0.4  # How many seconds holding the tablet key counts as a long press; releasing sooner than this counts as a short press
@export var aim_transition_seconds: float = 0.15  # While aiming with the right mouse button, how many seconds the camera takes to move from third person to the eyes (0 = switch at once)
@export var tablet_transition_seconds: float = 0.35  # While holding the tablet with two hands, how many seconds the camera takes to move from third person to the eyes
@export_range(0.0, 1.0) var hide_body_at_blend: float = 0.7  # Once the view blend value reaches this number we hide our own body (the camera is about to enter the head)
@export var normal_fov: float = 75.0  # The camera field of view (vertical, degrees): used everywhere except two-handed tablet viewing, aiming uses it too
@export var tablet_view_fov: float = 40.0  # The field of view for two-handed tablet viewing: narrower than usual, so the tablet looks bigger on screen and the text on its screen is readable
@export var lock_panel_fov: float = 40.0  # The field of view when looking at the lock panel: the camera is 0.7 m right in front of the lock, and with this field of view the whole lock fills most of the screen
@export var unlocked_panel_seconds: float = 0.8  # After a lock opens, how many seconds the panel stays before closing automatically, so the player can see the door handle turn

# ============================================================
# Member variables: state used inside the script (leading underscore = used only inside this script)
# ============================================================
var _look_delta := Vector2.ZERO  # The mouse movement accumulated between two physics frames, handled together at the physics frame
var _tablet_held_seconds := 0.0  # How many seconds the tablet key has been held, reset to zero on release
var _view_blend := THIRD_PERSON_BLEND  # The view blend value (the "slider"): 0 = third person, 1 = first person, in between = in transition
var _view_target := THIRD_PERSON_BLEND  # Where the slider is going: 0 or 1. Every frame the slider is pushed a little toward it
var _view_transition_seconds := 0.0  # How many seconds this transition takes. Set when we enter first person, and reused when we go back to third person (the way back is the way in)
var _view_is_tablet := false  # Whether this first-person view is because of holding the tablet with two hands: yes = the camera ends up straightened and facing the tablet. Also reused when going back to third person
var _lock_panel: KeypadLock = null  # Which lock's panel we are looking at now; null = not looking at any. _open_lock_panel() fills it and _close_lock_panel() clears it; while it is not empty the camera sits in front of the lock and the character stays still
var _want_raise_tablet := false  # True after pressing F to open a crate: the next time we read the intent, if the tablet is not yet held with two hands we do a long press, so it is raised with two hands; _read_intent() uses it up and sets it back to false
var _overlay: Node = null  # The host UI now covering the game picture (raid selection, build menu); null = none. open_overlay() fills it and close_overlay() clears it; while it is not empty the character stays still and the mouse is left to the UI (Assignment 10)
var _unlocked_seconds := 0.0  # How many seconds have passed since the lock being looked at opened; when it reaches unlocked_panel_seconds we close the panel. _open_lock_panel() resets it to zero

# ============================================================
# Node references (@onready): nodes in the scene that we use
# ============================================================
# @onready: assigned only after the node has entered the scene tree and its children are ready
@onready var _body: Humanoid = get_parent() as Humanoid  # Parent node: the humanoid body this brain drives
@onready var _camera_pivot: Node3D = $CameraPivot  # Camera pivot: looking left and right turns its Y axis, looking up and down turns its X axis
@onready var _shoulder_arm: SpringArm3D = $CameraPivot/ShoulderArm  # The shoulder arm that reaches out to the right: pushes the camera from the middle of the head to behind the right shoulder, and shortens if there is a wall on the right, so the camera is not pushed into the wall
@onready var _spring_arm: SpringArm3D = $CameraPivot/ShoulderArm/SpringArm3D  # The telescoping camera arm: starts from the end of the shoulder arm and reaches back, shortening if there is a wall behind
@onready var _third_person_position: Marker3D = $CameraPivot/ShoulderArm/SpringArm3D/ThirdPersonCameraPosition  # Where the camera should be in third person: hangs at the end of the camera arm and follows its wall avoidance
@onready var _first_person_position: Marker3D = $CameraPivot/FirstPersonCameraPosition  # The first-person record point for aiming: the position and direction the camera should have
@onready var _tablet_camera_position: Marker3D = $CameraPivot/TabletCameraPosition  # The first-person record point for looking at the tablet with two hands: the model's eyes, looking down at the tablet (both the position and the downward angle are stored on the node)
@onready var _camera: Camera3D = $PlayerCamera  # The only camera that really shoots the picture, placed between the two positions above every frame
@onready var _screen_tablet: ScreenTablet = $ScreenTabletLayer/SubViewportContainer/SubViewport/ScreenTablet  # The demo tablet at the bottom right: when holding the tablet with one hand it slides in from the right side of the screen, and this is what the player operates with the mouse later; we tell it to come out or go back in _on_tablet_hold_changed()
@onready var _tablet_os_viewport: SubViewport = $TabletOSViewport  # The tablet system's canvas: the whole game has only one tablet system and it is drawn on this; _ready() hands the picture it draws to the screens of the two tablets
@onready var _screen_tablet_container: SubViewportContainer = $ScreenTabletLayer/SubViewportContainer  # The frame that lays the demo tablet's small 3D world over the game picture; the mouse position must first be converted to the position inside it
@onready var _interact_prompt: InteractPrompt = $InteractPrompt  # The interact prompt "F: toggle light" on screen; _update_interact_prompt() tells it what to write every physics frame
@onready var _tablet_os = $TabletOSViewport/TabletOS  # The tablet system on the canvas (tablet_os.gd, no global class name); _ready() hands Locke's data entry point to it
@onready var _inventory_source: PlayerInventorySource = $PlayerInventorySource  # The backpack's data entry point: asks on behalf of the backpack on the tablet what is on the body, in crates and on the ground, and moves things; _ready() hands it to the tablet system
@onready var _locke_source: LockeLockSource = $LockeLockSource  # Locke's data entry point: asks on behalf of Locke on the tablet about the locks near the player; _ready() hands it to the tablet system
@onready var _lock_panel_hud: LockPanelHud = $LockPanelHud  # The "X" button at the top right while looking at the lock panel; _open_lock_panel() brings it out and _close_lock_panel() hides it
@onready var _screen_tablet_camera: Camera3D = $ScreenTabletLayer/SubViewportContainer/SubViewport/ScreenTabletCamera  # The camera that shoots the demo tablet; from it we cast a ray through the mouse position to see where it hits on the screen


# ============================================================
# Engine callbacks: functions Godot calls by itself at certain moments (these act as the entry points, GDScript has no main)
# ============================================================
## Called automatically by Godot: runs once after the node and its children have entered the scene tree, used for initialization.
func _ready() -> void:
	_body.add_to_group(PLAYER_GROUP)  # Add the body to the players group; later monsters find their target from this group
	_shoulder_arm.add_excluded_object(_body.get_rid())  # When the shoulder arm tests for walls it also ignores the body's own capsule; it starts from the middle of the body, and if it did not ignore it, it would hit itself as soon as it reached out
	_spring_arm.add_excluded_object(_body.get_rid())  # When the camera arm tests for walls, it ignores the body's own capsule
	_camera.make_current()  # Shoot the picture with the player camera (replacing the preview_camera in the scene)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED  # Lock and hide the mouse, so mouse movement is used only to turn the view
	_body.tablet_hold_changed.connect(_on_tablet_hold_changed)  # When the tablet state changes, switch the mouse (locked / shown)
	_body.interacted.connect(_on_body_interacted)  # When the body has finished interacting with something by F, we see whether to do something more on screen (such as popping up the lock panel)
	_lock_panel_hud.close_pressed.connect(_close_lock_panel)  # When the player clicks the "X" at the top right while looking at the panel, we close the panel
	_tablet_os.set_inventory_source(_inventory_source)  # Hand the backpack's data entry point to the tablet system; when the backpack is opened, the tablet system hands it on to the backpack (what is on the body and on the ground is managed by us, the host)
	_tablet_os.set_lock_source(_locke_source)  # Hand Locke's data entry point to the tablet system; when the player double-clicks Locke, the tablet system hands it on to Locke (the locks in the world are managed by us, the host, and the tablet system does not touch them directly)
	if not _body.is_node_ready():  # The brain is a child of the body, and Godot makes the children ready before the parent, so at this point the body may not be ready yet and may not know which tablet is in its hand
		await _body.ready  # If so, we wait for the body to emit ready (it is ready) before going on
	var tablet_os_image := _tablet_os_viewport.get_texture()  # We take the picture from the tablet system's canvas; every time the canvas draws a frame, this picture changes with it
	_body.get_tablet().set_screen_image(tablet_os_image)  # Then we hand the picture to the screen of the tablet in the body's hand
	_screen_tablet.set_screen_image(tablet_os_image)  # Then we hand the same picture to the demo tablet at the bottom right; the two tablets show the same tablet system (GDD 5.8)


## Called automatically by Godot: runs first whenever there is an input event (keyboard, mouse), earlier than the UI and earlier than every node's _unhandled_input().
## Here we only do one thing: when holding the tablet with two hands, hand the keyboard to the tablet system, then "eat" the key.
## It must be this early: nodes after the player in base.tscn (such as the debug V key that toggles vsync) receive _unhandled_input() first,
## and handing it over at the player's _unhandled_input() would be too late; typing a v in the tablet would also toggle vsync.
## Walking, running, jumping and the tablet key are read directly in _read_intent() by asking "is it held now", so "eating" does not affect them, and Tab can still put the tablet away.
func _input(event: InputEvent) -> void:
	if event is InputEventKey and _body.get_tablet_hold() == Humanoid.TabletHold.TWO_HAND:  # If this is a keyboard action and we are holding the tablet with two hands now
		_send_key_to_tablet_os(event)  # We hand it to the tablet system (except the tablet key Tab, see that function)
		get_viewport().set_input_as_handled()  # Then we tell Godot this key is handled, and the nodes after it (including _unhandled_input) will not receive it any more
	elif event is InputEventKey and event.is_action(&"inventory_rotate") and _body.get_tablet_hold() == Humanoid.TabletHold.ONE_HAND:  # If we hold the tablet with one hand and the key pressed is the one that rotates 90° in the backpack (R),
		_tablet_os_viewport.push_input(event)  # we hand only this one key to the tablet (with one hand the other keys still control the character); the backpack uses it to rotate 90° while dragging something, and when nothing is dragged nobody reacts to it
		get_viewport().set_input_as_handled()  # Eat this key, so the character side does not receive it


## Called automatically by Godot: runs whenever there is an input event (keyboard, mouse) that was not handled by the UI or other nodes.
## Here we handle only the mouse: while looking at the lock panel, clicking keys, the numeric keypad or Esc closes the panel; while holding the tablet, the mouse is handed to the tablet system; otherwise we record mouse movement, Esc releases the mouse, and clicking the picture locks the mouse again.
## The click on the "X" at the top right while looking at the panel was already caught by the button and does not get here.
## The keyboard while holding the tablet with two hands was already handed to the tablet and eaten in _input(), so it does not get here.
func _unhandled_input(event: InputEvent) -> void:
	if _overlay != null:  # If the raid selection or the build menu is covering the screen,
		return  # the keyboard and mouse are both left to the UI: do not turn the view, and Esc does not release the mouse either (the UI closes itself with Esc)
	if _lock_panel != null:  # If we are looking at a lock panel now
		if event.is_action_pressed(&"ui_cancel"):  # If Esc was pressed,
			_close_lock_panel()  # we close the panel and go back to the usual view
		elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:  # If the left mouse button was clicked,
			_click_lock_panel(event.position)  # we see what on the lock was clicked
		elif event is InputEventKey and event.pressed and not event.echo:  # If a key on the keyboard was pressed (auto-repeat from holding it does not count),
			_press_lock_panel_numpad(event)  # we see whether it is a number on the numeric keypad
		return  # While looking at the panel the mouse is left to the panel, and the view turning and mouse locking below are not done
	if event is InputEventMouse and _is_holding_tablet():  # If this is a mouse action (movement or button) and we are holding the tablet now (one hand or two)
		_send_mouse_to_tablet_os(event)  # We hand it to the tablet system
		return  # While holding the tablet the mouse is used only to click the tablet, and the view turning and mouse locking below are not done
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_look_delta += (event as InputEventMouseMotion).relative  # Accumulate the mouse movement, to be handled together at the physics frame
	elif event.is_action_pressed(&"ui_cancel"):  # ui_cancel is an action Godot ships with, Esc by default
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE  # Release the mouse
	elif event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		if not _is_holding_tablet():  # While holding the tablet the mouse is needed to click the tablet, and a click must not lock it back
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED  # When the mouse is not locked, click the picture to lock it again


## Called automatically by Godot: runs once every physics frame (60 times a second by default), delta is the seconds since the last frame.
## First turn this machine's camera, then read the intent and hand it to the body to execute, and finally decide from the aiming and tablet state which view the camera goes to.
func _physics_process(delta: float) -> void:
	_rotate_camera()
	var in_lock_panel := _lock_panel != null  # First we note whether we are looking at a lock panel at the start of this frame
	if in_lock_panel:  # If we are looking at a panel,
		_check_lock_panel_close(delta)  # we see whether to close it this frame (F pressed again, walked out of range, lock open for a while)
	var intent := _read_intent(delta, in_lock_panel or _overlay != null)  # Then we read the intent; if we were looking at a panel at the start of this frame, or a UI covers the screen, the intent is empty (the character stays still, and this F will not open the panel again)
	_body.apply_intent(intent, delta)
	_update_interact_prompt()  # The body has finished moving this frame, so we look whether anything is nearby to interact with, and update the "F: toggle light" on screen
	_screen_tablet.set_screen_allowed(_body.is_tablet_screen_lit())  # Then we tell the demo tablet at the bottom right whether the one in hand is lit, so its screen can light at the same moment
	_update_view(intent.aim)


## Called automatically by Godot: runs once every time a picture frame is drawn (the count follows the frame rate, and may be more or less than physics frames), after this frame's physics frame.
## First push the slider a little toward the target, then place the camera in the right position. It is here and not in the physics frame so that we place the camera after the camera arm has finished avoiding walls this frame.
func _process(delta: float) -> void:
	_move_view_blend(delta)
	_update_camera()


# ============================================================
# Feature functions: functions we write ourselves, called by the callbacks above
# ============================================================
## Use the mouse movement accumulated in this time to turn this machine's camera: left and right turn the camera pivot's Y axis, up and down turn the X axis.
## It only turns the camera, not the character. The camera is part of this machine's "presentation", so it is not put in the intent (rule 5).
func _rotate_camera() -> void:
	_camera_pivot.rotation.y -= _look_delta.x * mouse_sensitivity  # Mouse to the right, view to the right (around the negative Y direction)
	_camera_pivot.rotation.x = clampf(  # clampf: limits the number between the minimum and the maximum
		_camera_pivot.rotation.x - _look_delta.y * mouse_sensitivity,  # Mouse up, look up
		deg_to_rad(pitch_min_degrees), deg_to_rad(pitch_max_degrees))  # Degrees converted to radians
	_look_delta = Vector2.ZERO  # The mouse movement has been used up, so we reset to zero and accumulate again


## Read this frame's keys and camera direction into one CharacterIntent. It only reads input and moves nothing.
## Filtered by tablet state (design document section 5.8): what is not put in the intent, the body will not do this frame.
##   No tablet: everything can be done.
##   Tablet in one hand: can walk and press F to interact, cannot run, jump or aim (shooting and using medicine will be written here too later).
##   Tablet in two hands: can only operate the tablet, and walking, running, jumping and aiming are not put in the intent.
##   Looking at a lock panel (in_lock_panel is true): nothing is put in, and the character stands still.
func _read_intent(delta: float, in_lock_panel: bool) -> CharacterIntent:
	var intent := CharacterIntent.new()  # In a new intent everything defaults to "do nothing" (zero, false)
	var hold := _body.get_tablet_hold()  # Ask the body: are we holding the tablet now? How?
	var raising := _body.is_raising_tablet()  # Ask the body again: is raising it with one hand still going on (a query point); while raising, nothing movement-related is put in the intent
	intent.look_yaw = _camera_pivot.global_rotation.y  # The player's "looking direction" = the camera's left-right direction in the world
	if in_lock_panel:  # If we are looking at a lock panel this frame
		return intent  # We return an empty intent: the character stands still, does not run or jump, and F and the tablet key are not read either
	if _body.is_seated():  # If we are sitting on the steps, or getting up (a query point),
		return intent  # we also return an empty intent: nothing is done until we have stood up
	if hold != Humanoid.TabletHold.TWO_HAND and not raising:  # Only when not holding the tablet with two hands and not in the middle of raising can we walk
		# get_vector combines the four direction keys into one 2D vector, whose length does not exceed 1 even when walking diagonally
		intent.move = Input.get_vector(&"move_left", &"move_right", &"move_back", &"move_forward")
	if hold == Humanoid.TabletHold.NONE and not raising:  # Only when there is no tablet in hand and no raising in progress can we run, jump and aim
		intent.sprint = Input.is_action_pressed(&"sprint")  # True the whole time it is held
		intent.jump = Input.is_action_just_pressed(&"jump")  # True only in the frame it was just pressed
		intent.aim = Input.is_action_pressed(&"aim")  # True the whole time the right mouse button is held
	if _can_interact_now(hold, raising):  # When holding the tablet this way allows interacting (the rule is written in only one place, _can_interact_now(), and the interact prompt asks it too)
		intent.interact = Input.is_action_just_pressed(&"interact")  # If the player just pressed F this frame, we write "want to interact" in the intent; holding it down does not count again and again
	intent.tablet_press = _read_tablet_press(delta)  # The tablet key is read in every state, otherwise the tablet could not be put away
	if _want_raise_tablet:  # If we just opened a crate by pressing F,
		_want_raise_tablet = false  # this wish is used only once
		if hold != Humanoid.TabletHold.TWO_HAND:  # If the tablet is still put away or held with only one hand (opening a container needs the keyboard and mouse and the one-handed UI is too small, decided by the user on 2026-12-18),
			intent.tablet_press = CharacterIntent.TabletPress.LONG  # we long-press the tablet key for the player: the body checks the switch table, and both put-away and one-handed long presses become raising with two hands
	return intent


## Ask "holding the tablet this way, can we interact now": _read_intent() decides whether pressing F counts, and _update_interact_prompt() decides whether to show the prompt; both ask it, so the rule exists in only one copy.
## With no tablet in hand, or the tablet in one hand, we can interact: F is the character's key, and with one hand the keyboard is left to the character (decided by the user on 2026-12-19: everything that can be pressed with F counts).
## With two hands the keyboard all goes into the tablet, so we cannot interact; the frames of raising with one hand cannot either.
func _can_interact_now(hold: Humanoid.TabletHold, raising: bool) -> bool:
	return hold != Humanoid.TabletHold.TWO_HAND and not raising  # As long as it is not held with two hands and not in the middle of raising, we can interact


## _physics_process() calls this every frame after the body has moved: if we can interact now, ask the body who is the nearest interactable nearby, then ask it what the prompt says, join them into "F: toggle light" for the interact prompt; if we cannot interact or nothing is nearby we hand it an empty string (hidden).
## It only changes the picture, not the game state (rule 5).
func _update_interact_prompt() -> void:
	var target: Node3D = null  # First we assume there is nothing nearby to interact with
	if _lock_panel == null and _overlay == null and _can_interact_now(_body.get_tablet_hold(), _body.is_raising_tablet()):  # If we are not looking at a lock panel and holding the tablet this way allows interacting
		target = _body.get_interact_target()  # We ask the body: which interactable thing nearby is the nearest (the one interacted with when F is pressed is also it)
	if target == null:  # If we cannot interact, or there is not a single thing nearby
		_interact_prompt.set_text("")  # Hide the prompt
		return  # Do not go further
	var action_key := "UI_INTERACT_DEFAULT"  # Otherwise, first assume it does not say what to write about itself, and write "interact"
	if target.has_method(&"get_interact_prompt"):  # If it can say its own prompt (the switch says "toggle light", the door says "show keypad lock", a screw on the ground says "pick up screw")
		action_key = target.get_interact_prompt(_body)  # Use the text it says (a translation key, or text already assembled); we hand it the body, because for an item on the ground we need to see whether we can fit it on us
	_interact_prompt.set_text(tr("UI_INTERACT_PROMPT") % [_interact_key_name(), tr(action_key)])  # Join into "F: toggle light" and hand it to the interact prompt to show


## Called by _update_interact_prompt(): which letter the interact key has printed on it on the keyboard (the first key of interact in the input map).
## What is pressed is a position on the keyboard (a physical key), so we first convert it into the letter printed at that position on this computer's keyboard layout; if the key is changed in settings later, the prompt follows.
func _interact_key_name() -> String:
	for event in InputMap.action_get_events(&"interact"):  # We look at the keys bound to the interact action one by one
		var key := event as InputEventKey  # We only accept keyboard keys
		if key == null:  # If it is not a keyboard key (for example a gamepad bound later)
			continue  # look at the next one
		if key.physical_keycode != KEY_NONE and DisplayServer.get_name() == "headless":  # If it is bound to a physical position, but the game runs in a mode without a window (tests, scripts that measure cost),
			return OS.get_keycode_string(key.physical_keycode)  # there is no keyboard layout to ask (asking would report an error every frame, and when measuring cost in A10 we found this cost about 25 ms extra per frame), so we write directly the letter at this position on a US keyboard
		if key.physical_keycode != KEY_NONE:  # Otherwise, if it is bound to a physical position (our F is)
			return OS.get_keycode_string(DisplayServer.keyboard_get_keycode_from_physical(key.physical_keycode))  # Convert to the letter at this position on the current keyboard layout
		return OS.get_keycode_string(key.keycode)  # Otherwise we write the bound letter directly
	return "?"  # When not a single keyboard key is bound we write a question mark


## Decide whether the tablet key (Tab) in this frame is a short press, a long press, or neither. Called once every physics frame by _read_intent().
## While held we accumulate time, and the frame that just crosses the long press time counts as one long press; if released before the long press time, the frame of release counts as a short press.
func _read_tablet_press(delta: float) -> CharacterIntent.TabletPress:
	if Input.is_action_pressed(&"tablet"):  # Still held
		var before := _tablet_held_seconds
		_tablet_held_seconds += delta
		if before < tablet_long_press_seconds and _tablet_held_seconds >= tablet_long_press_seconds:
			return CharacterIntent.TabletPress.LONG  # Only the frame that crosses meets this, and continuing to hold does not count again
		return CharacterIntent.TabletPress.NONE
	# Not held: if it had been held (time greater than 0) but did not reach the long press time, it is a short press just released
	var is_short := _tablet_held_seconds > 0.0 and _tablet_held_seconds < tablet_long_press_seconds
	_tablet_held_seconds = 0.0  # Reset to zero, getting ready for the next press
	return CharacterIntent.TabletPress.SHORT if is_short else CharacterIntent.TabletPress.NONE


## While holding the tablet with two hands, _input() calls this for every keyboard action received (press, release, auto-repeat from holding):
## we hand this key as it is to the tablet system's canvas, and the place on the canvas where typing is going on (such as the thought pad's text box) behaves as if pressed by a real keyboard.
## Only the tablet key (Tab) is not handed over: it is always left to the player to put away and switch the tablet, so a Tab character cannot be typed in the tablet either. With the tablet in one hand not a single key is handed over (the keyboard controls only the character).
func _send_key_to_tablet_os(event: InputEventKey) -> void:
	if event.is_action(&"tablet"):  # If this key is the tablet key (whichever key it was changed to in the input map)
		return  # we do not hand it to the tablet; _read_tablet_press() still reads it, to put away or switch the tablet
	_tablet_os_viewport.push_input(event)  # We hand the other keys as they are to the tablet system's canvas; Chinese typed with an input method also comes in this way, one character at a time


## While holding the tablet, _unhandled_input() calls this for every mouse action received (movement or button):
## we work out which point on the tablet screen the mouse points at, convert this mouse action into a position on the tablet system's canvas, and hand it to the tablet system.
## When the mouse does not point at the screen we hand nothing. This is only this machine's input method; what happens inside the tablet system (opening windows and so on) is decided by the tablet system itself.
## With the tablet in one hand, if the focus lands on a text box after handing over, we make it give up focus at once: clicking a text box shows no cursor and does not open the system input method (with one hand the keyboard controls only the character). Buttons are not affected, and with one hand they can still be clicked.
func _send_mouse_to_tablet_os(event: InputEventMouse) -> void:
	var screen_uv := _get_mouse_screen_uv(event)  # First we ask: where on the tablet screen (0 to 1) does the mouse point; one hand and two hands each have their own calculation
	if screen_uv == TabletDevice.NOT_ON_SCREEN:  # If it did not hit the screen (clicked on the frame or outside the tablet)
		return  # we hand nothing, and this click does not count (GDD 5.8: only a click on this tablet's screen is valid)
	var os_event := event.duplicate() as InputEventMouse  # If it hit, we make a copy of this mouse action and leave the original alone
	os_event.position = screen_uv * Vector2(_tablet_os_viewport.size)  # Change the copy's position into pixels on the tablet system's canvas: screen position × canvas size (1280 × 768)
	os_event.global_position = os_event.position  # There is no outer layer beyond the canvas, so the "global position" is the same as the position
	_tablet_os_viewport.push_input(os_event, true)  # Then we hand it to the tablet system's canvas; the desktop icons, buttons and windows in the canvas react as if clicked by a real mouse
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:  # If this was the left button pressed (not movement, not release, not the right button),
		tablet_screen_clicked.emit()  # we tell others "the tablet screen was clicked"; the tablet sounds hear it and play the key click
	var focused := _tablet_os_viewport.gui_get_focus_owner()  # We look at who holds the focus in the tablet now
	var is_text_box := focused is LineEdit or focused is TextEdit  # Whether it is a text box that can be typed in (the rename panel's input box, the thought pad's text box)
	if _body.get_tablet_hold() != Humanoid.TabletHold.TWO_HAND and is_text_box:  # If we are not holding the tablet with two hands now (with one hand the keyboard controls only the character and does not go into the tablet), and the focus has landed on a text box
		_tablet_os_viewport.gui_release_focus()  # we make the text box give up focus at once; this way the system input method is not opened and the player pressing WASD is not swallowed into pinyin by the input method. We do not care when a button gets focus: if we took it away, the button would void this press, and with one hand buttons could not be clicked


## Called by _send_mouse_to_tablet_os(): works out where on the screen of "the tablet that can be operated now" the mouse points.
## With the tablet in one hand the one that can be operated is the demo tablet at the bottom right (using the small camera that shoots it); with two hands it is the one in hand (using the player's main camera). If it does not point at the screen we return TabletDevice.NOT_ON_SCREEN.
func _get_mouse_screen_uv(event: InputEventMouse) -> Vector2:
	if _body.get_tablet_hold() == Humanoid.TabletHold.ONE_HAND:  # If we hold the tablet with one hand now
		var event_in_box := _screen_tablet_container.make_input_local(event) as InputEventMouse  # We first convert the mouse position to "the position inside the demo tablet's frame"
		var mouse_in_view := event_in_box.position / _screen_tablet_container.stretch_shrink  # Then convert it to a pixel on the small 3D world's picture (the frame shrinks the picture by some factor, so here we divide back)
		var small_ray_origin := _screen_tablet_camera.project_ray_origin(mouse_in_view)  # Then from the camera that shoots the demo tablet we find the start of the line through this pixel
		var small_ray_direction := _screen_tablet_camera.project_ray_normal(mouse_in_view)  # and the direction of this line
		return _screen_tablet.get_screen_uv(small_ray_origin, small_ray_direction)  # Finally we ask the demo tablet: where on your screen does this line hit
	var ray_origin := _camera.project_ray_origin(event.position)  # Otherwise (the tablet in two hands), from the player's main camera we cast a ray through the mouse position, this is its start
	var ray_direction := _camera.project_ray_normal(event.position)  # and the direction of this line
	return _body.get_tablet().get_screen_uv(ray_origin, ray_direction)  # Ask the tablet in hand: where on your screen does this line hit


## Whether the local player is holding the tablet now (one hand or two both count).
## Called by _unhandled_input() and _on_tablet_hold_changed().
func _is_holding_tablet() -> bool:
	return _body.get_tablet_hold() != Humanoid.TabletHold.NONE


## After the tablet state changes, switch the mouse: holding the tablet = show the mouse (to click the tablet), putting the tablet away = lock the mouse (to turn the view).
## Called by the body's tablet_hold_changed signal (connected in _ready()). The mouse is only this machine's input method, not game state.
## Once the mouse is shown, _unhandled_input() no longer accumulates mouse movement, so the view naturally cannot turn.
## At the same time we tell the demo tablet at the bottom right whether to come out or go back: it comes out only when holding the tablet with one hand.
## Then we switch the tablet system's canvas on or off: it is drawn every frame while holding the tablet and not drawn when the tablet is put away (GDD 5.8: put away = powered off, costs no performance).
## When the tablet is put away, an open parts crate counts as closed (when empty it disappears, decided by the user on 2026-12-21).
## Finally, as long as it is not held with two hands, we make the text boxes in the tablet give up focus, and the system input method is closed with it.
func _on_tablet_hold_changed(_old_hold: Humanoid.TabletHold, new_hold: Humanoid.TabletHold) -> void:
	_look_delta = Vector2.ZERO  # Throw away the mouse movement not yet used before the switch, so the view does not jump at the moment of taking the tablet
	if _is_holding_tablet():
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE  # Show the mouse, so it can move freely over the screen
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED  # Lock and hide the mouse, back to turning the view
	_screen_tablet.set_shown(new_hold == Humanoid.TabletHold.ONE_HAND)  # If the new state is the tablet in one hand, we bring out the demo tablet; otherwise (put away or in two hands) it goes back off screen
	if _is_holding_tablet():  # If we are holding the tablet now (one hand or two)
		_tablet_os_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS  # we make the tablet system's canvas draw every frame, so the screens of both tablets show a live picture
	else:  # Otherwise (the tablet was put away)
		_tablet_os_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED  # we make the canvas stop and not draw, saving the graphics card's work; the screen is black anyway, so no difference can be seen
	if new_hold == Humanoid.TabletHold.NONE:  # If the tablet was put away,
		_inventory_source.tablet_put_down()  # tell the backpack's data entry point: if a parts crate is open, close it (when empty it disappears)
	if new_hold != Humanoid.TabletHold.TWO_HAND:  # If the new state is not the tablet in two hands (the keyboard no longer goes into the tablet)
		_tablet_os_viewport.gui_release_focus()  # we make the place being typed in the tablet give up focus; as soon as a text box loses focus it closes the system input method, so even with a Chinese input method on, the player pressing WASD is not swallowed by it


## Decide whether the camera should go to first person or third person (only sets the target, does not move the camera).
## Holding the tablet with two hands or holding the right button = first person, otherwise = third person. This only affects this machine's picture, not game state (rule 5).
func _update_view(aiming: bool) -> void:
	if _body.get_tablet_hold() == Humanoid.TabletHold.TWO_HAND:
		_view_target = FIRST_PERSON_BLEND
		_view_transition_seconds = tablet_transition_seconds  # Raising the tablet: a bit slower
		_view_is_tablet = true  # Raising the tablet: the camera ends up straightened
	elif aiming:
		_view_target = FIRST_PERSON_BLEND
		_view_transition_seconds = aim_transition_seconds  # Aiming: must be fast, otherwise the feel of shooting would be "sticky"
		_view_is_tablet = false  # Aiming: the camera keeps the direction the player is looking in
	else:
		_view_target = THIRD_PERSON_BLEND  # Back to third person: the transition time and _view_is_tablet are not changed, the way back is the way in


## Push the slider (_view_blend) a little toward the target (_view_target), and decide from the slider position whether to show our own body.
## Called once every drawn frame by _process(). When the transition time is 0 it jumps straight to the target.
func _move_view_blend(delta: float) -> void:
	if _view_transition_seconds <= 0.0:
		_view_blend = _view_target  # Transition time is 0: switch at once (this also avoids dividing by 0 below)
	else:
		# Push 1 / transition time per second: for example finishing in 0.15 s pushes 6.67 per second, and this frame pushes 6.67 × delta
		# move_toward: goes this much toward the target, but does not overshoot
		_view_blend = move_toward(_view_blend, _view_target, delta / _view_transition_seconds)
	# When the camera is about to enter the head we hide our own body, otherwise we would shoot the inside of the body
	_body.set_visual_visible(_view_blend < hide_body_at_blend)


## Place the only camera between the third-person position and the first-person position: _view_blend of 0 is the third-person position, and 1 is the eye position.
## Called once every drawn frame by _process(). Position and direction are blended together, so the camera also turns as it moves.
func _update_camera() -> void:
	if _lock_panel != null:  # If we are looking at a lock panel
		_camera.global_transform = _lock_panel.get_panel_view().global_transform  # we put the camera directly on the record point right in front of the lock, facing the lock squarely
		_camera.fov = lock_panel_fov  # Switch to the field of view for looking at the panel
		return  # The third-person and first-person placements below are not needed
	# smoothstep: turns the uniform slider into "slow start → fast in the middle → slow stop", so the camera moves more softly
	var eased := smoothstep(THIRD_PERSON_BLEND, FIRST_PERSON_BLEND, _view_blend)
	# Transform3D = position + rotation (+ scale); interpolate_with takes a middle value between two Transform3D by a ratio
	_camera.global_transform = _third_person_position.global_transform.interpolate_with(
		_get_first_person_transform(), eased)
	_camera.fov = lerpf(normal_fov, tablet_view_fov, eased) if _view_is_tablet else normal_fov  # When looking at the tablet, as the camera pushes in the field of view narrows slowly, and widens slowly again on leaving; aiming always uses the usual field of view


## Work out where the camera should be and which way it faces in first person. Called once every drawn frame by _update_camera().
## Each kind of first person has its own Marker3D record point under the camera pivot: aiming uses FirstPersonCameraPosition, looking at the tablet with two hands uses TabletCameraPosition.
## When aiming = the aiming record point as it is, following the direction the player is looking in (including the pivot's up-down angle);
## when looking at the tablet with two hands = first we take a "straightened pivot" (keeping only the left-right direction, without the up-down angle), then attach the tablet record point's own position and direction,
## so whether we looked up or down before taking the tablet, in the end the camera is at the eye position, looking down at the same angle, facing the tablet squarely.
## It only changes where the camera is placed this frame and does not change the camera pivot (_camera_pivot), so after the tablet is put down the camera goes back to the angle it was looking at.
func _get_first_person_transform() -> Transform3D:
	if not _view_is_tablet:
		return _first_person_position.global_transform  # Aiming: the aiming record point as it is, carrying the direction the player is looking in now
	var yaw := _camera_pivot.global_rotation.y  # Left-right direction: same as the camera pivot (with the tablet in two hands the body also faces this direction)
	# A "straightened camera pivot": the position is the same as the real pivot, and the direction keeps only left-right (no looking up or down, no tilting the head)
	var level_pivot := Transform3D(Basis.from_euler(Vector3(0.0, yaw, 0.0)), _camera_pivot.global_position)
	# Then we attach the tablet record point's own transform (where the eyes are, how much they look down) behind it, and get the camera's position and direction in the world
	return level_pivot * _tablet_camera_position.transform


## Called by the body's interacted signal (connected in _ready()): the body has just finished interacting with target by pressing F.
## If it interacted with a keypad lock, we pop up its panel; other things (the light switch) need nothing more on screen. It only changes this machine's picture, not game state (rule 5).
func _on_body_interacted(target: Node3D) -> void:
	if target is KeypadLock:  # If what was just interacted with is a keypad lock
		_open_lock_panel(target)  # we pop up this lock's panel
	elif target is SortiePoint:  # If what was just interacted with is the sortie point at the base tunnel mouth (Assignment 10),
		_open_map_select()  # we pop up the raid selection screen
	elif target is StorageBox:  # If what was just interacted with is a storage crate (decided by the user on 2026-12-18: raise the tablet with two hands and open the backpack, and the right column is this crate)
		_inventory_source.open_box(target)  # We tell the backpack's data entry point: the right column changes to this crate
		_tablet_os.open_inventory()  # Ask the tablet system to open the backpack (if it is already open, bring it to the front)
		_want_raise_tablet = true  # The next time we read the intent, raise the tablet with two hands


## Called by _on_body_interacted(): pop up the lock's panel. The camera cuts to right in front of the lock (_update_camera() places it every frame), the mouse changes from turning the view to a pointer so we can click the keys on the lock, and our own body is hidden in this machine's picture.
## While looking at the panel the character stays still (_read_intent() returns an empty intent); pressing F again, pressing Esc, clicking the "X" at the top right, walking out of range, and the lock being open for a while all close the panel.
func _open_lock_panel(lock: KeypadLock) -> void:
	_lock_panel = lock  # Note which lock we are looking at; _update_camera() gets from it where the camera should be placed
	_unlocked_seconds = 0.0  # Start counting from zero how long the lock has been open
	_lock_panel_hud.set_shown(true)  # Bring out the "X" button at the top right
	_look_delta = Vector2.ZERO  # Throw away the mouse movement not yet used, so the view does not jump after the panel is closed
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE  # Show the mouse, so we can click around on the lock
	_body.set_hidden_locally(true)  # Hide our own body in this machine's picture: the camera is in front of the lock and often lands right on us


## Called by _unhandled_input() when the left mouse button is clicked while looking at the panel: cast a ray from the camera through the mouse position, and ask the lock which digit key or the door handle was hit;
## if a digit key was hit we ask the lock to enter this digit, and if the door handle was hit we ask the lock to turn once (confirm the password).
## Whether it can be entered, whether the password is right, and how the lock changes are all decided by the lock itself (press_key(), try_open()); the brain only turns "where was clicked" into "which key was pressed".
func _click_lock_panel(mouse_position: Vector2) -> void:
	var ray_origin := _camera.project_ray_origin(mouse_position)  # First from the camera we find the start of the line through this pixel under the mouse
	var ray_direction := _camera.project_ray_normal(mouse_position)  # and the direction of this line
	var digit := _lock_panel.get_key_at(ray_origin, ray_direction)  # Then we ask the lock: which digit key did this line hit
	if digit != KeypadLock.NO_KEY:  # If a digit key was hit,
		_lock_panel.press_key(digit)  # we ask the lock to enter this digit
	elif _lock_panel.is_handle_at(ray_origin, ray_direction):  # Otherwise, if the door handle was hit,
		_lock_panel.try_open()  # we ask the lock to turn the door handle once; if the password is right the lock opens, and if not the lock clears


## Called by _unhandled_input() when a key on the keyboard is pressed while looking at the panel: if it is 0–9 on the numeric keypad, we ask the lock to enter this digit, the same as clicking that key with the mouse.
## Only the numeric keypad is accepted (decided so on purpose in the design): we look at the key's position on the keyboard, so NumLock on or off makes no difference; the row of digits above the main keyboard does not count.
func _press_lock_panel_numpad(event: InputEventKey) -> void:
	var key := event.physical_keycode  # This key's position on the keyboard (regardless of whether NumLock is on and what the keyboard layout is)
	if key < KEY_KP_0 or key > KEY_KP_9:  # If it is not 0 to 9 on the numeric keypad,
		return  # we do nothing (F and Esc are handled elsewhere)
	_lock_panel.press_key(key - KEY_KP_0)  # Otherwise, keypad 0 to 9 are numbered consecutively in Godot, so subtracting the number of 0 gives the digit on the key; we ask the lock to enter it


## Called by _physics_process() every physics frame while looking at the panel: see whether to close the panel this frame.
## Three cases close it: the player pressed F once more; the lock has been open for unlocked_panel_seconds seconds (first letting the player see the handle turn); the player's body is no longer in the lock's range (pushed away and so on).
func _check_lock_panel_close(delta: float) -> void:
	if Input.is_action_just_pressed(&"interact"):  # If the player pressed F once more,
		_close_lock_panel()  # we close the panel
	elif _lock_panel.is_open():  # Otherwise, if the lock is already open,
		_unlocked_seconds += delta  # we count how long it has been open,
		if _unlocked_seconds >= unlocked_panel_seconds:  # and when the time is up,
			_close_lock_panel()  # we close the panel, and the camera goes back behind the character to watch the door open
	elif not _lock_panel.can_interact(_body):  # Otherwise, if the lock says "I can't interact with you now" (the body left the range in front of the lock),
		_close_lock_panel()  # we close the panel automatically


## Close the lock's panel: called when F is pressed again, when walking out of range, when the lock has been open a while (_check_lock_panel_close()), when Esc is pressed (_unhandled_input()), and when "X" is clicked (LockPanelHud's close_pressed).
## First we ask the lock to clear the half-entered digits (next time it opens we enter from the start), then the camera goes back behind the character (_update_camera() places it as usual from the next frame), the mouse goes back to how it was before looking at the panel, and the body is shown again.
func _close_lock_panel() -> void:
	_lock_panel.clear_entered()  # First we ask the lock to clear the half-entered digits
	_lock_panel_hud.set_shown(false)  # Hide the "X" button
	_lock_panel = null  # We no longer look at any lock; _update_camera() and _read_intent() go back to their usual way
	_body.set_hidden_locally(false)  # Show our own body again
	if _is_holding_tablet():  # If the panel was opened while holding the tablet with one hand (the panel cannot be opened with two hands),
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE  # the mouse stays shown, and we go on to click the tablet at the bottom right
	else:  # Otherwise there is no tablet in hand,
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED  # lock and hide the mouse, back to turning the view


# ============================================================
# Feature functions: host UI covering the game picture (Assignment 10: raid selection, build menu)
# ============================================================
## Called by BuildController before opening a menu, and by _open_map_select() (a query point): whether a UI can be put over the screen now. It can only if we are not looking at a lock, no other UI covers the screen, and we are not holding the tablet with two hands.
func can_open_overlay() -> bool:
	return _overlay == null and _lock_panel == null and _body.get_tablet_hold() != Humanoid.TabletHold.TWO_HAND  # All three are met


## Called by BuildController and _open_map_select(): put a UI (CanvasLayer) over the game picture. While it covers, the character stays still, F cannot be pressed, and the mouse is shown for the UI.
## The UI is the picture of the host layer (rule 7c: only the host manages the mouse), so we are the ones who put it on and take it off.
func open_overlay(overlay: Node) -> void:
	if _overlay != null:  # If one is already covering,
		close_overlay()  # take it off first
	_overlay = overlay  # Note which one is covering; _read_intent(), _unhandled_input() and _update_interact_prompt() look at it
	add_child(overlay)  # Put it on the screen (its _ready() gives the focus to the first button)
	_look_delta = Vector2.ZERO  # Throw away the mouse movement not yet used, so the view does not jump after it is closed
	_interact_prompt.set_text("")  # Hide the interact prompt
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE  # Show the mouse, so buttons can also be clicked with the mouse


## Called when the UI is cancelled or a choice is made: take off the covering UI, and the mouse goes back to how it was.
func close_overlay() -> void:
	if _overlay == null:  # If nothing is covering,
		return  # we do nothing
	_overlay.queue_free()  # Delete the UI (deleted at the end of this frame)
	_overlay = null  # No longer covering
	if _is_holding_tablet():  # If we hold the tablet with one hand,
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE  # the mouse stays shown, to click the tablet
	else:  # Otherwise,
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED  # lock the mouse, back to turning the view


## Called by the start screen (StartMenu): make the player look toward the left-right direction yaw (radians, calculated the same way as the character's facing), with the up-down leveled.
## Whichever way the character faces when sitting down, the third-person camera looks that way from behind him; this is the position the start screen turns its camera to.
func look_toward(yaw: float) -> void:
	_camera_pivot.global_rotation = Vector3(0.0, yaw, 0.0)  # Turn the pivot left-right to yaw, with the up-down leveled
	_look_delta = Vector2.ZERO  # Throw away the mouse movement not yet used


## Called by the start screen every frame: the position and direction the player camera should be at now (third person over the shoulder), where the start screen's camera turns toward.
func get_camera_view() -> Transform3D:
	return _camera.global_transform  # The position _update_camera() placed every frame


## Called by the start screen: the player camera's field of view (degrees); when the start screen's camera has turned over, its field of view becomes this too.
func get_camera_fov() -> float:
	return _camera.fov


## Called when the start screen has finished turning its camera: go back to shooting the picture with the player's own camera.
func use_own_camera() -> void:
	_camera.make_current()  # The player camera shoots the picture again


## Called by tests: the UI covering the screen now (null if none).
func get_overlay() -> Node:
	return _overlay


## Called by _on_body_interacted() when F is pressed to deploy: pop up the raid selection screen. If one map is chosen we ask GameFlow to deploy, and on cancel we take it off.
func _open_map_select() -> void:
	if not can_open_overlay():  # If a UI cannot be put over the screen now,
		return
	var map_select: MapSelect = MAP_SELECT_SCENE.instantiate()  # Create the raid selection screen
	map_select.map_chosen.connect(_on_map_chosen)  # A map was chosen
	map_select.cancelled.connect(close_overlay)  # On cancel we take it off
	open_overlay(map_select)  # Put it on


## Called by the raid selection screen's map_chosen signal: take off the UI and ask the host GameFlow to deploy (hand what is in hand to the backend, save, change the map).
func _on_map_chosen(map_data: RaidMapData) -> void:
	close_overlay()  # First we take off the UI
	Autoloads.game_flow().deploy(map_data)  # Then deploy
