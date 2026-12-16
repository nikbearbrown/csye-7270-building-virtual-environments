extends Node3D
## A10 (CHANGE-BRIEF section 4, revision 2026-12-12 "3D Gallery"): the Assignment 3 prop room (rock, crystal, chest;
## showcase3d/prop_room.tscn, instanced and not edited) with the mage walkable.
## - RockCollider: a box collider on the rock, sized to the rock's measured bounds (x -1.7 to -0.7, y 0 to 0.7, z -0.4
##   to 0.4; run 3's probe of the mesh AABB), so the mage stops at it. This is the finished game's 3D collision.
## - MageBody: a CharacterBody3D (floating: no gravity, the floor has no collider) with a 0.5 x 1.4 x 0.4 box; the
##   prop room's own Sprite3D mage is moved under it when the scene starts, so she is the body's picture.
## A/D or the arrow keys walk her (the game's move_left / move_right); Esc goes back to the title.

const SPEED := 1.6          # m/s
const LEFT_LIMIT := -3.4    # the camera's left edge, roughly; the rock stops her on the right
## A10 run 4 (CHANGE-BRIEF revision 4): the line shown on entry.
const INFO := "The game's 3D assets from Assignment 3, with real 3D collision: walk into the rock."

@onready var body: CharacterBody3D = $MageBody
var mage: Sprite3D
var _info: Label


func _enter_tree() -> void:
	Controls.ensure()


func _ready() -> void:
	get_tree().paused = false
	mage = $PropRoom/Mage
	mage.reparent(body, true)
	var ui := CanvasLayer.new()
	add_child(ui)
	var box := Control.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.theme = MenuStyle.theme()
	ui.add_child(box)
	var heading := MenuStyle.label("3D Gallery: the Assignment 3 props", 12)
	heading.position = Vector2(12, 8)
	box.add_child(heading)
	# A10 run 4 (CHANGE-BRIEF revision 4): one line on entry saying what the gallery is for.
	_info = MenuStyle.label(INFO, 8)
	_info.name = "Info"
	_info.position = Vector2(12, 26)
	box.add_child(_info)
	var keys := MenuStyle.label("A/D or arrows: walk     Esc: back to the title", 8, MenuStyle.DIM)
	keys.name = "Keys"
	keys.position = Vector2(12, 340)
	box.add_child(keys)


## The line shown on entry (visible text, for tests).
func info_text() -> String:
	return _info.text if _info and _info.is_visible_in_tree() else ""


func _physics_process(_delta: float) -> void:
	var dir := Input.get_axis("move_left", "move_right")
	body.velocity = Vector3(dir * SPEED, 0.0, 0.0)
	body.move_and_slide()
	if body.global_position.x < LEFT_LIMIT:
		body.global_position.x = LEFT_LIMIT
	if dir != 0.0:
		mage.flip_h = dir < 0.0


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		get_tree().change_scene_to_file(Session.TITLE)
