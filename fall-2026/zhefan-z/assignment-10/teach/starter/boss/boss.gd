class_name Boss
extends Node2D
## The greybox boss: a box. Its whole decision-making is a behaviour tree (boss/boss_tree.gd, built on the library in
## bt/), ticked once per physics tick from _physics_process:
##   1. sense: write this tick's facts to the blackboard (HP, a hit since the last tick, the state, where the player is);
##   2. tick the tree: its actions command the boss's own state and speed (command(), face());
##   3. apply: obey the tick's first command (none: IDLE) and move.
## The tree never touches the player or the level. A correct tree gives at most one command per tick; `commands`
## keeps every command of the tick so the checks can see when more than one branch acted.
## Drawn as a box: red while TELEGRAPH (with a line along the lunge's path), white while STAGGER; its state above it.

enum State { IDLE, PATROL, TELEGRAPH, LUNGE, RECOVER, STAGGER, DEAD }

## CHANGE-BRIEF.md R1-R7, in physics ticks (60 per second).
const MAX_HP := 10
const LUNGE_RANGE := 160.0
const TELEGRAPH_TICKS := 45
const LUNGE_TICKS := 24
const RECOVER_TICKS := 40
const STAGGER_TICKS := 40
const LUNGE_SPEED := 450.0          # 24 ticks -> 180 px
const PATROL_SPEED := 45.0
## At each end of its patrol the boss stops for a pause drawn from `rng` (the only randomness), then turns.
const PAUSE_MIN_TICKS := 8
const PAUSE_MAX_TICKS := 24
const SIZE := Vector2(64, 48)
## The eye, relative to the feet when facing right; the line-of-sight ray starts here.
const EYE := Vector2(28, -40)
## The player's centre, relative to their feet; the line-of-sight ray ends here.
const PLAYER_CENTRE := Vector2(0, -20)
## Physics layer 2 ("sight_blocker"): the rock. Only the line-of-sight ray tests it; nothing collides with it.
const SIGHT_MASK := 1 << 1

@export var patrol_left := 320.0
@export var patrol_right := 460.0
@export var min_x := 40.0
@export var max_x := 600.0
## Seeds `rng`. The checks set it before the boss enters the scene tree.
@export var rng_seed := 1

var hp := MAX_HP
var state: State = State.IDLE
var facing := -1
var rng := RandomNumberGenerator.new()
var bb := Blackboard.new()
var tree: BTNode
## Every state commanded this tick, in order.
var commands: Array[State] = []

var _hits := 0
var _move := 0.0
var _player: Node2D


func _ready() -> void:
	add_to_group("boss")
	rng.seed = rng_seed
	bb.agent = self
	tree = BossTree.build(rng)


func _physics_process(delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Node2D
	_sense()
	commands.clear()
	_move = 0.0
	bb.tick_id += 1
	tree.tick(bb)
	_hits = 0
	state = commands[0] if not commands.is_empty() else State.IDLE
	position.x = clampf(position.x + _move * delta, min_x, max_x)
	queue_redraw()


# --- Called by the tree's actions: this boss's own state only ---

## This tick's state and horizontal speed. The first command of a tick is obeyed; later ones are only recorded.
func command(next: State, move_x: float) -> void:
	commands.append(next)
	if commands.size() == 1:
		_move = move_x


func face(dir: int) -> void:
	facing = 1 if dir >= 0 else -1


# --- Called by a shot ---

## Each shot costs 1 HP. The next tree tick decides what the hit means.
func take_hit() -> void:
	if hp <= 0:
		return
	hp -= 1
	_hits += 1


## The box, in global coordinates (shots test it).
func hit_rect() -> Rect2:
	return Rect2(global_position + Vector2(-SIZE.x / 2.0, -SIZE.y), SIZE)


# --- Internals ---

## The facts the tree reads. The ray itself is cast by the condition that needs it (PlayerInRange), from `eye` to
## `player_centre` in `space`.
func _sense() -> void:
	var f := bb.facts
	f[&"hp"] = hp
	f[&"hit"] = _hits > 0
	f[&"state"] = state
	f[&"x"] = position.x
	f[&"facing"] = facing
	f[&"eye"] = global_position + Vector2(EYE.x * facing, EYE.y)
	f[&"space"] = get_world_2d().direct_space_state
	if _player != null:
		f[&"player_distance"] = global_position.distance_to(_player.global_position)
		f[&"player_dir"] = 1 if _player.global_position.x >= global_position.x else -1
		f[&"player_centre"] = _player.global_position + PLAYER_CENTRE
	else:
		f[&"player_distance"] = INF
		f[&"player_dir"] = facing
		f[&"player_centre"] = global_position


func _draw() -> void:
	var colour := Color(0.55, 0.56, 0.62)
	match state:
		State.TELEGRAPH:
			colour = Color(0.9, 0.3, 0.25)
		State.LUNGE:
			colour = Color(1.0, 0.55, 0.2)
		State.RECOVER:
			colour = Color(0.42, 0.44, 0.7)
		State.STAGGER:
			colour = Color(1, 1, 1)
		State.DEAD:
			colour = Color(0.25, 0.25, 0.27)
	draw_rect(Rect2(Vector2(-SIZE.x / 2.0, -SIZE.y), SIZE), colour)
	draw_circle(Vector2(EYE.x * facing, EYE.y), 3.0, Color.BLACK)
	if state == State.TELEGRAPH:
		draw_line(Vector2(facing * SIZE.x / 2.0, -20), Vector2(facing * (SIZE.x / 2.0 + 180.0), -20),
			Color(0.9, 0.3, 0.25), 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(-SIZE.x / 2.0, -SIZE.y - 6), "%s  HP %d" % [State.keys()[state], hp],
		HORIZONTAL_ALIGNMENT_LEFT, -1, 12)
