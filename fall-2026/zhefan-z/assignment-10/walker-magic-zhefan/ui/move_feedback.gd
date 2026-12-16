class_name MoveFeedback
extends Node
## A10 (CHANGE-BRIEF revision 6): read-the-move feedback, visual only. Watches the great wolf's read-only state
## (GreatWolf.ai_state, ai_hp, ai_armoured) once per physics tick, after the wolf and the fireballs, and floats a short
## text above it on the HUD (ui/hud.gd show_feedback()):
##   "INTERRUPT!" (red) on the tick the wolf enters STAGGER: only a hit during its red, unarmoured wind-up does that;
##   "ARMOURED" (gold) when a hit lands while it winds up armoured (its gold wind-up), which costs 1 HP and does not
##   stagger it (R3 revised).
## Any other hit shows nothing. The text rises a little and fades: it is on screen for LIFE_TICKS ticks, the tick it
## appears included. It counts physics ticks, so it pauses with the game. The boss room adds it (game/boss_room.gd); it reads the wolf and writes only the
## HUD's feedback label.

const LIFE_TICKS := 45        # 0.75 s
const FADE_TICKS := 15        # the last quarter fades out
const RISE_PER_TICK := 0.4    # px; 18 px over its life
## Above the great wolf's head (its feet are its origin; the 2x sprite is about 100 px tall).
const HEAD := Vector2(0, -104)
const INTERRUPT := "INTERRUPT!"
const ARMOURED := "ARMOURED"

var boss: GreatWolf
var hud: Control
var _last_state := -1
var _last_hp := -1
var _left := 0
var _anchor := Vector2.ZERO


func _init() -> void:
	name = "MoveFeedback"
	process_physics_priority = 2   # after the wolf and the fireballs (0)


func _physics_process(_delta: float) -> void:
	if boss == null or hud == null:
		return
	if _left > 0:
		_left -= 1
		if _left == 0:
			hud.hide_feedback()
		else:
			var age := LIFE_TICKS - _left
			hud.place_feedback(_anchor - Vector2(0, RISE_PER_TICK * age), clampf(float(_left) / FADE_TICKS, 0.0, 1.0))
	var st: int = boss.ai_state
	var hp: int = boss.ai_hp
	if _last_hp >= 0:
		if st == GreatWolf.State.STAGGER and _last_state != GreatWolf.State.STAGGER:
			_show(INTERRUPT)
		elif hp < _last_hp and boss.ai_armoured and st != GreatWolf.State.STAGGER \
				and GreatWolf.State.TELEGRAPH in [st, _last_state]:
			_show(ARMOURED)
	_last_state = st
	_last_hp = hp


func _show(text: String) -> void:
	_left = LIFE_TICKS
	_anchor = boss.get_global_transform_with_canvas().origin + HEAD
	hud.show_feedback(text, text == ARMOURED, _anchor)
