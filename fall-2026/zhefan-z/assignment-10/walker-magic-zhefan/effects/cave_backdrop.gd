class_name CaveBackdrop
extends Node3D
## A10 run 4 (CHANGE-BRIEF section 4b, revision 4): the HD-2D cave, a real 3D scene rendered behind the boss room's 2D
## gameplay. Visual only: no body, collider or 2D node moves; nothing in gameplay reads it.
## The scene (effects/cave_backdrop.tscn) is written once by tools/make_cave_backdrop.py: low-poly walls, floor and
## rocks from primitives, Zhefan's Assignment 3 rock, crystal and chest, two torches (warm lights), a cold light, fog,
## glow and a depth-of-field camera.
## This script only moves the 3D camera with the player's x, for parallax: at the gameplay plane (z = 0) 1 unit is 32 px,
## and the camera moves PARALLAX of the player's offset from the room's centre, so the back wall drifts behind her.
## While it shows, it hides the 2D flat backdrop and the floor and wall boxes it replaces (`flat_paths`; only their
## `visible`, and only this script writes it). `--no-backdrop` after `--` on the command line turns it off, for the
## frame-time comparison (tests/capture_backdrop.gd).
## A10 run 5 (CHANGE-BRIEF revision 5): the scene also holds the lavish look (tools/make_cave_backdrop.py: crystals,
## light shafts in volumetric fog, stalactites, a foreground layer, dust and embers, the `ambience` clip, the vignette).
## This script adds light from the 2D action to the 3D cave: a warm light follows each fireball (follow_light()), and
## an impact or the great wolf's fall flashes one (flash()). The lights are this script's own pooled OmniLight3Ds; it
## writes only them. A 2D point maps to the 3D cave through the screen: at the gameplay plane 1 unit is 32 px, and the
## screen's centre is the 3D camera's x and the camera's height.

const PX := 32.0
const CENTER_X := 320.0
## The camera's share of the player's movement (0 = fixed, 1 = locked to her).
const PARALLAX := 0.35
## How fast the camera catches up, per second.
const FOLLOW := 5.0

@export var player_path: NodePath
## A10 run 5: the player's x at which the 3D camera is centred (the room's middle): 320 in the boss room, 640 in level 1
## (1280 px wide), so the cave drifts the same either way along the level.
@export var center_x := CENTER_X
## A10 run 5: the cave's brightness (the environment's adjustment_brightness, on this instance's own copy of the
## environment). Level 1 keeps the darker background of its Assignment 7 grade (Background/Darken, a CanvasModulate,
## does not reach the 3D cave), so its sprites keep their contrast.
@export var brightness := 1.0
## A10 run 5: with no player (the title screen), the camera drifts by itself: `drift` units to each side over
## `drift_period` seconds.
@export var drift := 0.0
@export var drift_period := 40.0
@export var flat_paths: Array[NodePath] = []

## Pooled lights for fireballs and flashes, and how far behind the gameplay plane they sit (they light the floor and
## the rocks just behind the action).
const LIGHT_POOL := 8
const LIGHT_Z := -0.8

var enabled := true
var _free_lights: Array[OmniLight3D] = []
var _time := 0.0
var _following := {}    # Node2D (a fireball) -> OmniLight3D
var _flashes := []      # [light, time left, duration, peak energy]

@onready var camera: Camera3D = $Camera
var _player: Node2D


func _ready() -> void:
	enabled = not OS.get_cmdline_user_args().has("--no-backdrop")
	_player = get_node_or_null(player_path) as Node2D
	visible = enabled
	camera.current = enabled
	for p in flat_paths:
		var n := get_node_or_null(p) as CanvasItem
		if n:
			n.visible = not enabled
	set_process(enabled)
	var vignette := get_node_or_null("Vignette") as CanvasLayer
	if vignette:
		vignette.visible = enabled
	if enabled:
		camera.position.x = _target_x()
		if brightness != 1.0:
			var we := $WorldEnvironment as WorldEnvironment
			we.environment = we.environment.duplicate()
			we.environment.adjustment_brightness = brightness
		for i in LIGHT_POOL:
			var l := OmniLight3D.new()
			l.visible = false
			l.omni_attenuation = 1.6
			l.light_volumetric_fog_energy = 0.5
			add_child(l)
			_free_lights.append(l)


func _process(delta: float) -> void:
	_time += delta
	camera.position.x = lerpf(camera.position.x, _target_x(), 1.0 - exp(-FOLLOW * delta))
	for target: Variant in _following.keys():   # untyped: a fireball may have been freed since the last frame
		var l: OmniLight3D = _following[target]
		if is_instance_valid(target) and (target as Node2D).is_inside_tree():
			l.position = to_cave((target as Node2D).global_position)
		else:
			_following.erase(target)
			_release(l)
	for f: Array in _flashes.duplicate():
		f[1] -= delta
		var l: OmniLight3D = f[0]
		if f[1] <= 0.0:
			_flashes.erase(f)
			_release(l)
		else:
			var k: float = f[1] / f[2]
			l.light_energy = f[3] * k * k


## The 3D point behind a 2D point (global canvas coordinates), at LIGHT_Z.
func to_cave(p: Vector2) -> Vector3:
	var screen := get_viewport().get_canvas_transform() * p
	return Vector3(camera.position.x + (screen.x - CENTER_X) / PX, camera.position.y + (180.0 - screen.y) / PX, LIGHT_Z)


## A light that follows `target` (a fireball) until it leaves the tree.
func follow_light(target: Node2D, color: Color, energy: float, light_range: float) -> void:
	var l := _take()
	if l == null:
		return
	l.light_color = color
	l.light_energy = energy
	l.omni_range = light_range
	l.position = to_cave(target.global_position)
	_following[target] = l


## A light at `p` that fades out over `duration` seconds (an impact, the great wolf's fall).
func flash(p: Vector2, color: Color, energy: float, duration: float, light_range: float) -> void:
	var l := _take()
	if l == null:
		return
	l.light_color = color
	l.light_energy = energy
	l.omni_range = light_range
	l.position = to_cave(p)
	_flashes.append([l, duration, duration, energy])


func _take() -> OmniLight3D:
	if not enabled or _free_lights.is_empty():
		return null
	var l: OmniLight3D = _free_lights.pop_back()
	l.visible = true
	return l


func _release(l: OmniLight3D) -> void:
	l.visible = false
	_free_lights.append(l)


func _target_x() -> float:
	if _player == null or not is_instance_valid(_player):
		return drift * sin(TAU * _time / drift_period)
	return (_player.global_position.x - center_x) / PX * PARALLAX
