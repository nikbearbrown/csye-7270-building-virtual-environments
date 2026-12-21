# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name BaseMap  # Global class name: the root node of the base map
extends WorldMap  # It is a map too: numbering the locks and telling GameFlow "the map is ready" both follow WorldMap
## The base (Assignment 10 brief, section 1, decided by the user on 2026-12-20): it is the subway station subway_base_layout, the main character always spawns in the SouthRight tunnel, and walking into the SouthLeft tunnel and pressing F sorties.
## The extra things done here: it places the furniture recorded by the backend GearService one piece at a time (a box that can hold things is filled again with what was put into it last round);
## in the base, pressing B builds new furniture (BuildController is a child of this map), and what is built is also placed from here.
## When furniture is taken apart, a parts crate appears on the spot (decided by the user on 2026-12-21): it takes 1 x 1 metre of floor (at 0.5 metre per cell that is 2 x 2 cells), holds the returned parts, and things can only be taken out of it; when the player closes it and it is empty, it is deleted.
## When the map is changed these nodes are all deleted; before leaving, GameFlow hands what is in the furniture, boxes and parts crates back to the backend (get_boxes()).


# ============================================================
# Constants
# ============================================================
const PARTS_BOX_ITEM := &"parts_box"  # The ID of the parts crate item (a hand-written special item, items/inventory/special/parts_box.tres)
const PARTS_ROOT_NAME := "PartsBoxes"  # The parts crates are all placed under this node (kept apart from furniture: it is not furniture, and taking apart will not pick it)
const SCALE_REFERENCE_PATH := ^"Layout/Visual/PlayerScaleReference"  # The static main-character reference placed in the subway station layout (only for seeing the size in the editor); we delete it when the game starts, so a second main character does not stand in the base


# ============================================================
# Exported variables (@export)
# ============================================================
@export var parts_box_size := Vector3(1.0, 1.0, 1.0)  # How big the parts crate is (metres): it takes 2 x 2 cells (0.5 metre per cell), and the user said on 2026-12-21 to make a cube first
@export var parts_box_color := Color(0.45, 0.42, 0.38)  # The placeholder colour of the parts crate (grey-brown, until a model replaces it later)


# ============================================================
# Member variables
# ============================================================
var _boxes: Dictionary[String, StorageBox] = {}  # The boxes placed in the base (parts crates included): name -> box node; GameFlow takes them from get_boxes() before leaving the base and before saving, and hands what is inside to the backend; building also takes materials from these boxes
var _parts_root: Node3D  # The parts crates are all placed under it; _ready() creates it


# ============================================================
# Node references
# ============================================================
@onready var _furniture_root: Node3D = $Furniture  # The built furniture is all placed under this node


# ============================================================
# Engine callbacks
# ============================================================
## Godot calls this once after all the children of the map are ready: it deletes the static reference, places the furniture the backend has recorded, and then does what WorldMap does (numbering the locks, telling GameFlow the map is ready).
## The furniture has to be placed before we tell GameFlow: GameFlow saves right away after coming back from an extraction, and by then the boxes must already exist.
func _ready() -> void:
	var reference := get_node_or_null(SCALE_REFERENCE_PATH)  # First we look for the static reference
	if reference != null:  # If there is one,
		reference.free()  # we delete it
	for piece: Dictionary in Autoloads.gear_service().get_furniture():  # Then each piece of furniture the backend has recorded
		spawn_piece(piece)  # we place it
	_parts_root = Node3D.new()  # Then we prepare the node for the parts crates
	_parts_root.name = PARTS_ROOT_NAME  # We give it a name so it is easy to find
	add_child(_parts_root)  # Put it into the map
	for entry: Dictionary in Autoloads.gear_service().get_parts_boxes():  # Each parts crate the backend has recorded
		spawn_parts_box(entry)  # we place it and fill in the parts inside
	super()  # Finally we do what WorldMap does


# ============================================================
# Feature functions
# ============================================================
## _ready() and BuildController (after one is built) call this: following one furniture record from the backend ({"key", "recipe", "x", "y", "z", "turns"}) it places the piece and hands back the placed node; if the recipe cannot be found it hands back null.
## A placed piece of furniture = the model (Visual) + a collision box as big as the model (it blocks people, rule 7: look and collision are kept apart); one that can hold things also gets a StorageBox, filled with what the backend has stored.
func spawn_piece(piece: Dictionary) -> Node3D:
	var recipe := BuildRecipeData.find(StringName(piece["recipe"]))  # First we find its recipe
	if recipe == null or recipe.scene == null:  # If it cannot be found (it was already skipped when loading the save, and this is only a safeguard),
		return null  # it cannot be placed
	var key: String = piece["key"]  # Its name
	var root := Node3D.new()  # The root of this piece of furniture
	root.name = key  # We use the furniture's name as the node name, so it is easy to find
	root.position = Vector3(piece["x"], piece["y"], piece["z"])  # Put it at the recorded position
	root.rotation.y = piece["turns"] * PI * 0.5  # Turn it by the recorded number of 90 degrees
	var model: Node3D = recipe.scene.instantiate()  # The model
	model.name = "Visual"  # The look is all under Visual (rule 7)
	root.add_child(model)  # The model goes into this piece of furniture
	var size := measure_model(model)  # We measure how big the model is
	var body := StaticBody3D.new()  # The collision that blocks people
	body.collision_layer = PhysicsLayers.WORLD  # On the "World" layer: the character is blocked when walking, and bullets and lines of sight are blocked too
	body.collision_mask = 0  # It does not move itself, so it need not collide with anything else
	var shape := CollisionShape3D.new()  # The collision shape node
	var box_shape := BoxShape3D.new()  # A box shape
	box_shape.size = size.size  # As big as the model
	shape.shape = box_shape  # Use this box
	shape.position = size.get_center()  # Put it in the middle of the model
	body.add_child(shape)  # The shape goes into the collision body
	root.add_child(body)  # The collision body goes into this piece of furniture
	if recipe.box_item_id != &"":  # If it is a box that can hold things,
		var box := StorageBox.new()  # we add a box
		box.name = "StorageBox"  # The node name
		box.item_id = recipe.box_item_id  # Which kind of box it is
		box.position = Vector3(size.get_center().x, 0.0, size.get_center().z)  # Put it in the middle of the bottom of the box: how close one has to be to open it is measured from here
		root.add_child(box)  # The box goes into this piece of furniture
		_boxes[key] = box  # We note it, for GameFlow to take when leaving
	_furniture_root.add_child(root)  # We place it in the map (at this moment the box's _ready() creates an empty box)
	if _boxes.has(key):  # If it is a box,
		var saved: Dictionary = Autoloads.gear_service().get_box(key)  # What the backend has recorded inside
		if not saved.is_empty():  # If something was recorded,
			var decoded := ItemCodec.decode(saved, {})  # we build the box item back (it was already checked when loading the save, so it cannot be broken)
			if decoded.has("item"):  # If it was built,
				_boxes[key].use_container(decoded["item"])  # we swap in the backend's copy
	return root  # We hand back the placed furniture


## _ready() and BuildController (after a piece of furniture is taken apart) call this: following one backend record ({"key", "x", "y", "z"}) it places a parts crate and hands back its box node.
## Look = a cube (Visual, a placeholder) + a collision box of the same size; the box StorageBox can only be taken from (take_only) and is filled with the parts the backend has stored; when the player closes it, _on_parts_box_closed() sees whether it is empty.
func spawn_parts_box(entry: Dictionary) -> StorageBox:
	var key: String = entry["key"]  # Its name
	var root := Node3D.new()  # The root of this crate
	root.name = key  # We use the name as the node name, so it is easy to find
	root.position = Vector3(entry["x"], entry["y"], entry["z"])  # Put it at the recorded position (the middle of the bottom)
	var mesh := MeshInstance3D.new()  # The look: a cube
	mesh.name = "Visual"  # The look is all under Visual (rule 7)
	var cube := BoxMesh.new()  # The cube mesh
	cube.size = parts_box_size  # As big as set
	var material := StandardMaterial3D.new()  # The placeholder colour
	material.albedo_color = parts_box_color  # Painted in the set colour
	cube.material = material  # The cube uses this colour
	mesh.mesh = cube  # The look node draws this cube
	mesh.position.y = parts_box_size.y * 0.5  # The cube's centre is raised by half, so its bottom sits on the ground
	root.add_child(mesh)  # The look goes into the crate
	var body := StaticBody3D.new()  # The collision that blocks people
	body.collision_layer = PhysicsLayers.WORLD  # On the "World" layer like furniture: it blocks people and also counts as an obstacle when building furniture
	body.collision_mask = 0  # It does not move itself
	var shape := CollisionShape3D.new()  # The collision shape node
	var box_shape := BoxShape3D.new()  # A box shape
	box_shape.size = parts_box_size  # As big as the look
	shape.shape = box_shape  # Use this box
	shape.position.y = parts_box_size.y * 0.5  # Lined up with the look
	body.add_child(shape)  # The shape goes into the collision body
	root.add_child(body)  # The collision body goes into the crate
	var box := StorageBox.new()  # The box that can be opened
	box.name = "StorageBox"  # The node name
	box.item_id = PARTS_BOX_ITEM  # It is the parts crate
	box.take_only = true  # Things can only be taken out
	root.add_child(box)  # The box sits in the middle of the bottom: how close one has to be to open it is measured from here
	_parts_root.add_child(root)  # We place it in the map (at this moment the box's _ready() creates an empty parts crate)
	var saved: Dictionary = Autoloads.gear_service().get_box(key)  # The parts the backend has recorded inside
	if not saved.is_empty():  # If something was recorded,
		var decoded := ItemCodec.decode(saved, {})  # we build the parts crate item back
		if decoded.has("item"):  # If it was built,
			box.use_container(decoded["item"])  # we swap in the backend's copy
	box.closed.connect(_on_parts_box_closed.bind(key))  # When the player closes it, we go and see whether it is empty
	_boxes[key] = box  # We note it: when GameFlow saves it hands the parts inside to the backend, and building can use the parts inside
	return box  # We hand back the box; BuildController puts the returned parts into it


## The parts crate's closed signal calls this (connected in spawn_parts_box()): when the player puts the tablet down or walks out of range, if the crate is empty it is deleted, and the backend also removes its record (decided by the user on 2026-12-21).
func _on_parts_box_closed(box: StorageBox, key: String) -> void:
	if not box.is_empty():  # If there are still parts inside,
		return  # we keep it, and it stays there
	Autoloads.gear_service().remove_parts_box(key)  # We ask the backend to remove its record
	_boxes.erase(key)  # It no longer counts as a base box
	box.get_parent().queue_free()  # We delete the whole parts crate (at the end of this frame)


## BuildController's taking apart and the tests call this: it hands back all the parts crates in the base (name -> box node).
func get_parts_boxes() -> Dictionary[String, StorageBox]:
	var result: Dictionary[String, StorageBox] = {}  # We prepare a table
	for key: String in _boxes:  # Each box
		if _boxes[key].take_only:  # We only want the parts crates
			result[key] = _boxes[key]  # Name -> box
	return result  # We hand it out


## BuildController calls this when it takes apart a piece of furniture: it deletes this piece from the map (with its box). If there is no such piece it does nothing.
func remove_piece(key: String) -> void:
	var piece := _furniture_root.get_node_or_null(NodePath(key))  # The node of this piece of furniture (the node name is the furniture's name)
	if piece != null:  # If there is one,
		piece.queue_free()  # we delete it (at the end of this frame)
	_boxes.erase(key)  # If it was a box, it no longer counts as a base box


## BuildController calls this when taking apart: it hands back all the built furniture nodes in the base (furniture name -> node), used to find the one in front of the main character.
func get_pieces() -> Dictionary[String, Node3D]:
	var result: Dictionary[String, Node3D] = {}  # We prepare a table
	for child: Node in _furniture_root.get_children():  # Each piece
		if not child.is_queued_for_deletion():  # Ones that are already going to be deleted do not count
			result[String(child.name)] = child  # Name -> node
	return result


## GameFlow calls this before leaving the base and before saving: it hands back all the boxes in the base (furniture name -> box node).
func get_boxes() -> Dictionary[String, StorageBox]:
	return _boxes.duplicate()  # We hand out a copy of the table (the nodes are still the same nodes)


## spawn_piece() and BuildController (making the ghost, checking whether it can be placed) call this: it measures how big a model is, and hands back a box that wraps all its meshes (relative to the model's own origin).
static func measure_model(model: Node3D) -> AABB:
	var result := AABB()  # At first it is empty
	var found := false  # No mesh found yet
	var stack: Array = [[model, Transform3D.IDENTITY]]  # The nodes to look at and their position relative to the model; we look layer by layer inward
	while not stack.is_empty():  # While there are nodes not yet looked at, we keep looking
		var entry: Array = stack.pop_back()  # Take one out
		var node: Node = entry[0]  # This node
		var to_model: Transform3D = entry[1]  # Its position relative to the model
		if node is MeshInstance3D and node.mesh != null:  # If it is a mesh,
			var box: AABB = to_model * node.mesh.get_aabb()  # Its size converted into the model's coordinates
			result = box if not found else result.merge(box)  # Merge it into the total box
			found = true  # Note that a mesh has been found
		for child: Node in node.get_children():  # Then we look at its children
			if child is Node3D:  # Only 3D nodes have a position
				stack.append([child, to_model * child.transform])  # The child's position relative to the model = its own x the child's
	return result  # We hand back the total box
