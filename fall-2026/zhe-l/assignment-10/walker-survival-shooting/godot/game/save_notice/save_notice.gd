# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name SaveNotice  # Global class name: the save reminder in the corner of the screen
extends CanvasLayer  # Drawn on the topmost layer of the game screen, and not deleted when the map changes (it hangs under the autoloaded GameFlow)
## When something goes wrong with the save (broken, from a newer version, the files do not match, something unrecognized, cannot be written), it shows one sentence at the bottom left of the screen and disappears by itself after a few seconds (brief 3.5, decided by the user on 2026-12-20).
## It only displays and decides nothing (rule 5): it listens to GameFlow's save_problem signal.


# ============================================================
# Exported variables (@export)
# ============================================================
@export var show_seconds: float = 8.0  # Feel value: how many seconds one reminder stays on screen


# ============================================================
# Member variables
# ============================================================
var _left_seconds := 0.0  # How many more seconds the current messages stay; at 0 we hide them


# ============================================================
# Node references
# ============================================================
@onready var _label: Label = $Label  # The line of text that shows the reminder


# ============================================================
# Engine callbacks
# ============================================================
## Godot calls this once when the node is ready: first we hide, then we listen to GameFlow's reminders.
func _ready() -> void:
	_label.text = ""  # At the start we write nothing
	_label.visible = false  # Hide it
	get_parent().save_problem.connect(show_message)  # The parent node is GameFlow: whenever it sends a reminder, we show it


## Godot calls this every frame: we count down how long the reminder still stays, and hide it when the time is up.
func _process(delta: float) -> void:
	if not _label.visible:  # When it is hidden,
		return  # there is nothing to count
	_left_seconds -= delta  # Count down
	if _left_seconds <= 0.0:  # If the time is up,
		_label.visible = false  # we hide it
		_label.text = ""  # and clear the old text so the next one starts fresh


## GameFlow calls this when it sends save_problem: it adds this sentence to the screen (if several come together, one line each) and starts counting the seconds again.
func show_message(message: String) -> void:
	_label.text = message if _label.text == "" else _label.text + "\n" + message  # Add it after what is already there
	_label.visible = true  # Show it
	_left_seconds = show_seconds  # Count from the start
