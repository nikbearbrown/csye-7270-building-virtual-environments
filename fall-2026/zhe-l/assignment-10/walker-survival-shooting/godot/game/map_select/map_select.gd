# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name MapSelect  # Global class name: the sortie selection screen
extends CanvasLayer  # Drawn one layer above the game screen; it belongs to the host's screen, not inside the tablet (decided by the user on 2026-12-20)
## The screen that pops up after pressing F "Sortie" at the base tunnel mouth: one button per raid map, and the last one is "Cancel".
## It can be used with the keyboard alone: when it opens the first button has focus, the up and down keys move, Enter chooses, Esc cancels (the keyboard operation Assignment 10 asks for).
## It only says out loud (by a signal) "which one the player chose"; whether to change the map is decided by the player brain passing it on to GameFlow.


# ============================================================
# Signals
# ============================================================
signal map_chosen(map_data: RaidMapData)  # The player chose a map; when the player brain hears it, it asks GameFlow to sortie
signal cancelled  # The player cancelled; when the player brain hears it, it closes the screen


# ============================================================
# Node references
# ============================================================
@onready var _list: VBoxContainer = $Panel/Margin/List  # The column that holds the buttons


# ============================================================
# Engine callbacks
# ============================================================
## Godot calls this once when the node is ready: we make one button per raid map, put "Cancel" last, and give focus to the first.
func _ready() -> void:
	for map_data: RaidMapData in RaidMapData.list_all():  # For each raid map
		var button := _add_button(tr(map_data.display_name))  # We make a button and write the map's name on it
		button.pressed.connect(map_chosen.emit.bind(map_data))  # Pressing it says "this one was chosen"
	var cancel := _add_button(tr("UI_CANCEL"))  # The last one is "Cancel"
	cancel.pressed.connect(cancelled.emit)  # Pressing it says "cancelled"
	get_first_button().grab_focus()  # Focus goes to the first button: with the keyboard alone, Enter works right away


## Godot calls this when input was not taken by the interface: pressing Esc cancels.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):  # If Esc was pressed,
		get_viewport().set_input_as_handled()  # we use this press up, so the player brain does not get it (otherwise it would release the mouse)
		cancelled.emit()  # We say "cancelled"


# ============================================================
# Feature functions
# ============================================================
## _ready() calls this: it adds one button to the column and hands it back.
func _add_button(text: String) -> Button:
	var button := Button.new()  # Create a button
	button.text = text  # Write the text on it
	button.custom_minimum_size = Vector2(360, 56)  # The button is big enough to read easily
	_list.add_child(button)  # Put it into the column
	return button  # Hand this button back


## _ready() and the tests call this: it hands back the first button in the column (the one under the title).
func get_first_button() -> Button:
	for child: Node in _list.get_children():  # Looking from top to bottom
		if child is Button:  # The first button
			return child  # is the one
	return null  # There is no button at all
