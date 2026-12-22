class_name BTComposite
extends BTNode
## A node with children. Sequence and Selector decide which child runs.

var children: Array[BTNode] = []


func _init(node_name := "", kids: Array[BTNode] = []) -> void:
	super(node_name)
	children = kids


func get_children() -> Array[BTNode]:
	return children


func reset() -> void:
	for c in children:
		c.reset()
