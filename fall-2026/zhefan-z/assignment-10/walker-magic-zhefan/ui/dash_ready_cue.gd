class_name DashReadyCue
extends CastReadyCue
## A10 (CHANGE-BRIEF revision 6): the dash bar, right of the fireball bar above her hat (ui/cast_ready_cue.gd draws
## both). `shows_ready` is true exactly when a Shift press now dashes (Player.dash_ready); the bar fills with the dash
## cooldown (Player.dash_charge). An arrow icon, in a cool blue so the two bars are told apart with the sound off.

## 5 x 7 arrow pointing the way she faces (mirrored when she faces left): C core, R rim, E outline.
const ARROW := ["..E..", "..EE.", "EEERE", "ECCCR", "EEERE", "..EE.", "..E.."]
const DASH_CORE := Color("d8f4ff")
const DASH_RIM := Color("5ab4ff")


func _init() -> void:
	name = "DashReadyCue"
	position = Vector2(10, CastReadyCue.OFFSET.y)
	process_physics_priority = 1


func _read_ready() -> bool:
	return player.dash_ready


func _read_charge() -> float:
	return player.dash_charge


func _icon() -> Array:
	return ARROW


func _draw() -> void:
	# The base class draws with the fireball's colours; draw the same shapes in the dash's.
	var icon := _icon()
	var flip := player != null and player.facing < 0
	for y in icon.size():
		var row: String = icon[y]
		for x in row.length():
			var c := row[x]
			if c == ".":
				continue
			var col := EDGE
			if c != "E":
				col = (DASH_CORE if c == "C" else DASH_RIM) if shows_ready else DARK
			var px := (4 - x) if flip else x
			draw_rect(Rect2(px - 8, y - 6, 1, 1), col)
	var bar := Rect2(-1, -2, BAR_W, 3)
	if _glow > 0.0:
		draw_rect(bar.grow(2), Color(DASH_CORE, 0.55 * _glow / GLOW_TIME))
	draw_rect(bar.grow(1), EDGE)
	draw_rect(bar, BAR_BACK)
	var w := floorf(BAR_W * fill)
	if w > 0.0:
		draw_rect(Rect2(bar.position, Vector2(w, bar.size.y)), DASH_CORE if shows_ready else DASH_RIM)
