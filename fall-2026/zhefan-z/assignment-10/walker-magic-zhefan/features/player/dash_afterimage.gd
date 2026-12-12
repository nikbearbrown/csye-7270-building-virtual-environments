class_name DashAfterimage
extends Node
## A10 (CHANGE-BRIEF revision 6): the dash's trail, the Assignment 7 lunge afterimage (features/wolf/lunge_afterimage.gd)
## reused for the witch. The same method with its own settings: while she dashes (Player.dashing), on the dash's first
## tick and every `interval_ticks` ticks after it, it leaves a ghost of her current image (a copy of her Sprite2D at its
## global transform, tinted, at `ghost_alpha`), fading to 0 over `ghost_life` seconds and then freed. The A7 script is
## not changed: it is typed to the wolf and copies the wolf's rig parts, so this copy reads the player's one sprite.
## Presentation only: it reads the player and never writes it; the ghosts are its own nodes, added to the player's
## parent just before the player so they draw behind her and stay where they were left.
## The player adds it in _ready (features/player/player.gd), so player.tscn is unchanged. It runs after the player's
## physics tick (process_physics_priority 1), so each ghost shows the pose that tick moved her to.

@export var interval_ticks := 2
@export_range(0.0, 1.0) var ghost_alpha := 0.5
@export var ghost_life := 0.2
@export var tint := Color(1.0, 0.72, 0.42)

var _dash_tick := -1   # ticks since the dash began; -1 outside a dash

@onready var player: Player = get_parent()
@onready var sprite: Sprite2D = get_node("../Sprite2D")


func _init() -> void:
	name = "DashAfterimage"
	process_physics_priority = 1


func _physics_process(_delta: float) -> void:
	if not player.dashing:
		_dash_tick = -1
		return
	_dash_tick += 1
	if _dash_tick % interval_ticks == 0:
		_leave_ghost()


func _leave_ghost() -> void:
	var host := player.get_parent()
	var ghost := Sprite2D.new()
	ghost.name = "DashGhost"
	ghost.texture = sprite.texture
	ghost.hframes = sprite.hframes
	ghost.vframes = sprite.vframes
	ghost.frame = sprite.frame
	ghost.centered = sprite.centered
	ghost.offset = sprite.offset
	ghost.flip_h = sprite.flip_h
	ghost.modulate = Color(tint, ghost_alpha)
	host.add_child(ghost, true)   # readable names (DashGhost, DashGhost2, ...) while several are alive
	host.move_child(ghost, player.get_index())
	ghost.global_transform = sprite.global_transform
	var fade := ghost.create_tween()
	fade.tween_property(ghost, "modulate:a", 0.0, ghost_life)
	fade.tween_callback(ghost.queue_free)
