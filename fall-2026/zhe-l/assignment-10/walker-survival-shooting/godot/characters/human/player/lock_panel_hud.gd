# ============================================================
# Class declaration: class name, parent class, what the whole script is for
# ============================================================
class_name LockPanelHud  # Global class name: the button on screen while looking at the lock panel
extends CanvasLayer  # Extends CanvasLayer: a 2D layer stuck on the game picture that does not follow the 3D camera
## The "X" button at the top right of the screen while looking at the lock panel (wanted by the user on 2026-12-18): the player clicks it with the mouse to close the panel on purpose.
## It only displays and reports "X was clicked" (rule 5): when it appears is told to it by the player brain (player_controller.gd), and closing the panel after the click is also done by the brain.
## The button catches the mouse click that lands on it first, so clicking X does not also click a key on the lock behind it.

# ============================================================
# Signals: announce "what has already happened"
# ============================================================
## Emitted after the player clicks "X". The player brain listens to it and closes the lock panel.
signal close_pressed

# ============================================================
# Node references (@onready): child nodes in the scene that we use
# ============================================================
@onready var _close_button: Button = $CloseButton  # The "X" button at the top right

# ============================================================
# Engine callbacks: functions Godot calls by itself at certain moments (these act as the entry points, GDScript has no main)
# ============================================================
## Godot calls this once after it and its child nodes are ready: at the start we are not looking at a panel, so we hide first, and then we start listening to the button.
func _ready() -> void:
	visible = false  # Do not show it yet; when the brain pops up the panel it calls set_shown(true)
	_close_button.pressed.connect(close_pressed.emit)  # When the button is clicked, we announce "X was clicked"

# ============================================================
# Feature functions
# ============================================================
## The player brain passes true when it pops up the lock panel and false when it closes it: show or hide the "X" button.
func set_shown(shown: bool) -> void:
	visible = shown  # The whole layer follows, shown or hidden; when hidden the button cannot be clicked either
