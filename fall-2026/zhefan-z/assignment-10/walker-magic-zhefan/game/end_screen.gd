extends Control
## A10 (CHANGE-BRIEF section 4): the end screen, after the great wolf falls and the after-scene closes, in a game
## started from the title. It shows this fight's time, the best time and whether it is new (Session.last_result, the
## boss room's BestTime.record() result). One Button, focused when the scene starts; Enter returns to the title
## (Esc too). Space does nothing (project.godot's ui_accept has no Space).

const CAVE := preload("res://assets/sprites/env/cave_bg.png")
const PORTRAIT := preload("res://assets/portraits/witch_victorious.png")

var back_button: Button
var _time: Label
var _best: Label
var _new: Label


func _enter_tree() -> void:
	Controls.ensure()


func _ready() -> void:
	get_tree().paused = false
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = MenuStyle.theme()
	var cave := TextureRect.new()
	cave.texture = CAVE
	cave.modulate = Color(0.45, 0.43, 0.54)
	cave.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cave)
	var portrait := TextureRect.new()
	portrait.texture = PORTRAIT
	portrait.position = Vector2(440, 120)
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(portrait)
	var heading := MenuStyle.label("THE GREAT WOLF FALLS", 24)
	heading.position = Vector2(40, 60)
	add_child(heading)
	var r: Dictionary = Session.last_result
	var ticks: int = r.get("ticks", 0)
	var best: int = r.get("best", 0)
	_time = MenuStyle.label("Time %s" % BestTime.format_ticks(ticks) if ticks > 0 else "Time -", 16)
	_time.name = "FightTime"
	_time.position = Vector2(64, 118)
	add_child(_time)
	_best = MenuStyle.label("Best %s" % BestTime.format_ticks(best) if best > 0 else "Best -", 16)
	_best.name = "BestTime"
	_best.position = Vector2(64, 144)
	add_child(_best)
	var new_text := ""
	if r.get("new_best", false):
		new_text = "NEW BEST" if r.get("saved", false) else "NEW BEST (not saved)"
	_new = MenuStyle.label(new_text, 16, MenuStyle.GOLD)
	_new.name = "NewBest"
	_new.position = Vector2(64, 170)
	add_child(_new)
	back_button = MenuStyle.button("Back to title", "Back to the title screen")
	back_button.position = Vector2(64, 222)
	add_child(back_button)
	MenuStyle.link_vertical([back_button])
	back_button.pressed.connect(_back)
	var keys := MenuStyle.label("Enter: back to the title", 8, MenuStyle.DIM)
	keys.position = Vector2(64, 316)
	add_child(keys)
	back_button.grab_focus.call_deferred()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_back()


func _back() -> void:
	get_tree().change_scene_to_file(Session.TITLE)
