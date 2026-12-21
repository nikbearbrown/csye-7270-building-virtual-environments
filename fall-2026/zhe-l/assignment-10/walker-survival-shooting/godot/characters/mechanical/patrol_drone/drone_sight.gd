# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name DroneSight  # Global class name: the drone's "did it see?" central calculation, and one result it computes
extends RefCounted  # A reference-counted object: freed automatically when nobody uses it
## The central calculation of "did it see?" (code rule 3: the result is worked out in only one function).
## How to use it: DroneSight.calculate(...) computes once and returns one DroneSight result, holding the level, the two distances, the two exposed fractions and every ray.
## The state machine looks only at level; the debug view draws the rest. When we add clothes, crouching or light later, we change only this and not the state machine.
## Steps (the sentence from the learning goal): first look at the distance, then at the frame angle, and finally use rays to see whether it is blocked; the less is exposed, the more the two distances shrink by the square root of the exposed fraction.
## Points outside the frame do not count as exposed (decided by the user on 2026-12-14): the suspicion zone and the discovery zone have different frame sizes, so there are two exposed fractions.

# ============================================================
# Constants: the three levels of seeing
# ============================================================
enum Level {
	NONE,  # Saw nothing: patrol as usual
	SUSPICIOUS,  # Suspicion: enter "puzzled", question mark over the head
	DISCOVERED,  # Discovery: enter "discovered", exclamation mark over the head
}

# ============================================================
# Member variables: the result of one calculation (calculate() fills it in and hands it to the brain)
# ============================================================
var level := Level.NONE  # Which level this calculation gave; the state machine looks only at this
var distance := 0.0  # The straight-line distance from the lens to the centre of the protagonist's body (the average position of the 9 points), in metres
var base_distances := Vector2.ZERO  # The cell taken from the distance table: x = suspicion distance, y = discovery distance (with the whole body exposed)
var suspicion_exposed := 0.0  # What fraction of the 9 points are inside the suspicion frame and not blocked (0 to 1)
var discovery_exposed := 0.0  # What fraction of the points are inside the discovery frame and not blocked (0 to 1)
var suspicion_distance := 0.0  # The real suspicion distance this time = the suspicion distance in the table x the square root of the suspicion exposed fraction
var discovery_distance := 0.0  # The real discovery distance this time = the discovery distance in the table x the square root of the discovery exposed fraction
var points: Array[Vector3] = []  # The positions of the 9 points on the protagonist at this moment; the debug view draws lines from the lens to these points
var in_suspicion_frame: Array[bool] = []  # Whether each point is inside the suspicion frame
var in_discovery_frame: Array[bool] = []  # Whether each point is inside the discovery frame
var blocked: Array[bool] = []  # Whether each point is blocked; only points inside the suspicion frame get a ray, the rest are recorded as blocked
var rays_cast := 0  # How many rays were really cast this time; used when measuring CPU


# ============================================================
# Feature functions: the central calculation
# ============================================================
## The drone's brain calls this once every physics frame: work out whether the drone sees the protagonist at this moment, and at which level.
## eye = the lens's position and orientation in the world (forward is -Z); space = the physics world used to cast rays; exclude = the collision bodies the rays skip (the drone itself and the protagonist itself).
static func calculate(data: DroneSightData, eye: Transform3D, space: PhysicsDirectSpaceState3D, target: Humanoid, lights_on: bool, exclude: Array[RID]) -> DroneSight:
	var result := DroneSight.new()  # First we prepare an empty result, "saw nothing" by default
	result.base_distances = data.get_distances(lights_on, target.get_movement())  # Depending on whether the lights are on and what the protagonist is doing, take that cell from the table
	result.points = target.get_sight_points()  # Read the positions of the 9 points on the protagonist at this moment
	var center := Vector3.ZERO  # We want the body centre: the average position of the 9 points
	for point in result.points:  # Add the 9 points together
		center += point
	center /= result.points.size()  # Then divide by the number of points, and that is the average position
	result.distance = eye.origin.distance_to(center)  # Step one, look at the distance: how far is the lens from the body centre
	if result.distance > result.base_distances.x:  # If even with the whole body exposed it is farther than the suspicion distance,
		return result  # it can never be seen, so we need not work out angles or rays and just hand back "saw nothing" (saves CPU)
	_check_frames(data, eye, result)  # Step two, look at the angle: whether each point is inside the two frames
	_cast_rays(eye, space, exclude, result)  # Step three, cast rays: whether the points inside the frame are blocked by a wall
	_decide_level(result)  # Finally we shrink the two distances by the exposed fraction and decide the level
	return result  # Hand the result to the brain: the state machine looks at level, the debug view looks at the rest


## calculate() calls this: look one by one at whether the points on the protagonist are inside the suspicion frame and the discovery frame.
static func _check_frames(data: DroneSightData, eye: Transform3D, result: DroneSight) -> void:
	var to_eye_space := eye.affine_inverse()  # The transform that turns positions in the world into positions "as seen standing on the lens"
	for point in result.points:  # We look one by one at the points on the protagonist
		var local := to_eye_space * point  # Where this point is as the lens sees it: x to the right, y up, -z forward
		var ahead := -local.z  # How far in front of the lens this point is; if it is 0 or less, it is behind the lens
		var left_right := rad_to_deg(atan2(local.x, ahead))  # How many degrees this point is off to the left or right (positive to the right)
		var up_down := rad_to_deg(atan2(local.y, Vector2(local.x, ahead).length()))  # How many degrees this point is off up or down (positive upward)
		var in_front := ahead > 0.0  # A point behind the lens is in no frame at all
		# A frame 80 degrees wide = 40 degrees to each side: so we compare with half the frame width, not with 80
		result.in_suspicion_frame.append(in_front and absf(left_right) <= data.suspicion_frame_degrees.x / 2.0 and absf(up_down) <= data.suspicion_frame_degrees.y / 2.0)
		result.in_discovery_frame.append(in_front and absf(left_right) <= data.discovery_frame_degrees.x / 2.0 and absf(up_down) <= data.discovery_frame_degrees.y / 2.0)


## calculate() calls this: from the lens, cast one ray to each point inside the suspicion frame, and see whether anything is in the way.
## The discovery frame is inside the suspicion frame, so casting rays to the points inside the suspicion frame is enough.
static func _cast_rays(eye: Transform3D, space: PhysicsDirectSpaceState3D, exclude: Array[RID], result: DroneSight) -> void:
	for i in result.points.size():  # We look one by one at the points on the protagonist
		if not result.in_suspicion_frame[i]:  # If this point is not inside the frame,
			result.blocked.append(true)  # we treat it as unseen and do not waste a ray
			continue
		var query := PhysicsRayQueryParameters3D.create(eye.origin, result.points[i])  # A ray from the lens to this point
		query.exclude = exclude  # Skip the drone's own and the protagonist's own collision bodies, otherwise the ray would hit itself as it starts or as it nears the end
		query.collision_mask = PhysicsLayers.WORLD | PhysicsLayers.CHARACTER_BODY  # The line of sight is blocked only by walls, crates and other characters' bodies; the hit boxes on the protagonist do not count, otherwise the protagonist's own hit boxes would block the view
		query.collide_with_areas = false  # Only solid things count: invisible areas such as a switch's interaction zone do not block the view
		var hit := space.intersect_ray(query)  # Fire it; if it hits something it returns information about what it hit, and if it hits nothing it returns empty
		result.blocked.append(not hit.is_empty())  # Hit something = this point is blocked
		result.rays_cast += 1  # Count one, used when measuring CPU


## calculate() calls this last: count the two exposed fractions, shrink the two distances by the square root of the exposed fraction, and decide the level.
static func _decide_level(result: DroneSight) -> void:
	var seen_suspicion := 0  # How many points are inside the suspicion frame and not blocked
	var seen_discovery := 0  # How many points are inside the discovery frame and not blocked
	for i in result.points.size():  # We look one by one at the points on the protagonist
		if result.blocked[i]:  # A point that is blocked (or not inside the frame)
			continue  # does not count as exposed
		seen_suspicion += 1  # A point that is not blocked is surely inside the suspicion frame (only those had rays cast)
		if result.in_discovery_frame[i]:  # If it is also inside the narrower discovery frame,
			seen_discovery += 1  # the discovery zone counts it too
	result.suspicion_exposed = float(seen_suspicion) / result.points.size()  # The suspicion zone's exposed fraction = exposed points / 9
	result.discovery_exposed = float(seen_discovery) / result.points.size()  # The discovery zone's exposed fraction
	result.suspicion_distance = result.base_distances.x * sqrt(result.suspicion_exposed)  # The suspicion distance times the square root of the exposed fraction: with 4/9 exposed only 2/3 is left
	result.discovery_distance = result.base_distances.y * sqrt(result.discovery_exposed)  # The discovery distance is the same
	if seen_discovery > 0 and result.distance <= result.discovery_distance:  # If it can be seen inside the discovery zone and is close enough,
		result.level = Level.DISCOVERED  # it is "discovered"
	elif seen_suspicion > 0 and result.distance <= result.suspicion_distance:  # In all other cases, if it can be seen inside the suspicion zone and is close enough,
		result.level = Level.SUSPICIOUS  # it is "suspicion"
	# If neither, we keep "saw nothing": when not one point is exposed, both distances are 0 and nothing is seen
