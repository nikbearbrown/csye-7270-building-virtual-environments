class_name Player
extends CharacterBody2D
## The mage. One clip per state on the AnimationPlayer (features/player/player.tscn), started when the state changes;
## RUN is the two-frame cycle, the others hold one image (CHANGE-BRIEF Clip 1). Code never writes the sprite's texture,
## hframes or frame: the clips own them. Code keeps flip_h and the blink (`visible`).
## Facing follows movement. Art and collision line up per CHARACTER-SHEET: the sprite's anchor
## (canvas 31,67) is the body origin at the feet, and the 14x44 rectangle spans canvas x 24-38, y 23-67.

signal failed(reason: String)
## SFX-CAST listens to this. Emitted once per cast, after the cooldown check and the spawn.
signal cast_fired(origin: Vector2, direction: Vector2)
## SFX-HURT listens to this. Emitted only when a hit lands (not while invulnerable).
signal hurt(hp: int)
## SFX-CLEAR listens to this. Emitted once, guarded by `cleared`.
signal cleared
## A10 (revision 6): a dash started (dir -1 or 1). The dash trail listens to it.
signal dashed(dir: int)

enum State { IDLE, RUN, RISE, FALL, CAST, HURT, FAIL, WIN }

## The clip each state plays; a pit fall plays "fail_pit" (the fall image) instead of "fail".
const CLIPS := {
	State.IDLE: &"idle", State.RUN: &"run", State.RISE: &"rise", State.FALL: &"fall",
	State.CAST: &"cast", State.HURT: &"hurt", State.FAIL: &"fail", State.WIN: &"win",
}

## The image each state's clip shows. Read only (tests compare the sprite with it); nothing writes it to the sprite.
## tests/test_anim_structure.gd checks that it equals each clip's texture key.
const TEXTURES := {
	State.IDLE: preload("res://assets/sprites/mage/mage_idle.png"),
	State.RUN: preload("res://assets/sprites/mage/mage_run_cycle_sheet.png"),
	State.RISE: preload("res://assets/sprites/mage/mage_rise.png"),
	State.FALL: preload("res://assets/sprites/mage/mage_fall.png"),
	State.CAST: preload("res://assets/sprites/mage/mage_cast.png"),
	State.HURT: preload("res://assets/sprites/mage/mage_hurt.png"),
	State.FAIL: preload("res://assets/sprites/mage/mage_fail.png"),
	State.WIN: preload("res://assets/sprites/mage/mage_win.png"),
}

const FIREBALL := preload("res://features/fireball/fireball.tscn")
## The crystal in the cast image, relative to the feet (canvas 42,7 minus anchor 31,67); mirrored with facing.
const STAFF_TIP := Vector2(11, -60)
## A10 (CHANGE-BRIEF revision 6): the dash on Shift. In physics ticks (always 60 per second), so the arithmetic is
## exact: 6 ticks at 600 px/s = 0.10 s and 60 px, then 120 ticks (2.0 s) before the next. Here, not in tuning.gd,
## which is out of scope.
const DASH_TICKS := 6
const DASH_SPEED := 600.0
const DASH_COOLDOWN_TICKS := 120

var state: State = State.IDLE
var facing := 1                 # 1 = right (as drawn), -1 = left (flip_h)
var is_failing := false
var is_cleared := false
var hp := Tuning.MAX_HP
var invulnerable := 0.0         # seconds left
## A10 (CHANGE-BRIEF revision 4): the time between casts. Level 1 keeps Tuning.CAST_COOLDOWN; the boss room sets
## its own on entry (game/boss_room.gd BOSS_CAST_COOLDOWN).
var cast_cooldown_time := Tuning.CAST_COOLDOWN
## A10 (CHANGE-BRIEF revision 5): physics layers that stop her fireballs (Fireball.stop_mask). 0 in level 1; the boss
## room sets the rock's layer.
var fireball_stop_mask := 0
## A10, read only: a click arriving now casts on the next physics tick. That tick first counts the cooldown and the
## knockback down by one step, then casts if both are 0 (_physics_process), so this repeats that arithmetic; failing
## or cleared, she never casts. The boss room's ready cue (ui/cast_ready_cue.gd) shows it.
var cast_ready: bool:
	get:
		var step := get_physics_process_delta_time()
		return maxf(_cast_cooldown - step, 0.0) == 0.0 and maxf(_hurt_hold - step, 0.0) == 0.0 \
			and not is_failing and not is_cleared
## A10, read only: how far the cooldown has run, 0 just after a cast to 1 when it is over.
var cast_charge: float:
	get:
		return 1.0 - _cast_cooldown / cast_cooldown_time if cast_cooldown_time > 0.0 else 1.0
## A10 (revision 6), read only: a dash press arriving now dashes on the next physics tick. That tick first counts the
## dash cooldown and the knockback down by one step, then dashes if both are 0 (_physics_process); failing or
## cleared, she never dashes. The dash bar (ui/cast_ready_cue.gd, DashReadyCue) shows it.
var dash_ready: bool:
	get:
		var step := get_physics_process_delta_time()
		return _dash_cooldown <= 1 and maxf(_hurt_hold - step, 0.0) == 0.0 and not is_failing and not is_cleared
## A10 (revision 6), read only: how far the dash cooldown has run, 0 as a dash starts to 1 when it is over.
var dash_charge: float:
	get:
		return 1.0 - float(_dash_cooldown) / DASH_COOLDOWN_TICKS
## A10 (revision 6), read only: a dash is moving her this tick; she cannot be hurt (take_damage) and does not fall.
var dashing: bool:
	get:
		return _dash_left > 0

## Headless tests drive the player through `scripted` instead of the keyboard and mouse:
## {"move": -1..1, "jump_pressed": bool (one frame), "jump_held": bool,
##  "cast_pressed": bool (one frame), "aim": global position}
var use_scripted := false
var scripted := {"move": 0.0, "jump_pressed": false, "jump_held": false, "cast_pressed": false, "aim": Vector2.ZERO}

var _coyote := 0.0
var _jump_buffer := 0.0
var _cast_cooldown := 0.0
var _cast_hold := 0.0
var _hurt_hold := 0.0
var _dash_request := false   # a Shift press arrived (_unhandled_input); used on the next physics tick
var _dash_left := 0          # ticks of the current dash still to move, this one included
var _dash_cooldown := 0      # ticks until the next dash
var _dash_dir := 1

@onready var sprite: Sprite2D = $Sprite2D
@onready var anim: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	_set_state(State.IDLE)
	add_child(DashAfterimage.new())   # A10 (revision 6): the dash's trail; added here, so player.tscn is unchanged


func _physics_process(delta: float) -> void:
	var move := _read_move()
	var jump_pressed := _read_jump_pressed()
	var jump_held := _read_jump_held()

	if is_on_floor():
		_coyote = Tuning.COYOTE_TIME
	else:
		_coyote = maxf(_coyote - delta, 0.0)
		velocity.y = minf(velocity.y + Tuning.GRAVITY * delta, Tuning.MAX_FALL_SPEED)

	_jump_buffer = Tuning.JUMP_BUFFER if jump_pressed else maxf(_jump_buffer - delta, 0.0)
	if _jump_buffer > 0.0 and _coyote > 0.0 and _hurt_hold == 0.0:
		velocity.y = Tuning.JUMP_VELOCITY
		_jump_buffer = 0.0
		_coyote = 0.0
	if not jump_held and velocity.y < Tuning.JUMP_CUT_VELOCITY and _hurt_hold == 0.0:
		velocity.y = Tuning.JUMP_CUT_VELOCITY

	_cast_cooldown = maxf(_cast_cooldown - delta, 0.0)
	_cast_hold = maxf(_cast_hold - delta, 0.0)
	_hurt_hold = maxf(_hurt_hold - delta, 0.0)
	invulnerable = maxf(invulnerable - delta, 0.0)
	sprite.visible = invulnerable == 0.0 or int(invulnerable / Tuning.BLINK_PERIOD) % 2 == 0

	var cast_pressed := _read_cast_pressed()
	_update_dash(move)
	if _dash_left > 0:
		# Dashing: a fixed burst along the ground or the air, no gravity; she can still cast.
		velocity = Vector2(_dash_dir * DASH_SPEED, 0.0)
		if cast_pressed and _cast_cooldown == 0.0:
			cast(_read_aim())
	elif _hurt_hold > 0.0:
		# Knocked back: no control until the hold ends.
		velocity.x = move_toward(velocity.x, 0.0, Tuning.AIR_ACCEL * 0.5 * delta)
	else:
		var accel := Tuning.GROUND_ACCEL if is_on_floor() else Tuning.AIR_ACCEL
		velocity.x = move_toward(velocity.x, move * Tuning.RUN_SPEED, accel * delta)
		# Facing follows movement, except while the cast image is up (she faces where she cast).
		if move != 0.0 and _cast_hold == 0.0:
			facing = 1 if move > 0.0 else -1
		if cast_pressed and _cast_cooldown == 0.0:
			cast(_read_aim())

	move_and_slide()
	_update_state()


## A10 (revision 6): the dash's tick. The tick after the last dash tick ends it: her speed becomes the run speed she
## asks for (0 if no key is held), so the burst covers its 60 px and does not slide on. A press starts a dash only
## with the cooldown over and outside the knockback; it goes the way she moves, else the way she faces.
func _update_dash(move: float) -> void:
	if _dash_left > 0:
		_dash_left -= 1
		if _dash_left == 0:
			velocity.x = move * Tuning.RUN_SPEED
	_dash_cooldown = maxi(_dash_cooldown - 1, 0)
	var request := _dash_request
	_dash_request = false
	if request and _dash_cooldown == 0 and _hurt_hold == 0.0 and _dash_left == 0:
		_dash_dir = (1 if move > 0.0 else -1) if move != 0.0 else facing
		facing = _dash_dir
		_dash_left = DASH_TICKS
		_dash_cooldown = DASH_COOLDOWN_TICKS
		dashed.emit(_dash_dir)


## A10 (revision 6): Shift, as an event, so a key a story scene or a menu swallows never reaches it, and none arrives
## while the tree is paused (this node pauses with it).
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("dash", false) and not is_failing and not is_cleared:
		_dash_request = true


## One fireball from the crystal toward `aim`. Turns to face the aim point first.
func cast(aim: Vector2) -> void:
	facing = 1 if aim.x >= global_position.x else -1
	var origin := global_position + Vector2(STAFF_TIP.x * facing, STAFF_TIP.y)
	var dir := aim - origin
	dir = dir.normalized() if dir.length() > 1.0 else Vector2(facing, 0)
	var fireball: Fireball = FIREBALL.instantiate()
	fireball.direction = dir
	fireball.position = origin
	fireball.stop_mask = fireball_stop_mask
	fireball.cast_from = ($CollisionShape2D as Node2D).global_position   # her body centre (A10 run 5)
	get_parent().add_child(fireball)
	_cast_cooldown = cast_cooldown_time
	_cast_hold = Tuning.CAST_HOLD
	cast_fired.emit(origin, dir)


func _update_state() -> void:
	if state in [State.FAIL, State.WIN]:
		return
	var next: State
	if _hurt_hold > 0.0:
		next = State.HURT
	elif _cast_hold > 0.0:
		next = State.CAST
	elif is_on_floor():
		next = State.IDLE if absf(velocity.x) < 5.0 else State.RUN
	else:
		next = State.RISE if velocity.y < 0.0 else State.FALL
	_set_state(next)


## Starts the state's clip when the state changes (so every RUN entry starts the cycle at frame 0); otherwise the
## clip keeps playing. flip_h stays in code.
func _set_state(next: State) -> void:
	var entering: bool = next != state or anim.assigned_animation != CLIPS[next]
	state = next
	if entering:
		_play(CLIPS[next])
	sprite.flip_h = facing < 0


## From the clip's first frame, applied at once (as the texture write was), on the physics callback from then on.
func _play(clip: StringName) -> void:
	anim.play(clip)
	anim.seek(0.0, true)


## Reached the exit: win image, input stops. A second call is a no-op.
func win() -> void:
	if is_failing or is_cleared:
		return
	is_cleared = true
	velocity = Vector2.ZERO
	invulnerable = 0.0
	sprite.visible = true
	set_physics_process(false)
	_set_state(State.WIN)
	cleared.emit()


## A wolf lunge. Ignored while invulnerable, dashing (A10 revision 6), failing or cleared; the invulnerability starts in the same
## call (CHANGE-BRIEF guard for SFX-HURT). HP 0 fails with the kneeling image.
func take_damage(amount: int, from_x: float) -> void:
	if is_failing or is_cleared or invulnerable > 0.0 or _dash_left > 0:
		return
	hp = maxi(hp - amount, 0)
	invulnerable = Tuning.INVULNERABLE_TIME
	_hurt_hold = Tuning.HURT_HOLD
	_cast_hold = 0.0
	var away := 1.0 if global_position.x >= from_x else -1.0
	velocity = Vector2(Tuning.KNOCKBACK.x * away, Tuning.KNOCKBACK.y)
	facing = -int(away)   # she faces what hit her
	hurt.emit(hp)
	if hp == 0:
		fail("Out of HP")
	else:
		_set_state(State.HURT)


## Pit kill zone (by_pit = true, shows the fall image) or HP 0 (kneeling fail image).
## The `is_failing` flag makes a second call in the same or a later frame a no-op.
func fail(reason: String, by_pit := false) -> void:
	if is_failing or is_cleared:
		return
	is_failing = true
	velocity = Vector2.ZERO
	sprite.visible = true
	set_physics_process(false)
	state = State.FAIL
	_play(&"fail_pit" if by_pit else CLIPS[State.FAIL])
	sprite.flip_h = facing < 0
	failed.emit(reason)


## For tests/capture_scene.gd only: place the player and show one state's image.
func capture_pose(pos: Vector2, state_name: String, face: int) -> void:
	set_physics_process(false)
	global_position = pos
	facing = face
	_set_state(State[state_name.to_upper()])


func _read_move() -> float:
	if use_scripted:
		return float(scripted.move)
	return Input.get_axis("move_left", "move_right")


func _read_jump_pressed() -> bool:
	if use_scripted:
		var pressed: bool = scripted.jump_pressed
		scripted.jump_pressed = false
		return pressed
	return Input.is_action_just_pressed("jump")


func _read_jump_held() -> bool:
	if use_scripted:
		return bool(scripted.jump_held)
	return Input.is_action_pressed("jump")


## Just-pressed only: holding the button does not repeat (CHANGE-BRIEF guard for SFX-CAST).
func _read_cast_pressed() -> bool:
	if use_scripted:
		var pressed: bool = scripted.cast_pressed
		scripted.cast_pressed = false
		return pressed
	return Input.is_action_just_pressed("cast")


func _read_aim() -> Vector2:
	if use_scripted:
		return scripted.aim
	return get_global_mouse_position()
