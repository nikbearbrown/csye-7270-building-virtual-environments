class_name BTSequence
extends BTComposite
## Runs its children in order. Stops at the first FAILURE (and answers FAILURE); answers RUNNING while a child is
## still running, and remembers that child, so the next tick resumes there instead of starting again from child 0
## (starting over would restart a running action every tick). SUCCESS when every child has succeeded.

## The child to tick first on the next tick: 0, or the child that answered RUNNING.
var running_index := 0


func _tick(bb: Blackboard) -> Status:
	var i := running_index
	while i < children.size():
		var s := children[i].tick(bb)
		if s == Status.RUNNING:
			running_index = i
			return Status.RUNNING
		if s == Status.FAILURE:
			running_index = 0
			return Status.FAILURE
		i += 1
	running_index = 0
	return Status.SUCCESS


func reset() -> void:
	running_index = 0
	super()
