class_name LookFx
extends Node
## A10 run 5 (CHANGE-BRIEF revision 5): the action's effects, visual only. No timing, hit-stop, body, HP or state
## changes; nothing in gameplay reads this node.
## - Each fireball carries a warm light into the 3D cave behind it (CaveBackdrop.follow_light()).
## - Each impact gets sparks and a short additive flash (effects/impact_sparks.tscn) on top of the A6 impact, which is
##   unchanged, and a flash of light on the cave.
## - A short, small screen shake when the player is hurt (the lunge hit) and when the great wolf falls: the Camera2D's
##   `offset` only, on the process clock, from this node's own seeded random numbers. This node is the only writer of
##   that offset; the camera's position stays its owner's.
## - When the great wolf falls: a burst of light and rising embers (effects/fall_burst.tscn) and a big flash.
## It watches the room (the player's parent) for new children: the fireballs and impacts are added there.

const SPARKS := preload("res://effects/impact_sparks.tscn")
const FALL_BURST := preload("res://effects/fall_burst.tscn")
const IMPACT_SCENE := "res://effects/fireball_impact.tscn"
const FIRE := Color(1.0, 0.6, 0.3)
## Shakes: peak offset in pixels and duration in seconds; the offset falls off with the square of the time left.
const SHAKE_HURT := Vector2(3.0, 0.22)
const SHAKE_FALL := Vector2(5.0, 0.45)

@export var player_path: NodePath
@export var camera_path: NodePath
@export var backdrop_path: NodePath
@export var boss_path: NodePath

var _camera: Camera2D
var _backdrop: CaveBackdrop
var _boss: Node2D
var _rng := RandomNumberGenerator.new()
var _shake_left := 0.0
var _shake_time := 1.0
var _shake_peak := 0.0


func _ready() -> void:
	_rng.seed = 7270
	var player := get_node_or_null(player_path) as Node2D
	_camera = get_node_or_null(camera_path) as Camera2D
	_backdrop = get_node_or_null(backdrop_path) as CaveBackdrop
	_boss = get_node_or_null(boss_path) as Node2D
	if player:
		player.get_parent().child_entered_tree.connect(_on_child)
		player.hurt.connect(func(_hp: int) -> void: shake(SHAKE_HURT))
	if _boss:
		_boss.defeated.connect(_on_boss_defeated)
	set_process(false)


func _on_child(n: Node) -> void:
	if n is Fireball:
		if _backdrop:
			_backdrop.follow_light(n, FIRE, 1.6, 4.0)
	elif n.scene_file_path == IMPACT_SCENE:
		var at: Vector2 = (n as Node2D).global_position
		var s := SPARKS.instantiate() as Node2D
		s.position = at
		add_child.call_deferred(s)
		if _backdrop:
			_backdrop.flash(at, Color(1.0, 0.72, 0.42), 5.0, 0.3, 5.5)


func _on_boss_defeated() -> void:
	var at := _boss.global_position + Vector2(0, -40)
	var b := FALL_BURST.instantiate() as Node2D
	b.position = at
	add_child.call_deferred(b)
	if _backdrop:
		_backdrop.flash(at, Color(1.0, 0.78, 0.5), 9.0, 1.0, 10.0)
	shake(SHAKE_FALL)


## peak_and_time: x = peak offset in pixels, y = seconds.
func shake(peak_and_time: Vector2) -> void:
	if _camera == null:
		return
	_shake_peak = maxf(_shake_peak if _shake_left > 0.0 else 0.0, peak_and_time.x)
	_shake_time = peak_and_time.y
	_shake_left = peak_and_time.y
	set_process(true)


func _process(delta: float) -> void:
	_shake_left -= delta
	if _shake_left <= 0.0:
		_camera.offset = Vector2.ZERO
		set_process(false)
		return
	var k := _shake_left / _shake_time
	_camera.offset = Vector2(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-1.0, 1.0)).round() * _shake_peak * k * k
