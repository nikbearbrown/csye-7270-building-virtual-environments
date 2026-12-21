# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name StartMenu  # Global class name: the start screen
extends Node  # An ordinary node: under it hang the start screen's camera (3D) and the title and buttons (a layer on the screen)
## The start screen when the game starts (storyboard panels 1 and 2, decided by the user on 2026-12-20): the main character sits on the steps going down from the base's central platform to the right track (changed by the user on 2026-12-21 from the platform edge), the camera faces him straight on, and he is on the right of the frame;
## the title (a placeholder) is at the top left, "Start game" and "Quit" at the bottom left, "Start game" has focus when it opens, and it can be used with the keyboard alone (Assignment 10).
## Pressing "Start game": the title and buttons fade out, the camera turns in about 1 second to the player camera's third-person over-the-shoulder position, and at the same time the main character stands straight up from the steps; as soon as the turn is done, the player can act.
## It is the host layer's screen (rule 7c): GameFlow creates it and asks the player brain to open_overlay() it on top (while it is on, the character does not move and the mouse goes to the interface), and when the turn is done the brain calls close_overlay() to delete it.


# ============================================================
# Exported variables (@export)
# ============================================================
@export var turn_seconds: float = 1.0  # Feel value: how many seconds the camera takes to turn from the start screen to third person (decided by the user on 2026-12-20: about 1 second)
@export var fade_seconds: float = 0.3  # Feel value: how many seconds the title and buttons take to fade out
@export var orbit_height: float = 0.8  # Feel value: how high the axis the camera turns around is (metres up from the main character's soles, about chest height when sitting)


# ============================================================
# Member variables
# ============================================================
var _seat: Node3D = null  # The place the main character sits (TitleSeat in the base map); if there is none, he does not sit
var _camera_spot: Node3D = null  # The place of the start screen camera (TitleCamera in the base map); if there is none, we do not change the camera
var _brain: PlayerController = null  # The player brain that has put us on (our parent node)
var _body: Humanoid = null  # The main character's body (the brain's parent node)
var _turning := false  # Whether the camera is turning (after "Start game" was pressed)
var _turn_time := 0.0  # How many seconds the camera has turned
var _from := Transform3D.IDENTITY  # Where the camera was when the turn started
var _from_fov := 0.0  # The field of view when the turn started


# ============================================================
# Node references
# ============================================================
@onready var _camera: Camera3D = $TitleCamera  # The start screen camera: it faces the sitting main character
@onready var _screen: Control = $Menu/Screen  # The whole screen of title and buttons; when fading out we change its transparency
@onready var _start_button: Button = $Menu/Screen/List/Start  # "Start game"
@onready var _quit_button: Button = $Menu/Screen/List/Quit  # "Quit"


# ============================================================
# Engine callbacks
# ============================================================
## Godot calls this once when the brain puts us on (add_child): the main character sits down, the camera is aimed at him, the player camera is turned in advance to behind him, and focus goes to "Start game".
func _ready() -> void:
	_brain = get_parent() as PlayerController  # What has put us on is the player brain
	_body = _brain.get_parent() as Humanoid if _brain != null else null  # The brain's parent node is the body
	_start_button.pressed.connect(_on_start_pressed)  # Clicking "Start game"
	_quit_button.pressed.connect(_on_quit_pressed)  # Clicking "Quit"
	if _body != null and _seat != null:  # If there is a main character and a seat,
		_body.sit_down(_seat.global_transform)  # the main character sits on the steps
		var forward := -_seat.global_basis.z  # Which way the seat faces (which way the main character's face points)
		_brain.look_toward(atan2(-forward.x, -forward.z))  # The player camera turns to behind the main character, looking the same direction; when the camera turns, it turns to there
	if _camera_spot != null:  # If there is a place for the start screen camera,
		_camera.global_transform = _camera_spot.global_transform  # the camera is moved there
		_camera.make_current()  # and it is the one that films the screen
	_start_button.grab_focus()  # Focus goes to "Start game": with the keyboard alone, Enter starts


## Godot calls this every frame: while turning, it pushes the camera bit by bit from the start screen's place to the player camera's place (slow start, slow stop), and after turn_seconds are full it hands over to the player.
func _process(delta: float) -> void:
	if not _turning:  # If "Start game" has not been pressed yet,
		return  # the camera does not move
	_turn_time += delta  # Count up
	var weight := smoothstep(0.0, 1.0, minf(_turn_time / turn_seconds, 1.0))  # How many tenths of the way we have gone: slow start -> fast in the middle -> slow stop
	_camera.global_transform = _orbit(_from, _brain.get_camera_view(), weight)  # It turns around the main character (a straight push would go through the main character's body); the brain places the player camera's position every frame
	_camera.fov = lerpf(_from_fov, _brain.get_camera_fov(), weight)  # The field of view slowly becomes the player camera's too
	if _turn_time >= turn_seconds:  # If the turn is full,
		_finish()  # we hand over to the player


# ============================================================
# Feature functions
# ============================================================
## GameFlow calls this before it puts us on: it hands us the place the main character sits and the camera's place (either can be null).
func setup(seat: Node3D, camera_spot: Node3D) -> void:
	_seat = seat  # Note the seat; _ready() makes the main character sit there
	_camera_spot = camera_spot  # Note the camera's place; _ready() puts the camera there


## Called when "Start game" is pressed: the buttons cannot be pressed again, the title and buttons fade out, the main character stands up, and the camera starts to turn; if there is no start screen camera, we hand over straight away.
func _on_start_pressed() -> void:
	_start_button.disabled = true  # Pressing once is enough
	_quit_button.disabled = true  # We cannot quit while turning either
	if _body != null:  # If there is a main character,
		_body.stand_up()  # he stands up from the steps (1 second)
	if _camera_spot == null or _brain == null:  # If there is no start screen camera,
		_finish()  # we hand over to the player directly
		return
	create_tween().tween_property(_screen, "modulate:a", 0.0, fade_seconds)  # The title and buttons fade out
	_from = _camera.global_transform  # Note where the camera starts turning from
	_from_fov = _camera.fov  # and the field of view at the start
	_turn_time = 0.0  # Count from the start
	_turning = true  # _process() starts turning the camera


## Called when _process() has finished turning, or when there is no camera: it switches back to the player camera and asks the brain to take us down (the character can move, and the mouse is locked back to turn the view).
func _finish() -> void:
	_turning = false  # No more turning
	if _brain == null:  # If there is no brain,
		queue_free()  # we can only delete ourselves
		return
	_brain.use_own_camera()  # The player camera films the screen
	_brain.close_overlay()  # The brain takes us down (we are deleted at the end of this frame)


## Called by _process() every frame: the camera turns from from to to around the main character, weight tenths of the way (0 to 1).
## We see both positions as "an angle around a vertical axis through the main character + how far from the axis + how high", and take the in-between of each of the three by weight;
## the facing is also split into "how much it turned horizontally + how much it looks up or down", and the horizontal part turns in the same direction as the position, so the camera faces the main character the whole way through the turn
## (turning by quaternion directly takes a messy path when the front and back are exactly 180 degrees apart, and does not face the main character halfway: found on 2026-12-21 after the main character was changed to sit on the steps).
func _orbit(from: Transform3D, to: Transform3D, weight: float) -> Transform3D:
	var pivot := _body.global_position + Vector3.UP * orbit_height if _body != null else from.origin  # The vertical axis is on the main character
	var a := from.origin - pivot  # Where the start is relative to the vertical axis
	var b := to.origin - pivot  # Where the end is relative to the vertical axis
	var start_angle := atan2(a.x, a.z)  # The start's angle around the vertical axis
	var turn := wrapf(atan2(b.x, b.z) - start_angle, -PI, PI)  # How much the position has to turn around the vertical axis: the nearer way
	var angle := start_angle + turn * weight  # The angle turned to in this frame
	var radius := lerpf(Vector2(a.x, a.z).length(), Vector2(b.x, b.z).length(), weight)  # How far from the axis
	var height := lerpf(a.y, b.y, weight)  # How high
	var origin := pivot + Vector3(sin(angle) * radius, height, cos(angle) * radius)  # The camera's position in this frame
	var from_euler := from.basis.get_euler()  # The start's facing split into: x = looking up or down, y = which way horizontally
	var to_euler := to.basis.get_euler()  # The end's facing split up too
	var yaw_turn := wrapf(to_euler.y - from_euler.y - turn, -PI, PI) + turn  # How much the horizontal facing has to turn: first it follows the position by turn, and the small remaining difference goes the nearer way
	var yaw := from_euler.y + yaw_turn * weight  # Which way it faces horizontally in this frame
	var pitch := lerpf(from_euler.x, to_euler.x, weight)  # How much it looks up or down in this frame
	return Transform3D(Basis.from_euler(Vector3(pitch, yaw, 0.0)), origin)  # No head tilt (no turning around the front-back axis)


## Called when "Quit" is pressed: it asks GameFlow to save and quit the game.
func _on_quit_pressed() -> void:
	Autoloads.game_flow().quit_game()  # In the base we save first, then quit


## The tests call this: whether the camera is turning.
func is_turning() -> bool:
	return _turning
