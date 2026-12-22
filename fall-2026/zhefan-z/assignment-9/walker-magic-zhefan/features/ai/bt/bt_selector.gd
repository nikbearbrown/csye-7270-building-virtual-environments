class_name BTSelector
extends BTComposite
## Tries its children in priority order, every tick, and answers with the first that does not fail; the children
## after it are not ticked. If every child fails, FAILURE.
## It remembers which child answered last tick (the active branch). When a different child answers this tick, a
## higher priority has taken over (or the active branch has ended), so the old branch is reset: an action it was
## running is abandoned, not resumed later. This is what makes an interrupt (the great wolf's stagger) cancel the lunge.

## The child that did not fail on the last tick, or -1.
var active_index := -1


func _tick(bb: Blackboard) -> Status:
	for i in children.size():
		var s := children[i].tick(bb)
		if s != Status.FAILURE:
			if active_index != -1 and active_index != i:
				children[active_index].reset()
			active_index = i
			return s
	if active_index != -1:
		children[active_index].reset()
		active_index = -1
	return Status.FAILURE


func reset() -> void:
	active_index = -1
	super()
