# ============================================================
# Class declaration: what it extends, what the whole script does
# ============================================================
extends Node  # Boot screen: the project's main scene, it does one thing and hands over
## When the editor runs with F5, or the exported game opens, Godot first loads this scene (the project's main scene).
## It asks GameFlow to open the start screen: read the save, go to the base, the main character sits on the steps (GameFlow.open_title()).


# ============================================================
# Engine callbacks
# ============================================================
## Godot calls this once when the node is ready: we wait until the end of this frame (a scene cannot be changed while another scene is still getting ready), then ask GameFlow to open the start screen.
func _ready() -> void:
	Autoloads.game_flow().open_title.call_deferred()  # After this frame ends we read the save, go to the base and show the start screen
