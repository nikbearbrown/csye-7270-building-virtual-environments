# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name DroneSightData  # Global class name: the definition of how one kind of drone "sees"
extends Resource  # Extends Resource: can be saved as a .tres file, shared by every drone of the same kind
## The definition of how one kind of drone "sees" (code rule 1: design values live in data files, not hard-coded).
## The sizes of the two frames (suspicion zone, discovery zone), and the 6-cell distance table of "action × lighting" (decided by the user on 2026-12-13).
## Each cell holds two distances: x = suspicion distance, y = discovery distance (metres); these are the distances with the whole body exposed, and are still multiplied by √exposed fraction in the calculation.
## The item ID spreadsheet (my Chinese .xlsx, not in this repository) has no enemy sheet yet, so for now the values are written by hand in patrol_drone_sight.tres; once the spreadsheet gets enemies, they will be generated from it.

# ============================================================
# Exported variables (@export): definition data shown in the Inspector and saved into the .tres
# ============================================================
## The size of the suspicion zone's frame (degrees): x = horizontal width, y = vertical height. Half to each side, half up and half down.
@export var suspicion_frame_degrees := Vector2(80.0, 60.0)
## The size of the discovery zone's frame (degrees), narrower than the suspicion zone: the corner of the eye can only raise suspicion, only straight ahead can recognize.
@export var discovery_frame_degrees := Vector2(48.0, 36.0)
@export_group("Lights on")
@export var lit_still := Vector2(50.0, 10.0)  # Lights on, standing still: suspicion 50 m, discovery 10 m
@export var lit_walk := Vector2(50.0, 10.0)  # Lights on, walking: the same as standing
@export var lit_run := Vector2(50.0, 32.0)  # Lights on, running: suspicion 50 m, discovery 32 m (by the ratio of MGSV's running 70 / 45)
@export_group("Lights off")
@export var dark_still := Vector2(25.0, 7.5)  # Lights off, standing still: suspicion ×0.5, discovery ×0.75
@export var dark_walk := Vector2(25.0, 7.5)  # Lights off, walking: the same as standing
@export var dark_run := Vector2(25.0, 25.0)  # Lights off, running: suspicion = discovery = 25 m, so there is no question-mark stage


# ============================================================
# Functions: called by the "did it see?" central calculation
# ============================================================
## The "did it see?" central calculation (calculate() in drone_sight.gd) calls this: take the cell out of the 6-cell table by whether the lights are on and what the player is doing.
## Returns x = suspicion distance, y = discovery distance (with the whole body exposed).
func get_distances(lights_on: bool, movement: Humanoid.Movement) -> Vector2:
	if lights_on:  # If the lights are on, we look in the "lights on" column
		match movement:  # We pick a row by the player's action this frame
			Humanoid.Movement.RUN:  # Running:
				return lit_run  # it is the lights-on running cell
			Humanoid.Movement.WALK:  # Walking:
				return lit_walk  # it is the lights-on walking cell
			_:  # Anything else is standing still:
				return lit_still  # it is the lights-on standing cell
	match movement:  # Otherwise the lights are off, and we look in the "lights off" column
		Humanoid.Movement.RUN:  # Running:
			return dark_run  # it is the lights-off running cell
		Humanoid.Movement.WALK:  # Walking:
			return dark_walk  # it is the lights-off walking cell
		_:  # Anything else is standing still:
			return dark_still  # it is the lights-off standing cell
