class_name CastReadyCue
extends Node2D
## A10 (CHANGE-BRIEF revision 4): the fireball ready cue, readable with the sound off. The boss room adds one as a
## child of the player (game/boss_room.gd), so it rides above her hat.
## - Ready (a click now casts, Player.cast_ready): a small flame, pale gold core and orange rim in a dark outline,
##   its rim pulsing.
## - Recharging or knocked back: a thin bar that fills with the cooldown (Player.cast_charge); no flame.
## Code-drawn, no new art. It only reads the player; it writes nothing but its own drawing.

const CORE := Color("fff2a8")
const RIM := Color("ff8a2a")
const EDGE := Color("1a1420")
const BAR_BACK := Color("2a1c24")
## Above the hat: the sprite's anchor is at her feet, the hat's tip about 64 px up.
const OFFSET := Vector2(0, -76)
## 5 x 7 flame, one string per row: C core, R rim, E outline.
const FLAME := ["..E..", ".ERE.", "ERCRE", "ERCRE", "ERCCE", ".ECE.", "..E.."]
const BAR_W := 12

var player: Player
## What the cue shows: true = the flame (ready), false = the bar. Set on the physics tick after the player's own, so
## it is the state the next click meets.
var shows_ready := false
var _charge := 0.0
var _time := 0.0


func _init() -> void:
	name = "CastReadyCue"
	position = OFFSET
	process_physics_priority = 1   # after the player (0)


func _physics_process(_delta: float) -> void:
	if player == null:
		return
	shows_ready = player.cast_ready
	_charge = clampf(player.cast_charge, 0.0, 1.0)
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	if shows_ready:
		queue_redraw()


func _draw() -> void:
	if shows_ready:
		var pulse := 0.65 + 0.35 * sin(_time * TAU * 2.0)
		for y in FLAME.size():
			var row: String = FLAME[y]
			for x in row.length():
				var c := row[x]
				if c == ".":
					continue
				var col := EDGE if c == "E" else (CORE if c == "C" else RIM.lerp(CORE, 1.0 - pulse))
				draw_rect(Rect2(x - 2, y - 6, 1, 1), col)
		return
	draw_rect(Rect2(-BAR_W / 2.0 - 1, -3, BAR_W + 2, 4), EDGE)
	draw_rect(Rect2(-BAR_W / 2.0, -2, BAR_W, 2), BAR_BACK)
	var fill := floorf(BAR_W * _charge)
	if fill > 0.0:
		draw_rect(Rect2(-BAR_W / 2.0, -2, fill, 2), RIM)
