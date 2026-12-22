class_name BTNode
extends RefCounted
## A behaviour-tree node, written from scratch (Godot 4 has none built in). The tree is ticked from its root once
## per decision (for the great wolf: once per physics tick); each node answers SUCCESS, FAILURE or RUNNING.
## RUNNING means "not finished, tick me again next decision": the parent must come back to this node, not start over.
## Subclasses override _tick() and, if they keep progress between ticks, reset().

enum Status { SUCCESS, FAILURE, RUNNING }

## Shown by the debug view.
var name := ""
## What this node answered the last time it was ticked, and on which tree tick (Blackboard.tick_id). A node whose
## last_tick equals the blackboard's tick_id was visited this tick.
var last_status: Status = Status.FAILURE
var last_tick := -1


func _init(node_name := "") -> void:
	name = node_name


## Ticks the node once. Not overridden: it records the answer for the debug view, then asks _tick().
func tick(bb: Blackboard) -> Status:
	last_tick = bb.tick_id
	last_status = _tick(bb)
	return last_status


func _tick(_bb: Blackboard) -> Status:
	return Status.FAILURE


## Forget any progress (a running child, an action's timer). Called when a higher-priority branch takes over.
func reset() -> void:
	pass


## The node's children, in order (none for a leaf).
func get_children() -> Array[BTNode]:
	return []


static func status_name(s: Status) -> String:
	return ["SUCCESS", "FAILURE", "RUNNING"][s]
