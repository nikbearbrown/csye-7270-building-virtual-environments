# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
extends Node3D  # Attached to the drone's Visual node: it only handles the look and decides no state of the drone
## The idle look of the patrol drone: it makes the model's own DroneIdle animation (the four rotors spinning + the camera red dot blinking) loop separately on each drone.
## The animation comes from the Blender file drone_patrol_rotors_v05.blend and was exported into patrol_drone.glb by tools/blender/export_drone_patrol.py.

# ============================================================
# Constants: names that already exist in the model
# ============================================================
const IDLE_CLIP := &"DroneIdle"  # One animation controls the four rotors and the camera red dot, 1 second long

# ============================================================
# Node references: nodes that came in with the model
# ============================================================
@onready var _player: AnimationPlayer = $drone_model/AnimationPlayer  # The animation player that came with the model on import; every drone has its own
@onready var _indicator: MeshInstance3D = $drone_model/DronePatrol/CameraLens/CameraIndicator  # The red dot in the middle of the lens; DroneIdle changes the emission strength of its material, on and off

# ============================================================
# Engine callbacks: functions Godot calls automatically at certain moments
# ============================================================
## Godot calls this once after the drone's look has entered the scene and all child nodes are ready. Here we give the red dot its own material, then start looping the idle animation.
func _ready() -> void:
	# First we copy the red dot's mesh, together with its material, for this drone;
	# if we did not copy it, all drones would share one material, several drones' animations would fight over changing it, and each could not blink on its own
	_indicator.mesh = _indicator.mesh.duplicate(true)
	_player.get_animation(IDLE_CLIP).loop_mode = Animation.LOOP_LINEAR  # Then we make the animation join back to the start when it reaches the end, looping forever
	_player.play(IDLE_CLIP)  # Finally we start playing; gun barrel turning and flying are still controlled by the body and have nothing to do with this animation
