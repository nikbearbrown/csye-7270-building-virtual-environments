extends Node2D
## A10 run 5: a one-shot effect (effects/impact_sparks.tscn, effects/fall_burst.tscn), visual only. On entering the
## tree it starts its particles once; its additive `Flash` sprite grows and fades over `flash_time`; the whole effect
## frees itself after `life` seconds. Process clock; nothing in gameplay reads it.

@export var life := 0.6
@export var flash_time := 0.15
@export var flash_growth := 2.5

var _t := 0.0

@onready var _flash: Sprite2D = get_node_or_null("Flash")


func _ready() -> void:
	for c in get_children():
		if c is GPUParticles2D:
			(c as GPUParticles2D).restart()


func _process(delta: float) -> void:
	_t += delta
	if _flash:
		var k := clampf(_t / flash_time, 0.0, 1.0)
		_flash.modulate.a = 1.0 - k
		_flash.scale = Vector2.ONE * (1.0 + flash_growth * k)
	if _t >= life:
		queue_free()
