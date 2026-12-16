extends Sprite2D
## A10 run 4 (CHANGE-BRIEF revision 4, prompt-4 step 8): the boss room's rock drawn from Zhefan's Assignment 3 rock.glb,
## in place of the grey box. Visual only: the rock's StaticBody2D, its 56 x 100 shape and its layers are unchanged.
## The child SubViewport `View` (56 x 100 px, its own 3D world, transparent) renders the .glb with an orthographic
## camera; this sprite shows that texture, centred on the rock body, so it covers exactly the collider's rectangle.
## Outline = collider: the model's bounds are x -0.5..0.5, y 0..0.7, z -0.4..0.4 (measured, run 4). Turned on its side
## (90 degrees about z) and scaled 0.8 across, they become 0.56 wide and 1.0 tall, centred; the orthographic camera's
## view is 1.0 tall and 56/100 of that wide. An orthographic view straight down -z puts the silhouette's extremes at
## the bounds' extremes, so the drawn rock touches all four sides of the 56 x 100 rectangle and no further.


func _ready() -> void:
	texture = ($View as SubViewport).get_texture()


## A10 run 5 (CHANGE-BRIEF revision 5): the rock is a hiding place. While the witch's body overlaps the rock's
## collider, this sprite is drawn in front of her (z_index HIDING_Z, above the player's 0) and fades to HIDING_ALPHA so
## she stays visible; when she leaves it fades back and returns behind. Visual only: this script is the one writer of
## its own z_index and modulate, and reads the player's position and the two collision shapes. Her movement is unchanged.
const HIDING_ALPHA := 0.5
const HIDING_Z := 1
const FADE_TIME := 0.15   # seconds from opaque to HIDING_ALPHA

@export var player_path: NodePath

var _player: Node2D
var _player_shape: CollisionShape2D
var _rock_shape: CollisionShape2D


func _enter_tree() -> void:
	set_process(not player_path.is_empty())


func _process(delta: float) -> void:
	if _player == null:
		_player = get_node_or_null(player_path) as Node2D
		if _player == null:
			return
		_player_shape = _player.get_node_or_null("CollisionShape2D") as CollisionShape2D
		_rock_shape = get_parent().get_node_or_null("Shape") as CollisionShape2D
	var hiding := _overlaps()
	z_index = HIDING_Z if hiding else 0
	var target := HIDING_ALPHA if hiding else 1.0
	modulate.a = move_toward(modulate.a, target, delta * (1.0 - HIDING_ALPHA) / FADE_TIME)


## True while the witch's body rectangle overlaps the rock's (touching edges do not count).
func _overlaps() -> bool:
	if _player_shape == null or _rock_shape == null:
		return false
	return _rect(_player_shape).intersects(_rect(_rock_shape))


static func _rect(shape: CollisionShape2D) -> Rect2:
	var size := (shape.shape as RectangleShape2D).size
	return Rect2(shape.global_position - size * 0.5, size)
