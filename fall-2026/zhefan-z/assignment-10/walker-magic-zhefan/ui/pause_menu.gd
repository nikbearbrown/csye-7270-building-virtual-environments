class_name PauseMenu
extends Control
## A10 (CHANGE-BRIEF section 4): the pause menu, opened with the HUD's PAUSED overlay when Esc pauses play (level 1
## and the boss room add it under their UI layer in _ready; it is not in either scene file, so no node path changes).
## Resume, Restart, Title, Quit: Buttons with an accessibility name, keyboard only; focus on Resume when it opens.
## Esc again resumes (the room's SessionInput, as before). It only emits what was chosen; the room acts on it.

signal resume_chosen
signal restart_chosen
signal title_chosen
signal quit_chosen

var resume_button: Button
var restart_button: Button
var title_button: Button
var quit_button: Button


func _ready() -> void:
	name = "PauseMenu"
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = MenuStyle.theme()
	visible = false
	var list := VBoxContainer.new()
	list.name = "List"
	list.position = Vector2(252, 196)
	list.add_theme_constant_override("separation", 4)
	add_child(list)
	resume_button = MenuStyle.button("Resume", "Resume the game")
	restart_button = MenuStyle.button("Restart", "Restart this room")
	title_button = MenuStyle.button("Title", "Back to the title screen")
	quit_button = MenuStyle.button("Quit", "Quit the game")
	for b: Button in [resume_button, restart_button, title_button, quit_button]:
		list.add_child(b)
	MenuStyle.link_vertical([resume_button, restart_button, title_button, quit_button])
	resume_button.pressed.connect(resume_chosen.emit)
	restart_button.pressed.connect(restart_chosen.emit)
	title_button.pressed.connect(title_chosen.emit)
	quit_button.pressed.connect(quit_chosen.emit)


func open() -> void:
	visible = true
	resume_button.grab_focus()


func close() -> void:
	var owner_now := get_viewport().gui_get_focus_owner()
	if owner_now and is_ancestor_of(owner_now):
		owner_now.release_focus()
	visible = false
