class_name StoryScene
extends CanvasLayer
## A10 (CHANGE-BRIEF section 4, story scenes): a short scene in a dialogue box with Zhefan's generated portraits
## (assets/portraits/, from the Assignment 8 art; assets/portraits/SOURCES.md). The lines are drafted by Claude Code
## for Zhefan to change (HANDOFF.md, run 3).
## While a scene is open the whole tree is paused (this layer keeps processing), so the great wolf's tree does not
## tick, the fight's clock (game/boss_room.gd, a physics callback) does not count, and the player does not move.
## Every key press goes to the scene and no further: any key advances a line, Esc skips the rest. A mouse click
## advances too. When the last line is passed or Esc is pressed, the box hides, and two physics ticks later the tree is
## unpaused and `finished` is emitted (see _close()).

signal finished

const WITCH := "Witch"
const WOLF := "Great Wolf"
const PORTRAITS := {
	"witch_curious": preload("res://assets/portraits/witch_curious.png"),
	"witch_determined": preload("res://assets/portraits/witch_determined.png"),
	"witch_victorious": preload("res://assets/portraits/witch_victorious.png"),
	"wolf_snarl": preload("res://assets/portraits/wolf_snarl.png"),
	"wolf_calm": preload("res://assets/portraits/wolf_calm.png"),
}
## Drafted by Claude Code (run 3); Zhefan's to change. [speaker, portrait, line]
const SCENES := {
	"opening": [
		[WITCH, "witch_curious", "Paw prints in the frost... and a warm light, far below."],
		[WITCH, "witch_curious", "Whoever lit it, I want to meet them."],
	],
	"before": [
		[WOLF, "wolf_snarl", "Grrr... Turn back, little flame. This cave is mine."],
		[WITCH, "witch_determined", "Not until I see what you are guarding."],
	],
	## A10 (CHANGE-BRIEF revision 6): the tips card, before the before scene; Zhefan's two tips, word for word. No
	## portrait: the text takes the portrait's place.
	"tips": [
		["Tips", "", "Shift: dash. You cannot be hurt while dashing; dash through its lunge.\nHit it during the red warning to interrupt it. Gold means armoured: dodge instead."],
	],
	"after": [
		[WOLF, "wolf_calm", "...Your fire burns brighter than my teeth. Go on."],
		[WITCH, "witch_victorious", "Thank you. I will keep it burning."],
	],
}

var scene_id := ""
var _index := 0
var _closed := false
var _paused_by_me := false
var _portrait: TextureRect
var _speaker: Label
var _text: Label
var _hint: Label


## Opens scene `id` over `parent` and returns it; connect to `finished`.
static func play(parent: Node, id: String) -> StoryScene:
	var s := StoryScene.new()
	s.scene_id = id
	s.name = "Story"
	parent.add_child(s)
	return s


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = MenuStyle.theme()
	add_child(root)
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.035, 0.05, 0.45)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(dim)
	var box := Panel.new()
	box.name = "Box"
	box.add_theme_stylebox_override("panel", MenuStyle.panel())
	box.position = Vector2(16, 256)
	box.size = Vector2(608, 94)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(box)
	_portrait = TextureRect.new()
	_portrait.name = "Portrait"
	_portrait.position = Vector2(20, 218)
	_portrait.size = Vector2(128, 128)
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_portrait)
	_speaker = MenuStyle.label("", 12, MenuStyle.GOLD)
	_speaker.name = "Speaker"
	_speaker.position = Vector2(158, 262)
	root.add_child(_speaker)
	_text = MenuStyle.label("", 12)
	_text.name = "Text"
	_text.position = Vector2(158, 282)
	_text.size = Vector2(452, 40)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(_text)
	_hint = MenuStyle.label("any key: next     Esc: skip", 8, MenuStyle.DIM)
	_hint.name = "Hint"
	_hint.position = Vector2(158, 332)
	root.add_child(_hint)
	_show(0)
	if not get_tree().paused:
		get_tree().paused = true
		_paused_by_me = true


## The speaker's name and the line on screen (what a player reads).
func speaker_text() -> String:
	return _speaker.text


func line_text() -> String:
	return _text.text


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey or event is InputEventMouseButton):
		return
	get_viewport().set_input_as_handled()
	if _closed:
		return
	if event is InputEventKey:
		var k := event as InputEventKey
		if not k.pressed or k.echo:
			return
		if k.keycode == KEY_ESCAPE or k.physical_keycode == KEY_ESCAPE:
			_close()
		else:
			_advance()
	elif event is InputEventMouseButton:
		if (event as InputEventMouseButton).pressed:
			_advance()


func _advance() -> void:
	if _index + 1 >= (SCENES[scene_id] as Array).size():
		_close()
	else:
		_show(_index + 1)


func _show(i: int) -> void:
	_index = i
	var line: Array = SCENES[scene_id][i]
	_speaker.text = line[0]
	_portrait.texture = PORTRAITS.get(line[1])
	_text.text = line[2]
	# A10 (revision 6): a line with no portrait (the tips card) starts its text where the portrait would be.
	var left := 158.0 if _portrait.texture else 36.0
	_speaker.position.x = left
	_text.position.x = left
	_text.size.x = 610.0 - left
	_hint.position.x = left


## The key or click that closes the scene must not also act in the game (a Space that jumps, a click that casts):
## Input.is_action_just_pressed() stays true for the physics tick the event arrived in. So the box hides at once, input
## is still swallowed, and the tree stays paused for two more physics ticks before it is unpaused.
func _close() -> void:
	_closed = true
	visible = false
	await get_tree().physics_frame
	await get_tree().physics_frame
	if _paused_by_me:
		get_tree().paused = false
	# A10 (revision 6): give the name back before `finished`, so a scene opened from it (the before scene after the
	# tips card) is the one named "Story".
	name = "StoryClosed"
	finished.emit()
	queue_free()
