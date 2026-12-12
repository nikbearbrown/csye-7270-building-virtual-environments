extends Control
## HUD (code-drawn, not generated): HP hearts top-left (UI-HEART), the one-line fail reason,
## the PAUSED overlay and the Cleared screen. Shows state; never changes it.

const PALE := Color("e8e6f0")
const EDGE := Color("1a1420")
const RED := Color("d62839")
const EMPTY := Color("2a1c24")
## A10 (revision 6): the read-the-move colours, the wind-up's red and the armour's gold.
const ALERT := Color("ff5a48")
const GOLD := Color("ffcf4a")
## Seconds the controls hint stays before it fades.
const CONTROLS_HOLD := 7.0
## 7x6 heart, one string per row.
const HEART := [".XX.XX.", "XXXXXXX", "XXXXXXX", ".XXXXX.", "..XXX..", "...X..."]

var hp := 5
var max_hp := 5

var _message: Label
var _sub: Label
var _dim: ColorRect
var _mutes: Label
var _save_warning: Label   # A10: the save file's warning (BestTime.warning), small, top centre
var _feedback: Label       # A10 (revision 6): "INTERRUPT!" / "ARMOURED" over the great wolf (ui/move_feedback.gd)
var _controls: Label       # A10 (revision 6): the controls hint, bottom centre, as level 1 first starts


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dim = ColorRect.new()
	_dim.color = Color(0.03, 0.035, 0.05, 0.6)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dim.visible = false
	add_child(_dim)
	_message = _make_label(24, 140)
	_sub = _make_label(12, 172)
	_mutes = _make_label(10, 4)
	_mutes.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_mutes.size.x = 632
	_save_warning = _make_label(8, 18)
	_save_warning.visible = false
	_feedback = _make_label(16, 0)
	_feedback.size.x = 200
	_feedback.label_settings.outline_size = 6
	_feedback.visible = false
	_controls = _make_label(8, 338)
	_controls.visible = false
	hide_message()


## Small note top-right while a bus is muted (M = music, N = sound effects).
func set_mutes(music_muted: bool, sfx_muted: bool) -> void:
	var parts: PackedStringArray = []
	if music_muted:
		parts.append("music off (M)")
	if sfx_muted:
		parts.append("sfx off (N)")
	_mutes.text = "  ".join(parts)


func mute_text() -> String:
	return _mutes.text


func _make_label(size: int, y: float) -> Label:
	var l := Label.new()
	var s := LabelSettings.new()
	s.font_size = size
	s.font_color = PALE
	s.outline_size = 4
	s.outline_color = EDGE
	l.label_settings = s
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(0, y)
	l.size = Vector2(640, size + 8)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func set_hp(value: int, maximum: int) -> void:
	hp = value
	max_hp = maximum
	queue_redraw()


func show_fail(reason: String) -> void:
	_show(reason, "", false)


func show_paused(on: bool) -> void:
	if on:
		_show("PAUSED", "Esc to resume", true)
	else:
		hide_message()


func show_cleared() -> void:
	_show("CLEARED", "R to play again
Enter: the great wolf", true)


## A9 boss room: the great wolf is down. R fights it again.
## A10: with the fight's result from BestTime.record(): the fight's time, the best time and whether it is new.
func show_boss_down(result: Dictionary = {}) -> void:
	var line := ""
	if result.has("ticks"):
		line = "Time %s" % BestTime.format_ticks(result.ticks)
		if result.best > 0:
			line += "   Best %s" % BestTime.format_ticks(result.best)
		if result.new_best:
			line += "   NEW BEST" if result.saved else "   NEW BEST (not saved)"
		line += "\n"
	_show("THE GREAT WOLF FALLS", line + "R to fight again", true)


## A10: the save file's warning ("" hides it).
func show_save_warning(text: String) -> void:
	_save_warning.text = text
	_save_warning.visible = not text.is_empty()


func save_warning_text() -> String:
	return _save_warning.text if _save_warning.visible else ""


## A10 (revision 6): the read-the-move text, centred on `at` (canvas coordinates); `gold` for ARMOURED, red otherwise.
func show_feedback(text: String, gold: bool, at: Vector2) -> void:
	_feedback.text = text
	_feedback.label_settings.font_color = GOLD if gold else ALERT
	_feedback.visible = true
	place_feedback(at, 1.0)


func place_feedback(at: Vector2, alpha: float) -> void:
	_feedback.position = at - Vector2(_feedback.size.x / 2.0, _feedback.size.y / 2.0)
	_feedback.modulate.a = alpha


func hide_feedback() -> void:
	_feedback.visible = false


## What the read-the-move text says on screen ("" when none shows).
func feedback_text() -> String:
	return _feedback.text if _feedback.visible else ""


## A10 (revision 6): the controls, for a few seconds as play first starts, then fading.
func show_controls_hint(text: String) -> void:
	_controls.text = text
	_controls.visible = true
	_controls.modulate.a = 1.0
	var fade := _controls.create_tween()
	fade.tween_interval(CONTROLS_HOLD)
	fade.tween_property(_controls, "modulate:a", 0.0, 1.0)
	fade.tween_callback(_controls.hide)


func controls_hint_text() -> String:
	return _controls.text if _controls.visible else ""


func hide_message() -> void:
	_message.visible = false
	_sub.visible = false
	_dim.visible = false


func message_text() -> String:
	return _message.text if _message.visible else ""


func sub_text() -> String:
	return _sub.text if _sub.visible else ""


func _show(main_text: String, sub_text: String, dim: bool) -> void:
	_message.text = main_text
	_sub.text = sub_text
	_message.visible = true
	_sub.visible = not sub_text.is_empty()
	_dim.visible = dim


func _draw() -> void:
	for i in max_hp:
		_draw_heart(Vector2(8 + i * 10, 8), RED if i < hp else EMPTY)


func _draw_heart(at: Vector2, fill: Color) -> void:
	for pass_i in 2:
		for y in HEART.size():
			for x in HEART[y].length():
				if HEART[y][x] != "X":
					continue
				if pass_i == 0:
					draw_rect(Rect2(at + Vector2(x - 1, y - 1), Vector2(3, 3)), EDGE)
				else:
					draw_rect(Rect2(at + Vector2(x, y), Vector2(1, 1)), fill)
