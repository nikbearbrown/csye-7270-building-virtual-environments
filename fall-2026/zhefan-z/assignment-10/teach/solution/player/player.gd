class_name GreyPlayer
extends Node2D
## The greybox player: a capsule on the floor. A/D or the arrow keys move it; Space or J fires a straight shot the way
## it faces (one every COOLDOWN_TICKS). No HP: the greybox is about the boss's decisions.

const SPEED := 110.0
const COOLDOWN_TICKS := 21          # 0.35 s
const RADIUS := 7.0
const HEIGHT := 40.0

@export var facing := 1

var _cooldown := 0


func _ready() -> void:
	add_to_group("player")
	process_physics_priority = -20     # before the shots and the boss


func _physics_process(delta: float) -> void:
	var dir := Input.get_axis("move_left", "move_right")
	if dir != 0.0:
		facing = 1 if dir > 0.0 else -1
	position.x = clampf(position.x + dir * SPEED * delta, 16.0, 624.0)
	_cooldown = maxi(_cooldown - 1, 0)
	if Input.is_action_just_pressed("fire") and _cooldown == 0:
		_cooldown = COOLDOWN_TICKS
		var shot := Shot.new()
		shot.position = position + Vector2(10.0 * facing, -HEIGHT / 2.0)
		shot.direction = facing
		get_parent().add_child(shot)
	queue_redraw()


func _draw() -> void:
	var colour := Color(0.4, 0.75, 0.95)
	draw_rect(Rect2(-RADIUS, -HEIGHT + RADIUS, RADIUS * 2.0, HEIGHT - RADIUS * 2.0), colour)
	draw_circle(Vector2(0, -HEIGHT + RADIUS), RADIUS, colour)
	draw_circle(Vector2(0, -RADIUS), RADIUS, colour)
	draw_circle(Vector2(4.0 * facing, -HEIGHT + RADIUS), 2.0, Color.BLACK)
