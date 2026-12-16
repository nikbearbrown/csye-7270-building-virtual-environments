class_name GreatWolfTree
extends RefCounted
## The great wolf's behaviour tree (CHANGE-BRIEF.md "The tree", with the 2026-12-08 revision), its conditions and
## its actions.
##
##   Selector (root, priority order)
##   ├── Sequence: Dead?                          → Die
##   ├── Sequence: Hit while telegraphing?        → Stagger
##   ├── Sequence: Player in lunge range and visible?, Lunge ready? → Telegraph → Lunge → Recover
##   ├── Sequence: Was hit?                       → Chase            (R8: at once, even without line of sight)
##   ├── Sequence: Player visible?                → Pause → Chase    (R6 revised: a seeded pause, then the chase)
##   └── Patrol
##
## Conditions read only blackboard facts (great_wolf.gd _sense()). Actions command only the wolf (bb.agent).
## The root Selector re-checks the higher priorities every tick; when Stagger takes over from the running attack
## branch, the Selector resets that branch (BTSelector), so the lunge it interrupted never resumes.
## "Lunge ready?" is my reading of the brief: the player can be hit (not failing, cleared or blinking after a hit).
## "Hit while telegraphing?" ignores hits while the wolf is armoured (R3 revised, 2026-12-08 evening).
## "Was hit?" reads the wolf's "was_hit" fact: set by a hit while patrolling, pausing or chasing, cleared when R1 takes
## over (TELEGRAPH) or after GreatWolf.PROVOKED_TICKS ticks (great_wolf.gd).


static func build(rng: RandomNumberGenerator) -> BTNode:
	var die_branch: Array[BTNode] = [BTCondition.new("Dead?", is_dead), Die.new("Die")]
	var stagger_branch: Array[BTNode] = [BTCondition.new("Hit while telegraphing?", hit_while_telegraphing),
		Stagger.new("Stagger", GreatWolf.STAGGER_TICKS)]
	var attack_branch: Array[BTNode] = [BTCondition.new("Player in lunge range and visible?", in_lunge_range),
		BTCondition.new("Lunge ready?", lunge_ready), Telegraph.new("Telegraph", GreatWolf.TELEGRAPH_TICKS),
		Lunge.new("Lunge", GreatWolf.LUNGE_TICKS), Recover.new("Recover", GreatWolf.RECOVER_TICKS)]
	var hit_branch: Array[BTNode] = [BTCondition.new("Was hit?", was_hit), Chase.new("Chase")]
	var sight_branch: Array[BTNode] = [BTCondition.new("Player visible?", player_visible), Pause.new("Pause", rng),
		Chase.new("Chase")]
	var root: Array[BTNode] = [BTSequence.new("Die branch", die_branch),
		BTSequence.new("Stagger branch", stagger_branch), BTSequence.new("Attack branch", attack_branch),
		BTSequence.new("Hit chase branch", hit_branch), BTSequence.new("Sight chase branch", sight_branch),
		Patrol.new("Patrol")]
	return BTSelector.new("Root", root)


# --- Conditions (read only) ---

static func is_dead(bb: Blackboard) -> bool:
	return bb.facts[&"hp"] <= 0


## R3 revised: a hit counts only while the telegraph is not armoured (the one after a stagger is; great_wolf.gd).
static func hit_while_telegraphing(bb: Blackboard) -> bool:
	return bb.facts[&"hit"] and bb.facts[&"state"] == GreatWolf.State.TELEGRAPH and not bb.facts[&"armoured"]


static func in_lunge_range(bb: Blackboard) -> bool:
	return bb.facts[&"player_visible"] and bb.facts[&"player_distance"] <= GreatWolf.LUNGE_RANGE


static func lunge_ready(bb: Blackboard) -> bool:
	return bb.facts[&"player_hittable"]


static func player_visible(bb: Blackboard) -> bool:
	return bb.facts[&"player_visible"]


static func was_hit(bb: Blackboard) -> bool:
	return bb.facts[&"was_hit"]


# --- Actions (command the wolf's own state) ---

## DEAD, for good (duration 0: RUNNING until reset, and nothing above it resets it).
class Die extends BTAction:
	func _run(bb: Blackboard) -> void:
		(bb.agent as GreatWolf).command(GreatWolf.State.DEAD, 0.0)


class Stagger extends BTAction:
	func _run(bb: Blackboard) -> void:
		(bb.agent as GreatWolf).command(GreatWolf.State.STAGGER, 0.0)


## Faces the player once, on entry: the lunge's direction is fixed while the warning line shows it.
class Telegraph extends BTAction:
	func _enter(bb: Blackboard) -> void:
		(bb.agent as GreatWolf).face(bb.facts[&"player_dir"])

	func _run(bb: Blackboard) -> void:
		(bb.agent as GreatWolf).command(GreatWolf.State.TELEGRAPH, 0.0)


class Lunge extends BTAction:
	func _run(bb: Blackboard) -> void:
		(bb.agent as GreatWolf).command(GreatWolf.State.LUNGE, GreatWolf.LUNGE_SPEED * float(bb.facts[&"facing"]))


class Recover extends BTAction:
	func _run(bb: Blackboard) -> void:
		(bb.agent as GreatWolf).command(GreatWolf.State.RECOVER, 0.0)


## R6's pause before a chase on sight: an idle pause drawn from the wolf's seeded generator (RUNNING, IDLE), then
## SUCCESS every tick until the branch is reset, i.e. until something else took over. So the pause comes once per
## sighting, not once per tick.
class Pause extends BTNode:
	var rng: RandomNumberGenerator
	var pause_left := -1

	func _init(node_name: String, generator: RandomNumberGenerator) -> void:
		super(node_name)
		rng = generator

	func _tick(bb: Blackboard) -> Status:
		if pause_left < 0:
			pause_left = rng.randi_range(GreatWolf.PAUSE_MIN_TICKS, GreatWolf.PAUSE_MAX_TICKS)
		if pause_left > 0:
			pause_left -= 1
			(bb.agent as GreatWolf).command(GreatWolf.State.IDLE, 0.0)
			return Status.RUNNING
		return Status.SUCCESS

	func reset() -> void:
		pause_left = -1


## One tick of the chase (R6 revised, R8): face the player and run at CHASE_SPEED toward them. SUCCESS, so its branch's
## condition is asked again next tick. Without a player (failing, cleared) the distance is INF and it holds still.
## A10 (CHANGE-BRIEF revision 2026-12-12), hysteresis: it stops once within CHASE_STOP (60 px) and starts again only
## beyond CHASE_RESTART (72 px), so a player between the two cannot switch it on and off tick by tick. `holding` is
## this node's memory of that; reset() (the Selector leaving the branch) forgets it.
class Chase extends BTNode:
	var holding := false

	func _tick(bb: Blackboard) -> Status:
		var wolf := bb.agent as GreatWolf
		var dir: int = bb.facts[&"player_dir"]
		var dist: float = bb.facts[&"player_distance"]
		wolf.face(dir)
		if dist <= GreatWolf.CHASE_STOP:
			holding = true
		elif dist > GreatWolf.CHASE_RESTART:
			holding = false
		var run: bool = is_finite(dist) and not holding
		wolf.command(GreatWolf.State.CHASE, GreatWolf.CHASE_SPEED * dir if run else 0.0)
		return Status.SUCCESS

	func reset() -> void:
		holding = false


## Back and forth between the wolf's patrol bounds. Never finishes.
class Patrol extends BTNode:
	func _tick(bb: Blackboard) -> Status:
		var wolf := bb.agent as GreatWolf
		var x: float = bb.facts[&"x"]
		var dir: int = bb.facts[&"facing"]
		if x <= wolf.patrol_left:
			dir = 1
		elif x >= wolf.patrol_right:
			dir = -1
		wolf.face(dir)
		wolf.command(GreatWolf.State.PATROL, GreatWolf.PATROL_SPEED * dir)
		return Status.RUNNING
