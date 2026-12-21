# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name DroneSightData  # Global class name: the definition of "how one kind of drone sees"
extends Resource  # Extends Resource: it can be saved as a .tres file, and one kind of drone shares one copy
## The definition of "how one kind of drone sees" (code rule 1: design numbers live in data files, not hard-coded).
## The sizes of the two frames (suspicion zone, discovery zone), and the 6-cell distance table of "movement x lighting" (decided by the user on 2026-12-13).
## Each cell holds two distances: x = suspicion distance, y = discovery distance (metres); these are the distances with the whole body exposed, and the calculation also multiplies them by the square root of the exposed fraction.
## The spreadsheet (the item ID list .xlsx) has no enemy sheet yet, so for now it is written by hand in patrol_drone_sight.tres; once the spreadsheet gets enemies, this will be generated from it.

# ============================================================
# Exported variables (@export): the definition data shown in the inspector and saved into the .tres
# ============================================================
## The size of the suspicion-zone frame (degrees): x = horizontal width, y = vertical height. Half to the left and half to the right, half up and half down.
@export var suspicion_frame_degrees := Vector2(80.0, 60.0)
## The size of the discovery-zone frame (degrees): narrower horizontally, with the same vertical range as the suspicion zone; the central calculation and the view wireframe both share it.
@export var discovery_frame_degrees := Vector2(48.0, 60.0)  # x is the full angle left to right, y is the full angle up to down; the real check takes half of each
@export_group("Lights on")
@export var lit_still := Vector2(50.0, 10.0)  # Lights on, standing still: suspicion 50 m, discovery 10 m
@export var lit_walk := Vector2(50.0, 10.0)  # Lights on, walking: the same as standing still
@export var lit_run := Vector2(50.0, 32.0)  # Lights on, running: suspicion 50 m, discovery 32 m (in the ratio of MGSV's run 70 / 45)
@export_group("Lights off")
@export var dark_still := Vector2(25.0, 7.5)  # Lights off, standing still: suspicion x0.5, discovery x0.75
@export var dark_walk := Vector2(25.0, 7.5)  # Lights off, walking: the same as standing still
@export var dark_run := Vector2(25.0, 25.0)  # Lights off, running: suspicion = discovery = 25 m, so there is no question-mark stage


# ============================================================
# Feature functions: called by the central calculation of "did it see?"
# ============================================================
## The central calculation of "did it see?" (calculate() in drone_sight.gd) calls this: depending on whether the lights are on and what the protagonist is doing, take that cell out of the 6-cell table.
## It returns x = suspicion distance, y = discovery distance (with the whole body exposed).
func get_distances(lights_on: bool, movement: Humanoid.Movement) -> Vector2:
	if lights_on:  # If the lights are on, we look in the "lights on" column
		match movement:  # Pick a row by the protagonist's movement this frame
			Humanoid.Movement.RUN:  # If running,
				return lit_run  # it is the lights-on running cell
			Humanoid.Movement.WALK:  # If walking,
				return lit_walk  # it is the lights-on walking cell
			_:  # In all other cases it is standing still,
				return lit_still  # it is the lights-on standing cell
	match movement:  # In all other cases the lights are off, and we look in the "lights off" column
		Humanoid.Movement.RUN:  # If running,
			return dark_run  # it is the lights-off running cell
		Humanoid.Movement.WALK:  # If walking,
			return dark_walk  # it is the lights-off walking cell
		_:  # In all other cases it is standing still,
			return dark_still  # it is the lights-off standing cell
