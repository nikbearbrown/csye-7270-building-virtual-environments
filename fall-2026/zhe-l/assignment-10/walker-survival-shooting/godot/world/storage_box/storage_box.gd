# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name StorageBox  # Global class name: a storage crate that can be opened
extends Node3D  # Extends Node3D: it has a position in the world
## A storage crate that can be opened (backpack step 3, see game-map/inventory.md): it hangs under the crate model in the map, and holds the crate as an item (the small_box and big_box in the "containers" sheet of the item table, with cells).
## At the start we put a few things into the crate by start_items (for tests, not a design).
## F opens it (decided by the user on 2026-12-18): the body asks it to interact() (it changes nothing itself), then emits interacted; when the player brain hears that, it raises the tablet in one hand and opens the backpack, and the right column shows this crate.
## When we walk out of open_range, the right column of the backpack screen turns back to the ground (the data entry PlayerInventorySource asks can_interact() every physics frame).
## What is inside the crate can be changed only through the crate item's place() / take_out() (rule 4), and the backpack screen does that through the data entry.
## A take-only crate (take_only): the parts crate that appears when we dismantle furniture (decided by the user on 2026-12-21). The player can only take things out and cannot put things in; when it is closed (the tablet is put down, or we walk out of range) it emits closed, and the base map deletes it once it sees it is empty.


# ============================================================
# Constants
# ============================================================
const OPEN_PROMPT := "UI_INTERACT_OPEN"  # The interaction prompt: "Open %s" (a translation key, see localization/ui_text.csv)


# ============================================================
# Signals
# ============================================================
signal closed(box: StorageBox)  # The player closed this crate (put the tablet down, or walked out of range); only take-only crates emit it. The base map listens to it, and deletes the crate once it is empty


# ============================================================
# Exported variables (@export)
# ============================================================
@export var item_id: StringName = &""  # Which kind of crate this is: fill in an ID from the "containers" sheet of the item table (small_box, big_box)
@export var start_items: Array[StringName] = []  # What we put into the crate at the start (item IDs, one each), put into the first free spot in order; only a test prop
@export var open_range: float = 1.4  # A feel parameter: how close we must be to press F to open it (in metres, measured from the character's soles to this node)
@export var take_only := false  # Whether it is a crate we can only take things out of (the parts crate); the backpack's data entry looks at it and does not let the player put things in


# ============================================================
# Member variables
# ============================================================
var _container: ItemInstance  # The crate as an item (with cells), holding what is in the crate; created by _ready()


# ============================================================
# Engine callbacks
# ============================================================
## Godot calls this once when it has entered the scene tree and is ready: we register as something we can interact with, create the crate item, and put the starting things into it.
func _ready() -> void:
	add_to_group(Humanoid.INTERACTABLE_GROUP)  # First we register as something we can press F on
	_container = ItemCatalog.make_instance(item_id)  # Then we create the crate item by its ID
	if _container == null:  # If the ID was written wrong,
		push_error("%s: item_id (%s) not found" % [name, item_id])  # we report an error, so it is easy to fix
		return
	for id in start_items:  # Then we put the starting things in one by one
		var thing := ItemCatalog.make_instance(id)  # Create one
		if thing == null:  # If the ID was written wrong,
			continue  # we skip this one (the item catalog has already reported the error)
		var spot := _container.find_free_spot(thing)  # Find the first free spot
		if spot.is_empty():  # If it no longer fits,
			push_warning("%s cannot fit %s" % [name, id])  # we give a reminder
			continue  # skip
		_container.place(thing, spot["block"], spot["x"], spot["y"], spot["rotated"])  # Put it in


# ============================================================
# Feature functions
# ============================================================
## Called when the body presses F, and every physics frame by the backpack screen's data entry, to ask "can this character open me?" (a query point): only if it is close enough. It only answers.
func can_interact(actor: Node3D) -> bool:
	return _container != null and actor.global_position.distance_to(global_position) <= open_range  # The crate exists and we are close enough


## Called after the body has confirmed it can interact and that I am the nearest one. Opening the crate does not change game state (the things stay in the crate), so we do nothing;
## the body goes on to emit interacted, and the player brain raises the tablet on this machine's screen and opens the backpack, and the right column shows me.
func interact(_actor: Node3D) -> void:
	pass  # Opening is only a matter of this machine's screen, done by the player brain


## Called every physics frame by the player brain (when I am the nearest interactable nearby): hands back the text on the prompt, and the brain builds "F: Open Small crate".
func get_interact_prompt(_actor: Node3D) -> String:
	return tr(OPEN_PROMPT) % tr(_container.data.display_name)  # Writes "Open Small crate"


## Called by the base map BaseMap after it has placed a built crate into the base: what is in the crate is replaced by the copy the backend keeps (what was put in during the last round).
## Called only just after placing, before anyone has opened it; what is handed in must be the same kind of crate, otherwise we do not replace it and hand back false.
func use_container(container: ItemInstance) -> bool:
	if container == null or (_container != null and container.data.id != _container.data.id):  # If what was handed in is empty, or not the same kind of crate,
		return false  # we do not replace it
	_container = container  # In other cases, what is in the crate is the backend's copy; from then on what get_container() hands out is that
	return true  # We tell the caller: replaced


## Called by the backpack's data entry when the player closes this crate (puts the tablet down, or walks out of range): a take-only crate emits closed, so the base map can check whether it is empty; an ordinary crate does nothing.
func notify_closed() -> void:
	if take_only:  # If it is a take-only crate,
		closed.emit(self)  # we tell the base map: the player closed me


## Called by the base map when the crate is closed (a query point): is there nothing left in the crate? It only answers.
func is_empty() -> bool:
	return _container == null or _container.get_placements().is_empty()  # Either there is no crate item, or there is nothing inside


## Called by the backpack screen's data entry: gets the crate item, to draw its cells, put things in and take things out (only through its place() / take_out()).
func get_container() -> ItemInstance:
	return _container  # Hand out the crate item
