# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name PatrolDroneBrain  # Global class name: the patrol drone's brain
extends Node  # A plain node: the brain needs no position, it only makes decisions
## The patrol drone's brain (code rule 7a): every physics frame it decides "where to fly, where to look", fills in a DroneIntent and hands it to the body.
## It is a state machine with three states: Patrol, Suspicious, Discovered (Assignment 9 builds only these three).
## It can also hear: the player's footsteps and landings call hear_noise(); a sound within 10 m puts it into Suspicious, but never straight into Discovered (brief R6).
## The order in each frame: first take a look at the player (the central calculation in drone_sight.gd) -> change state by the level seen and the sound heard -> decide what to do this frame by the current state -> hand it to the body.
## The state changes in the frame the condition becomes true (brief R5 / R8: the same physics frame). All timing counts physics frames, not real time, so every run gives the same result.

# ============================================================
# Constants: the states, and structural numbers that are never tuned
# ============================================================
enum State {
	PATROL,  # Patrol: fly through the patrol points, stop at each one for 3 seconds and look left and right
	SUSPICIOUS,  # Suspicious: fly to the last suspicious position, stop there for 3 seconds and look left and right, then return to Patrol if nothing new happens
	DISCOVERED,  # Discovered: stay in place and fire at the player; once the player is completely out of sight, keep firing at the place they were last seen, and go to check it after 10 seconds
}
const FACING_TOLERANCE := deg_to_rad(1.0)  # When the nose is less than 1 degree off the target direction, it counts as "already aimed" and may start flying forward
const PLAYER_GROUP := PlayerController.PLAYER_GROUP  # Every player's body is in this group (rule 6: never assume there is only one player); the name is defined only once, in the player's brain

# ============================================================
# Exported variables (@export): set in the Inspector
# ============================================================
## Patrol route: a node in the level whose Marker3D children, in order, are the patrol points. The route belongs to the level, not to the drone.
@export var patrol_route: Node3D
@export var arrive_distance: float = 0.1  # When the horizontal distance to the target point is less than this many metres, it counts as arrived. Temporary value
@export var block_check_distance: float = 1.0  # How far ahead of the body's centre we check whether something is in the way; if something is, it counts as arrived (brief R1 / R7: stop when blocked). Temporary value
@export var look_around_seconds: float = 3.0  # How many seconds to stop and look around after arriving (decided by the user: 3 seconds at a patrol point, 3 seconds at a suspicious position)
@export var look_around_degrees: float = 30.0  # How many degrees to swing to the left and to the right while looking around. Temporary value, to be tuned by eye in the game
@export var lost_seconds: float = 10.0  # How long after losing track of the player we fly over to check (decided by the user on 2026-12-13: 10 seconds)
@export var sight_data: DroneSightData  # How this kind of drone "sees": the sizes of the two frames and the 6-cell distance table (patrol_drone_sight.tres)
## The level's lights manager; we only ask it whether the lights are on (a query, we do not listen to signals). If none is given, we treat the lights as on.
@export var ceiling_lights: CeilingLights

# ============================================================
# Member variables: state used inside this script (leading underscore = internal to this script)
# ============================================================
var _state := State.PATROL  # Which state we are in now; changed only through _enter_patrol() / _enter_suspicious() / _enter_discovered() (rule 4)
var _points: Array[Vector3] = []  # The positions of the patrol points; _ready() reads them from the patrol route, and we use this copy from then on
var _target_index := 0  # Which patrol point we are flying to while patrolling; when we return to Patrol after Suspicious, we carry on to this point
var _last_suspicious_position := Vector3.ZERO  # Last suspicious position: where we fly to when Suspicious (when the player was seen = where the player was at that moment)
var _last_seen_position := Vector3.ZERO  # Last confirmed position: where the player was last seen while Discovered; after losing track we face it, and go to check it after 10 seconds
var _last_seen_points: Array[Vector3] = []  # Where the 9 body parts on the player were when last seen (number 0 is the head); while Discovered the gun aims at these and each bullet picks a body part from them, and after losing track we keep firing here too (brief R10)
var _lost_frames := 0  # While Discovered, how many frames in a row the player has been completely out of sight; 0 = visible now
var _look_frames_left := 0  # How many more physics frames to look around; greater than 0 = we are stopped and looking around
var _look_base_yaw := 0.0  # The nose's facing when the look-around started; the left and right swings are centred on it
var _intent := DroneIntent.new()  # The intent we refill every frame; built only once and reused
var _target: Humanoid = null  # The player nearest to us this frame; null when there are no players
var _sight: DroneSight = null  # This frame's "did it see?" result; null when there are no players. The state machine and the debug view read it
var _heard := false  # Whether we have heard a sound since the last state change step; hear_noise() sets it to true, and _update_state() clears it back to false after using it
var _heard_position := Vector3.ZERO  # Where the sound we heard was made; hearing gets only this, not where the player is now

# ============================================================
# Node references (@onready): nodes the script uses
# ============================================================
@onready var _body: PatrolDrone = get_parent() as PatrolDrone  # The parent node: the drone body this brain drives


# ============================================================
# Engine callbacks: functions Godot calls automatically at set times
# ============================================================
## Godot calls this once after the node and its children have all entered the scene tree. Here we join the "can hear sounds" group, then read and record the patrol point positions.
## The brain's process_physics_priority is set to 1 in the scene: within one physics frame the player (0) moves and makes sounds first and we judge afterwards, so we can change state in the very frame we hear the sound.
func _ready() -> void:
	add_to_group(Humanoid.NOISE_LISTENER_GROUP)  # First we join the noise-listener group: from now on the player's footsteps and landings will tell us
	if patrol_route == null:  # If the level gave no patrol route,
		return  # we record no points; while patrolling the drone hovers in place
	for child in patrol_route.get_children():  # We look at each child under the route, in scene-tree order
		if child is Marker3D:  # If it is a patrol point,
			_points.append(child.global_position)  # we record its position in the world; patrol flies in this order


## Godot calls this once per physics frame (fixed at 60 frames per second in tests). We look first, then change state, then decide what to do by the state, and finally hand it to the body.
func _physics_process(delta: float) -> void:
	_intent.move = Vector3.ZERO  # First we clear last frame's wishes: by default, do not move
	_intent.look_yaw = _body.get_facing_yaw()  # By default keep looking where we look now, that is, do not turn
	_intent.aim = false  # By default do not aim: the gun slowly returns to centre
	_intent.fire = false  # By default do not fire
	_target = _nearest_player()  # Then we find the player nearest to us
	_sight = _look_for_player()  # Take a look at this player: work out which level we see this frame
	_update_state()  # Change state by the level seen; it changes in the very frame the condition becomes true
	match _state:  # Then we decide what to do this frame by the current state
		State.PATROL:  # When patrolling,
			_patrol()  # we fly through the patrol points
		State.SUSPICIOUS:  # When Suspicious,
			_investigate()  # we fly to the last suspicious position and take a look
		State.DISCOVERED:  # When Discovered,
			_engage()  # we face the player (or the place the player was last seen)
	_body.apply_intent(_intent, delta)  # Finally we hand the intent to the body, and the body flies and turns


# ============================================================
# Functions: for the outside to read
# ============================================================
## The player's body calls this on every footstep and every landing (_make_noise()): it tells us where a sound was made and how far it carries.
## We only record it and do not change state here; whether to change is decided by this frame's _update_state(), together with what we see.
func hear_noise(noise_position: Vector3, radius: float) -> void:
	if _body.global_position.distance_to(noise_position) > radius:  # If we are farther from the sound than it can carry,
		return  # we cannot hear it and record nothing
	_heard = true  # Otherwise we heard it
	_heard_position = noise_position  # We record where it was made; when several sounds come in the same frame, we keep the last one


## Tests and the future debug view call this: read which state the drone is in now. Read-only.
func get_state() -> State:
	return _state  # We hand out the current state


## Tests and the future debug view call this: read this frame's "did it see?" result (null when there are no players). Read-only.
func get_sight() -> DroneSight:
	return _sight  # We hand out the result computed this frame


## The field-of-view wireframe (drone_sight_zones.gd) calls this every frame: how far to draw the suspicion zone and the discovery zone this frame (x = suspicion distance, y = discovery distance). Read-only.
## Decided by the user on 2026-12-14: draw this cell's full-body distances (they change only with the lights and the player's action, not with how much is exposed). When the scene has no player, we use standing still.
func get_zone_distances() -> Vector2:
	if _sight != null:  # If we looked at the player this frame,
		return _sight.base_distances  # we use the cell the central calculation picked
	return sight_data.get_distances(_is_lights_on(), Humanoid.Movement.STILL)  # Otherwise we take the "standing still" row


# ============================================================
# Functions: the state machine (the conditions for changing state, and what to do on entering each state)
# ============================================================
## _physics_process() calls this every frame: from the level seen this frame, it decides whether to change state.
func _update_state() -> void:
	var level := DroneSight.Level.NONE if _sight == null else _sight.level  # First we read which level we saw this frame; with no player it is "not seen"
	match _state:
		State.PATROL, State.SUSPICIOUS:  # When patrolling or Suspicious:
			if level == DroneSight.Level.DISCOVERED:  # If we saw the "discovered" level,
				_enter_discovered()  # we go straight into Discovered (both Patrol and Suspicious can go straight there, brief R8)
			elif level == DroneSight.Level.SUSPICIOUS:  # Otherwise, if we saw the "suspicion" level,
				_enter_suspicious(_target.global_position)  # we go into Suspicious (if already Suspicious, we switch to the new position and start over, brief R5 / R7)
			elif _heard:  # Otherwise, if we saw nothing but heard a sound,
				_enter_suspicious(_heard_position)  # we also go into Suspicious and go to look where the sound was made (brief R6); a sound never takes us straight into Discovered
		State.DISCOVERED:  # When Discovered:
			if level != DroneSight.Level.NONE:  # If the player is still visible (the suspicion level is enough, the discovery level is not needed),
				_remember_seen_target()  # we record the player's current position and body parts as the last confirmed position
				_lost_frames = 0  # We reset the lose-track timer: the player is still in sight
			else:  # Otherwise, the player is completely out of sight,
				_lost_frames += 1  # so we add one frame to the lose-track timer
				if _lost_frames >= _seconds_to_frames(lost_seconds):  # If it has reached 10 seconds,
					_enter_suspicious(_last_seen_position)  # we fly to the last confirmed position to check: checking works the same as Suspicious (stop for 3 seconds on arrival, then return to Patrol)
	_heard = false  # Finally we use up the sound we heard: each sound counts only once (a sound heard while Discovered changes nothing, and is cleared too)


## _update_state() and _investigate() call this: return to Patrol. We carry on to the patrol point we had not reached before.
func _enter_patrol() -> void:
	_state = State.PATROL  # We switch to Patrol
	_look_frames_left = 0  # We reset the look-around timer: back on Patrol we first go to the patrol point, instead of carrying on swinging in place


## _update_state() calls this: go into Suspicious (or see or hear something again while Suspicious), and record the position to go and look at.
func _enter_suspicious(position: Vector3) -> void:
	_state = State.SUSPICIOUS  # We switch to Suspicious
	_last_suspicious_position = position  # We record the last suspicious position; _investigate() will fly there
	_look_frames_left = 0  # We reset the look-around timer: with a new position we must fly there again and count 3 seconds again on arrival (predicted learner challenge 4)


## _update_state() calls this: go into Discovered, and record where the player is now.
func _enter_discovered() -> void:
	_state = State.DISCOVERED  # We switch to Discovered
	_remember_seen_target()  # Last confirmed position = where the player is now; we also record the player's body parts, for the gun to aim at
	_lost_frames = 0  # We reset the lose-track timer
	_look_frames_left = 0  # We stop looking around


# ============================================================
# Functions: what each state does this frame
# ============================================================
## Called every frame in the Patrol state: if we are looking around, we keep looking; otherwise we fly toward the current patrol point; on arrival (or when blocked) we stop and look around, and after looking we move on to the next point.
func _patrol() -> void:
	if _points.is_empty():  # If there are no patrol points,
		return  # we change nothing, and the drone hovers in place
	if _look_frames_left > 0:  # If we are stopped and looking around,
		if _look_around():  # we keep swinging left and right; if the look-around finished this frame,
			_target_index = (_target_index + 1) % _points.size()  # we switch to the next patrol point; after the last one, back to the first
		return  # We do not fly forward while looking around
	if _fly_toward(_points[_target_index]):  # Otherwise we fly toward the patrol point; if we arrived or are blocked,
		_start_look_around()  # we stop and start looking around


## Called every frame in the Suspicious state: fly to the last suspicious position; on arrival (or when blocked) stop and look around for 3 seconds, and after looking return to Patrol.
func _investigate() -> void:
	# [Exercise E1] Right now the drone only flies to the last suspicious position; once there it hovers forever and never returns to Patrol.
	# Fill in the "once there" part (brief R7):
	#   1. On the frame it arrives (or is blocked), it stops and starts looking around for 3 seconds;
	#   2. While looking around it does not fly forward, it only swings left and right;
	#   3. When the 3 seconds are over and it has seen or heard nothing in that time, it returns to Patrol.
	# Ready-made functions you can use: _start_look_around() (starts the look-around timer), _look_around() (swings for one frame, returns true when the look-around is over),
	# _enter_patrol() (returns to Patrol), and the variable _look_frames_left (how many frames of looking around are left; greater than 0 = looking around now).
	# _patrol() above is how Patrol does "stop at the point and look around"; compare with it.
	# When done, run the check: godot --headless --fixed-fps 60 --path . --script res://tests/check_e1_suspicious_to_patrol.gd
	_fly_toward(_last_suspicious_position)  # Fly toward the last suspicious position; it returns true on arrival or when blocked (nothing uses that return value yet)


## Called every frame in the Discovered state: stay in place, turn the nose to face the player, aim the gun at the player and fire (brief R9); once the player is out of sight, keep firing at the last confirmed position (brief R10).
## We only say "where to aim, whether to fire"; how the gun turns, the rhythm of the three-round burst and where the bullets land are all the body's job.
func _engage() -> void:
	_turn_toward(_last_seen_position)  # While the player is visible, _last_seen_position is updated to the player's position every frame, so this line means "face the player"
	_intent.aim = true  # We want to aim with the gun
	_intent.aim_points = _last_seen_points  # We aim at the body parts on the player: this frame's while visible, the last seen ones while out of sight
	_intent.fire = true  # We want to fire; the body starts a burst only once the gun is aimed


## _update_state() and _enter_discovered() call this when they see the player: record the last confirmed position, and where the 9 body parts on the player are at this moment.
func _remember_seen_target() -> void:
	_last_seen_position = _target.global_position  # The position at the player's feet: used to turn the body, and to fly over and check after losing track
	_last_seen_points = _target.get_sight_points()  # The body parts on the player (head first): the gun aims at them, and bullets pick from them


# ============================================================
# Functions: actions shared by several states
# ============================================================
## _patrol() and _investigate() call this: first turn in place until aimed at point, then fly forward once aimed. Returns true on arrival or when something blocks the way ahead.
func _fly_toward(point: Vector3) -> bool:
	var to_point := point - _body.global_position  # The line from the drone to the target point
	to_point.y = 0.0  # We look only at the horizontal direction: the drone never changes height, and a suspicious position on the ground only gets flown to from directly above
	if to_point.length() < arrive_distance:  # If we are already close enough,
		return true  # it counts as arrived
	_turn_toward(point)  # We turn the body toward the target point
	if absf(angle_difference(_body.get_facing_yaw(), _intent.look_yaw)) > FACING_TOLERANCE:  # If the nose is not aimed yet,
		return false  # this frame we only turn, without flying (turn first, then fly; decided by the user on 2026-12-14)
	if _is_blocked(to_point.normalized()):  # If something is in the way ahead,
		return true  # we stop here and count it as arrived (brief R1 / R7)
	_intent.move = to_point.normalized()  # Nothing is wrong, so we fly at full speed toward the target point
	return false  # We are not there yet


## _fly_toward() and _engage() call this: set "the direction we want to look" to the direction that faces point; the body turns there at 90 degrees per second.
func _turn_toward(point: Vector3) -> void:
	var to_point := point - _body.global_position  # The line from the drone to this point
	if Vector2(to_point.x, to_point.z).length() < arrive_distance:  # If this point is directly below or above us,
		return  # there is no horizontal direction to turn to, so we keep the old facing
	_intent.look_yaw = atan2(-to_point.x, -to_point.z)  # The facing at which the nose points at this point (Godot's forward is -Z)


## _fly_toward() calls this: cast a short ray from the body's centre in the flying direction, and see whether a solid body is in the way within block_check_distance.
func _is_blocked(direction: Vector3) -> bool:
	var from := _body.global_position  # The ray starts from the body's centre
	var query := PhysicsRayQueryParameters3D.create(from, from + direction * block_check_distance)  # It looks block_check_distance metres ahead
	query.exclude = [_body.get_rid()]  # It skips our own collision box
	query.collide_with_areas = false  # Only solid bodies count; invisible areas do not block the way
	return not _body.get_world_3d().direct_space_state.intersect_ray(query).is_empty()  # Hitting something = blocked


## _patrol() and _investigate() call this just after arriving at a point: start the look-around timer, and record the centre direction of the look-around.
func _start_look_around() -> void:
	_look_frames_left = _seconds_to_frames(look_around_seconds)  # We turn the 3 seconds into physics frames (180 frames at 60 frames per second); after that _look_around() subtracts one every frame
	_look_base_yaw = _body.get_facing_yaw()  # Wherever the nose faces on arrival is the centre of the left and right swings


## _patrol() and _investigate() call this every frame while looking around. Looking around has three parts: look left first, then right, and finally back to the middle. Returns true if the look-around finished this frame.
func _look_around() -> bool:
	var total := _seconds_to_frames(look_around_seconds)  # How many frames the whole look-around takes
	var done := total - _look_frames_left  # How many frames we have already looked around
	var swing := deg_to_rad(look_around_degrees)  # How far to swing to one side (radians)
	if done * 3 < total:  # If we are in the first part (the first third),
		_intent.look_yaw = _look_base_yaw + swing  # we look left (a larger facing angle = turning left)
	elif done * 3 < total * 2:  # If we are in the second part (the middle third),
		_intent.look_yaw = _look_base_yaw - swing  # we look right
	else:  # Otherwise it is the last part,
		_intent.look_yaw = _look_base_yaw  # and we come back to the middle
	_look_frames_left -= 1  # This frame of looking around is done, so the frames left go down by one
	return _look_frames_left == 0  # 0 frames left means the look-around is finished; the caller decides what to do after that


## Called wherever we time something: turns seconds into physics frames (at 60 frames per second, 3 seconds = 180 frames, 10 seconds = 600 frames).
func _seconds_to_frames(seconds: float) -> int:
	return roundi(seconds * Engine.physics_ticks_per_second)  # Seconds × physics frames per second


# ============================================================
# Functions: seeing
# ============================================================
## _physics_process() calls this every frame: uses the central calculation to work out which level of _target we see this frame. Returns null when there are no players.
func _look_for_player() -> DroneSight:
	if _target == null:  # If there is no player in the scene,
		return null  # we can see nothing
	var lights_on := _is_lights_on()  # We ask whether the lights are on
	var exclude: Array[RID] = [_body.get_rid(), _target.get_rid()]  # The rays skip our own collider and the player's own collider
	var space := _body.get_world_3d().direct_space_state  # The physics world we cast rays in
	return DroneSight.calculate(sight_data, _body.get_eye_transform(), space, _target, lights_on, exclude)  # We hand it to the central calculation; the result is used by the state machine and the debug view


## _look_for_player() and get_zone_distances() call this: ask the level's lights manager whether the lights are on. If the level gave no lights manager, we treat the lights as on.
func _is_lights_on() -> bool:
	return ceiling_lights == null or ceiling_lights.is_lights_on()  # Only a query; we do not listen to the lights' on/off signal (brief R3)


## _physics_process() calls this every frame: finds the humanoid body nearest to us in the players group. Returns null if there is none.
func _nearest_player() -> Humanoid:
	var nearest: Humanoid = null  # The nearest player found so far; none at first
	var nearest_distance := INF  # The nearest distance so far; at first we treat it as infinitely far
	for node in get_tree().get_nodes_in_group(PLAYER_GROUP):  # We look at the players in the group one by one
		var player := node as Humanoid  # Only humanoid bodies count
		if player == null:
			continue
		var d := _body.global_position.distance_to(player.global_position)  # How far this player is from us
		if d < nearest_distance:  # If it is nearer than the nearest so far,
			nearest = player  # we switch to it
			nearest_distance = d
	return nearest  # We hand back the nearest one
