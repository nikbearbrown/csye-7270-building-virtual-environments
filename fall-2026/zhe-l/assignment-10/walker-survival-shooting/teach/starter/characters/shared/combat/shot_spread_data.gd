# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name ShotSpreadData  # Global class name: the definition of "how inaccurate" a gun is
extends Resource  # A data file: numbers filled in in the Inspector, saved as .tres
## The definition of "how inaccurate" a gun is (code rule 1: design values live in data files).
## Decided by the user on 2026-12-14: every shot first picks which body part to go at (the head 10%, the other body parts share the rest equally), then lands on a random point on a disc centred on that body part;
## the circle's radius = the distance from the muzzle to the body part × radius_ratio, multiplied again when the side that fires is itself moving.
## The drone and the future human enemies both use this one format, so it lives in characters/shared/combat/, not in the drone folder.

# ============================================================
# Exported variables (@export): set in the Inspector
# ============================================================
@export_range(0.0, 1.0) var head_chance: float = 0.1  # The chance that a bullet picks the head (decided by the user: 10%); the other body parts share the rest of the chance equally
@export var radius_ratio: float = 0.05  # The circle's radius as a fraction of the distance (decided by the user: 5%, a 0.5 m radius at 10 m)
@export var walk_multiplier: float = 1.5  # What the radius is multiplied by when the side that fires is walking (decided by the user: 1.5)
@export var run_multiplier: float = 2.0  # What the radius is multiplied by when the side that fires is running (decided by the user: 2)


# ============================================================
# Functions
# ============================================================
## The spread's central calculation (pick_point() in shot_spread.gd) calls this: get the multiplier for the radius from what the side that fires is doing now.
func get_movement_multiplier(movement: Humanoid.Movement) -> float:
	match movement:  # We look at what the side that fires is doing:
		Humanoid.Movement.WALK:  # If it is walking,
			return walk_multiplier  # the radius is multiplied by the walking multiplier
		Humanoid.Movement.RUN:  # If it is running,
			return run_multiplier  # the radius is multiplied by the running multiplier
	return 1.0  # Otherwise (standing still) it is not enlarged
