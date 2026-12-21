# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name WorldItem  # Global class name: one item lying on the ground
extends Node3D  # Extends Node3D: it has a position in the world
## One item lying on the ground (backpack step 3, see game-map/inventory.md). It holds one specific item, an ItemInstance (it can be a schoolbag with things in it).
## It comes from two places: ones placed in the map (item_id filled in the inspector, and the item is created when the game starts), and ones the player throws on the ground from the backpack screen (the data entry makes them with spawn()).
## It can be picked up with F (decided by the user on 2026-12-18, like Tarkov): walk close and press F, the body asks it to interact(), and it asks the body's equipment slots to auto_store() it; if it is taken in, it disappears from the ground, and if it does not fit, it stays on the ground.
## When a stackable stack is only partly taken in (decided by the user on 2026-12-19), the rest stays on the ground and the count after the name changes with it (for example "Screw x3").
## The "Ground" in the right column of the backpack screen lists the WorldItems at the main character's feet (the data entry PlayerInventorySource finds them by the world_items group).
## The look is only a placeholder: a flat box sized by the item's size, with the name floating above it; when there is a model later, we just replace what is under Visual (rule 7).


# ============================================================
# Constants
# ============================================================
const GROUP := &"world_items"  # Items on the ground all join this group; the backpack screen's data entry looks here for "what is at the feet"
const SCENE_PATH := "res://items/world/world_item.tscn"  # The path of this scene itself; spawn() makes new ones from it
const PICK_UP_PROMPT := "UI_INTERACT_PICK_UP"  # The interaction prompt: "Pick up %s" (a translation key, see localization/ui_text.csv)
const NO_SPACE_PROMPT := "UI_INTERACT_NO_SPACE"  # The prompt when it does not fit on the body: "%s (no space)"
const COUNT_FORMAT := "%s ×%d"  # When a stack has more than 1, the count is written after the name, for example "Screw ×5" (with only 1 it is not written, the same as the backpack cells)
const PLACEHOLDER_CELL_METERS := 0.1  # How big each cell of the placeholder box is drawn (metres); the item spreadsheet says 1 cell = 0.1 metre
const PLACEHOLDER_THICKNESS := 0.04  # The thickness of the placeholder box (metres)


# ============================================================
# Exported variables (@export)
# ============================================================
@export var item_id: StringName = &""  # For an item placed in the map: fill in the ID from the item spreadsheet (for example screw_item), and one is created when the game starts; not needed for ones thrown out of the backpack
@export var pick_up_range: float = 1.2  # Feel value: how close one has to be to pick it up with F (metres, measured from the character's soles to the item)


# ============================================================
# Member variables
# ============================================================
var item: ItemInstance  # The specific item on the ground; once it is picked up, this node is deleted


# ============================================================
# Node references (@onready)
# ============================================================
@onready var _mesh: MeshInstance3D = $Visual/Mesh  # The placeholder flat box
@onready var _label: Label3D = $Visual/Label  # The name floating above it


# ============================================================
# Engine callbacks
# ============================================================
## Godot calls this once when it enters the scene tree and is ready: it registers as something that can be interacted with and as an item on the ground; for one placed in the map, it first creates the item; then it lays out the look by the item's size.
func _ready() -> void:
	add_to_group(Humanoid.INTERACTABLE_GROUP)  # First we register as something that can be interacted with by F, so the body can find it when it presses F
	add_to_group(GROUP)  # Then we register as an item on the ground, so the "Ground" of the backpack screen can list it
	if item == null and item_id != &"":  # If it was placed in the map (no item yet, but an ID was filled in),
		item = ItemCatalog.make_instance(item_id)  # we create one by ID, and the item catalog gives it a unique ID
	if item == null:  # If there is still no item (the ID was mistyped),
		push_error("%s has no item (item_id = %s)" % [name, item_id])  # we report an error so it can be fixed
		queue_free()  # We do not leave an empty shell on the ground
		return
	var box := BoxMesh.new()  # Then we make the placeholder flat box
	box.size = Vector3(maxi(item.data.width, 1) * PLACEHOLDER_CELL_METERS, PLACEHOLDER_THICKNESS, maxi(item.data.height, 1) * PLACEHOLDER_CELL_METERS)  # Width x thickness x length, worked out by how many cells the item takes
	_mesh.mesh = box  # We hand it to the look
	_mesh.position.y = PLACEHOLDER_THICKNESS / 2.0  # The bottom of the box sits on the ground
	refresh_label()  # The name (and the count) floats above, in the player's language


# ============================================================
# Feature functions
# ============================================================
## The backpack screen's data entry calls this when the player throws something on the ground: it makes one item on the ground under parent at position, holding the_item.
static func spawn(the_item: ItemInstance, parent: Node, position: Vector3) -> WorldItem:
	var node: WorldItem = (load(SCENE_PATH) as PackedScene).instantiate()  # We make one from the scene
	node.item = the_item  # First we hand the item to it; when _ready() sees there is already an item, it does not create one by ID again
	parent.add_child(node)  # We put it into the world; at this moment its _ready() runs, registering the groups and laying out the look
	node.global_position = position  # Place it at the feet
	return node  # We hand it to the caller


## The body calls this when it presses F, asking "can I pick you up?" (a query point, rule 3): the character has to be close enough to me. It only answers and changes nothing.
func can_interact(actor: Node3D) -> bool:
	return item != null and actor.global_position.distance_to(global_position) <= pick_up_range  # There is something, and it is close enough


## The body calls this after it has confirmed that interaction is possible and I am the nearest one: it asks the character's equipment slots to take me in (rule 4: only through auto_store()).
## If all is taken in, I disappear from the ground; if only part is taken in, the rest stays on the ground and the count after the name gets smaller; if it does not fit, nothing changes (the prompt already said "no space").
func interact(actor: Node3D) -> void:
	var result: StringName = actor.get_equipment().auto_store(item)  # We ask the equipment slots to take it in
	if result == HumanEquipment.EQUIP_OK:  # If all was taken in,
		take_away()  # this item now belongs to the character's body, so we delete the one on the ground
	elif result == HumanEquipment.PARTLY_STORED:  # If only part was taken in,
		refresh_label()  # there is less left on the ground, so we change the count


## _ready(), after F takes in only part, and after the backpack screen's data entry splits off or merges away part of this stack from the ground, call this: it changes the floating name to how it is now.
func refresh_label() -> void:
	_label.text = _display_name()  # The name, with the count after it when there is more than 1


## refresh_label() and get_interact_prompt() use it: the name shown to the player, in the player's language; when a stack has more than 1, "x count" is written after it.
func _display_name() -> String:
	var item_name := tr(item.data.display_name)  # First we translate the name
	return COUNT_FORMAT % [item_name, item.get_count()] if item.get_count() > 1 else item_name  # If there is more than 1, we add the count


## The player brain calls this every physics frame (when I am the nearest thing that can be interacted with): it hands back the words in the prompt, which the brain puts together as "F: Pick up Screw".
## We ask the character's equipment slots whether it fits (only asking, no change): if it does not fit we write "Screw (no space)", so one knows before pressing F that it cannot be picked up.
func get_interact_prompt(actor: Node3D) -> String:
	var item_name := _display_name()  # The item's name (with the count when there is more than 1), in the player's language
	if actor.get_equipment().find_store_spot(item).is_empty():  # If it fits nowhere on the body,
		return tr(NO_SPACE_PROMPT) % item_name  # we write "Screw (no space)"
	return tr(PICK_UP_PROMPT) % item_name  # Otherwise we write "Pick up Screw"


## The backpack screen's data entry calls this: it asks which item the one on the ground is.
func get_item() -> ItemInstance:
	return item  # We hand it out; changing it can still only go through the data entry's fixed procedure


## The backpack screen's data entry calls this after the player drags something from the ground into a cell, or uses a bandage from the ground: the item has been taken away, so the one on the ground is deleted.
func take_away() -> void:
	item = null  # We no longer hold it
	remove_from_group(GROUP)  # It no longer counts as an item on the ground right away, so this frame the "Ground" no longer lists it
	remove_from_group(Humanoid.INTERACTABLE_GROUP)  # And it can no longer be picked up with F
	queue_free()  # We delete ourselves when this frame ends
