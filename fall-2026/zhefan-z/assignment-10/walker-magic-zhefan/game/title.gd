extends Control
## A10 (CHANGE-BRIEF section 4): the title screen, the main scene. Start, 3D Gallery, Quit: Buttons with an
## accessibility name, keyboard only (arrows or W/S move, Enter activates; Space never does: project.godot's
## ui_accept has no Space). Focus is on Start when the scene starts (grab_focus.call_deferred()).
## Zhefan's generated witch portrait stands over the cave (assets/portraits/witch_title.png, from the Assignment 8 art;
## labelled generated in the credits line). The best time is shown if there is one (BestTime.peek(): read only).
## Start is the only place that sets the real save path: BestTime.path = save_path (user://best_time.json unless a
## test set another before the scene entered the tree). Then the opening story scene, then level 1.
## Entering this scene ends any game in progress (Session.end()) and unpauses the tree.

const PORTRAIT := preload("res://assets/portraits/witch_title.png")
const CAVE := preload("res://assets/sprites/env/cave_bg.png")

## The save file Start will use. Tests set a scratch path here before the scene enters the tree.
var save_path := BestTime.DEFAULT_PATH
## Tests set this so Quit only says goodbye and does not end the test run.
var test_mode := false

var start_button: Button
var gallery_button: Button
var quit_button: Button
var _best: Label
var _status: Label


func _enter_tree() -> void:
	Controls.ensure()


func _ready() -> void:
	Session.end()
	get_tree().paused = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = MenuStyle.theme()
	var cave := TextureRect.new()
	cave.texture = CAVE
	cave.modulate = Color(0.55, 0.53, 0.64)
	cave.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cave)
	var portrait := TextureRect.new()
	portrait.name = "Portrait"
	portrait.texture = PORTRAIT
	portrait.position = Vector2(410, 360 - PORTRAIT.get_height() - 8)
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(portrait)
	var title := MenuStyle.label("The Little Flame Witch", 24)
	title.name = "GameTitle"
	title.position = Vector2(40, 64)
	add_child(title)
	var menu := VBoxContainer.new()
	menu.name = "Menu"
	menu.position = Vector2(64, 132)
	menu.add_theme_constant_override("separation", 6)
	add_child(menu)
	start_button = MenuStyle.button("Start", "Start the game")
	gallery_button = MenuStyle.button("3D Gallery", "Open the 3D gallery")
	quit_button = MenuStyle.button("Quit", "Quit the game")
	for b: Button in [start_button, gallery_button, quit_button]:
		menu.add_child(b)
	MenuStyle.link_vertical([start_button, gallery_button, quit_button])
	start_button.pressed.connect(_on_start)
	gallery_button.pressed.connect(_on_gallery)
	quit_button.pressed.connect(_on_quit)
	_best = MenuStyle.label("", 12, MenuStyle.GOLD)
	_best.name = "Best"
	_best.position = Vector2(64, 222)
	add_child(_best)
	var best_ticks := BestTime.peek(save_path)
	_best.text = "Best time %s" % BestTime.format_ticks(best_ticks) if best_ticks > 0 else ""
	_status = MenuStyle.label("", 12)
	_status.name = "Status"
	_status.position = Vector2(64, 244)
	add_child(_status)
	var keys := MenuStyle.label("Arrows or W/S: choose     Enter: select", 8, MenuStyle.DIM)
	keys.position = Vector2(64, 316)
	add_child(keys)
	var credits := MenuStyle.label("Witch and wolf portraits: AI-generated (Gemini), Zhefan Zhang", 8, MenuStyle.DIM)
	credits.name = "Credits"
	credits.position = Vector2(64, 332)
	add_child(credits)
	start_button.grab_focus.call_deferred()


## What the best-time line shows ("" for none).
func best_text() -> String:
	return _best.text


func _on_start() -> void:
	Session.start()
	BestTime.path = save_path
	var story := StoryScene.play(self, "opening")
	story.finished.connect(func() -> void: get_tree().change_scene_to_file(Session.LEVEL_1))


func _on_gallery() -> void:
	get_tree().change_scene_to_file(Session.GALLERY)


func _on_quit() -> void:
	_status.text = "Goodbye."
	if not test_mode:
		get_tree().quit()
