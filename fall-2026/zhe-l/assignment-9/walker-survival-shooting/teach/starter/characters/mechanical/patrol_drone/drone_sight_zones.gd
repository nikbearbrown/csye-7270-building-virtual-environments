# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name DroneSightZones  # Global class name: draws the drone's two field-of-view zones
extends MeshInstance3D  # Draws wireframes with one mesh
## The field-of-view part of the range rings (brief R11; decided by the user on 2026-12-13: always shown, not put behind the F3 toggle).
## Two cone-shaped wireframes come out of the lens (decided by the user on 2026-12-14): the suspicion zone (80 degrees horizontal, 60 degrees vertical) and the discovery zone (48 degrees horizontal, 36 degrees vertical),
## and their length is this cell's full-body distance (the brain's get_zone_distances(), for example 50 m / 10 m with the lights on and standing).
## Each cone = 4 lines from the lens to the four far corners + one rectangle at the far end. The corners' directions use the same kind of angle as the central calculation uses to judge "inside the frame or not".
## Presentation only: it only reads the brain and the data; deleting it does not change whether the drone can see.

# ============================================================
# Exported variables (@export): set in the Inspector
# ============================================================
@export var body: PatrolDrone  # This drone's body: we read the lens's position and facing
@export var brain: PatrolDroneBrain  # This drone's brain: we read how far to draw this frame and how big the frames are
@export var suspicion_color: Color = Color(0.3, 0.5, 1.0, 1.0)  # The colour of the suspicion zone's wireframe (decided by the user: a cool colour, blue here)
@export var discovery_color: Color = Color(0.7, 0.4, 1.0, 1.0)  # The colour of the discovery zone's wireframe (purple here)

# ============================================================
# Member variables: state used inside this script (leading underscore = internal to this script)
# ============================================================
var _lines := ImmediateMesh.new()  # The lines, redrawn every frame
var _suspicion_material := StandardMaterial3D.new()  # The material for the suspicion zone's lines
var _discovery_material := StandardMaterial3D.new()  # The material for the discovery zone's lines


# ============================================================
# Engine callbacks: functions Godot calls automatically at set times
# ============================================================
## Godot calls this once when the node enters the scene tree. We prepare the mesh and the materials in the two colours.
func _ready() -> void:
	mesh = _lines  # The lines we draw are the mesh this node shows
	top_level = true  # Placed by world coordinates: every frame we put it straight onto the lens
	for pair in [[_suspicion_material, suspicion_color], [_discovery_material, discovery_color]]:  # We set up both materials the same way
		var material: StandardMaterial3D = pair[0]
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED  # Not affected by lighting: still easy to see with the lights off
		material.albedo_color = pair[1]  # Each gets its own colour
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA  # Later, setting the colour's alpha to 0 makes it invisible (the user, 2026-12-13)


## Godot calls this once per rendered frame. We put the wireframe onto the lens and redraw the two cones at this frame's distances.
func _process(_delta: float) -> void:
	global_transform = body.get_eye_transform()  # The wireframe starts from the lens and turns together with the body
	var distances := brain.get_zone_distances()  # How far to draw this frame: x = suspicion zone, y = discovery zone
	_lines.clear_surfaces()  # First we wipe what was drawn last frame
	_draw_cone(brain.sight_data.suspicion_frame_degrees, distances.x, _suspicion_material)  # We draw the suspicion zone
	_draw_cone(brain.sight_data.discovery_frame_degrees, distances.y, _discovery_material)  # We draw the discovery zone


# ============================================================
# Functions
# ============================================================
## _process() calls this: draw one cone-shaped wireframe. frame_degrees = the frame's width and height (degrees), distance = how far to draw (metres).
func _draw_cone(frame_degrees: Vector2, distance: float, material: StandardMaterial3D) -> void:
	if distance <= 0.0:  # If this cell's distance is 0,
		return  # there is nothing to draw
	var half_wide := deg_to_rad(frame_degrees.x * 0.5)  # How far to the left and to the right (radians)
	var half_high := deg_to_rad(frame_degrees.y * 0.5)  # How far up and down (radians)
	var corners: Array[Vector3] = [  # The four far corners: top left, top right, bottom right, bottom left (joined in this order into a rectangle)
		_corner(-half_wide, half_high, distance),
		_corner(half_wide, half_high, distance),
		_corner(half_wide, -half_high, distance),
		_corner(-half_wide, -half_high, distance),
	]
	_lines.surface_begin(Mesh.PRIMITIVE_LINES, material)  # We start drawing a set of line segments: every two points make one segment
	for i in corners.size():  # For each corner:
		_lines.surface_add_vertex(Vector3.ZERO)  # from the lens (the wireframe's origin)
		_lines.surface_add_vertex(corners[i])  # to this corner
		_lines.surface_add_vertex(corners[i])  # then from this corner
		_lines.surface_add_vertex(corners[(i + 1) % corners.size()])  # to the next corner; the four segments make the far rectangle
	_lines.surface_end()  # This cone is done


## _draw_cone() calls this: in the lens's coordinates, the point reached by going distance metres in the direction "left_right left or right, up_down up or down".
## The direction is worked out the opposite way to the central calculation's _check_frames(): that one uses atan2 to get angles from a point, this one gets a point from angles, so the wireframe's edges are exactly the edges of the judgement.
func _corner(left_right: float, up_down: float, distance: float) -> Vector3:
	var direction := Vector3(sin(left_right) * cos(up_down), sin(up_down), -cos(left_right) * cos(up_down))  # First turn left or right, then tilt up or down; forward is -Z
	return direction * distance  # We go distance metres along this direction
