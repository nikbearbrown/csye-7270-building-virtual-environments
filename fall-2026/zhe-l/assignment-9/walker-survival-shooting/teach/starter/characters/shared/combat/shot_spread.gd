# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name ShotSpread  # Global class name: the central calculation of the firing spread
extends RefCounted  # Holds only one static function, so it needs no node
## The central calculation of the firing spread (code rule 3: the result is decided by one central calculation; the method decided by the user on 2026-12-14).
## Which point a bullet goes toward is decided in two steps:
##   1. Pick a body part: the head has a chance of head_chance, and the other body parts share the rest of the chance equally.
##   2. Add the spread: draw a line from the muzzle to this body part, and draw a circle centred on the body part, at right angles to this line, with radius = distance × radius_ratio × the movement multiplier;
##      the bullet lands on one random point, spread evenly over the whole disc. The farther away, the bigger the circle, so the farther away, the less accurate.
## The random number generator is passed in by the side that fires (with a fixed seed), so the same seed gives exactly the same result every time, and tests can be repeated.
## Later, new sources of spread (scopes, proficiency, injuries...) are all multiplied in here, without changing the code that fires.


# ============================================================
# Functions
# ============================================================
## The firing body calls this once for every shot (the drone: _fire_one_shot() in patrol_drone.gd). Returns the world point this shot goes toward.
## aim_points: the body parts on the target, number 0 must be the head (the player's body ray points have the head first); with only one point, we fire at that point.
static func pick_point(data: ShotSpreadData, muzzle: Vector3, aim_points: Array[Vector3], movement: Humanoid.Movement, rng: RandomNumberGenerator) -> Vector3:
	var part := _pick_part(data, aim_points, rng)  # First we pick which body part this shot goes at
	var to_part := part - muzzle  # The line from the muzzle to this body part
	var distance := to_part.length()  # The length of the line is the distance
	if distance < 0.001:  # If the muzzle is right against the body part,
		return part  # there is no direction to speak of, so we fire straight at this point
	var radius := distance * data.radius_ratio * data.get_movement_multiplier(movement)  # The circle's radius = distance × ratio × movement multiplier
	var forward := to_part / distance  # The direction of this line (length 1)
	var side := forward.cross(Vector3.UP)  # We find a direction at right angles to this line, used as "across" on the disc
	if side.length() < 0.001:  # If this line is exactly vertical (straight up or straight down), the cross product with "up" gives no direction,
		side = forward.cross(Vector3.RIGHT)  # so we use the cross product with "right" instead
	side = side.normalized()  # We make its length 1
	var up := forward.cross(side)  # "Upright" on the disc: at right angles to both the line and "across"
	var r := radius * sqrt(rng.randf())  # How far from the centre: taking the square root is what spreads it evenly over the whole disc (without it, points crowd near the centre)
	var angle := rng.randf() * TAU  # How far round the circle to turn: from 0 to a full turn
	return part + (side * cos(angle) + up * sin(angle)) * r  # The centre (the body part) plus this point's offset on the disc


## pick_point() calls this: pick the head by head_chance, otherwise share equally among the other body parts.
static func _pick_part(data: ShotSpreadData, aim_points: Array[Vector3], rng: RandomNumberGenerator) -> Vector3:
	if aim_points.size() == 1:  # If there is only one point,
		return aim_points[0]  # we can only fire at it
	if rng.randf() < data.head_chance:  # If this shot drew the head (a 10% chance),
		return aim_points[0]  # we fire at the head (number 0 is the head)
	return aim_points[rng.randi_range(1, aim_points.size() - 1)]  # Otherwise we share equally among the remaining body parts: each has the same chance
