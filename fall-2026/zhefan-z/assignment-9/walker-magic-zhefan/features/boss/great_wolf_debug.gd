extends Node2D
## A9 B4: the great wolf's debug view, toggled by the `debug_ai` action (F3); off by default.
## When on, over the wolf: the active path through its behaviour tree (root to the node where this tick's tick
## ended) and that node's name and answer, the 160 px lunge-range circle, and the line-of-sight ray, green when it
## reaches the player and red up to where it is blocked; and, while the wolf is armoured (R3 revised), "ARMOURED" in gold.
## Reads the wolf, its tree and its blackboard; writes only this node. When off it is hidden and does no per-tick work
## (physics processing off, nothing drawn), so it costs nothing while the game is measured.

const CLEAR := Color(0.35, 1.0, 0.45, 0.9)
const BLOCKED := Color(1.0, 0.25, 0.2, 0.9)
const RANGE := Color(1.0, 0.85, 0.3, 0.55)
const TEXT := Color(0.95, 0.95, 1.0, 1.0)
const DIM := Color(0.7, 0.72, 0.8, 1.0)
const GOLD := Color(1.0, 0.8, 0.2, 1.0)
const FONT_SIZE := 8

var enabled := false
## What the view shows, read each physics tick after the wolf's (tests read these too).
var shown_path: PackedStringArray = []
var shown_leaf := ""
var shown_status := ""
var shown_ray_blocked := false
var shown_armoured := false
var circle_radius := GreatWolf.LUNGE_RANGE

@onready var wolf: GreatWolf = get_parent()


func _ready() -> void:
	process_physics_priority = 10      # after the wolf (0): shows this tick's decision
	_set_enabled(false)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_ai"):
		_set_enabled(not enabled)


func _set_enabled(on: bool) -> void:
	enabled = on
	visible = on
	set_physics_process(on)
	if not on:
		shown_path = []
		shown_leaf = ""
		shown_status = ""
		shown_armoured = false
	queue_redraw()


func _physics_process(_delta: float) -> void:
	_read()
	queue_redraw()


## Follows the tree from the root: in each composite, the last child ticked this tick is where control ended
## (a Selector stops at the first child that did not fail; a Sequence at the child that ran, failed or was last).
func _read() -> void:
	var node: BTNode = wolf.tree
	var tick := wolf.bb.tick_id
	var path: PackedStringArray = [node.name]
	while true:
		var next: BTNode = null
		for c in node.get_children():
			if c.last_tick == tick:
				next = c
		if next == null:
			break
		node = next
		path.append(node.name)
	shown_path = path
	shown_leaf = node.name
	shown_status = BTNode.status_name(node.last_status)
	shown_ray_blocked = not wolf.sight_clear
	shown_armoured = wolf.armoured


func _draw() -> void:
	if not enabled:
		return
	draw_arc(Vector2.ZERO, circle_radius, 0.0, TAU, 64, RANGE, 1.0)
	if wolf.sight_to != Vector2.ZERO:
		var from := to_local(wolf.sight_from)
		var end := to_local(wolf.sight_end)
		draw_line(from, end, BLOCKED if shown_ray_blocked else CLEAR, 1.0)
		if shown_ray_blocked:
			draw_line(end, to_local(wolf.sight_to), Color(BLOCKED, 0.25), 1.0)
			draw_rect(Rect2(end - Vector2(2, 2), Vector2(4, 4)), BLOCKED)
	var font := ThemeDB.fallback_font
	var top := -96.0
	draw_string(font, Vector2(-80, top), "%s (%s)" % [shown_leaf, shown_status], HORIZONTAL_ALIGNMENT_CENTER, 160,
		FONT_SIZE + 2, TEXT)
	draw_string(font, Vector2(-120, top + 11), " > ".join(shown_path), HORIZONTAL_ALIGNMENT_CENTER, 240, FONT_SIZE,
		DIM)
	if shown_armoured:
		draw_string(font, Vector2(-80, top - 11), "ARMOURED", HORIZONTAL_ALIGNMENT_CENTER, 160, FONT_SIZE + 2, GOLD)
