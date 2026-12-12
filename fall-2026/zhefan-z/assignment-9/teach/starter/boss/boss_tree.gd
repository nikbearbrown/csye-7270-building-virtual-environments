class_name BossTree
extends RefCounted
## The greybox boss's behaviour tree: CHANGE-BRIEF.md's tree without the approach (the greybox boss does not chase).
##
##   Selector (root, priority order)
##   ├── Sequence: Dead?                          → Die
##   ├── Sequence: Hit while telegraphing?        → Stagger
##   ├── Sequence: Player in range and visible?   → Telegraph → Lunge → Recover
##   └── Patrol
##
## "Player in range and visible?" is PlayerInRange (boss/player_in_range.gd, exercise 3). Conditions read only the
## blackboard; actions command only the boss (bb.agent).


## The whole tree. `in_range` replaces the attack branch's condition (the checks for exercises 1 and 2 pass a stand-in,
## so they do not depend on exercise 3); by default it is PlayerInRange.
static func build(rng: RandomNumberGenerator, in_range: BTNode = null) -> BTNode:
	var die_branch: Array[BTNode] = [BTCondition.new("Dead?", is_dead), Die.new("Die")]
	var stagger_branch: Array[BTNode] = [BTCondition.new("Hit while telegraphing?", hit_while_telegraphing),
		Stagger.new("Stagger", Boss.STAGGER_TICKS)]
	var root: Array[BTNode] = [BTSequence.new("Die branch", die_branch),
		BTSequence.new("Stagger branch", stagger_branch), attack_branch(in_range), Patrol.new("Patrol", rng)]
	return BTSelector.new("Root", root)


## The attack branch alone: the condition, then Telegraph (45 ticks), Lunge (24), Recover (40).
static func attack_branch(in_range: BTNode = null) -> BTNode:
	var condition: BTNode = in_range if in_range != null else PlayerInRange.new()
	var kids: Array[BTNode] = [condition, Telegraph.new("Telegraph", Boss.TELEGRAPH_TICKS),
		Lunge.new("Lunge", Boss.LUNGE_TICKS), Recover.new("Recover", Boss.RECOVER_TICKS)]
	return BTSequence.new("Attack branch", kids)


# --- Conditions (read only) ---

static func is_dead(bb: Blackboard) -> bool:
	return bb.facts[&"hp"] <= 0


static func hit_while_telegraphing(bb: Blackboard) -> bool:
	return bb.facts[&"hit"] and bb.facts[&"state"] == Boss.State.TELEGRAPH


# --- Actions (command the boss's own state) ---

## DEAD, for good (duration 0: RUNNING until reset).
class Die extends BTAction:
	func _run(bb: Blackboard) -> void:
		(bb.agent as Boss).command(Boss.State.DEAD, 0.0)


class Stagger extends BTAction:
	func _run(bb: Blackboard) -> void:
		(bb.agent as Boss).command(Boss.State.STAGGER, 0.0)


## Faces the player once, on entry: the lunge's direction is fixed while the warning line shows it.
class Telegraph extends BTAction:
	func _enter(bb: Blackboard) -> void:
		(bb.agent as Boss).face(bb.facts[&"player_dir"])

	func _run(bb: Blackboard) -> void:
		(bb.agent as Boss).command(Boss.State.TELEGRAPH, 0.0)


class Lunge extends BTAction:
	func _run(bb: Blackboard) -> void:
		(bb.agent as Boss).command(Boss.State.LUNGE, Boss.LUNGE_SPEED * float(bb.facts[&"facing"]))


class Recover extends BTAction:
	func _run(bb: Blackboard) -> void:
		(bb.agent as Boss).command(Boss.State.RECOVER, 0.0)


## Back and forth between the patrol bounds; at each end, a pause drawn from the seeded generator, then a turn.
## Never finishes.
class Patrol extends BTNode:
	var rng: RandomNumberGenerator
	var wait := 0

	func _init(node_name: String, generator: RandomNumberGenerator) -> void:
		super(node_name)
		rng = generator

	func _tick(bb: Blackboard) -> Status:
		var boss := bb.agent as Boss
		var x: float = bb.facts[&"x"]
		var dir: int = bb.facts[&"facing"]
		if wait > 0:
			wait -= 1
			if wait == 0:
				boss.face(-dir)
			boss.command(Boss.State.PATROL, 0.0)
			return Status.RUNNING
		if (x <= boss.patrol_left and dir < 0) or (x >= boss.patrol_right and dir > 0):
			wait = rng.randi_range(Boss.PAUSE_MIN_TICKS, Boss.PAUSE_MAX_TICKS)
			boss.command(Boss.State.PATROL, 0.0)
			return Status.RUNNING
		boss.face(dir)
		boss.command(Boss.State.PATROL, Boss.PATROL_SPEED * dir)
		return Status.RUNNING

	func reset() -> void:
		wait = 0
