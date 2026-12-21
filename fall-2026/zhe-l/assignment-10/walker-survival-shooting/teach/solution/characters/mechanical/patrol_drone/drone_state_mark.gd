# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name DroneStateMark  # Global class name: the state mark over the drone's head
extends Sprite3D  # An image placed in the 3D world, always facing the camera
## The question mark / exclamation mark over the drone's head (brief R7 / R9; code rules 5 and 7: presentation is separate from state, and the look goes under Visual).
## Its only job is to "draw it": every frame it asks the brain which state it is in now, and shows the question mark for Suspicious, the exclamation mark for Discovered, and nothing for Patrol.
## It decides nothing; delete this node and the drone behaves exactly the same.

# ============================================================
# Exported variables (@export): set in the Inspector
# ============================================================
@export var brain: PatrolDroneBrain  # This drone's brain: we only read its state
@export var suspicious_texture: Texture2D  # The image for Suspicious: an amber question mark (assets/ui/drone_suspicious.png)
@export var discovered_texture: Texture2D  # The image for Discovered: a warning-red exclamation mark (assets/ui/drone_discovered.png)
@export var mark_height: float = 0.35  # How tall the image is in the world (metres). Temporary value, to be tuned by eye in the game


# ============================================================
# Engine callbacks: functions Godot calls automatically at set times
# ============================================================
## Godot calls this once when the node enters the scene tree. We hide it first: the drone starts on Patrol, with no mark.
func _ready() -> void:
	visible = false  # Nothing over its head while patrolling


## Godot calls this once per rendered frame. We switch the image by the brain's current state, or hide it.
func _process(_delta: float) -> void:
	match brain.get_state():  # We ask the brain which state it is in now:
		PatrolDroneBrain.State.SUSPICIOUS:  # If it is Suspicious,
			_show(suspicious_texture)  # we show the question mark
		PatrolDroneBrain.State.DISCOVERED:  # If it is Discovered,
			_show(discovered_texture)  # we show the exclamation mark
		_:  # Otherwise (Patrol),
			visible = false  # we show nothing


# ============================================================
# Functions
# ============================================================
## _process() calls this: switch to this image, work out its size from mark_height, then show it.
func _show(new_texture: Texture2D) -> void:
	texture = new_texture  # We switch the image
	pixel_size = mark_height / new_texture.get_height()  # How big each pixel is in the world: so the whole image is exactly mark_height metres tall (the source image is 1254 pixels)
	visible = true  # We show it
