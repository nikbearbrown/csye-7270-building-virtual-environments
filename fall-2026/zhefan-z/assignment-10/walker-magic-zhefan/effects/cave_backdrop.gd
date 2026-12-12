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

const PX := 32.0
const CENTER_X := 320.0
## The camera's share of the player's movement (0 = fixed, 1 = locked to her).
const PARALLAX := 0.35
## How fast the camera catches up, per second.
const FOLLOW := 5.0

@export var player_path: NodePath
@export var flat_paths: Array[NodePath] = []

var enabled := true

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
	if enabled:
		camera.position.x = _target_x()


func _process(delta: float) -> void:
	camera.position.x = lerpf(camera.position.x, _target_x(), 1.0 - exp(-FOLLOW * delta))


func _target_x() -> float:
	if _player == null or not is_instance_valid(_player):
		return 0.0
	return (_player.global_position.x - CENTER_X) / PX * PARALLAX
