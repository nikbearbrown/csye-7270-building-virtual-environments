class_name BTAction
extends BTNode
## A leaf that does something over a number of ticks. On its first tick it calls _enter(); then it answers RUNNING
## and calls _run() on each of `duration` ticks (0 = until reset). On the tick after the last one it answers SUCCESS
## without running, so the next sibling in a Sequence starts on that same tick: an action of duration N fills exactly
## N ticks. Actions write only their agent's own state (through bb.agent).

var duration := 0
## Ticks run so far, or -1 when not started.
var elapsed := -1


func _init(node_name := "", ticks := 0) -> void:
	super(node_name)
	duration = ticks


func _tick(bb: Blackboard) -> Status:
	if elapsed < 0:
		elapsed = 0
		_enter(bb)
	if duration > 0 and elapsed >= duration:
		elapsed = -1
		return Status.SUCCESS
	elapsed += 1
	_run(bb)
	return Status.RUNNING


func reset() -> void:
	elapsed = -1


func _enter(_bb: Blackboard) -> void:
	pass


func _run(_bb: Blackboard) -> void:
	pass
