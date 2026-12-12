class_name Shot
extends Node2D
## A straight shot: flies along x until it hits the boss's box (1 HP) or leaves the screen. It passes through the rock,
## which blocks only sight.

const SPEED := 300.0
const RADIUS := 4.0

var direction := 1


func _ready() -> void:
	process_physics_priority = -10     # after the player, before the boss: a hit counts in the boss's tick
	queue_redraw()


func _physics_process(delta: float) -> void:
	position.x += direction * SPEED * delta
	for boss: Boss in get_tree().get_nodes_in_group("boss"):
		if boss.hp > 0 and boss.hit_rect().grow(RADIUS).has_point(global_position):
			boss.take_hit()
			queue_free()
			return
	if position.x < -20.0 or position.x > 660.0:
		queue_free()


func _draw() -> void:
	draw_circle(Vector2.ZERO, RADIUS, Color(1.0, 0.8, 0.3))
