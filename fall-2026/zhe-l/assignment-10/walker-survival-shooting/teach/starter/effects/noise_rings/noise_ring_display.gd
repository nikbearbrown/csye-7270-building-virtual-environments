# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name NoiseRingDisplay  # Global class name: draws how far a sound carries
extends Node3D  # Placed in the level; the rings are drawn in world coordinates
## The sound part of the range rings (brief R11; decided by the user on 2026-12-13: always shown, not put behind the F3 toggle).
## Every footstep or landing (the player's _make_noise()) draws a ring where the sound happened, with a radius equal to how far this sound carries (10 m);
## the ring slowly fades over ring_seconds (0.5 seconds) and is then deleted (decided by the user on 2026-12-14).
## Presentation only: it also joins the "can hear sounds" group, but it only draws rings and decides nothing; delete this node and whether the drone can hear does not change at all.
## When this becomes the real game later, setting ring_color's alpha to 0 makes the rings invisible (the user, 2026-12-13).

# ============================================================
# Constants: structural numbers that are never tuned
# ============================================================
const RING_SEGMENTS := 64  # How many straight segments make up one ring; the more segments, the rounder
const FLOOR_LIFT := 0.05  # How many metres the ring sits above the sound's position: the player's feet are on the floor, so we lift it a little to avoid flickering where it overlaps the floor

# ============================================================
# Exported variables (@export): set in the Inspector
# ============================================================
@export var ring_color: Color = Color(0.3, 0.9, 1.0, 1.0)  # The colour of the sound ring (decided by the user: a cool colour, cyan here)
@export var ring_seconds: float = 0.5  # How many seconds a ring takes from appearing to fading out completely (decided by the user on 2026-12-14)

# ============================================================
# Member variables: state used inside this script (leading underscore = internal to this script)
# ============================================================
var _rings: Array[MeshInstance3D] = []  # The rings being drawn now
var _ages: Array[float] = []  # How many seconds each ring has existed, matching _rings one to one


# ============================================================
# Engine callbacks: functions Godot calls automatically at set times
# ============================================================
## Godot calls this once when the node enters the scene tree. We join the "can hear sounds" group, so from then on we are called for every sound.
func _ready() -> void:
	add_to_group(Humanoid.NOISE_LISTENER_GROUP)  # In the same group as the drone's brain: every sound the player makes calls hear_noise()


## Godot calls this once per rendered frame. We make each ring a little older and a little fainter; rings whose time is up are deleted.
func _process(delta: float) -> void:
	for i in range(_rings.size() - 1, -1, -1):  # We look from the last one backwards, so deleting one does not affect the ones not yet looked at
		_ages[i] += delta  # This ring is one frame older
		if _ages[i] >= ring_seconds:  # If it has reached 0.5 seconds,
			_rings[i].queue_free()  # we delete this ring
			_rings.remove_at(i)
			_ages.remove_at(i)
			continue
		var material := _rings[i].material_override as StandardMaterial3D  # This ring's own material
		material.albedo_color.a = ring_color.a * (1.0 - _ages[i] / ring_seconds)  # The alpha drops little by little from its original value to 0


# ============================================================
# Functions
# ============================================================
## The player's body calls this for every sound it makes (_make_noise() in humanoid.gd): draw a ring of radius radius where the sound happened.
func hear_noise(noise_position: Vector3, radius: float) -> void:
	var mesh := ImmediateMesh.new()  # A mesh whose lines can be drawn stroke by stroke in code
	var material := StandardMaterial3D.new()  # Each ring gets its own material, so each ring can fade on its own
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED  # Not affected by lighting: still easy to see with the lights off
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA  # Allows transparency, which is needed to fade slowly
	material.albedo_color = ring_color  # It starts with the full colour
	mesh.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)  # We start drawing one connected line
	for i in RING_SEGMENTS + 1:  # We go once round the circle, with one extra point back at the start, so the ring closes
		var angle := TAU * i / RING_SEGMENTS  # This point's angle on the circle
		mesh.surface_add_vertex(Vector3(cos(angle) * radius, FLOOR_LIFT, sin(angle) * radius))  # A point on the circle (centred on the sound's position)
	mesh.surface_end()  # This ring is drawn
	var ring := MeshInstance3D.new()  # The node that puts this ring into the scene
	ring.mesh = mesh
	ring.material_override = material
	ring.top_level = true  # Placed by world coordinates, not moving with this node of ours
	add_child(ring)  # First we add it to the scene tree
	ring.global_position = noise_position  # Then we put the ring's centre where the sound happened
	_rings.append(ring)  # We record it; _process() fades it every frame
	_ages.append(0.0)  # It has just appeared, 0 seconds
