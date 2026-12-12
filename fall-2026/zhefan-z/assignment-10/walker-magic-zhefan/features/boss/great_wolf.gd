class_name GreatWolf
extends CharacterBody2D
## A9: the great wolf, boss of the boss room (CHANGE-BRIEF.md). The A2 wolf images at twice the size, 10 HP; its lunge
## costs the player 2 HP. Its whole decision-making is a behaviour tree (features/boss/great_wolf_tree.gd, built on
## features/ai/bt/), ticked once per physics tick from _physics_process:
##   1. sense: write this tick's facts to the blackboard (HP, a hit since last tick, the state, the player's distance,
##      direction, whether the line-of-sight ray reaches the player);
##   2. tick the tree: its actions command this wolf's own state and horizontal speed (command(), face());
##   3. apply: on a state change play that state's clip (the only code that plays this AnimationPlayer), move, and
##      while LUNGE, hurt an overlapping player once.
## The tree never touches the player or the level. If no action commands a state this tick (the tick after RECOVER or
## STAGGER ends, before the next decision), the wolf is IDLE for that tick.
## Revision 2026-12-08: it chases (R6 revised, R8). A hit while patrolling, pausing or chasing sets the blackboard's
## "was_hit" for PROVOKED_TICKS ticks (cleared when it starts TELEGRAPH).
## Revision 2026-12-08 (evening): interrupt once, then dodge (R3 revised). A stagger makes the wolf `armoured` until
## its next LUNGE and RECOVER have run: while armoured, a hit during TELEGRAPH costs 1 HP and does not stagger, and the
## telegraph plays its gold clip (telegraph_armoured) instead of the red one.
## Visual only: the clips (great_wolf.tscn) own the sprite's texture, position and rotation, the eye glow and the
## lunge warning line; this script writes Facing.scale.x and the flash uniform only.

## Emitted once, when the wolf enters DEAD. SFX-WOLF-DOWN and the boss room listen to it.
signal defeated

enum State { IDLE, PATROL, CHASE, TELEGRAPH, LUNGE, RECOVER, STAGGER, DEAD }

const CLIPS := {
	State.IDLE: &"idle", State.PATROL: &"patrol", State.CHASE: &"chase", State.TELEGRAPH: &"telegraph",
	State.LUNGE: &"lunge", State.RECOVER: &"recover", State.STAGGER: &"stagger", State.DEAD: &"dead",
}
## R3 revised: TELEGRAPH's clip while armoured (the same tracks, the warning line and eye glow in gold).
const ARMOURED_TELEGRAPH_CLIP := &"telegraph_armoured"

## CHANGE-BRIEF.md R1-R7 (ticks at the 60 Hz physics rate).
const MAX_HP := 10
const LUNGE_RANGE := 160.0
const TELEGRAPH_TICKS := 45
const LUNGE_TICKS := 24
const RECOVER_TICKS := 40
const STAGGER_TICKS := 40
const LUNGE_DAMAGE := 2
## Mine (not in the brief).
const LUNGE_SPEED := 450.0          # 24 ticks -> 180 px, a little past the lunge range
## Revision 2026-12-08 (R6 revised, R8): the chase. 165 px/s is 1.5x the player's run (Tuning.RUN_SPEED 110), so she
## cannot outrun it, and from the far wall (about 380 px outside the lunge range) it reaches range in about 2.3 s:
## at most 7 casts at the 0.35 s cooldown, fewer than the 10 hits it takes.
const CHASE_SPEED := 165.0
const CHASE_STOP := 60.0            # closer than this, the chase holds still (no jitter on top of the player)
const CHASE_RESTART := 72.0         # A10: once holding, the chase runs again only beyond this (hysteresis)
const PROVOKED_TICKS := 180         # R8: a hit makes it chase for this long, unless R1 takes over first
const PATROL_SPEED := 45.0
const PAUSE_MIN_TICKS := 8          # R6: the seeded pause before a chase on sight, drawn from `rng`
const PAUSE_MAX_TICKS := 24
const HIT_FLASH_TICKS := 6
const STAGGER_FLASH_TICKS := 12
## The eye, relative to the feet when facing right (wolf_run.png pixel 69,11 at 2x); the line-of-sight ray starts here.
const EYE := Vector2(58, -54)
## The player's centre, relative to their feet (the 14x44 body).
const PLAYER_CENTRE := Vector2(0, -22)
## Physics layers: world (1) and sight blockers (6) stop the line-of-sight ray.
const SIGHT_MASK := (1 << 0) | (1 << 5)
const SIGHT_BLOCKER_LAYER := 1 << 5   # A10: the rock; it blocks sight even from inside (_line_of_sight)
## A10 (CHANGE-BRIEF revision 3): physics layer 7, the rock's body for the great wolf only. Nothing else masks it, so
## the rock still does not stop the player or the small wolf.
const ROCK_STOP_LAYER := 1 << 6

@export var patrol_left := 430.0
@export var patrol_right := 560.0
@export var min_x := 80.0
@export var max_x := 560.0
## The boss's only randomness: the pause before a chase on sight. Tests set it before the wolf enters the tree.
@export var rng_seed := 9

var hp := MAX_HP
var state: State = State.IDLE
var facing := -1
var target: Node2D                  # the player; set by the boss room
var rng := RandomNumberGenerator.new()
var bb := Blackboard.new()
var tree: BTNode
## R3 revised: set on entering STAGGER; cleared when the RECOVER after the next LUNGE ends. While set, a hit during
## TELEGRAPH does not stagger. Written only by _enter().
var armoured := false

## A10 (CHANGE-BRIEF revision 2026-12-12): read-only views for tests and other systems (the HUD, the save code).
## Writing one does nothing but report an error; the wolf's own state is written only by _enter() and take_damage().
var ai_state: State:
	get:
		return state
	set(_value):
		push_error("GreatWolf.ai_state is read-only")
var ai_hp: int:
	get:
		return hp
	set(_value):
		push_error("GreatWolf.ai_hp is read-only")
var ai_armoured: bool:
	get:
		return armoured
	set(_value):
		push_error("GreatWolf.ai_armoured is read-only")

## The last line-of-sight ray (global), for the debug view: from, to, and where it was blocked (or `to`).
var sight_from := Vector2.ZERO
var sight_to := Vector2.ZERO
var sight_end := Vector2.ZERO
var sight_clear := false

var _hits := 0                      # fireball hits since the last tree tick
var _provoking_hit := false         # one of them landed while patrolling, pausing or chasing (R8)
var _provoked_ticks := 0            # R8: ticks of chase left; the blackboard's "was_hit" is this > 0
var _cmd_state: State = State.IDLE
var _cmd_move := 0.0
var _lunge_landed := false
var _armoured_lunged := false       # the armoured cycle's LUNGE has started; its RECOVER's end clears the armour
var _flash_ticks := 0
var _flash_on := false

@onready var body_shape: CollisionShape2D = $CollisionShape2D
@onready var lunge_hitbox: Area2D = $LungeHitbox
@onready var facing_node: Node2D = $Facing
@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var flash_material: ShaderMaterial = ($Facing/Body/Sprite2D as CanvasItem).material


func _ready() -> void:
	collision_layer = 1 << 2            # enemy: fireballs hit it
	collision_mask = (1 << 0) | ROCK_STOP_LAYER   # world, and (A10, revision 3) the rock: it stops this wolf only
	lunge_hitbox.collision_layer = 0
	lunge_hitbox.collision_mask = 1 << 1   # player
	lunge_hitbox.monitoring = false
	flash_material = flash_material.duplicate()
	($Facing/Body/Sprite2D as CanvasItem).material = flash_material
	($Facing/Body/Rig as CanvasItem).material = flash_material   # A10 run cycle: the running rig flashes with the sprite
	rng.seed = rng_seed
	bb.agent = self
	tree = GreatWolfTree.build(rng)
	_enter(State.IDLE)
	_apply_facing()


func _physics_process(_delta: float) -> void:
	_sense()
	_cmd_state = State.IDLE
	_cmd_move = 0.0
	bb.tick_id += 1
	tree.tick(bb)
	_hits = 0
	if _cmd_state != state:
		_enter(_cmd_state)
	# R8's flag: cleared when R1 takes over (TELEGRAPH), else counted down once per tick.
	_provoked_ticks = 0 if state == State.TELEGRAPH else maxi(_provoked_ticks - 1, 0)
	velocity = Vector2(_cmd_move, 0.0)
	move_and_slide()
	global_position.x = clampf(global_position.x, min_x, max_x)
	_apply_facing()
	_lunge_contact()
	_update_flash()


# --- Called by the tree's actions: this wolf's own state only ---

## This tick's state and horizontal speed.
func command(next: State, move_x: float) -> void:
	_cmd_state = next
	_cmd_move = move_x


func face(dir: int) -> void:
	facing = 1 if dir >= 0 else -1


# --- Called by a fireball ---

## Each fireball costs 1 HP (R7). Recorded for the next tree tick, which decides what the hit means: STAGGER during
## TELEGRAPH (R3), nothing more during LUNGE (R4), DEAD at 0 HP whatever the state (R7). A dead wolf ignores hits.
func take_damage(amount: int) -> void:
	if state == State.DEAD or hp <= 0:
		return
	hp = maxi(hp - amount, 0)
	_hits += 1
	if state in [State.PATROL, State.IDLE, State.CHASE]:
		_provoking_hit = true
	_flash_ticks = maxi(_flash_ticks, HIT_FLASH_TICKS)


# --- Internals ---

func _sense() -> void:
	var f := bb.facts
	f[&"hp"] = hp
	f[&"hit"] = _hits > 0
	if _provoking_hit:
		_provoked_ticks = PROVOKED_TICKS
		_provoking_hit = false
	f[&"was_hit"] = _provoked_ticks > 0
	f[&"state"] = state
	f[&"armoured"] = armoured
	f[&"x"] = global_position.x
	f[&"facing"] = facing
	var valid: bool = target != null and is_instance_valid(target) and not target.get("is_failing") \
		and not target.get("is_cleared")
	f[&"player_hittable"] = valid and float(target.get("invulnerable")) == 0.0
	if valid:
		var d := target.global_position - global_position
		f[&"player_distance"] = d.length()
		f[&"player_dir"] = 1 if d.x >= 0.0 else -1
		f[&"player_visible"] = _line_of_sight()
	else:
		f[&"player_distance"] = INF
		f[&"player_dir"] = facing
		f[&"player_visible"] = false
		sight_clear = false


## A ray from the eye to the player's centre against the world and the sight blockers (the rock). The wolf's own body
## is on the enemy layer, which the ray does not test, and is excluded as well.
func _line_of_sight() -> bool:
	sight_from = global_position + Vector2(EYE.x * facing, EYE.y)
	sight_to = target.global_position + PLAYER_CENTRE
	var q := PhysicsRayQueryParameters2D.create(sight_from, sight_to, SIGHT_MASK, [get_rid()])
	var space := get_world_2d().direct_space_state
	var hit := space.intersect_ray(q)
	if hit.is_empty():
		# A10 (CHANGE-BRIEF revision 2): the rock blocks sight even when the eye is inside it. A ray that starts inside
		# a shape ignores that shape unless hit_from_inside is set; only the sight blockers get it, not the walls.
		var rock_q := PhysicsRayQueryParameters2D.create(sight_from, sight_to, SIGHT_BLOCKER_LAYER, [get_rid()])
		rock_q.hit_from_inside = true
		hit = space.intersect_ray(rock_q)
	sight_clear = hit.is_empty()
	sight_end = sight_to if sight_clear else (hit.position as Vector2)
	return sight_clear


## State entry: the armour (R3 revised), the clip from its first frame, and the lunge hitbox. The only code that plays
## the AnimationPlayer.
func _enter(next: State) -> void:
	var prev := state
	state = next
	if next == State.STAGGER:
		armoured = true
		_armoured_lunged = false
	elif next == State.LUNGE and armoured:
		_armoured_lunged = true
	elif prev == State.RECOVER and _armoured_lunged:
		armoured = false
		_armoured_lunged = false
	anim.play(ARMOURED_TELEGRAPH_CLIP if next == State.TELEGRAPH and armoured else CLIPS[next])
	anim.seek(0.0, true)
	if next == State.LUNGE:
		_lunge_landed = false
		lunge_hitbox.monitoring = true
	elif prev == State.LUNGE:
		lunge_hitbox.set_deferred("monitoring", false)
	if next == State.STAGGER:
		_flash_ticks = maxi(_flash_ticks, STAGGER_FLASH_TICKS)
	if next == State.DEAD:
		set_deferred("collision_layer", 0)
		lunge_hitbox.set_deferred("monitoring", false)
		defeated.emit()


## While LUNGE, the first overlapping player loses LUNGE_DAMAGE HP (once per lunge; the player's own invulnerability
## and knockback apply).
func _lunge_contact() -> void:
	if state != State.LUNGE or _lunge_landed:
		return
	for body in lunge_hitbox.get_overlapping_bodies():
		if body != self and body.has_method("take_damage"):
			body.take_damage(LUNGE_DAMAGE, global_position.x)
			_lunge_landed = true
			return


func _apply_facing() -> void:
	facing_node.scale.x = facing
	body_shape.position.x = 16.0 * facing
	lunge_hitbox.position.x = 16.0 * facing


## The white flash, counted in physics ticks (a hit: 6, entering STAGGER: 12). The uniform is written only on change.
func _update_flash() -> void:
	_flash_ticks = maxi(_flash_ticks - 1, 0)
	var on := _flash_ticks > 0
	if on != _flash_on:
		_flash_on = on
		flash_material.set_shader_parameter("flash", 1.0 if on else 0.0)
