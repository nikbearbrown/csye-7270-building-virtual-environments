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
## A10 run 5 (CHANGE-BRIEF revision 5): the 3D cave of both rooms drifts behind the portrait (it hides the painted
## cave while it shows; `--no-backdrop` keeps the painted one), the A7 embers rise over it, and the title has a soft
## warm glow (a wide shadow on its label and a faint additive halo behind it). Visual only.
const BACKDROP := preload("res://effects/cave_backdrop.tscn")
const EMBERS := preload("res://effects/embers.tscn")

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
	cave.name = "Cave"
	add_child(cave)
	var backdrop := BACKDROP.instantiate() as CaveBackdrop
	backdrop.flat_paths = [NodePath("../Cave")]
	backdrop.drift = 2.5
	backdrop.brightness = 0.8
	add_child(backdrop)
	var embers := EMBERS.instantiate() as Node2D
	embers.position = Vector2(320, 180)
	add_child(embers)
	var halo := TextureRect.new()
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	g.colors = PackedColorArray([Color(1.0, 0.6, 0.28, 0.22), Color(1.0, 0.5, 0.2, 0.08), Color(1.0, 0.4, 0.15, 0.0)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.width = 128
	gt.height = 32
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	halo.texture = gt
	halo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	halo.position = Vector2(10, 48)
	halo.size = Vector2(320, 68)
	halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	halo.material = add
	add_child(halo)
	var portrait := TextureRect.new()
	portrait.name = "Portrait"
	portrait.texture = PORTRAIT
	portrait.position = Vector2(410, 360 - PORTRAIT.get_height() - 8)
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(portrait)
	var title := MenuStyle.label("The Little Flame Witch", 24)
	title.name = "GameTitle"
	title.position = Vector2(40, 64)
	title.label_settings.shadow_size = 10
	title.label_settings.shadow_color = Color(1.0, 0.58, 0.25, 0.3)
	title.label_settings.shadow_offset = Vector2.ZERO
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
