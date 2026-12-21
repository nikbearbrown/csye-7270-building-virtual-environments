# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name PatrolDrone  # Global class name: the patrol drone's body
extends CharacterBody3D  # Extends CharacterBody3D: moved by code, handles its own collisions
## The patrol drone's body (code rule 7a: mechanical enemies have their own bodies).
## Its only job is to "carry out the intent": fly horizontally at a fixed height, turn at 90 degrees per second, turn the gun under its belly to aim, and fire in the rhythm of a three-round burst.
## It makes no decisions: where to fly, where to look and whether to fire are all filled into a DroneIntent by the brain every physics frame, which then calls apply_intent().
## Turning the gun and firing are logic, using the three nodes Gun / GunPitch / Muzzle under the body (not under Visual, so they are not lost when the model is swapped);
## how the gun barrel on the model follows them, the muzzle flash and the tracer are the job of the GunVisual node under Visual (drone_gun_visual.gd), which listens to the shot_fired signal.

# ============================================================
# Signals: what happened (for presentation only; no decisions are made in the listeners)
# ============================================================
## Emitted once for every bullet fired: from = the muzzle, to = where the bullet stopped (the point where it hit something, or the point at full range), hit_character = whether it hit a humanoid character.
## The muzzle flash, the tracer and later the gunshot sound all listen to it; it does no damage (in Assignment 9 the player has no health).
signal shot_fired(from: Vector3, to: Vector3, hit_character: bool)

# ============================================================
# Exported variables (@export): feel parameters shown in the Inspector and tuned there
# ============================================================
## Feel parameters (code rule 1a): tuned in the Inspector, not hard-coded.
@export var fly_speed: float = 2.0  # Full flying speed, m/s. Temporary value, not decided yet, to be tuned by eye in the game
@export var turn_speed_degrees: float = 90.0  # Body turn speed, degrees/s (decided by the user on 2026-12-13: a half turn takes 2 seconds)
@export var gun_data: DroneGunData  # The definition of the gun under the belly: how it turns, its rhythm, how inaccurate it is (patrol_drone_gun.tres)
@export var random_seed: int = 7270  # The random seed for the firing spread; the same seed gives exactly the same hit points every time (decided by the user on 2026-12-14: a fixed seed)

# ============================================================
# Member variables: state used inside this script (leading underscore = internal to this script)
# ============================================================
var _rng := RandomNumberGenerator.new()  # This drone's own random number generator; used only for the firing spread, the state machine uses no random numbers
var _burst_shots_left := 0  # How many shots of this burst are still to be fired; 0 = not inside a burst, and the next shot must wait until the gun is aimed to start a new burst
var _shot_wait_frames := 0  # How many more physics frames until the next shot; 0 = we may fire this frame

# ============================================================
# Node references (@onready): child nodes the script uses
# ============================================================
@onready var _eye: Marker3D = $Eye  # The lens's position and facing (forward is -Z); it is a child of the body, not under Visual, so it is not lost when the model is swapped
@onready var _gun: Node3D = $Gun  # The axis the gun turns left and right on (matches GunYaw in the model); we change only its rotation.y
@onready var _gun_pitch: Node3D = $Gun/GunPitch  # The axis the gun turns up and down on (matches GunPitch in the model); we change only its rotation.x
@onready var _muzzle: Marker3D = $Gun/GunPitch/Muzzle  # The muzzle: bullets leave from here, and the muzzle flash is drawn here too; forward is -Z


# ============================================================
# Engine callbacks: functions Godot calls automatically at set times
# ============================================================
## Godot calls this once when the node enters the scene tree. We set the random number generator's seed, so the hit points are the same on every run from then on.
func _ready() -> void:
	_rng.seed = random_seed  # We use the seed from the Inspector; changing the seed gives a different series of hit points


# ============================================================
# Functions: called by the brain, or read from outside
# ============================================================
## The brain calls this once every physics frame, so the drone flies, turns, aims and fires as the intent says.
## The drone flies only in the horizontal plane, at the height where it was placed (2 m above the platform in the test map); the body never moves up or down.
func apply_intent(intent: DroneIntent, delta: float) -> void:
	_update_velocity(intent.move)  # First we turn "where we want to fly" into this frame's velocity
	_update_facing(intent.look_yaw, delta)  # Then we turn the body a little toward "the direction we want to look"
	move_and_slide()  # Then we move by the velocity; hitting a wall slides along it instead of passing through. "Stop when blocked" is judged by the brain with a ray, not in the body
	_update_gun(intent, delta)  # After the body has moved, we turn the gun a little toward the target (the gun's angles are relative to the body)
	_update_trigger(intent)  # Finally we decide by the three-round burst rhythm whether to fire this frame


## The brain calls this every physics frame: get the lens's position and facing in the world at this moment, for the "did it see?" central calculation. Read-only.
func get_eye_transform() -> Transform3D:
	return _eye.global_transform  # The lens turns with the body, so its facing is the body's facing


## Tests and the future debug view call this: read the body's current facing (radians, around Y). Read-only, it changes nothing.
func get_facing_yaw() -> float:
	return rotation.y  # The whole body turns, so the body's Y rotation is the facing


## GunVisual (drone_gun_visual.gd) calls this every frame: read how far the gun is turned left or right relative to the body now (radians, left is positive). Read-only.
func get_gun_yaw() -> float:
	return _gun.rotation.y  # The angle of the left-right axis


## GunVisual calls this every frame: read how far the gun is turned up or down relative to the body now (radians, up is positive). Read-only.
func get_gun_pitch() -> float:
	return _gun_pitch.rotation.x  # The angle of the up-down axis


## Tests and GunVisual call this: read the muzzle's position and facing in the world at this moment (forward is -Z). Read-only.
func get_muzzle_transform() -> Transform3D:
	return _muzzle.global_transform  # The muzzle node's world transform


## Query point (code rule 3): is the muzzle aimed at point now (off by no more than aim_tolerance_degrees)? _update_trigger() asks it before starting a new burst.
func is_gun_aimed_at(point: Vector3) -> bool:
	var to_point := point - _gun_pitch.global_position  # The line from the up-down axis to the target point; the barrel sticks out from this axis
	if to_point.length() < 0.001:  # If the target point is right on the axis,
		return false  # there is no direction to speak of, so it does not count as aimed
	var barrel := -_muzzle.global_basis.z  # The direction the barrel points now (the muzzle's forward)
	return barrel.angle_to(to_point) <= deg_to_rad(gun_data.aim_tolerance_degrees)  # If the angle between the two directions is small enough, it is aimed


# ============================================================
# Functions: moving and turning
# ============================================================
## apply_intent() calls this once per physics frame. We turn the horizontal direction in the intent into a velocity, and then move_and_slide() moves by that velocity.
func _update_velocity(move: Vector3) -> void:
	var flat := Vector3(move.x, 0.0, move.z)  # We take only the horizontal part: even if the brain filled in up or down, the drone does not change height
	var strength := minf(flat.length(), 1.0)  # How hard to push: 0 is stopped, 1 is full speed; more than 1 still counts as full speed
	velocity = flat.normalized() * fly_speed * strength  # Velocity = direction × full speed × strength; when the direction is zero, normalized() is zero too, so the drone stops


## apply_intent() calls this once per physics frame. We turn the body toward target_yaw at turn_speed_degrees.
## The whole body turns together (unlike the humanoid, which turns only its Visual): the lens is mounted on the body, and the rays cast from the lens must turn with the body too.
func _update_facing(target_yaw: float, delta: float) -> void:
	var max_step := deg_to_rad(turn_speed_degrees) * delta  # The most we can turn this frame (radians): 90 degrees per second × this frame's time
	# rotate_toward turns by at most max_step each time, and takes the shorter way round; once it gets there it stays at target_yaw
	rotation.y = rotate_toward(rotation.y, target_yaw, max_step)


# ============================================================
# Functions: the gun
# ============================================================
## apply_intent() calls this once per physics frame. We turn the gun toward the point to aim at, at turn_speed_degrees (180 degrees/s): left-right first, then up-down.
## When not aiming, the gun slowly returns to centre. The gun can only turn within ±40 degrees left and right and ±30 degrees up and down in front of the body; beyond that it must wait for the body to turn.
func _update_gun(intent: DroneIntent, delta: float) -> void:
	var max_step := deg_to_rad(gun_data.turn_speed_degrees) * delta  # The most the gun can turn this frame (radians)
	var yaw_limit := deg_to_rad(gun_data.yaw_limit_degrees)  # The most it may turn left or right (radians)
	var pitch_limit := deg_to_rad(gun_data.pitch_limit_degrees)  # The most it may turn up or down (radians)
	var want_yaw := 0.0  # The left-right angle the gun wants to reach; returns to centre by default
	var want_pitch := 0.0  # The up-down angle the gun wants to reach; returns to centre by default
	if intent.aim and not intent.aim_points.is_empty():  # If the brain wants us to aim and gave us body parts,
		var center := _average(intent.aim_points)  # we aim at the average position of these body parts (the body's centre); each shot then picks from the body parts
		var from_yaw_axis := to_local(center) - _gun.position  # In the body's coordinates, the line from the left-right axis to the centre
		want_yaw = clampf(atan2(-from_yaw_axis.x, -from_yaw_axis.z), -yaw_limit, yaw_limit)  # How far left or right the muzzle must turn to aim at it (forward is -Z), within the limit
	_gun.rotation.y = move_toward(_gun.rotation.y, want_yaw, max_step)  # First we turn a little left or right: at most max_step
	if intent.aim and not intent.aim_points.is_empty():  # After turning left or right, if we are still aiming,
		var from_pitch_axis := _gun.to_local(_average(intent.aim_points)) - _gun_pitch.position  # In the gun's coordinates, the line from the up-down axis to the centre
		var flat := Vector2(from_pitch_axis.x, from_pitch_axis.z).length()  # How long this line is in the horizontal direction
		want_pitch = clampf(atan2(from_pitch_axis.y, flat), -pitch_limit, pitch_limit)  # How far up or down the muzzle must turn to aim at it (up is positive), within the limit
	_gun_pitch.rotation.x = move_toward(_gun_pitch.rotation.x, want_pitch, max_step)  # Then we turn a little up or down


## apply_intent() calls this once per physics frame. It decides by the three-round burst rhythm whether to fire this frame:
## two shots within a burst are shot_interval_seconds apart (0.1 seconds = 6 frames), and after a burst we pause burst_pause_seconds (1 second = 60 frames) before the next burst starts;
## the first shot of every burst waits until the gun is aimed (the query point is_gun_aimed_at()).
func _update_trigger(intent: DroneIntent) -> void:
	if not intent.fire or intent.aim_points.is_empty():  # If the brain does not want us to fire (or gave no body parts to fire at),
		_burst_shots_left = 0  # this burst is cancelled
		_shot_wait_frames = 0  # and the wait is reset too: the next time we are told to fire, a burst starts as soon as the gun is aimed
		return
	if _shot_wait_frames > 0:  # If we are still waiting for the next shot,
		_shot_wait_frames -= 1  # we wait out one frame this frame
		if _shot_wait_frames > 0:  # If we have not waited long enough yet,
			return  # we do not fire this frame
	if _burst_shots_left == 0:  # If a new burst is to start,
		if not is_gun_aimed_at(_average(intent.aim_points)):  # we first ask whether the gun is aimed; if it is not,
			return  # we do not fire this frame, and ask again next frame
		_burst_shots_left = gun_data.shots_per_burst  # It is aimed: this burst fires 3 shots
	_fire_one_shot(intent.aim_points)  # We fire one shot
	_burst_shots_left -= 1  # This burst has one shot fewer left
	if _burst_shots_left > 0:  # If this burst is not finished yet,
		_shot_wait_frames = _seconds_to_frames(gun_data.shot_interval_seconds)  # we wait 0.1 seconds before the next shot
	else:  # Otherwise, this burst is finished,
		_shot_wait_frames = _seconds_to_frames(gun_data.burst_pause_seconds)  # so we pause 1 second before starting the next burst


## _update_trigger() calls this: actually fire one shot. First the spread's central calculation picks the point this shot goes toward, then we cast a ray from the muzzle to there,
## to see where the bullet stops; finally we emit the shot_fired signal, and the muzzle flash and the tracer are drawn. It does no damage.
func _fire_one_shot(aim_points: Array[Vector3]) -> void:
	var from := _muzzle.global_position  # The bullet leaves from the muzzle
	var point := ShotSpread.pick_point(gun_data.spread, from, aim_points, _get_movement(), _rng)  # Central calculation: pick a body part, add the spread, and get the point this shot goes toward
	var direction := (point - from).normalized()  # The direction the bullet flies
	var query := PhysicsRayQueryParameters3D.create(from, from + direction * gun_data.shot_range)  # It flies along this direction all the way to full range
	query.exclude = [get_rid()]  # We do not shoot ourselves
	query.collide_with_areas = false  # Only solid bodies count; invisible areas do not stop bullets
	var hit := get_world_3d().direct_space_state.intersect_ray(query)  # We see what the bullet touches first
	var to: Vector3 = from + direction * gun_data.shot_range  # When it touches nothing, the bullet stops at the end of its range
	var hit_character := false  # We first assume it hit no one
	if not hit.is_empty():  # If it touched something,
		to = hit.position  # the bullet stops at the point it touched
		hit_character = hit.collider is Humanoid  # If what it touched is a humanoid character, it counts as hitting someone
	shot_fired.emit(from, to, hit_character)  # We tell the presentation: this shot has been fired (the muzzle flash and the tracer listen to it)


## _fire_one_shot() calls this: whether we ourselves count as moving now, passed to the spread's central calculation to enlarge the radius (decided by the user: the drone uses only the "walk" level).
func _get_movement() -> Humanoid.Movement:
	if Vector2(velocity.x, velocity.z).length() > 0.01:  # If we have horizontal velocity this frame,
		return Humanoid.Movement.WALK  # it counts as walking: the radius is multiplied by 1.5
	return Humanoid.Movement.STILL  # Otherwise it counts as standing still: the radius is not enlarged (the drone stays still while Discovered, so for now it is always this level)


## _update_gun() and _update_trigger() call this: the average position of several points.
func _average(points: Array[Vector3]) -> Vector3:
	var sum := Vector3.ZERO  # We start adding from zero
	for p in points:  # We add them up one by one
		sum += p
	return sum / points.size()  # Dividing by the count gives the average position


## Called wherever we time something: turns seconds into physics frames (at 60 frames per second, 0.1 seconds = 6 frames, 1 second = 60 frames).
func _seconds_to_frames(seconds: float) -> int:
	return roundi(seconds * Engine.physics_ticks_per_second)  # Seconds × physics frames per second
