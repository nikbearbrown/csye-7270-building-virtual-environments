# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name ItemCodec  # Global class name: translation between items and plain data
extends RefCounted  # We only use its static functions, so there is no need to create one
## It copies an item (ItemInstance, together with what is inside it) into plain data (dictionaries, arrays, numbers, strings), or builds an item back from plain data.
## Who uses it: before changing maps, the host GameFlow copies the main character's gear and what is in the base boxes to the backend GearService (rule 6a: only plain data is handed to the backend),
## and after entering a map it builds the items back from the backend's plain data; GearService uses it to check a whole save when reading it (built in temporary variables, and if it fails the real data is not touched).
## The shape of the plain data: {"uid": unique ID, "id": item ID, "count": how many, "contents": [{"block", "x", "y", "rotated", "item": the plain data of the item inside}...]}.
## Numbers read back from JSON are all floats (the "data format" point of rule 1a), so when building items back we turn the integers back one by one; if it is not an integer (e.g. 3.5) it counts as bad data.


# ============================================================
# Constants
# ============================================================
const BAD := "bad_item"  # A reason of decode(): the shape of this data is wrong (a missing field, a wrong type, it does not fit in the cell it names, or a repeated unique ID)
const UNKNOWN := "unknown_item"  # A reason of decode(): the item catalog does not have this item ID (a kind of item was deleted later); the caller skips this one, warns once, and does not count the save as broken


# ============================================================
# Feature functions
# ============================================================
## GameFlow and GearService call this: it copies an item together with what is in it into plain data. The copy has no link to the item, so changing the copy does not change the item.
static func encode(item: ItemInstance) -> Dictionary:
	var contents: Array = []  # First we prepare what is inside
	for placement in item.get_placements():  # We look one by one at the records inside it
		contents.append({"block": placement.block, "x": placement.x, "y": placement.y, "rotated": placement.rotated, "item": encode(placement.item)})  # We note which cell it is in and whether it is rotated, and copy the item inside in the same way (layer by layer inward)
	return {"uid": item.uid, "id": String(item.data.id), "count": item.get_count(), "contents": contents}  # Then we hand over its own unique ID, item ID, count and what is inside


## GameFlow and GearService call this: it builds an item (together with what is in it) back from plain data.
## used_uids is "the unique IDs already seen this time": we record the numbers of this item and every item inside into it, and a repeat counts as bad data.
## It hands back {"item": the item} or {"reason": BAD / UNKNOWN}. When an item inside is not recognized, we skip that one, still build the outer one, and note in "skipped" how many were skipped.
static func decode(data: Variant, used_uids: Dictionary) -> Dictionary:
	if not data is Dictionary:  # If it is not a dictionary,
		return {"reason": BAD}  # bad data
	var uid: Variant = as_int(data.get("uid"))  # The unique ID, turned back into an integer
	var count: Variant = as_int(data.get("count"))  # The count, turned back into an integer
	var id: Variant = data.get("id")  # The item ID
	var contents: Variant = data.get("contents")  # What is inside
	if uid == null or uid < 1 or count == null or count < 1 or not id is String or not contents is Array:  # If any one is missing or of the wrong type,
		return {"reason": BAD}  # bad data
	if used_uids.has(uid):  # If this unique ID has been seen already,
		return {"reason": BAD}  # bad data: one item can only be in one place
	used_uids[uid] = true  # Note this number
	var item_data: ItemData = null  # The definition of this kind of item; first we assume it cannot be found
	if ItemCatalog.data_path(StringName(id)) != "":  # If it has a definition file (generated from the item spreadsheet, or a hand-written special item; if not, we do not ask the item catalog, so it does not report an error)
		item_data = ItemCatalog.get_data(StringName(id))  # We go and get it from the item catalog
	if item_data == null:  # If the item catalog does not have it,
		return {"reason": UNKNOWN}  # we tell the caller: skip this one
	if count > item_data.max_stack:  # If the count is more than one cell can stack,
		return {"reason": BAD}  # bad data
	var item := ItemInstance.new(uid, item_data, count)  # We create this item
	var skipped := 0  # How many inside were skipped because they were not recognized
	for entry: Variant in contents:  # Then we build back what is inside, one by one
		if not entry is Dictionary:  # If this entry is not a dictionary,
			return {"reason": BAD}  # bad data
		var block: Variant = as_int(entry.get("block"))  # Which block of grid
		var x: Variant = as_int(entry.get("x"))  # Which column the top-left corner is in
		var y: Variant = as_int(entry.get("y"))  # Which row the top-left corner is in
		var rotated: Variant = entry.get("rotated")  # Whether it is rotated
		if block == null or x == null or y == null or not rotated is bool:  # If the position is wrong,
			return {"reason": BAD}  # bad data
		var inner := decode(entry.get("item"), used_uids)  # We build back the one inside (layer by layer inward)
		if inner.get("reason", "") == UNKNOWN:  # If the one inside is not recognized,
			skipped += 1  # we skip it and note it
			continue
		if inner.has("reason"):  # If the one inside is broken,
			return inner  # the whole item counts as bad data
		skipped += int(inner.get("skipped", 0))  # The ones skipped inside the one inside count too
		if item.place(inner["item"], block, x, y, rotated) != ItemInstance.PLACE_OK:  # We put it back in its original cell through the container's fixed entry point (rule 4); if it cannot be put in (overlap, sticking out of the grid, tags not accepted),
			return {"reason": BAD}  # bad data
	return {"item": item, "skipped": skipped}  # It is built, and we hand it over


## GearService calls this when reading a save: the biggest unique ID in one item's data (including those inside it); after reading we hand it to the item catalog, so new numbers start after it.
static func max_uid(data: Dictionary) -> int:
	var biggest := int(data.get("uid", 0))  # First we look at its own number
	for entry: Dictionary in data.get("contents", []):  # Then we look at each one inside
		biggest = maxi(biggest, max_uid(entry.get("item", {})))  # Layer by layer inward, we look for the biggest
	return biggest  # We hand back the biggest number


## decode(), SaveStore and the backends call this when reading a save: it turns numbers read back from JSON into integers. If it is an integer (or an integer written as a float, e.g. 3.0) it hands back the integer; otherwise (3.5, a string, missing) it hands back null.
static func as_int(value: Variant) -> Variant:
	if value is int:  # If it was an integer to begin with,
		return value  # we hand it back as it is
	if value is float and is_finite(value) and value == floorf(value):  # An integer written as a float,
		return int(value)  # we turn it into an integer
	return null  # In all other cases it is not an integer
