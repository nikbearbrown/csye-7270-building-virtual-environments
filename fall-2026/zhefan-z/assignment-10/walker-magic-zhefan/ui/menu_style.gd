class_name MenuStyle
extends RefCounted
## A10: the menus' look, in the HUD's style (ui/hud.gd): the engine's default font, pale text with a dark outline,
## flat panels with a 1 px border, the gold of the palette (assets/sprites/EDIT-LOG.md, gold-base) for focus. Built
## in code, like the HUD. Shared by the title screen, the pause menu, the story scenes, the end screen and the gallery.

const PALE := Color("e8e6f0")
const EDGE := Color("1a1420")
const GOLD := Color("d4a63a")
const DIM := Color("9f9cad")
const PANEL := Color(0.06, 0.05, 0.09, 0.9)
const PANEL_EDGE := Color(0.35, 0.33, 0.42)


static func theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 12
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = PANEL if state == "normal" or state == "disabled" else Color(0.16, 0.12, 0.2, 0.95)
		sb.set_border_width_all(1)
		sb.border_color = PANEL_EDGE if state == "normal" or state == "disabled" else GOLD
		sb.content_margin_left = 8
		sb.content_margin_right = 8
		sb.content_margin_top = 2
		sb.content_margin_bottom = 2
		t.set_stylebox(state, "Button", sb)
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.set_border_width_all(1)
	focus.border_color = GOLD
	t.set_stylebox("focus", "Button", focus)
	t.set_color("font_color", "Button", PALE)
	for c: String in ["font_focus_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		t.set_color(c, "Button", GOLD)
	t.set_color("font_outline_color", "Button", EDGE)
	t.set_constant("outline_size", "Button", 4)
	t.set_color("font_color", "Label", PALE)
	t.set_color("font_outline_color", "Label", EDGE)
	t.set_constant("outline_size", "Label", 4)
	return t


## A menu button: keyboard focus, a screen-reader name, and no hover-steals-focus surprises.
static func button(text: String, access_name: String) -> Button:
	var b := Button.new()
	b.text = text
	b.name = text.replace(" ", "")
	b.accessibility_name = access_name
	b.custom_minimum_size = Vector2(136, 20)
	b.focus_mode = Control.FOCUS_ALL
	return b


static func label(text: String, size: int, color: Color = PALE) -> Label:
	var l := Label.new()
	l.text = text
	var s := LabelSettings.new()
	s.font_size = size
	s.font_color = color
	s.outline_size = 4
	s.outline_color = EDGE
	l.label_settings = s
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## A panel: the menus' fill and border.
static func panel() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = PANEL
	sb.set_border_width_all(1)
	sb.border_color = PANEL_EDGE
	return sb


## A vertical list of buttons whose focus moves only with ui_up / ui_down (arrows, W, S) and stops at the ends; left
## and right do nothing.
static func link_vertical(buttons: Array) -> void:
	for i in buttons.size():
		var b: Button = buttons[i]
		var up: Button = buttons[maxi(i - 1, 0)]
		var down: Button = buttons[mini(i + 1, buttons.size() - 1)]
		b.focus_neighbor_top = b.get_path_to(up)
		b.focus_neighbor_bottom = b.get_path_to(down)
		b.focus_neighbor_left = NodePath(".")
		b.focus_neighbor_right = NodePath(".")
		b.focus_previous = b.get_path_to(up)
		b.focus_next = b.get_path_to(down)
