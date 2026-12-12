class_name BTCondition
extends BTNode
## A leaf that asks a question of the blackboard: SUCCESS if `test` returns true, FAILURE otherwise. It only reads;
## it never changes the game or the agent. Never RUNNING.

## func(bb: Blackboard) -> bool
var test: Callable


func _init(node_name := "", test_fn := Callable()) -> void:
	super(node_name)
	test = test_fn


func _tick(bb: Blackboard) -> Status:
	return Status.SUCCESS if test.call(bb) else Status.FAILURE
