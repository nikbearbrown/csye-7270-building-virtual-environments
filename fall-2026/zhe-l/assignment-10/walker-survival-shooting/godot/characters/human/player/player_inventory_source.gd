# ============================================================
# Class declaration: class name, parent class, what the whole script is for
# ============================================================
class_name PlayerInventorySource  # Global class name: the data entry point of the backpack software in the game
extends Node  # Extends Node: a node under the player brain, with no position and nothing displayed
## The data entry point of the backpack software in the game (host layer, player side), done the same way as Locke's LockeLockSource:
## the backpack software on the tablet cannot see the game world (rules 7b, 7c); what is worn on the body, what is in crates and on the ground, and the blood of each part are all asked from it;
## when the player drags things or uses a bandage in the backpack, the backpack software only hands the request to it, and it changes the real items (rule 4: only through place / take_out / equip / unequip / treat).
## When debugging, the backpack software uses the stand-in entry debug/inventory/debug_inventory_source.gd, which looks the same:
##   eight functions get_snapshot(), query_move(uid, where), request_move(uid, where), query_use(uid, part), request_use(uid, part),
##   query_split(uid, how many, where), request_split(uid, how many, where), request_quick_move(uid), and one signal, changed.
## Stacking (decided by the user on 2026-12-19): "where" can be {"kind": "stack", "uid": that stack}: merge into a stack of the same kind, and what does not fit stays where it was; splitting goes through request_split().
## Only plain data goes back and forth: the unique ID of an item, translation keys for names, sizes, positions; the backpack software never holds items, crates or bodies as objects.
## The right column (decided by the user on 2026-12-18): usually it is the "ground" (items on the ground within ground_radius of the feet); after pressing F to open a crate it is that crate, and walking out of the crate's range changes it back to the ground.
## In co-op: these requests will later be sent to the host (rule 6a), and the backpack software needs no change.


# ============================================================
# Constants
# ============================================================
const OK := ""  # The request succeeded (an empty string, like the "rows" of containers, equipment slots and health)
const NOT_FOUND := "not_found"  # No item with this unique ID can be found (maybe someone just took it)
const NO_TARGET := "no_target"  # The place to put it does not exist (for example that container is no longer nearby)
const TAKE_ONLY := "take_only"  # The place to put it is a crate that can only be taken from (the parts crate, decided by the user on 2026-12-21: the player cannot put things into it)
const PROBE_UID := 0  # The unique ID used by the temporary stack made only to ask "does it fit after splitting"; only on a real split does the item catalog issue a new number
## Health parts → part names handed to the backpack software (the backpack software does not know HumanHealth, it only knows these words)
const PART_IDS := {
	HumanHealth.Part.HEAD: "head",
	HumanHealth.Part.CHEST: "chest",
	HumanHealth.Part.ABDOMEN: "abdomen",
	HumanHealth.Part.UPPER_ARM_L: "upper_arm_l",
	HumanHealth.Part.UPPER_ARM_R: "upper_arm_r",
	HumanHealth.Part.FOREARM_L: "forearm_l",
	HumanHealth.Part.FOREARM_R: "forearm_r",
	HumanHealth.Part.THIGH_L: "thigh_l",
	HumanHealth.Part.THIGH_R: "thigh_r",
	HumanHealth.Part.CALF_L: "calf_l",
	HumanHealth.Part.CALF_R: "calf_r",
}


# ============================================================
# Signals
# ============================================================
signal changed  # What the backpack software wants to see has changed (things moved, picked up, things on the ground came near or went far, blood changed, a crate opened or closed); the backpack software listens to it and asks get_snapshot() again


# ============================================================
# Exported variables (@export)
# ============================================================
@export var actor: Humanoid  # The body of the character holding the tablet (the Player in the player scene)
@export var ground_radius: float = 1.5  # Feel parameter: how far (metres) from the feet an item on the ground still counts as "ground"
@export var drop_distance: float = 0.45  # Feel parameter: how far (metres) from the feet a thing thrown on the ground lands


# ============================================================
# Member variables
# ============================================================
var _box: StorageBox = null  # The crate the right column shows now; null = the right column is the ground. open_box() fills it, and walking out of range clears it
var _last_snapshot: Dictionary = {}  # What we last handed to the backpack software; every physics frame it is compared with the new one, and changed is sent only if they differ


# ============================================================
# Engine callbacks
# ============================================================
## Godot calls this every physics frame: if we walked out of the crate's range we change the right column back to the ground; if someone is listening, we check whether what we hand to the backpack software has changed, and send changed if it has.
## This way, however things change (picked up by pressing F, blood lost when hit, walking close to things on the ground), the backpack software will know.
func _physics_process(_delta: float) -> void:
	if actor == null:  # If the character is not wired up yet,
		return  # we do nothing
	if _box != null and (not is_instance_valid(_box) or not _box.can_interact(actor)):  # If the open crate is gone, or we walked out of its range,
		_close_box()  # close it, and the right column goes back to the ground
	if changed.get_connections().is_empty():  # If no backpack software is listening (the backpack has never been opened),
		return  # no need to compute
	var snapshot := get_snapshot()  # Work out how things look now
	if snapshot != _last_snapshot:  # If it is different from what we handed out last time,
		_last_snapshot = snapshot  # note this one
		changed.emit()  # Tell the backpack software to draw again


# ============================================================
# Feature functions: called by the host
# ============================================================
## The player brain calls this after pressing F to open a crate: the right column changes to show this crate.
func open_box(box: StorageBox) -> void:
	_box = box  # Note the crate; from then on the right column of get_snapshot() is it
	_announce()  # Tell the backpack software at once


## The player brain calls this when the tablet is put away: if the open one is a take-only crate (the parts crate) we close it, and the base map will see whether it is empty (decided by the user on 2026-12-21: check once when the tablet is put down).
## An ordinary crate is not closed: when the tablet is raised again, the right column is still it (same as before).
func tablet_put_down() -> void:
	if _box != null and is_instance_valid(_box) and _box.take_only:  # If what is open is a take-only crate,
		_close_box()  # close it
		_announce()  # Tell the backpack software: the right column has changed back to the ground


# ============================================================
# Feature functions: the five called by the backpack software
# ============================================================
## Called when the backpack software opens and when it receives changed: hand back how things look now, all plain data (dictionaries, arrays, numbers, words).
## {"slots": [{"slot": slot name, "item": item or null}…], "side": {"kind": "ground", "items": [items…]} or {"kind": "box", "item": the crate},
##  "health": {"dead": whether dead, "parts": [{"id": part name, "hp": how much is left, "max": the most, "bleeding": whether bleeding}…]}}
## Each item is a dictionary written by _describe(): unique ID, translation key for the name, width and height, the slots it can be worn in, the medical effect, and for those that can hold things, their grid and what is inside.
func get_snapshot() -> Dictionary:
	var equipment := actor.get_equipment()  # The equipment slots on the body
	var slots: Array = []  # Middle column: four slots, in the order of SLOTS (vest, belt, backpack, safe box)
	for slot in HumanEquipment.SLOTS:  # We look at the slots one by one
		var worn := equipment.get_equipped(slot)  # Which item this slot wears
		slots.append({"slot": String(slot), "item": _describe(worn) if worn != null else null})  # If nothing is worn it is null
	var side: Dictionary  # Right column
	if _box != null:  # If a crate is open,
		side = {"kind": "box", "item": _describe(_box.get_container())}  # the right column is the crate and its grid
	else:  # Otherwise it is the ground,
		var ground: Array = []  # The items on the ground near the feet
		for node in _ground_items():  # We write them in one by one
			ground.append(_describe(node.get_item()))
		side = {"kind": "ground", "items": ground}
	var health := actor.get_health()  # The health on the body
	var parts: Array = []  # The 11 parts
	for part: HumanHealth.Part in HumanHealth.Part.values():  # We look at them one by one in the order of the health
		parts.append({"id": PART_IDS[part], "hp": health.get_hp(part), "max": health.get_max_hp(part), "bleeding": health.is_bleeding(part)})
	return {"slots": slots, "side": side, "health": {"dead": health.is_dead(), "parts": parts}}


## A query point (rule 3): the backpack software calls this when dragging something past a place, asking "can uid be put at target", used to paint that cell green or red.
## It only answers: we really try to move it there and immediately put it back as it was, so the result is exactly the same as really putting it. It returns OK or the reason it cannot.
## target is {"kind": "grid", "owner": the container's unique ID, "block", "x", "y", "rotated"}, {"kind": "slot", "slot": slot name}, {"kind": "ground"}
## or {"kind": "stack", "uid": the unique ID of a stack of the same kind} (merge).
func query_move(uid: int, target: Dictionary) -> String:
	return _move(uid, target, false)  # Try it, leave nothing behind


## The fixed flow that changes state (rule 4): the backpack software calls this on release, putting uid at target. If it cannot, nothing changes and the reason is returned.
func request_move(uid: int, target: Dictionary) -> String:
	return _move(uid, target, true)  # Try it, and keep it if it works


## A query point: the backpack software calls this when dragging a medical item past a part on the health page, asking "can uid be used on the part part_id". It only answers.
func query_use(uid: int, part_id: String) -> String:
	return _use(uid, part_id, false)  # Only ask


## The fixed flow that changes state: the backpack software calls this when a medical item is dropped on a part: use up this one and treat this part by its medical effect (only stopping bleeding for now).
func request_use(uid: int, part_id: String) -> String:
	return _use(uid, part_id, true)  # Really use it


## A query point: the backpack software calls this when dragging a stack past a place while holding Shift, asking "can amount be split off the stack uid and put at target", used for painting. It only answers.
## target is like in query_move(), but it can only be a grid, a stack of the same kind, or the ground (decided by the user on 2026-12-19).
func query_split(uid: int, amount: int, target: Dictionary) -> String:
	return _split(uid, amount, target, false)  # Only ask


## The fixed flow that changes state (rule 4): the backpack software calls this after OK is pressed in the split panel: split amount off the stack uid and put it at target.
## When merged into a stack of the same kind, what does not fit goes back into the original stack. If it cannot be done nothing changes and the reason is returned.
func request_split(uid: int, amount: int, target: Dictionary) -> String:
	return _split(uid, amount, target, true)  # Really split


## The fixed flow that changes state: called when an item is Ctrl + left-clicked in the backpack software (decided by the user on 2026-12-18).
## An item on the body → moved to the right column: if a crate is open it goes into the crate's first free spot, and if no crate is open it is thrown at the feet; an item of the right column (in the crate, on the ground) → taken onto the body like pressing F.
func request_quick_move(uid: int) -> String:
	var from := _locate(uid)  # First we find where this item is
	if from.is_empty():  # If we cannot find it,
		return NOT_FOUND  # we cannot do it
	var item: ItemInstance = from["item"]  # The item to move
	if not _is_on_body(item):  # If it is in the right column (in the crate or on the ground),
		return _quick_store(from)  # take it onto the body
	if _box == null:  # Otherwise it is on the body: if no crate is open,
		return request_move(uid, {"kind": "ground"})  # throw it at the feet
	_detach(from)  # If a crate is open, we first take it out, so we can ask the crate where it fits
	var spot := _box.get_container().find_free_spot(item)  # Ask the crate for the first free spot (first without rotating, then rotated 90°)
	_reattach(from)  # After asking, put it back as it was
	if spot.is_empty():  # If it does not fit in the crate,
		return String(HumanEquipment.NO_SPACE)  # nothing changes, and we tell the backpack software it does not fit
	return request_move(uid, {"kind": "grid", "owner": _box.get_container().uid, "block": spot["block"], "x": spot["x"], "y": spot["y"], "rotated": spot["rotated"]})  # Put it in that free spot


# ============================================================
# Feature functions: for internal use
# ============================================================
## Called by query_move() and request_move(): first take this one out of where it was, then put it at target;
## if we are only asking (commit is false), or it cannot be put in, we put it back where it was. Only when it is really placed do we handle the node on the ground (delete it or create a new one).
func _move(uid: int, target: Dictionary, commit: bool) -> String:
	var from := _locate(uid)  # First we find where this item is now
	if from.is_empty():  # If we cannot find it,
		return NOT_FOUND  # nothing can be done
	var kind: String = target.get("kind", "")  # What kind of place to put it in
	if kind == "stack":  # If it is put onto a stack of the same kind,
		if _in_take_only_box(_locate(int(target.get("uid", 0))).get("container")):  # if that stack is in a take-only crate,
			return TAKE_ONLY  # merging into it is not allowed
		return _merge(from, int(target.get("uid", 0)), commit)  # Go through merging
	if kind == "ground" and from["where"] == "ground":  # If it was on the ground already and is put back on the ground,
		return OK  # nothing needs to change
	var owner: ItemInstance = null  # The container to put it in
	if kind == "grid":  # If it is put into a grid,
		owner = _find_container(int(target.get("owner", 0)))  # first we find that container (before taking it out: when what is dragged is the container itself, it can no longer be found after it is taken out)
		if owner == null:  # If we cannot find it,
			return NO_TARGET  # it cannot be put
		if _in_take_only_box(owner):  # If it is a take-only crate (or inside one),
			return TAKE_ONLY  # putting things into it is not allowed
	var item: ItemInstance = from["item"]  # The item to move
	_detach(from)  # Then we take it out of where it was
	var reason := _attach(item, target, owner)  # Then we try to put it in the new place
	if reason != OK or not commit:  # If it cannot be put in, or we are only asking,
		if reason == OK:  # if it was put in but we are only asking,
			_undo_attach(item, target, owner)  # first take it out of the new place
		_reattach(from)  # then put it back where it was
		return reason  # Return the result
	if from["where"] == "ground":  # It is really placed: if it was taken from the ground,
		(from["node"] as WorldItem).take_away()  # delete that node on the ground
	if kind == "ground":  # If it is thrown on the ground,
		WorldItem.spawn(item, actor.get_parent(), _drop_position())  # create an item on the ground at the feet, with this item in it (what it holds goes along too)
	_announce()  # Tell the backpack software at once
	return OK


## Called by _move() when putting onto a stack of the same kind: merge the from stack as far as possible into the stack whose unique ID is stack_uid. If only asking, we only ask can_merge().
## If everything is merged, from is taken away from where it was; what does not fit stays where it was and does not move (decided by the user on 2026-12-19).
func _merge(from: Dictionary, stack_uid: int, commit: bool) -> String:
	var to := _locate(stack_uid)  # Find the stack to merge into
	if to.is_empty():  # If we cannot find it,
		return NO_TARGET  # we cannot merge
	var item: ItemInstance = from["item"]  # The stack being dragged
	var stack: ItemInstance = to["item"]  # The stack to merge into
	if not commit:  # If we are only asking,
		return String(stack.can_merge(item))  # return the query point's answer, nothing changes
	var reason := String(stack.merge_from(item))  # Really merge: as much as can be merged
	if reason != OK:  # If it cannot be merged (full, different kinds, cannot stack),
		return reason  # nothing changed, and we return the reason
	if item.get_count() == 0:  # If it was all merged in,
		_detach(from)  # take the emptied stack away from where it was
		if from["where"] == "ground":  # If it is on the ground,
			(from["node"] as WorldItem).take_away()  # delete that node on the ground
	elif from["where"] == "ground":  # If some are left and it is on the ground,
		(from["node"] as WorldItem).refresh_label()  # change the count floating on the ground
	_announce()  # Tell the backpack software
	return OK


## Called by query_split() and request_split(): split amount off the stack uid and put it at target.
## First we ask whether the stack itself can be split (can_split), then with a temporary stack (unique ID PROBE_UID) we ask whether the target accepts it; if only asking, we stop here.
## A real split: split a new stack off the original stack (the item catalog issues a new number), and put it into a grid, merge it into a stack (what does not fit goes back to the original stack), or throw it on the ground.
func _split(uid: int, amount: int, target: Dictionary, commit: bool) -> String:
	var from := _locate(uid)  # First we find where this stack is
	if from.is_empty():  # If we cannot find it,
		return NOT_FOUND
	var item: ItemInstance = from["item"]  # The stack to split
	var reason := String(item.can_split(amount))  # First we ask whether it can split off this many
	if reason != OK:  # If not (cannot stack, wrong count),
		return reason
	var probe := ItemInstance.new(PROBE_UID, item.data, amount)  # A temporary stack, with the same size and kind as the one really split off, used to ask whether the target accepts it
	var kind: String = target.get("kind", "")  # What kind of place to put it in
	var owner: ItemInstance = null  # The container when put into a grid
	var stack: ItemInstance = null  # The stack to merge into when merging
	match kind:  # Look at where it goes:
		"grid":  # A grid,
			owner = _find_container(int(target.get("owner", 0)))  # find that container
			if owner == null:
				return NO_TARGET
			if _in_take_only_box(owner):  # A take-only crate does not accept split-off pieces
				return TAKE_ONLY
			reason = String(owner.can_place(probe, int(target.get("block", -1)), int(target.get("x", 0)), int(target.get("y", 0)), bool(target.get("rotated", false))))  # Ask whether the container accepts it
		"stack":  # A stack of the same kind,
			var to := _locate(int(target.get("uid", 0)))  # find it
			if to.is_empty():
				return NO_TARGET
			stack = to["item"]
			if _in_take_only_box(to.get("container")):  # If that stack is in a take-only crate,
				return TAKE_ONLY  # merging into it is not allowed
			reason = String(ItemInstance.SAME_STACK) if stack == item else String(stack.can_merge(probe))  # Splitting off and merging back into itself is meaningless; otherwise we ask whether it accepts
		"ground":  # The ground,
			reason = OK  # The ground accepts everything
		_:  # Slots, the health page and such places,
			return NO_TARGET  # a split-off piece cannot be put there
	if reason != OK or not commit:  # If it cannot, or we are only asking,
		return reason  # nothing changes
	var piece := item.split_off(amount, ItemCatalog.issue_uid())  # A real split: split off a new stack and issue a new unique ID
	match kind:  # Then we place it:
		"grid":
			owner.place(piece, int(target.get("block", -1)), int(target.get("x", 0)), int(target.get("y", 0)), bool(target.get("rotated", false)))  # Put it in that cell (we just asked, so it must fit)
		"stack":
			stack.merge_from(piece)  # Merge into that stack
			if piece.get_count() > 0:  # What does not fit,
				item.merge_from(piece)  # goes back into the original stack (just split off, so it must merge back)
		"ground":
			WorldItem.spawn(piece, actor.get_parent(), _drop_position())  # Throw it at the feet, as a separate pile (decided by the user: stacks on the ground are each their own)
	if from["where"] == "ground":  # If the original stack was on the ground,
		(from["node"] as WorldItem).refresh_label()  # change the count floating on the ground
	_announce()  # Tell the backpack software
	return OK


## Called by _physics_process() (walked out of range, crate gone) and tablet_put_down(): close the open crate, change the right column back to the ground, then tell the crate it was closed (a take-only crate lets the base map see whether it is empty).
func _close_box() -> void:
	var old := _box  # Note the crate that was open
	_box = null  # The right column changes back to the ground
	if is_instance_valid(old):  # If the crate is still there,
		old.notify_closed()  # tell it: it was closed


## Called by _move() and _split() (a query point): whether container is the open take-only crate, or is inside it. If so the player cannot put things in. It only answers.
func _in_take_only_box(container: Variant) -> bool:
	if _box == null or not _box.take_only or not container is ItemInstance:  # No crate open, an ordinary crate open, or not putting into a container,
		return false  # we do not block
	var box_item := _box.get_container()  # The item of the take-only crate
	return container == box_item or not _locate_in(box_item, (container as ItemInstance).uid).is_empty()  # It is that one, or it is inside it


## Called by request_quick_move() when an item of the right column was clicked: take it onto the body like pressing F (wear it if it can be worn, first fill up stacks of the same kind, then look for a free spot).
## All taken: it is taken away from where it was; only part taken: the rest is put back; none taken: nothing changes.
func _quick_store(from: Dictionary) -> String:
	var item: ItemInstance = from["item"]  # The item to take
	_detach(from)  # First take it out of where it was (auto_store only takes things that have no place to stay)
	var result := actor.get_equipment().auto_store(item)  # Ask the equipment slots to take it
	if result == HumanEquipment.EQUIP_OK:  # If everything was taken,
		if from["where"] == "ground":  # if it is on the ground,
			(from["node"] as WorldItem).take_away()  # delete that node on the ground
		_announce()
		return OK
	_reattach(from)  # Otherwise, the rest (or the whole item) is put back where it was
	if from["where"] == "ground":  # If it is on the ground,
		(from["node"] as WorldItem).refresh_label()  # the count may have changed
	if result == HumanEquipment.PARTLY_STORED:  # If part was taken,
		_announce()  # things changed, so we tell the backpack software
	return String(result)  # Return the result: partly / does not fit


## Called by request_quick_move(): ask whether item is on the body (worn in a slot, or inside worn equipment, searching layer by layer inward).
func _is_on_body(item: ItemInstance) -> bool:
	var equipment := actor.get_equipment()  # The equipment slots on the body
	for slot in HumanEquipment.SLOTS:  # We look at the slots one by one
		var worn := equipment.get_equipped(slot)  # The item worn in this slot
		if worn != null and (worn == item or worn.contains(item)):  # If it is this one, or it is inside it,
			return true  # it is on the body
	return false  # Not on the body: it is in a crate or on the ground


## Called by query_use() and request_use(): ask the health whether it can be used (a query point); if really used, first take this one out and throw it away (used up), then ask the health to treat.
func _use(uid: int, part_id: String, commit: bool) -> String:
	var part: int = PART_IDS.find_key(part_id) if PART_IDS.values().has(part_id) else -1  # Change the part name back to the health's part
	if part < 0:  # If we do not know this part,
		return NO_TARGET  # it cannot be used
	var from := _locate(uid)  # Find this item
	if from.is_empty():  # If we cannot find it,
		return NOT_FOUND  # it cannot be used
	var item: ItemInstance = from["item"]  # The item to use
	var health := actor.get_health()  # The health
	var reason := String(health.can_treat(item.data.medical_effect, part))  # First we ask the health whether it works (not a medical item, the part is not bleeding, the person is dead: none of these work)
	if reason != OK or not commit:  # If it does not work, or we are only asking,
		return reason  # return the result, nothing changes
	_detach(from)  # A real use: first take this one out, and it is used up (nobody holds it any more)
	if from["where"] == "ground":  # If it was on the ground,
		(from["node"] as WorldItem).take_away()  # delete that node on the ground
	health.treat(item.data.medical_effect, part)  # Then we ask the health to treat this part by the effect
	_announce()  # Tell the backpack software
	return OK


## Called by _move() and _use(): find where an item is by unique ID. We search in the order body → crate → ground, and also search layer by layer inside bags.
## Returns {"item": item, "where": "slot"/"grid"/"ground", …position}; if not found it returns an empty dictionary.
func _locate(uid: int) -> Dictionary:
	var equipment := actor.get_equipment()  # The equipment slots on the body
	for slot in HumanEquipment.SLOTS:  # First we look at the four slots
		var worn := equipment.get_equipped(slot)  # The item worn in this slot
		if worn == null:  # If nothing is worn,
			continue  # look at the next one
		if worn.uid == uid:  # If it is this one,
			return {"item": worn, "where": "slot", "slot": slot}  # it is worn in this slot
		var inside := _locate_in(worn, uid)  # Otherwise we look inside it
		if not inside.is_empty():  # If it is inside,
			return inside  # hand out the position
	if _box != null:  # Then we look at the open crate
		var in_box := _locate_in(_box.get_container(), uid)  # Inside the crate
		if not in_box.is_empty():  # If it is inside,
			return in_box
	for node in _ground_items():  # Last we look at the ground near the feet
		var thing := node.get_item()  # This item on the ground
		if thing.uid == uid:  # If it is this one,
			return {"item": thing, "where": "ground", "node": node}  # it is on the ground, and we note which node it is
		var in_thing := _locate_in(thing, uid)  # Also search inside bags on the ground
		if not in_thing.is_empty():
			return in_thing
	return {}  # None of them


## Called by _locate(): find in container the item whose unique ID is uid, also searching inside small bags it holds.
func _locate_in(container: ItemInstance, uid: int) -> Dictionary:
	for placement in container.get_placements():  # We look at the records inside it one by one
		if placement.item.uid == uid:  # If it is this one,
			return {"item": placement.item, "where": "grid", "container": container, "block": placement.block, "x": placement.x, "y": placement.y, "rotated": placement.rotated}  # note which cell of which container it is in, and whether it is rotated
		if placement.item.data.is_container():  # If this item can hold things too,
			var inside := _locate_in(placement.item, uid)  # we search inside it again
			if not inside.is_empty():
				return inside
	return {}  # Not inside


## Called by _move(): find a container that can hold things by unique ID: one worn on the body, the open crate, or a small bag inside them.
func _find_container(uid: int) -> ItemInstance:
	var equipment := actor.get_equipment()  # The equipment slots on the body
	for slot in HumanEquipment.SLOTS:  # First we look at what is worn
		var worn := equipment.get_equipped(slot)
		if worn != null and worn.uid == uid:  # If it is this one,
			return worn
	if _box != null and _box.get_container().uid == uid:  # Then we look at the open crate
		return _box.get_container()
	var found := _locate(uid)  # Last we see whether it is a small bag placed somewhere
	if not found.is_empty() and (found["item"] as ItemInstance).data.is_container():  # If we found it and it can hold things,
		return found["item"]
	return null  # There is no such container


## Called by _move() and _use(): take an item out of the place from says (for one on the ground we do not touch the node yet, and delete it once it is really placed).
func _detach(from: Dictionary) -> void:
	match from["where"]:  # See where it was:
		"slot":  # Worn in a slot,
			actor.get_equipment().unequip(from["slot"])  # take it off
		"grid":  # In some container,
			(from["container"] as ItemInstance).take_out(from["item"])  # take it out


## Called by _move(): put the item that was taken out back as it was in the place from says (it was just freed, so it must fit back).
func _reattach(from: Dictionary) -> void:
	match from["where"]:  # See where it was:
		"slot":  # Worn in a slot,
			actor.get_equipment().equip(from["slot"], from["item"])  # wear it again
		"grid":  # In some container,
			(from["container"] as ItemInstance).place(from["item"], from["block"], from["x"], from["y"], from["rotated"])  # put it back in the same cell, with the same direction


## Called by _move(): try to put item at target. Returns OK or the reason given by the container or equipment slot. Throwing on the ground always works (creating the real node is done only after it is settled).
func _attach(item: ItemInstance, target: Dictionary, owner: ItemInstance) -> String:
	match target.get("kind", ""):  # See what kind of place to put it in:
		"grid":  # Put into a grid,
			return owner.place(item, int(target.get("block", -1)), int(target.get("x", 0)), int(target.get("y", 0)), bool(target.get("rotated", false)))  # ask that container to place it
		"slot":  # Worn in a slot,
			return actor.get_equipment().equip(StringName(target.get("slot", "")), item)  # ask the equipment slot to wear it
		"ground":  # Thrown on the ground,
			return OK  # the ground accepts everything
	return NO_TARGET  # A place we do not know


## Called by _move() when "only asking": take out again the thing that was just tried at target.
func _undo_attach(item: ItemInstance, target: Dictionary, owner: ItemInstance) -> void:
	match target.get("kind", ""):  # See where it was just put:
		"grid":  # In a grid,
			owner.take_out(item)  # take it out
		"slot":  # On a slot,
			actor.get_equipment().unequip(StringName(target.get("slot", "")))  # take it off


## Called by get_snapshot() and _locate(): the items on the ground within ground_radius of the feet, sorted by unique ID (the same order every time, so the backpack software's list does not jump around).
func _ground_items() -> Array[WorldItem]:
	var result: Array[WorldItem] = []  # Start from empty
	for node in get_tree().get_nodes_in_group(WorldItem.GROUP):  # We look at every item on the ground
		var world_item := node as WorldItem
		if world_item.get_item() != null and world_item.global_position.distance_to(actor.global_position) <= ground_radius:  # If it is still there, and near the feet,
			result.append(world_item)  # take it in
	result.sort_custom(func(a: WorldItem, b: WorldItem) -> bool: return a.get_item().uid < b.get_item().uid)  # Sort by unique ID
	return result


## Called by _move() when throwing things: work out where to throw. For each more thing on the ground we turn an angle around the feet, so they are not piled together.
func _drop_position() -> Vector3:
	var angle := _ground_items().size() * 1.1  # Turn an angle (radians) by how many things are already near the feet
	return actor.global_position + Vector3(sin(angle), 0.0, cos(angle)) * drop_distance  # A point on the circle around the feet


## Called by get_snapshot(): write one item as plain data for the backpack software. For one that can hold things, we write its grid and what is inside too (what is inside is also such a dictionary).
func _describe(item: ItemInstance) -> Dictionary:
	var info := {  # The item itself
		"uid": item.uid,  # Unique ID: the backpack software reports this when it asks to move it
		"id": String(item.data.id),  # Which kind it is (item ID): when the backpack software drags a stack past another stack, it uses this to see whether they are the same kind
		"name": item.data.display_name,  # The translation key of the name, translated by the backpack software itself
		"description": item.data.description,  # The translation key of the description (empty = not written yet), used by the info panel
		"count": item.get_count(),  # How many are in this stack: shown at the bottom right of the cell (not shown for 1)
		"max_stack": item.data.max_stack,  # How many fit in one cell at most: only above 1 can it stack
		"weight": item.get_total_weight(),  # How heavy in total (count × weight of one, plus what is held inside), used by the info panel
		"w": item.data.width,  # Width when not rotated
		"h": item.data.height,  # Height when not rotated
		"equip_slot": String(item.data.equip_slot),  # Which slot it can be worn in (empty = cannot be worn)
		"medical": String(item.data.medical_effect),  # The medical effect (empty = not a medical item)
		"blocks": [],  # Its grids
	}
	for block: GridBlockData in item.data.grid:  # Each grid block
		info["blocks"].append({"w": block.width, "h": block.height, "x": block.layout_x, "y": block.layout_y, "items": []})
	for placement in item.get_placements():  # Then we put what is inside into the block it is in
		info["blocks"][placement.block]["items"].append({"item": _describe(placement.item), "x": placement.x, "y": placement.y, "rotated": placement.rotated})
	for block in info["blocks"]:  # The items in each block are sorted by unique ID, the same order every time
		block["items"].sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["item"]["uid"] < b["item"]["uid"])
	return info


## Called after things are moved, used up, or a crate is opened: note the new look at once and tell the backpack software (without waiting for the next physics frame).
func _announce() -> void:
	_last_snapshot = get_snapshot()  # Note how it looks this time, so the next physics frame will not send it once more
	changed.emit()  # Tell the backpack software to draw again
