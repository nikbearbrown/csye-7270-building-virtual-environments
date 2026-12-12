class_name BTSequence
extends BTComposite
## Exercise 1: write _tick() (BTNode.tick() records the answer for you and calls it).
## A Sequence runs its children in order, stops at the first FAILURE, and returns RUNNING while a child is still
## running. Check: tests/ex1_sequence.gd.


func _tick(_bb: Blackboard) -> Status:
	# Stub: answers SUCCESS without ticking any child. Replace it.
	return Status.SUCCESS
