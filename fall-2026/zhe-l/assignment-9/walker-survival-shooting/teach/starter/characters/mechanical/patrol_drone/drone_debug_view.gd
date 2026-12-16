# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name DroneDebugView  # Global class name: the drone's debug view
extends Node3D  # Placed under the drone's Visual; the rays are drawn in the 3D world, the text on the screen
## The debug view Assignment 9 asks for (brief R12): F3 (the input action toggle_debug_view) opens or closes it; it starts closed.
## It shows how this frame's "did it see?" was decided (content decided by the user on 2026-12-13, how to draw it on 2026-12-14):
##   - English text at the top left of the screen: the state name, the full-body distances in that cell of the table, this frame's real suspicion distance and discovery distance (multiplied by √exposed fraction), the two exposed fractions, and how many rays were cast;
##   - rays from the lens to the player's body: green = seen, red = blocked; points outside the frame had no ray cast and are not drawn.
## When a learner's prediction is wrong, they can see which step (distance, angle, rays) differs from what they expected.
## Presentation only: it only reads the results of the brain and the central calculation; deleting it does not change how the drone behaves.

# ============================================================
# Constants: structural numbers that are never tuned
# ============================================================
const TOGGLE_ACTION := &"toggle_debug_view"  # The input action that opens and closes the debug view (bound to F3 in the project settings)
const STATE_NAMES := ["PATROL", "SUSPICIOUS", "DISCOVERED"]  # The English names of the states, in the same order as PatrolDroneBrain.State

# ============================================================
# Exported variables (@export): set in the Inspector
# ============================================================
@export var body: PatrolDrone  # This drone's body: we read the lens's position
@export var brain: PatrolDroneBrain  # This drone's brain: we read the state and this frame's calculation result
@export var seen_color: Color = Color(0.2, 1.0, 0.3, 1.0)  # Rays that see: green (decided by the user on 2026-12-14)
@export var blocked_color: Color = Color(1.0, 0.25, 0.2, 1.0)  # Rays that are blocked: red (decided by the user)

# ============================================================
# Member variables: state used inside this script (leading underscore = internal to this script)
# ============================================================
var _shown := false  # Whether the debug view is open now; one press of F3 flips it
var _lines := ImmediateMesh.new()  # The rays, redrawn every frame
var _seen_material := StandardMaterial3D.new()  # The material of the green rays
var _blocked_material := StandardMaterial3D.new()  # The material of the red rays

# ============================================================
# Node references (@onready): child nodes the script uses
# ============================================================
@onready var _rays: MeshInstance3D = $Rays  # The node that draws the rays; top_level, uses world coordinates
@onready var _overlay: CanvasLayer = $Overlay  # A layer on the screen; the text is drawn on this layer and does not move with the 3D camera
@onready var _text: Label = $Overlay/Text  # The text at the top left


# ============================================================
# Engine callbacks: functions Godot calls automatically at set times
# ============================================================
## Godot calls this once when the node enters the scene tree. We prepare the rays' mesh and materials and the look of the text, then close the view to start with.
func _ready() -> void:
	_rays.mesh = _lines  # The rays are drawn on this mesh
	for pair in [[_seen_material, seen_color], [_blocked_material, blocked_color]]:  # We set up both materials the same way
		var material: StandardMaterial3D = pair[0]
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED  # Not affected by lighting: still easy to see with the lights off
		material.no_depth_test = true  # Drawn on top of everything: the part of a red line blocked by a wall is still visible
		material.albedo_color = pair[1]
	var look := LabelSettings.new()  # The look of the text
	look.font_size = 18  # Font size
	look.outline_size = 4  # A black outline, easy to read on both bright and dark backgrounds
	look.outline_color = Color.BLACK
	_text.label_settings = look
	_set_shown(false)  # Closed at first


## Godot calls this when an input was not used up by another node. We respond only to F3: press once to open, press again to close.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(TOGGLE_ACTION):  # If F3 was just pressed,
		_set_shown(not _shown)  # we close it if it is open, and open it if it is closed


## Godot calls this once per rendered frame. While the debug view is open, we rewrite the text and redraw the rays from this frame's calculation result.
func _process(_delta: float) -> void:
	if not _shown:  # If it is closed,
		return  # there is nothing to do
	var sight := brain.get_sight()  # This frame's "did it see?" result (null when there are no players)
	_text.text = _describe(sight)  # First we write the text
	_draw_rays(sight)  # Then we draw the rays


# ============================================================
# Functions
# ============================================================
## _ready() and _unhandled_input() call this: open or close the debug view (the text and the rays together).
func _set_shown(shown: bool) -> void:
	_shown = shown  # We record whether it is open now
	_overlay.visible = shown  # The text opens and closes with it
	_rays.visible = shown  # So do the rays


## _process() calls this: write this frame's decision as a few lines of English.
func _describe(sight: DroneSight) -> String:
	var lines: Array[String] = []  # We collect it line by line
	lines.append("Drone state: %s" % STATE_NAMES[brain.get_state()])  # First line: the state name
	if sight == null:  # If there is no player in the scene,
		lines.append("No player in the scene")  # we only say there is no player
		return "\n".join(lines)
	var total := sight.points.size()  # How many points there are in total (9)
	lines.append("Distance to player: %.1f m" % sight.distance)  # How far the lens is from the centre of the player's body
	lines.append("Table (full body): suspicion %.1f m / discovery %.1f m" % [sight.base_distances.x, sight.base_distances.y])  # That cell of the table
	if sight.in_suspicion_frame.is_empty():  # If the first step already found it too far (the central calculation did not check the angles or cast rays),
		lines.append("Too far: beyond the full-body suspicion distance, no rays cast")  # we just say it is too far
		return "\n".join(lines)
	var suspicion_count := roundi(sight.suspicion_exposed * total)  # How many points are exposed in the suspicion frame
	var discovery_count := roundi(sight.discovery_exposed * total)  # How many points are exposed in the discovery frame
	lines.append("Exposed: suspicion frame %d/%d, discovery frame %d/%d" % [suspicion_count, total, discovery_count, total])  # The two exposed fractions
	lines.append("Suspicion distance: %.1f x sqrt(%d/%d) = %.1f m" % [sight.base_distances.x, suspicion_count, total, sight.suspicion_distance])  # This frame's real suspicion distance
	lines.append("Discovery distance: %.1f x sqrt(%d/%d) = %.1f m" % [sight.base_distances.y, discovery_count, total, sight.discovery_distance])  # This frame's real discovery distance
	lines.append("Rays cast: %d (green = seen, red = blocked)" % sight.rays_cast)  # How many rays were cast
	return "\n".join(lines)  # We join the lines into one piece of text


## _process() calls this: draw lines from the lens to the points on the player's body that really had a ray cast, green if seen, red if blocked.
func _draw_rays(sight: DroneSight) -> void:
	_lines.clear_surfaces()  # First we wipe what was drawn last frame
	if sight == null or sight.in_suspicion_frame.is_empty():  # If there is no player, or it was too far and no rays were cast,
		return  # we draw nothing
	var eye := body.get_eye_transform().origin  # The rays start from the lens
	for blocked in [false, true]:  # We draw all the green lines first, then all the red lines (one set of line segments per colour)
		var material := _blocked_material if blocked else _seen_material
		var started := false  # This set has not started drawing yet
		for i in sight.points.size():  # We look at the points on the player's body one by one
			if not sight.in_suspicion_frame[i] or sight.blocked[i] != blocked:  # Points outside the frame are not drawn; points not of this set's colour are skipped for now
				continue
			if not started:  # If this set has not started yet,
				_lines.surface_begin(Mesh.PRIMITIVE_LINES, material)  # we start it now: every two points make one line segment
				started = true
			_lines.surface_add_vertex(eye)  # From the lens
			_lines.surface_add_vertex(sight.points[i])  # to this point
		if started:  # If this set drew any lines,
			_lines.surface_end()  # we finish this set
