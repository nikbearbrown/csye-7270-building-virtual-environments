class_name CastReadyCue
extends Node2D
## A10 (CHANGE-BRIEF revision 4): the fireball ready cue, readable with the sound off. Revision 6 makes it one of two
## cooldown bars side by side above her hat, in both rooms: this one (the fireball, a flame icon) on the left, the dash
## bar (ui/dash_ready_cue.gd, DashReadyCue, an arrow icon) on the right. The rooms add both as children of the player
## (CastReadyCue.attach(), from game/boss_room.gd and game/main.gd), so player.tscn is unchanged.
## - `shows_ready` keeps the run 4 meaning: true exactly when a click now casts (Player.cast_ready), read on the
##   physics tick after the player's own. tests/test_boss_cooldown.gd reads it as before.
## - The bar fills with the cooldown (Player.cast_charge). Ready: the bar is full and bright, the icon lit, and a short
##   glow (GLOW_TIME) rings it as it turns ready. Not ready (recharging or knocked back): the icon is dark and the bar
##   shows how far the cooldown has run.
## Code-drawn, no new art. It only reads the player; it writes nothing but its own drawing.

const CORE := Color("fff2a8")
const RIM := Color("ff8a2a")
const EDGE := Color("1a1420")
const BAR_BACK := Color("2a1c24")
const DARK := Color("6a5060")
## Above the hat: the sprite's anchor is at her feet, the hat's tip about 64 px up. The two bars sit either side.
const OFFSET := Vector2(-10, -76)
## 5 x 7 icon, one string per row: C core, R rim, E outline.
const FLAME := ["..E..", ".ERE.", "ERCRE", "ERCRE", "ERCCE", ".ECE.", "..E.."]
const BAR_W := 10
## Seconds the ring glows after the bar turns ready.
const GLOW_TIME := 0.3

var player: Player
## What the cue shows: true = ready (full, bright), false = filling. Set on the physics tick after the player's own,
## so it is the state the next click meets.
var shows_ready := false
## How full the bar is drawn, 0 to 1.
var fill := 0.0
var _glow := 0.0


## Adds the fireball bar and the dash bar above `p`.
static func attach(p: Player) -> void:
	for cue: CastReadyCue in [CastReadyCue.new(), DashReadyCue.new()]:
		cue.player = p
		p.add_child(cue)


func _init() -> void:
	name = "CastReadyCue"
	position = OFFSET
	process_physics_priority = 1   # after the player (0)


## What a press now would do, and how far the cooldown has run. The dash bar overrides both.
func _read_ready() -> bool:
	return player.cast_ready


func _read_charge() -> float:
	return player.cast_charge


func _icon() -> Array:
	return FLAME


func _physics_process(_delta: float) -> void:
	if player == null:
		return
	var was := shows_ready
	shows_ready = _read_ready()
	fill = 1.0 if shows_ready else clampf(_read_charge(), 0.0, 1.0)
	if shows_ready and not was:
		_glow = GLOW_TIME
	queue_redraw()


func _process(delta: float) -> void:
	if _glow > 0.0:
		_glow = maxf(_glow - delta, 0.0)
		queue_redraw()


func _draw() -> void:
	# Icon on the left: lit when ready, dark while filling.
	var icon := _icon()
	for y in icon.size():
		var row: String = icon[y]
		for x in row.length():
			var c := row[x]
			if c == ".":
				continue
			var col := EDGE
			if c != "E":
				col = (CORE if c == "C" else RIM) if shows_ready else DARK
			draw_rect(Rect2(x - 8, y - 6, 1, 1), col)
	# Bar on the right of the icon, 3 px tall inside a 1 px outline.
	var bar := Rect2(-1, -2, BAR_W, 3)
	if _glow > 0.0:
		var a := _glow / GLOW_TIME
		draw_rect(bar.grow(2), Color(CORE, 0.55 * a))
	draw_rect(bar.grow(1), EDGE)
	draw_rect(bar, BAR_BACK)
	var w := floorf(BAR_W * fill)
	if w > 0.0:
		draw_rect(Rect2(bar.position, Vector2(w, bar.size.y)), CORE if shows_ready else RIM)
