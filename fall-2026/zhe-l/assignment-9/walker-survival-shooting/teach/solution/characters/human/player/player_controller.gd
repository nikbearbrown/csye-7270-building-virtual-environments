# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name PlayerController  # Global class name: the player brain
extends Node3D  # Extends Node3D: so the camera under it moves along with the body
## Player brain (code rule 7a): reads keyboard and mouse, turns the local camera, packs the input into an intent, and hands it to the body.
## Attached under the humanoid body (Humanoid); its parent is the body it drives.
## The mouse turns only the camera, not the character; the body decides its facing from the move direction.

# ============================================================
# Constants: values defined once that never change
# ============================================================
const PLAYER_GROUP := &"players"  # Every player body joins this group (rule 6: never assume there is only one player)
const THIRD_PERSON_BLEND := 0.0  # View blend value: camera fully at the third-person position
const FIRST_PERSON_BLEND := 1.0  # View blend value: camera fully at the first-person position

# ============================================================
# Exported variables (@export): feel parameters shown in the Inspector and tuned there
# ============================================================
## Camera feel parameters (code rule 1a): tuned in the Inspector, not hard-coded.
@export var mouse_sensitivity: float = 0.0025  # Radians the view turns per pixel of mouse movement
@export_range(-89.0, 0.0) var pitch_min_degrees: float = -70.0  # How far down you can look, in degrees
@export_range(0.0, 89.0) var pitch_max_degrees: float = 60.0  # How far up you can look, in degrees
@export var tablet_long_press_seconds: float = 0.4  # Seconds the tablet key must be held to count as a long press; released sooner = short press
@export var aim_transition_seconds: float = 0.15  # Seconds for the camera to move from third person to the eyes when aiming with the right button (0 = cut instantly)
@export var tablet_transition_seconds: float = 0.35  # Seconds for the camera to move from third person to the eyes when holding the tablet in both hands
@export_range(0.0, 1.0) var hide_body_at_blend: float = 0.7  # Hide your own body once the view blend passes this value (the camera is nearly inside the head)
@export var normal_fov: float = 75.0  # The camera's field of view (vertical, degrees): used everywhere except when looking at the tablet two-handed, aiming included
@export var tablet_view_fov: float = 40.0  # The field of view when looking at the tablet two-handed: narrower than usual, so the tablet looks bigger in the frame and the text on the screen is readable

# ============================================================
# Member variables: state used inside this script (leading underscore = internal to this script)
# ============================================================
var _look_delta := Vector2.ZERO  # Mouse movement accumulated between two physics frames, processed together in the physics frame
var _tablet_held_seconds := 0.0  # Seconds the tablet key has been held; reset on release
var _view_blend := THIRD_PERSON_BLEND  # View blend value (the "slider"): 0 = third person, 1 = first person, in between = mid-transition
var _view_target := THIRD_PERSON_BLEND  # Where the slider is heading: 0 or 1. The slider is pushed toward it a little every frame
var _view_transition_seconds := 0.0  # How long this transition takes. Set when entering first person, reused when going back (leave the way you came in)
var _view_is_tablet := false  # Whether this first-person view is because of the two-handed tablet: yes = the camera ends up level, facing the tablet. Reused when going back

# ============================================================
# Node references (@onready): nodes the script uses
# ============================================================
# @onready: assigned after the node enters the scene tree and its children are ready
@onready var _body: Humanoid = get_parent() as Humanoid  # Parent node: the humanoid body this brain drives
@onready var _camera_pivot: Node3D = $CameraPivot  # Camera pivot: looking left/right turns its Y axis, up/down turns its X axis
@onready var _shoulder_arm: SpringArm3D = $CameraPivot/ShoulderArm  # The shoulder arm reaching to the right: pushes the camera from the middle of the head to behind the right shoulder, and shortens if there is a wall on the right, so the camera is never pushed into the wall
@onready var _spring_arm: SpringArm3D = $CameraPivot/ShoulderArm/SpringArm3D  # The camera arm that shortens: it reaches backward from the end of the shoulder arm, and shortens if there is a wall behind
@onready var _third_person_position: Marker3D = $CameraPivot/ShoulderArm/SpringArm3D/ThirdPersonCameraPosition  # Where the camera belongs in third person: at the camera arm's end, dodging walls with it
@onready var _first_person_position: Marker3D = $CameraPivot/FirstPersonCameraPosition  # The first-person marker for aiming: where the camera belongs and how it faces
@onready var _tablet_camera_position: Marker3D = $CameraPivot/TabletCameraPosition  # The first-person marker for looking at the tablet two-handed: the model's eyes, looking down at the tablet (both the position and the downward angle are stored on the node)
@onready var _camera: Camera3D = $PlayerCamera  # The only camera that actually renders; placed between the two positions above every frame
@onready var _screen_tablet: ScreenTablet = $ScreenTabletLayer/SubViewportContainer/SubViewport/ScreenTablet  # The demo tablet in the lower right: it slides in from the right edge of the screen when the tablet is held one-handed, and it is the one the player operates with the mouse later; we tell it in _on_tablet_hold_changed() whether to come out or go back
@onready var _tablet_os_viewport: SubViewport = $TabletOSViewport  # The tablet OS canvas: the whole game has only this one tablet OS drawn on it; _ready() hands the picture it draws to the screens of both tablets
@onready var _screen_tablet_container: SubViewportContainer = $ScreenTabletLayer/SubViewportContainer  # The frame that lays the demo tablet's small 3D world over the game picture; the mouse position must first be converted to a position inside it
@onready var _screen_tablet_camera: Camera3D = $ScreenTabletLayer/SubViewportContainer/SubViewport/ScreenTabletCamera  # The camera that films the demo tablet; we shoot a line from it through the mouse position and see where it hits the screen


# ============================================================
# Engine callbacks: functions Godot calls automatically at set times (the entry points; GDScript has no main)
# ============================================================
## Called by Godot: runs once after the node and its children have entered the scene tree; used for setup.
func _ready() -> void:
	_body.add_to_group(PLAYER_GROUP)  # Put the body in the players group; monsters will pick targets from this group
	_shoulder_arm.add_excluded_object(_body.get_rid())  # When the shoulder arm checks for walls it also ignores the body's own capsule; it starts from the middle of the body, so without this it would hit itself as soon as it reached out
	_spring_arm.add_excluded_object(_body.get_rid())  # When the camera arm checks for walls, ignore the body's own capsule
	_camera.make_current()  # Render with the player camera (replaces preview_camera in the scene)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED  # Lock and hide the mouse; mouse movement only turns the view
	_body.tablet_hold_changed.connect(_on_tablet_hold_changed)  # When the tablet state changes, switch the mouse (locked / visible)
	if not _body.is_node_ready():  # The brain is a child of the body, and Godot readies the children before the parent, so at this moment the body may not be ready yet and may not know which tablet is in its hand
		await _body.ready  # If so, we wait for the body to emit ready (it is ready now) before going on
	var tablet_os_image := _tablet_os_viewport.get_texture()  # We get the picture of the tablet OS canvas; every time the canvas draws a frame, this picture changes with it
	_body.get_tablet().set_screen_image(tablet_os_image)  # Then we hand the picture to the screen of the tablet in the body's hand
	_screen_tablet.set_screen_image(tablet_os_image)  # Then we hand the same picture to the demo tablet in the lower right; both show the same single tablet OS (GDD 5.8)


## Called by Godot: runs first for every input event (keyboard, mouse), earlier than the UI and earlier than every node's _unhandled_input().
## Here it handles only one thing: while the tablet is held two-handed, it hands the keyboard to the tablet OS and then "eats" the key.
## It must be this early: nodes after the player in base.tscn (for example the debug V key that toggles vsync) receive _unhandled_input() first,
## so handing it over in the player's _unhandled_input() would be too late, and typing a v into the tablet would also toggle vsync.
## Walk, run, jump and the tablet key are asked directly in _read_intent() ("is it held right now?"), so "eating" does not affect them, and Tab still puts the tablet away.
func _input(event: InputEvent) -> void:
	if event is InputEventKey and _body.get_tablet_hold() == Humanoid.TabletHold.TWO_HAND:  # If this is a keyboard action and the tablet is held two-handed now
		_send_key_to_tablet_os(event)  # we hand it to the tablet OS (except the tablet key Tab, see that function)
		get_viewport().set_input_as_handled()  # Then we tell Godot this key has been handled, so the nodes after it (including _unhandled_input) never receive it


## Called by Godot: runs for every input event (keyboard, mouse) that the UI or other nodes did not handle.
## Only handles the mouse here: while the tablet is held, it hands the mouse to the tablet OS; otherwise it records mouse movement, Esc frees the mouse, and clicking the view locks it again.
## The keyboard while holding the tablet two-handed has already been handed to the tablet and eaten in _input(), so it never gets here.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouse and _is_holding_tablet():  # If this is a mouse action (movement or a button) and the tablet is held now (one-handed or two-handed)
		_send_mouse_to_tablet_os(event)  # we hand it to the tablet OS
		return  # While the tablet is held the mouse is only for clicking the tablet, so we skip turning the view and locking the mouse below
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_look_delta += (event as InputEventMouseMotion).relative  # Accumulate mouse movement, processed in the physics frame
	elif event.is_action_pressed(&"ui_cancel"):  # ui_cancel is a built-in Godot action, Esc by default
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE  # Free the mouse
	elif event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		if not _is_holding_tablet():  # While holding the tablet the mouse is for clicking the tablet, so a click must not lock it again
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED  # Click the view while the mouse is free to lock it again


## Called by Godot: runs once per physics frame (60 times a second by default); delta is the seconds since the last frame.
## First turns the local camera, then reads the intent and hands it to the body, and finally decides which view the camera heads for from the aim and tablet state.
func _physics_process(delta: float) -> void:
	_rotate_camera()
	var intent := _read_intent(delta)
	_body.apply_intent(intent, delta)
	_screen_tablet.set_screen_allowed(_body.is_tablet_screen_lit())  # Then we tell the demo tablet in the lower right whether the tablet in hand is lit, so its screen lights at the same moment
	_update_view(intent.aim)


## Called by Godot: runs once per rendered frame (follows the frame rate, so more or fewer times than physics frames), after this frame's physics frame.
## First pushes the slider toward its target a little, then places the camera. It is here rather than in the physics frame so the camera arm has finished dodging walls this frame.
func _process(delta: float) -> void:
	_move_view_blend(delta)
	_update_camera()


# ============================================================
# Functions: our own functions, called by the callbacks above
# ============================================================
## Turns the local camera by the mouse movement accumulated over this time: left/right turns the pivot's Y axis, up/down its X axis.
## Turns only the camera, not the character. The camera is local "presentation", so it is not part of the intent (rule 5).
func _rotate_camera() -> void:
	_camera_pivot.rotation.y -= _look_delta.x * mouse_sensitivity  # Mouse right, view right (negative direction around Y)
	_camera_pivot.rotation.x = clampf(  # clampf: limits a value between a minimum and a maximum
		_camera_pivot.rotation.x - _look_delta.y * mouse_sensitivity,  # Mouse up, look up
		deg_to_rad(pitch_min_degrees), deg_to_rad(pitch_max_degrees))  # Degrees converted to radians
	_look_delta = Vector2.ZERO  # The mouse movement is used up; reset and start accumulating again


## Reads this frame's keys and camera facing into a CharacterIntent. Reads input only, moves nothing.
## Filtered by the tablet state (design document section 5.8): whatever is not put in the intent, the body does not do this frame.
##   Not holding the tablet: everything is allowed.
##   One-handed: walking only; no sprint, jump, aim or interact (shooting and using medicine will go here later too).
##   Two-handed: operating the tablet only; walk, sprint, jump and aim are not put in the intent.
func _read_intent(delta: float) -> CharacterIntent:
	var intent := CharacterIntent.new()  # Everything in a new intent defaults to "don't" (zero, false)
	var hold := _body.get_tablet_hold()  # Ask the body: is the tablet held now, and how?
	var raising := _body.is_raising_tablet()  # Then we ask the body whether the one-handed raise is still under way (a query point): while it is, no movement goes into the intent
	intent.look_yaw = _camera_pivot.global_rotation.y  # The player's "look direction" = the camera's left/right facing in the world
	if hold != Humanoid.TabletHold.TWO_HAND and not raising:  # Walking only when not holding the tablet two-handed and not in the middle of the raise
		# get_vector combines four direction keys into a 2D vector whose length stays at most 1 when moving diagonally
		intent.move = Input.get_vector(&"move_left", &"move_right", &"move_back", &"move_forward")
	if hold == Humanoid.TabletHold.NONE and not raising:  # Sprint, jump and aim only with no tablet in hand and not in the middle of the raise
		intent.sprint = Input.is_action_pressed(&"sprint")  # True for as long as it is held
		intent.jump = Input.is_action_just_pressed(&"jump")  # True only on the frame it was just pressed
		intent.aim = Input.is_action_pressed(&"aim")  # True for as long as the right button is held
		intent.interact = Input.is_action_just_pressed(&"interact")  # If the player has just pressed F this frame, we write "wants to interact" into the intent; holding the key does not count again
	intent.tablet_press = _read_tablet_press(delta)  # The tablet key is read in every state, or the tablet could never be put away
	return intent


## Decides whether the tablet key (Tab) was a short press, a long press, or neither this frame. Called once per physics frame by _read_intent().
## While held, time accumulates; the frame that crosses the long-press time counts as one long press. Released before the long-press time, the release frame counts as a short press.
func _read_tablet_press(delta: float) -> CharacterIntent.TabletPress:
	if Input.is_action_pressed(&"tablet"):  # Still held
		var before := _tablet_held_seconds
		_tablet_held_seconds += delta
		if before < tablet_long_press_seconds and _tablet_held_seconds >= tablet_long_press_seconds:
			return CharacterIntent.TabletPress.LONG  # Only the crossing frame matches, so holding on does not count again
		return CharacterIntent.TabletPress.NONE
	# Not held: it was held (time above 0) but not for the long-press time, so it was just released as a short press
	var is_short := _tablet_held_seconds > 0.0 and _tablet_held_seconds < tablet_long_press_seconds
	_tablet_held_seconds = 0.0  # Reset, ready for the next press
	return CharacterIntent.TabletPress.SHORT if is_short else CharacterIntent.TabletPress.NONE


## While the tablet is held two-handed, _input() calls this every time it receives a keyboard action (press, release, or the repeats of a held key):
## we hand the key unchanged to the tablet OS canvas, and the place on the canvas currently being typed into (for example the thought pad's text box) behaves as if a real keyboard had pressed it.
## Only the tablet key (Tab) is not handed over: it always stays with the player for putting away and switching the tablet, so a Tab character cannot be typed in the tablet either. When holding the tablet one-handed no key is handed over at all (the keyboard only controls the character).
func _send_key_to_tablet_os(event: InputEventKey) -> void:
	if event.is_action(&"tablet"):  # If this key is the tablet key (whatever key it has been remapped to in the input map)
		return  # we do not hand it to the tablet; _read_tablet_press() still reads it and puts away or switches the tablet
	_tablet_os_viewport.push_input(event)  # Every other key we hand unchanged to the tablet OS canvas; Chinese text typed with an input method also comes in this way, one character at a time


## While the tablet is held, _unhandled_input() calls this every time it receives a mouse action (movement or a button):
## we work out which point on the tablet screen the mouse points at, turn this mouse action into a position on the tablet OS canvas, and hand it to the tablet OS.
## When the mouse is not pointing at the screen we hand over nothing. This is only the local input method; what happens inside the tablet OS (opening windows and so on) is decided by the tablet OS itself.
## When holding the tablet one-handed, if the focus lands on a text box after handing over, we make it give up the focus at once: clicking a text box shows no cursor and does not open the system IME (one-handed, the keyboard only controls the character). Buttons are not affected, so they can still be clicked one-handed.
func _send_mouse_to_tablet_os(event: InputEventMouse) -> void:
	var screen_uv := _get_mouse_screen_uv(event)  # First we ask: where on the tablet screen does the mouse point (0 to 1); one-handed and two-handed each have their own way of working it out
	if screen_uv == TabletDevice.NOT_ON_SCREEN:  # If it did not hit the screen (the click is on the frame or outside the tablet)
		return  # we hand over nothing, and this click does not count (GDD 5.8: only a click on this tablet's screen counts)
	var os_event := event.duplicate() as InputEventMouse  # If it hit, we make a copy of this mouse action and leave the original alone
	os_event.position = screen_uv * Vector2(_tablet_os_viewport.size)  # We change the copy's position to a pixel on the tablet OS canvas: screen position × canvas size (1280 × 768)
	os_event.global_position = os_event.position  # There is no outer layer around the canvas, so the "global position" is the same as the position
	_tablet_os_viewport.push_input(os_event, true)  # Then we hand it to the tablet OS canvas; the desktop icons, buttons and windows on the canvas react as if a real mouse had clicked them
	var focused := _tablet_os_viewport.gui_get_focus_owner()  # We take a look at who holds the focus in the tablet now
	var is_text_box := focused is LineEdit or focused is TextEdit  # Whether it is a text box that can be typed into (the rename panel's input box, the thought pad's text box)
	if _body.get_tablet_hold() != Humanoid.TabletHold.TWO_HAND and is_text_box:  # If the tablet is not held two-handed now (one-handed, the keyboard only controls the character and does not go into the tablet), and the focus has landed on a text box
		_tablet_os_viewport.gui_release_focus()  # we make the text box give up the focus at once; that way the system IME does not open, and the player's WASD is not swallowed by the IME as pinyin. We leave it alone when a button gets the focus: if we took it away, the button would cancel this press, and buttons could not be clicked one-handed


## _send_mouse_to_tablet_os() calls this: it works out where the mouse points on the screen of "the tablet that can be operated right now".
## When holding the tablet one-handed, the one that can be operated is the demo tablet in the lower right (using the small camera that films it); when holding it two-handed, it is the one in hand (using the player's main camera). If the mouse is not on the screen, it returns TabletDevice.NOT_ON_SCREEN.
func _get_mouse_screen_uv(event: InputEventMouse) -> Vector2:
	if _body.get_tablet_hold() == Humanoid.TabletHold.ONE_HAND:  # If the tablet is held one-handed now
		var event_in_box := _screen_tablet_container.make_input_local(event) as InputEventMouse  # we first convert the mouse position to "the position inside the demo tablet's frame"
		var mouse_in_view := event_in_box.position / _screen_tablet_container.stretch_shrink  # then to a pixel in the small 3D world's picture (the frame shrank the picture by some factor, so we divide it back here)
		var small_ray_origin := _screen_tablet_camera.project_ray_origin(mouse_in_view)  # Then, on the camera that films the demo tablet, we find the start of the line that passes through this pixel
		var small_ray_direction := _screen_tablet_camera.project_ray_normal(mouse_in_view)  # and the direction of this line
		return _screen_tablet.get_screen_uv(small_ray_origin, small_ray_direction)  # Finally we ask the demo tablet: where on your screen does this line hit
	var ray_origin := _camera.project_ray_origin(event.position)  # Otherwise (holding the tablet two-handed), we shoot a line from the player's main camera through the mouse position; this is its start
	var ray_direction := _camera.project_ray_normal(event.position)  # and the direction of this line
	return _body.get_tablet().get_screen_uv(ray_origin, ray_direction)  # We ask the tablet in hand: where on your screen does this line hit


## Whether the local player is holding the tablet now (one-handed or two-handed both count).
## Called by _unhandled_input() and _on_tablet_hold_changed().
func _is_holding_tablet() -> bool:
	return _body.get_tablet_hold() != Humanoid.TabletHold.NONE


## Switches the mouse after the tablet state changes: holding the tablet = show the mouse (for clicking the tablet), tablet put away = lock the mouse (for turning the view).
## Called by the body's tablet_hold_changed signal (connected in _ready()). The mouse is only the local input method, not game state.
## Once the mouse is visible, _unhandled_input() stops accumulating mouse movement, so the view naturally stops turning.
## At the same time we tell the demo tablet in the lower right whether to come out or go back: it comes out only while the tablet is held one-handed.
## Then we switch the tablet OS canvas on or off: while the tablet is held it draws every frame, while the tablet is put away it does not draw (GDD 5.8: put away = powered off, costs no performance).
## Finally, whenever the tablet is not held two-handed, we make the text box in the tablet give up the focus, and the system IME closes with it.
func _on_tablet_hold_changed(_old_hold: Humanoid.TabletHold, new_hold: Humanoid.TabletHold) -> void:
	_look_delta = Vector2.ZERO  # Drop mouse movement not yet used before the switch, so the view doesn't jerk when taking the tablet
	if _is_holding_tablet():
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE  # Show the mouse; it can move freely on screen
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED  # Lock and hide the mouse; back to turning the view
	_screen_tablet.set_shown(new_hold == Humanoid.TabletHold.ONE_HAND)  # If the new state is one-handed, we let the demo tablet come out; otherwise (put away or two-handed) it goes back off screen
	if _is_holding_tablet():  # If the tablet is held now (one-handed or two-handed)
		_tablet_os_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS  # we let the tablet OS canvas draw every frame, so the screens of both tablets show a live picture
	else:  # Otherwise (the tablet has been put away)
		_tablet_os_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED  # we stop the canvas drawing, saving the graphics card's work; the screen is dark anyway, so there is no visible difference
	if new_hold != Humanoid.TabletHold.TWO_HAND:  # If the new state is not two-handed (the keyboard no longer goes into the tablet)
		_tablet_os_viewport.gui_release_focus()  # we make the place being typed into in the tablet give up the focus; as soon as a text box loses the focus it closes the system IME, so a player with the Chinese IME on pressing WASD is not swallowed by it


## Decides whether the camera should head for first or third person (only sets the target, does not move the camera).
## Two-handed tablet or right button held = first person, otherwise third person. This only affects the local picture, not game state (rule 5).
func _update_view(aiming: bool) -> void:
	if _body.get_tablet_hold() == Humanoid.TabletHold.TWO_HAND:
		_view_target = FIRST_PERSON_BLEND
		_view_transition_seconds = tablet_transition_seconds  # Raising the tablet: a little slower
		_view_is_tablet = true  # Raising the tablet: the camera ends up level
	elif aiming:
		_view_target = FIRST_PERSON_BLEND
		_view_transition_seconds = aim_transition_seconds  # Aiming: must be fast, or shooting feels "sticky"
		_view_is_tablet = false  # Aiming: the camera keeps the player's own look direction
	else:
		_view_target = THIRD_PERSON_BLEND  # Back to third person: transition time and _view_is_tablet unchanged, leave the way you came in


## Pushes the slider (_view_blend) toward the target (_view_target) a little, and shows or hides your own body by the slider position.
## Called once per rendered frame by _process(). With a transition time of 0 it jumps straight to the target.
func _move_view_blend(delta: float) -> void:
	if _view_transition_seconds <= 0.0:
		_view_blend = _view_target  # Transition time 0: cut instantly (this also avoids dividing by 0 below)
	else:
		# Push 1 / transition time per second: e.g. finishing in 0.15 s means 6.67 per second, so 6.67 × delta this frame
		# move_toward: moves toward the target by this much, but never overshoots
		_view_blend = move_toward(_view_blend, _view_target, delta / _view_transition_seconds)
	# Hide your own body when the camera is nearly inside the head, or it would film the inside of the body
	_body.set_visual_visible(_view_blend < hide_body_at_blend)


## Places the one camera between the third-person and first-person positions: _view_blend 0 = third-person position, 1 = the eyes.
## Called once per rendered frame by _process(). Position and orientation are blended together, so the camera also turns as it moves.
func _update_camera() -> void:
	# smoothstep: turns the even slider into "slow start -> fast middle -> slow stop", so the camera moves more softly
	var eased := smoothstep(THIRD_PERSON_BLEND, FIRST_PERSON_BLEND, _view_blend)
	# Transform3D = position + rotation (+ scale); interpolate_with takes the in-between value of two Transform3Ds by a ratio
	_camera.global_transform = _third_person_position.global_transform.interpolate_with(
		_get_first_person_transform(), eased)
	_camera.fov = lerpf(normal_fov, tablet_view_fov, eased) if _view_is_tablet else normal_fov  # When looking at the tablet, the field of view narrows gradually as the camera pushes in, and widens gradually again on the way out; aiming always uses the normal field of view


## Works out where the camera belongs, and how it faces, in first person. Called once per rendered frame by _update_camera().
## Each kind of first person has its own Marker3D under the camera pivot: aiming uses FirstPersonCameraPosition, looking at the tablet two-handed uses TabletCameraPosition.
## Aiming = the aiming marker as it is, following the player's look direction (including the pivot's up/down angle);
## looking at the tablet two-handed = first take a "levelled pivot" (keep only the left/right facing, no up/down angle), then chain the tablet marker's own position and facing onto it,
## so whether you looked up or down before taking the tablet, the camera ends at the eye position, looking down at the same angle, square to the tablet.
## Only changes where the camera sits this frame, not the camera pivot (_camera_pivot), so after putting the tablet down the camera returns to the old view angle.
func _get_first_person_transform() -> Transform3D:
	if not _view_is_tablet:
		return _first_person_position.global_transform  # Aiming: the aiming marker as it is, with the player's current look direction
	var yaw := _camera_pivot.global_rotation.y  # Left/right facing: the same as the camera pivot (with the two-handed tablet the body also faces this way)
	# A "levelled camera pivot": the same position as the real pivot, with only the left/right facing kept (no looking up or down, no head tilt)
	var level_pivot := Transform3D(Basis.from_euler(Vector3(0.0, yaw, 0.0)), _camera_pivot.global_position)
	# Then chain the tablet marker's own transform (where the eyes are, how far down they look) onto it, to get the camera's position and facing in the world
	return level_pivot * _tablet_camera_position.transform

