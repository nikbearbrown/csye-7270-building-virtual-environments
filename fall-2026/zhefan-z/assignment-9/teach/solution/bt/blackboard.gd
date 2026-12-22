class_name Blackboard
extends RefCounted
## What the tree knows. The agent's sensing code writes `facts` before each tick (positions, line of sight, HP, hits);
## conditions read them and never write. Actions command the agent through `agent`, which changes only the agent's
## own state. `tick_id` counts tree ticks (the debug view uses it to show the active path).

var tick_id := 0
var facts := {}
var agent: Object


func get_fact(key: StringName, default: Variant = null) -> Variant:
	return facts.get(key, default)
