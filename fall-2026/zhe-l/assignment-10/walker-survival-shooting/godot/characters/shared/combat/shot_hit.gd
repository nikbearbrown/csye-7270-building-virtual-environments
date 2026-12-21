# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name ShotHit  # Global class name: a bullet is fired, and after it hits, damage is recorded
extends RefCounted  # It holds only static functions, so no node is needed
## The ray and the hit of one bullet (decided by the user on 2026-12-17: which part is hit is worked out from where the bullet lands).
## A bullet touches only two layers, "world" and "hitbox": it passes through the capsule a character walks with, and lands on a wall or on the hit box of some part.
## The drone, and later human enemies and the protagonist, all use this one copy when they fire; for now nobody has connected it (the user, 2026-12-17: leave the drone alone for now), only tests use it.
## The central calculation for damage (bullet, armor, penetration, GDD 3.2.1) will live elsewhere later; the number it works out is then handed to deliver().


# ============================================================
# Feature functions
# ============================================================
## The shooter calls this once for every round fired: shoot a ray from "from" toward "to", and hand back the first thing the bullet touches (a Godot ray result; empty if it touched nothing).
## exclude = the collision bodies to skip, for example the shooter's own hit boxes. It only looks and changes nothing.
static func cast(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3, exclude: Array[RID]) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(from, to)  # Make a ray from the muzzle to the end of the range
	query.collision_mask = PhysicsLayers.WORLD | PhysicsLayers.HITBOX  # A bullet touches only walls, crates and hit boxes; the capsule a character walks with does not count, so a bullet can hit the parts inside the capsule
	query.collide_with_areas = true  # A hit box is an Area3D, so this must be turned on for the ray to touch it
	query.exclude = exclude  # Skip what the shooter does not want to hit
	return space.intersect_ray(query)  # Fire it and hand back the first thing it touches; then deliver() records the damage, and the presentation draws the tracer


## The shooter calls this after getting the result of cast(): if what was touched is a hit box, make that part take "damage" points of damage. It hands back the hit box that was hit, or null when no person was hit.
static func deliver(hit: Dictionary, damage: float) -> Hitbox:
	var hitbox := hit.get("collider") as Hitbox  # We check whether the bullet touched a hit box; for a wall, a crate, or nothing at all this is null
	if hitbox == null:  # If no person was hit,
		return null  # we record no damage
	hitbox.health.apply_damage(hitbox.part, damage)  # In all other cases, we make the person this box belongs to take this hit on this part; how health goes down is decided by the health component
	return hitbox  # Hand back the box that was hit, so the shooter can use it to know which part was hit
