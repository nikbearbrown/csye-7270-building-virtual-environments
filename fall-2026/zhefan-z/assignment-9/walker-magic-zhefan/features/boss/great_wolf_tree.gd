class_name GreatWolfTree
extends RefCounted
## The great wolf's behaviour tree (CHANGE-BRIEF.md "The tree"), its conditions and its actions.
##
##   Selector (root, priority order)
##   ├── Sequence: Dead?                          → Die
##   ├── Sequence: Hit while telegraphing?        → Stagger
##   ├── Sequence: Player in lunge range and visible?, Lunge ready? → Telegraph → Lunge → Recover
##   ├── Sequence: Player visible?                → Approach
##   └── Patrol
##
## Conditions read only blackboard facts (great_wolf.gd _sense()). Actions command only the wolf (bb.agent).
## The root Selector re-checks the higher priorities every tick; when Stagger takes over from the running attack
## branch, the Selector resets that branch (BTSelector), so the lunge it interrupted never resumes.
## "Lunge ready?" is my reading of the brief: the player can be hit (not failing, cleared or blinking after a hit).


static func build(rng: RandomNumberGenerator) -> BTNode:
	var die_branch: Array[BTNode] = [BTCondition.new("Dead?", is_dead), Die.new("Die")]
	var stagger_branch: Array[BTNode] = [BTCondition.new("Hit while telegraphing?", hit_while_telegraphing),
		Stagger.new("Stagger", GreatWolf.STAGGER_TICKS)]
	var attack_branch: Array[BTNode] = [BTCondition.new("Player in lunge range and visible?", in_lunge_range),
		BTCondition.new("Lunge ready?", lunge_ready), Telegraph.new("Telegraph", GreatWolf.TELEGRAPH_TICKS),
		Lunge.new("Lunge", GreatWolf.LUNGE_TICKS), Recover.new("Recover", GreatWolf.RECOVER_TICKS)]
	var chase_branch: Array[BTNode] = [BTCondition.new("Player visible?", player_visible), Approach.new("Approach", rng)]
	var root: Array[BTNode] = [BTSequence.new("Die branch", die_branch),
		BTSequence.new("Stagger branch", stagger_branch), BTSequence.new("Attack branch", attack_branch),
		BTSequence.new("Chase branch", chase_branch), Patrol.new("Patrol")]
	return BTSelector.new("Root", root)


# --- Conditions (read only) ---

static func is_dead(bb: Blackboard) -> bool:
	return bb.facts[&"hp"] <= 0


static func hit_while_telegraphing(bb: Blackboard) -> bool:
	return bb.facts[&"hit"] and bb.facts[&"state"] == GreatWolf.State.TELEGRAPH


static func in_lunge_range(bb: Blackboard) -> bool:
	return bb.facts[&"player_visible"] and bb.facts[&"player_distance"] <= GreatWolf.LUNGE_RANGE


static func lunge_ready(bb: Blackboard) -> bool:
	return bb.facts[&"player_hittable"]


static func player_visible(bb: Blackboard) -> bool:
	return bb.facts[&"player_visible"]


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


## Before each approach, an idle pause drawn from the wolf's seeded generator (RUNNING, IDLE); then one tick of moving
## toward the player per tick (SUCCESS, so "Player visible?" is asked again next tick). The pause is drawn again only
## after the branch is reset, i.e. after something else took over.
class Approach extends BTNode:
	var rng: RandomNumberGenerator
	var pause_left := -1

	func _init(node_name: String, generator: RandomNumberGenerator) -> void:
		super(node_name)
		rng = generator

	func _tick(bb: Blackboard) -> Status:
		var wolf := bb.agent as GreatWolf
		if pause_left < 0:
			pause_left = rng.randi_range(GreatWolf.PAUSE_MIN_TICKS, GreatWolf.PAUSE_MAX_TICKS)
		if pause_left > 0:
			pause_left -= 1
			wolf.command(GreatWolf.State.IDLE, 0.0)
			return Status.RUNNING
		var dir: int = bb.facts[&"player_dir"]
		wolf.face(dir)
		var far: bool = bb.facts[&"player_distance"] > GreatWolf.APPROACH_STOP
		wolf.command(GreatWolf.State.APPROACH, GreatWolf.APPROACH_SPEED * dir if far else 0.0)
		return Status.SUCCESS

	func reset() -> void:
		pause_left = -1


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
