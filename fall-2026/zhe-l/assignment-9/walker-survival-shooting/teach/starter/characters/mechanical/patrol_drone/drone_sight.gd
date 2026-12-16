# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name DroneSight  # Global class name: the drone's "did it see?" central calculation, and one result it computes
extends RefCounted  # Reference-counted object: freed automatically when nothing uses it any more
## The "did it see?" central calculation (code rule 3: the result is computed in only one function).
## How to use it: DroneSight.calculate(...) computes once and returns one DroneSight result, holding the level, the two distances, the two exposed fractions and every ray.
## The state machine looks only at level; the debug view draws the rest. Later, adding clothing, crouching or lighting changes only this file, not the state machine.
## The steps (the sentence in the learning objectives): distance first, then the frame angle, and finally rays to check whether anything blocks the view; the less is exposed, the shorter both distances, by √exposed fraction.
## Points outside the frame do not count as exposed (decided by the user on 2026-12-14): the suspicion zone and the discovery zone have frames of different sizes, so there are two exposed fractions.

# ============================================================
# Constants: the three levels of seeing
# ============================================================
enum Level {
	NONE,  # Not seen: patrol goes on as usual
	SUSPICIOUS,  # Suspicion: the brain enters "Suspicious", question mark overhead
	DISCOVERED,  # Discovered: the brain enters "Discovered", exclamation mark overhead
}

# ============================================================
# Member variables: the result of one calculation (calculate() fills it in, then hands it to the brain)
# ============================================================
var level := Level.NONE  # Which level this calculation came out as; the state machine looks only at this
var distance := 0.0  # The straight-line distance from the lens to the centre of the player's body (the average position of the 9 points), in metres
var base_distances := Vector2.ZERO  # The cell taken from the distance table: x = suspicion distance, y = discovery distance (with the whole body exposed)
var suspicion_exposed := 0.0  # What fraction of the 9 points are inside the suspicion frame and not blocked (0 to 1)
var discovery_exposed := 0.0  # What fraction are inside the discovery frame and not blocked (0 to 1)
var suspicion_distance := 0.0  # This time's real suspicion distance = the table's suspicion distance × √(the suspicion zone's exposed fraction)
var discovery_distance := 0.0  # This time's real discovery distance = the table's discovery distance × √(the discovery zone's exposed fraction)
var points: Array[Vector3] = []  # Where the 9 points on the player's body are at this moment; the debug view draws lines from the lens to these points
var in_suspicion_frame: Array[bool] = []  # Whether each point is inside the suspicion frame
var in_discovery_frame: Array[bool] = []  # Whether each point is inside the discovery frame
var blocked: Array[bool] = []  # Whether each point is blocked; only points inside the suspicion frame get a ray, the rest are recorded as blocked
var rays_cast := 0  # How many rays were really cast this time; used when measuring CPU time


# ============================================================
# Functions: the central calculation
# ============================================================
## The drone's brain calls this once every physics frame: it works out whether the drone sees the player at this moment, and at which level.
## eye = the lens's position and facing in the world (forward is -Z); space = the physics world to cast rays in; exclude = the colliders the rays must skip (the drone's own and the player's own).
static func calculate(data: DroneSightData, eye: Transform3D, space: PhysicsDirectSpaceState3D, target: Humanoid, lights_on: bool, exclude: Array[RID]) -> DroneSight:
	var result := DroneSight.new()  # First we prepare an empty result, "not seen" by default
	result.base_distances = data.get_distances(lights_on, target.get_movement())  # We take the cell out of the table by whether the lights are on and what the player is doing
	result.points = target.get_sight_points()  # We read where the 9 points on the player's body are at this moment
	var center := Vector3.ZERO  # We want the centre of the body: the average position of the 9 points
	for point in result.points:  # We add up the 9 points
		center += point
	center /= result.points.size()  # Then we divide by the number of points, which gives the average position
	result.distance = eye.origin.distance_to(center)  # Step one, distance: how far the lens is from the centre of the body
	if result.distance > result.base_distances.x:  # If it is farther than the suspicion distance even with the whole body exposed,
		return result  # it cannot be seen at all, so we skip the angles and the rays and hand back "not seen" at once (saves CPU)
	_check_frames(data, eye, result)  # Step two, angles: whether each point is inside the two frames
	_cast_rays(eye, space, exclude, result)  # Step three, rays: whether the points inside the frame are blocked by a wall
	_decide_level(result)  # Finally we shorten the two distances by the exposed fractions and settle the level
	return result  # We hand the result to the brain: the state machine looks at level, the debug view at the rest


## calculate() calls this: look at the points on the player's body one by one, and check whether each is inside the suspicion frame and the discovery frame.
static func _check_frames(data: DroneSightData, eye: Transform3D, result: DroneSight) -> void:
	var to_eye_space := eye.affine_inverse()  # The transform that turns a position in the world into a position "as seen from the lens"
	for point in result.points:  # We look at the points on the player's body one by one
		var local := to_eye_space * point  # Where this point is as the lens sees it: x to the right, y up, -z forward
		var ahead := -local.z  # How far in front of the lens this point is; 0 or less means it is behind the lens
		var left_right := rad_to_deg(atan2(local.x, ahead))  # How many degrees left or right this point is off (right is positive)
		var up_down := rad_to_deg(atan2(local.y, Vector2(local.x, ahead).length()))  # How many degrees up or down this point is off (up is positive)
		var in_front := ahead > 0.0  # A point behind the lens counts as inside no frame
		# A frame 80 degrees wide = 40 degrees to each side: so we compare with half the frame's width, not with 80
		result.in_suspicion_frame.append(in_front and absf(left_right) <= data.suspicion_frame_degrees.x / 2.0 and absf(up_down) <= data.suspicion_frame_degrees.y / 2.0)
		result.in_discovery_frame.append(in_front and absf(left_right) <= data.discovery_frame_degrees.x / 2.0 and absf(up_down) <= data.discovery_frame_degrees.y / 2.0)


## calculate() calls this: cast one ray from the lens to every point inside the suspicion frame, to see whether anything in between blocks it.
## The discovery frame lies inside the suspicion frame, so casting rays to the points inside the suspicion frame is enough.
static func _cast_rays(eye: Transform3D, space: PhysicsDirectSpaceState3D, exclude: Array[RID], result: DroneSight) -> void:
	for i in result.points.size():  # We look at the points on the player's body one by one
		if not result.in_suspicion_frame[i]:  # If this point is not inside the frame,
			result.blocked.append(true)  # we treat it as not seen, and do not waste a ray on it
			continue
		var query := PhysicsRayQueryParameters3D.create(eye.origin, result.points[i])  # One ray from the lens to this point
		query.exclude = exclude  # It skips the drone's own and the player's own colliders; otherwise the ray would hit its own side just after leaving or just before arriving
		query.collide_with_areas = false  # Only solid bodies count: invisible areas such as the switch's interact area do not block the view
		var hit := space.intersect_ray(query)  # We cast it; if it hits something it returns what it hit, if it hits nothing it returns an empty result
		result.blocked.append(not hit.is_empty())  # Hitting something = this point is blocked
		result.rays_cast += 1  # We count one ray, for measuring CPU time


## calculate() calls this last: count the two exposed fractions, shorten the two distances by √exposed fraction, then settle the level.
static func _decide_level(result: DroneSight) -> void:
	var seen_suspicion := 0  # How many points are inside the suspicion frame and not blocked
	var seen_discovery := 0  # How many points are inside the discovery frame and not blocked
	for i in result.points.size():  # We look at the points on the player's body one by one
		if result.blocked[i]:  # A point that is blocked (or not inside the frame)
			continue  # does not count as exposed
		seen_suspicion += 1  # A point that is not blocked must be inside the suspicion frame (only those got a ray)
		if result.in_discovery_frame[i]:  # If it is also inside the narrower discovery frame,
			seen_discovery += 1  # it counts for the discovery zone too
	result.suspicion_exposed = float(seen_suspicion) / result.points.size()  # The suspicion zone's exposed fraction = the number of exposed points ÷ 9
	result.discovery_exposed = float(seen_discovery) / result.points.size()  # The discovery zone's exposed fraction
	result.suspicion_distance = result.base_distances.x * sqrt(result.suspicion_exposed)  # The suspicion distance is multiplied by √exposed fraction: with 4/9 exposed only 2/3 is left
	result.discovery_distance = result.base_distances.y * sqrt(result.discovery_exposed)  # The same for the discovery distance
	# [Exercise E2] Right now the drone never "discovers" the player character; at most it is "suspicious".
	# Replace the false below with the condition for "discovered" (brief R3, R4): the player character has exposed points in the discovery zone's frame,
	# and their distance is no more than this time's real discovery distance (the table's discovery distance has already been multiplied by √exposed fraction above).
	# Already computed above and ready to use: seen_suspicion, seen_discovery, result.distance,
	# result.suspicion_distance, result.discovery_distance, result.base_distances. Compare with the "suspicion" line below.
	# When done, run the check: godot --headless --fixed-fps 60 --path . --script res://tests/check_e2_discovered.gd
	if false:  # [Exercise E2] replace false with the condition for "discovered"
		result.level = Level.DISCOVERED  # it is "discovered"
	elif seen_suspicion > 0 and result.distance <= result.suspicion_distance:  # Otherwise, if something is seen in the suspicion zone and it is close enough,
		result.level = Level.SUSPICIOUS  # it is "suspicion"
	# If neither, it stays "not seen": when not a single point is exposed, both distances are 0, and nothing can be seen
