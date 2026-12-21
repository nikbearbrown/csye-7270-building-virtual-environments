# ============================================================
# Class declaration: class name, parent class, what the whole script is for
# ============================================================
class_name InteractPrompt  # Global class name: interact prompt
extends CanvasLayer  # Extends CanvasLayer: a 2D layer stuck on the game picture that does not follow the 3D camera
## Interact prompt: when the player stands next to something they can interact with, one line of text appears on screen, like "F: toggle light" or "F: show keypad lock" (wanted by the user on 2026-12-17).
## It only displays (rule 5): what to write and when to show it are told to it by the player brain (player_controller.gd) every physics frame.
## It shows only on this computer's own screen, teammates do not see it, and it does not affect whether interaction works.

# ============================================================
# Node references (@onready): child nodes in the scene that we use
# ============================================================
@onready var _panel: PanelContainer = $Panel  # The small translucent backing panel: the whole prompt, hiding it means not showing
@onready var _label: Label = $Panel/Label  # The line of text on the panel

# ============================================================
# Engine callbacks: functions Godot calls by itself at certain moments (these act as the entry points, GDScript has no main)
# ============================================================
## Godot calls this once after the prompt and its child nodes are ready: at the start nothing is near to interact with, so we hide it first.
func _ready() -> void:
	_panel.visible = false  # Do not show it yet; when the brain finds something to interact with nearby, it calls show_prompt()

# ============================================================
# Feature functions
# ============================================================
## The player brain calls this every physics frame: when something is nearby to interact with we get the whole line to write (already translated, for example "F: toggle light"), and when there is nothing we get an empty string.
## If the text is the same as last frame we change nothing, so we do not re-lay out the text every frame.
func set_text(text: String) -> void:
	if text == _label.text and _panel.visible == (text != ""):  # If the text to write is the same as now, and shown / hidden is also the same
		return  # We do nothing
	_label.text = text  # Otherwise, we change the text to the new one
	_panel.visible = text != ""  # If there is text we show the panel, an empty string hides it
