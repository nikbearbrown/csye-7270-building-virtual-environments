# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name HumanEquipment  # Global class name: the equipment-slot component of a humanoid body
extends Node  # It only records who wears what in which slot and needs no position, so it is a plain node
## The equipment-slot component of a humanoid body (architecture rule 7a: a small component attached to the body, like Health). The protagonist uses it, and later human enemies use the same body and the same component.
## Four slots: rig, belt, backpack, safe box (GDD 9.1); each slot wears one item that can hold things; which slot an item can be worn in is written in its definition, ItemData.equip_slot.
## Wearing goes only through equip(), taking off goes only through unequip() (rule 4); before wearing we ask can_equip() (the query point of rule 3).
## The things inside a piece of equipment that is taken off stay inside (like Tarkov); where it goes after being taken off (on the ground, in a crate) is decided by the backpack screen's data entry PlayerInventorySource.
## Picking up things from the ground with F goes through auto_store() (decided by the user on 2026-12-18, like Tarkov): if it is equipment and its slot is empty, it is worn directly; in all other cases we look for the first free spot in the order rig -> belt -> backpack, and never put it in the safe box.
## Stackable things (decided by the user on 2026-12-19): first, in the same order, top up the not-yet-full stack of the same kind that we are carrying, then look for free spots for what remains; whatever does not fit stays on the ground.
## The weight carried is worked out by get_carried_weight(): the equipment in the four slots together with what is inside, the safe box included; the tablet in the hand is not in a slot and does not count.
## Who uses it: the world item WorldItem on the ground (picked up with F), the backpack screen's data entry PlayerInventorySource (dragging around), and tests.
## Not done yet: the safe box's death rule. Changing equipment stays "take off first, then wear" (decided by the user on 2026-12-18).


# ============================================================
# Constants
# ============================================================
const SLOT_RIG := &"rig"  # The rig slot
const SLOT_BELT := &"belt"  # The belt slot (belt, waist wrap)
const SLOT_BACKPACK := &"backpack"  # The backpack slot
const SLOT_SAFE_BOX := &"safe_box"  # The safe box slot
const SLOTS: Array[StringName] = [SLOT_RIG, SLOT_BELT, SLOT_BACKPACK, SLOT_SAFE_BOX]  # The list of the four slots, defined only once in the whole game; the order is later the top-to-bottom order of the middle column of the backpack screen

## The reasons it cannot be worn. can_equip() and equip() return one of them; later the screen shows a hint by it
const EQUIP_OK := &""  # It can be worn
const NO_SUCH_SLOT := &"no_such_slot"  # There is no such slot (the name was misspelled)
const WRONG_SLOT := &"wrong_slot"  # This item is not worn in this slot, for example wearing a rig into the backpack slot, or wearing a screw on the body
const SLOT_TAKEN := &"slot_taken"  # This slot already wears other equipment, which must be taken off first
const NO_SPACE := &"no_space"  # When picking something up, there is nowhere on the body to put it (auto_store() hands it back)
const PARTLY_STORED := &"partly_stored"  # When picking up a stackable pile, only part of it was taken, and the rest is still where it was (auto_store() hands it back)
## The order of looking for free spots when picking things up with F (decided by the user on 2026-12-18): rig -> belt -> backpack; the safe box is not filled automatically
const STORE_ORDER: Array[StringName] = [SLOT_RIG, SLOT_BELT, SLOT_BACKPACK]


# ============================================================
# Member variables
# ============================================================
var _worn: Dictionary[StringName, ItemInstance] = {}  # Which item each slot wears right now; slots that wear nothing are not in it. Only equip() / unequip() change it


# ============================================================
# Feature functions
# ============================================================
## Query point (rule 3): later the backpack screen calls this when equipment is dragged onto a slot, and picking up equipment calls it when it wants to wear it directly; it asks "is it OK to wear item in slot".
## It only answers and changes nothing. It returns EQUIP_OK for yes; for no it returns one of the reasons in the constants above, or ItemInstance.ALREADY_PLACED.
func can_equip(slot: StringName, item: ItemInstance) -> StringName:
	if not slot in SLOTS:  # If there is no such slot,
		return NO_SUCH_SLOT  # it cannot be worn
	if item.data.equip_slot != slot:  # If this item's definition says it is not worn in this slot,
		return WRONG_SLOT  # it cannot be worn
	if _worn.has(slot):  # If this slot already wears one,
		return SLOT_TAKEN  # it must be taken off first
	if item.is_placed():  # If this item is sitting in some container, or is already worn in another slot,
		return ItemInstance.ALREADY_PLACED  # it must be taken out first, so one item is never in two places at once (the same reason as containers use)
	return EQUIP_OK  # All conditions passed, it can be worn


## Fixed function that changes state (rule 4): later the backpack screen calls this on release, and picking up equipment calls it, to wear item in slot.
## It first checks with can_equip(); if not allowed it changes nothing and hands the reason back; if allowed it records that this slot wears it.
func equip(slot: StringName, item: ItemInstance) -> StringName:
	var reason := can_equip(slot, item)  # We first ask the query point whether it is allowed
	if reason != EQUIP_OK:  # If not,
		return reason  # we change nothing and hand the reason to the caller (later the screen shows a hint with it)
	_worn[slot] = item  # In all other cases, we record that this slot wears this item; after that this row of the backpack screen's middle column shows its grid
	item.set_placed(true)  # And mark that it now has a place to stay; after that it cannot be put into a container or worn in another slot until it is taken off
	return EQUIP_OK  # Tell the caller it is worn


## Fixed function that changes state: later the backpack screen calls this when equipment is dragged away or thrown on the ground, to take off the equipment in slot and hand it out.
## The things loaded inside go along with it. If the slot was empty to begin with, or there is no such slot, it returns null.
func unequip(slot: StringName) -> ItemInstance:
	if not _worn.has(slot):  # If this slot wears nothing (or there is no such slot at all),
		return null  # there is nothing to take off
	var item: ItemInstance = _worn[slot]  # We first find the one being worn
	_worn.erase(slot)  # Empty this slot; after that this row of the backpack screen's middle column is empty on the left and shows no grid on the right
	item.set_placed(false)  # Mark that it has no place to stay now, and the caller goes on to put it on the ground or in another container
	return item  # Hand the equipment that was taken off to the caller


## Later the backpack screen calls this when drawing the middle column, and picking things up calls it when looking for a place to put them: ask which item slot wears right now. If it wears nothing it returns null.
func get_equipped(slot: StringName) -> ItemInstance:
	return _worn.get(slot)  # If there is one, hand it out; if not, it is null


## Query point (rule 3): before picking something up with F, and when the player brain writes the interaction hint, this is called to ask "where on my body does item go". It only answers and changes nothing.
## The rules (decided by the user on 2026-12-18, like Tarkov): if it is equipment and its slot is empty, wear it; a stackable thing first looks for a not-yet-full stack of the same kind on the body (decided by the user on 2026-12-19);
## in all other cases we look for the first free spot in the order rig -> belt -> backpack (the safe box is not filled automatically).
## It hands back {"slot": slot name} (wear), {"stack": that stack} (merge in) or {"container": that equipment, "block", "x", "y", "rotated"} (put in); if nowhere works it hands back an empty dictionary.
func find_store_spot(item: ItemInstance) -> Dictionary:
	if item.data.equip_slot != &"" and can_equip(item.data.equip_slot, item) == EQUIP_OK:  # If it can be worn and that slot is empty,
		return {"slot": item.data.equip_slot}  # we wear it directly
	if item.data.is_stackable():  # If it is stackable, we first look, in the order rig -> belt -> backpack, for a not-yet-full stack of the same kind
		for slot in STORE_ORDER:  # Look slot by slot
			var worn := get_equipped(slot)  # Which item this slot wears
			var stack := worn.find_stack_for(item) if worn != null else null  # Ask whether it has a stack inside that this can merge into
			if stack != null:  # If there is,
				return {"stack": stack}  # merge into it first
	for slot in STORE_ORDER:  # In all other cases, we look in the order rig -> belt -> backpack
		var worn := get_equipped(slot)  # Which item this slot wears
		if worn == null:  # If it wears nothing,
			continue  # look at the next slot
		var spot := worn.find_free_spot(item)  # Ask where inside this equipment it fits
		if not spot.is_empty():  # If it fits,
			spot["container"] = worn  # record which equipment it goes into
			return spot  # and put it here
	return {}  # There is nowhere on the body to put it


## Fixed function that changes state (rule 4): when picking up something from the ground with F, the world item WorldItem on the ground calls this; when Ctrl + clicking something in the right column of the backpack screen, the data entry calls it too. It stores item on my body.
## We use find_store_spot() again and again to find places: if something is left after merging into a stack of the same kind, we keep looking, until everything is stored or nowhere is left.
## If everything is stored it returns EQUIP_OK; if only part was stored it returns PARTLY_STORED (the rest is still in item); if none was stored it returns NO_SPACE (nothing changed).
## When everything merges into other stacks, item becomes 0 pieces: the caller must take it away from where it was.
func auto_store(item: ItemInstance) -> StringName:
	var stored_any := false  # Whether anything was stored this time (merging into another stack counts too)
	while true:  # We keep looking until everything is stored or nothing fits; each merge either fills that stack or uses up item, so it must stop
		var spot := find_store_spot(item)  # First look for a place
		if spot.is_empty():  # If nowhere fits,
			return PARTLY_STORED if stored_any else NO_SPACE  # if some was stored we say "partly", if none was stored we say it does not fit (the thing stays on the ground)
		if spot.has("stack"):  # If it merges into a stack already on the body,
			(spot["stack"] as ItemInstance).merge_from(item)  # merge as much as can be merged
			stored_any = true  # Record that some was stored
			if item.get_count() == 0:  # If all of it merged in,
				return EQUIP_OK  # everything is stored
			continue  # In all other cases some is left, so we go on looking for the next stack or free spot
		if spot.has("slot"):  # If it is to be worn,
			return equip(spot["slot"], item)  # we wear it
		var container: ItemInstance = spot["container"]  # In all other cases, it goes into some piece of equipment
		return container.place(item, spot["block"], spot["x"], spot["y"], spot["rotated"])  # The whole remaining pile goes into the spot that was found (PLACE_OK and EQUIP_OK are both empty strings)
	return NO_SPACE  # We never get here; it is written so every path has a return value


## Central calculation (rule 3): later the load (walk and run speed, load level) and the backpack screen's weight bar call this to ask "how heavy is what I carry" (kilograms). Read-only.
## Decided by the user on 2026-12-18: the equipment in the four slots together with the things inside all count, the safe box included; the tablet in the hand is not in a slot and does not count.
func get_carried_weight() -> float:
	var total := 0.0  # We start adding from 0
	for slot in SLOTS:  # We look slot by slot (rig, belt, backpack, safe box)
		var worn := get_equipped(slot)  # Which item this slot wears
		if worn != null:  # If it wears one,
			total += worn.get_total_weight()  # add its total weight together with what is inside
	return total  # Hand out the weight carried
