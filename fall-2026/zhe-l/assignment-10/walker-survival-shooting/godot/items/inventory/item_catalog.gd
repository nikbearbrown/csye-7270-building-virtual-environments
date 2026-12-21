# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name ItemCatalog  # Global class name: the item catalog
extends RefCounted  # We only use its static functions, so there is no need to create one
## The item catalog: in the game, looking up "the definition of this kind of item" by item ID and creating "one specific item" both come here (code rule 2: definition vs instance).
## The definitions are items/inventory/data/<lower-case ID>.tres, generated from the item spreadsheet by the conversion script tools/convert_items.py;
## besides these there are a few special items that are not in the item spreadsheet, written by hand in items/inventory/special/ (for example the parts crate parts_box that appears when furniture is taken apart, decided by the user on 2026-12-21: it is not a container and does not go into the containers sheet).
## Creating items and splitting a stack both get their unique IDs from here (issue_uid()); for now it is single-player, and later in co-op the host will hand out the numbers (rule 6a), changing only the one place issue_uid().
## Who uses it: the world items WorldItem and the boxes StorageBox create the items they hold when they start; the tests use it too.


# ============================================================
# Constants
# ============================================================
const DATA_DIR := "res://items/inventory/data/"  # The folder where the conversion script writes the .tres files
const SPECIAL_DIR := "res://items/inventory/special/"  # Hand-written special items (not in the item spreadsheet, the conversion script does not touch this folder)


# ============================================================
# Member variables (static: there is only one for the whole game)
# ============================================================
static var _next_uid := 1  # The unique ID of the next new item; it goes up by one each time one is handed out, so it never repeats
static var _cache: Dictionary[StringName, ItemData] = {}  # The definitions already read: ID -> definition; each kind of item reads its file only once


# ============================================================
# Feature functions
# ============================================================
## World items, boxes and tests call this when they want the definition of a kind of item by ID. If the ID is not found, it hands back null.
static func get_data(id: StringName) -> ItemData:
	if _cache.has(id):  # If we have read it already,
		return _cache[id]  # we hand it over directly
	var path := data_path(id)  # Otherwise we work out its file (generated from the item spreadsheet, or a hand-written special item)
	if path == "":  # If neither place has this file (the ID was mistyped, or it was deleted from the sheet),
		push_error("The item catalog has no %s" % id)  # we report an error in the output panel so it can be fixed
		return null  # We hand back null
	var data := load(path) as ItemData  # Read it in
	_cache[id] = data  # Remember it so next time we use it directly
	return data  # Hand it to the caller


## get_data() and ItemCodec (which first asks whether such an item exists when reading a save) call this: it hands back where the definition file of this kind of item is; first we look for one generated from the item spreadsheet, then a hand-written special item, and if neither exists we hand back an empty string. It only answers and reports no error.
static func data_path(id: StringName) -> String:
	var file_name := String(id).to_lower() + ".tres"  # The file name uses the lower-case ID (the same as the conversion script)
	for folder: String in [DATA_DIR, SPECIAL_DIR]:  # First we look at the one generated from the item spreadsheet, then the hand-written one
		if ResourceLoader.exists(folder + file_name):  # If it is here,
			return folder + file_name  # we hand back its path
	return ""  # Neither place has it


## World items and boxes call this when they start: it creates one specific item by ID and gives it a new unique ID. If the ID is not found, it hands back null.
## count is how many are in this stack, and if not given it is 1 (an item that cannot stack is 1 whatever is written).
static func make_instance(id: StringName, count := 1) -> ItemInstance:
	var data := get_data(id)  # First we find the definition of this kind of item
	if data == null:  # If we cannot find it,
		return null  # we cannot create it
	return ItemInstance.new(issue_uid(), data, count)  # Then we create one (a stack of count), give it a new unique ID, and hand it to the caller


## make_instance() and the data entry call this when they split a stack: it hands out a new unique ID. It goes up by one each time, so it never repeats.
static func issue_uid() -> int:
	var uid := _next_uid  # We take out the next number that has not been handed out
	_next_uid += 1  # The number goes up, so the next one handed out will not repeat it
	return uid  # Hand it to the caller


## The backend GearService calls this after reading a save: the items in the save have already used the numbers up to used_uid, and we let the next number start after it, so new items do not collide with numbers in the save.
## It only moves up and never back (a number already handed out cannot be handed out again).
static func ensure_uid_above(used_uid: int) -> void:
	_next_uid = maxi(_next_uid, used_uid + 1)  # If the largest number in the save is bigger than our next number, we carry on after it; otherwise nothing changes
