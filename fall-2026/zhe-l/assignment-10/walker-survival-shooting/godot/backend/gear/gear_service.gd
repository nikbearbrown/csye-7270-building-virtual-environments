# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
extends Node  # The backend module that is autoloaded, named GearService; there is only one in the whole game
## The "gear and base" part of the backend (rule 6a: backend = everything outside a raid): what the main character wears, what is in the base boxes, and the furniture built in the base.
## When the map changes, the main character's body is deleted and created again, and the items on the body would be lost with it; so before leaving a map, the host GameFlow copies them into plain data and hands them to this module (settle_*),
## and in the new map it takes the plain data back from here and builds the items again (get_*). Only plain data (dictionaries, arrays, numbers, strings) is stored here, no nodes and no ItemInstance.
## Save: three files, each looking after one thing (brief 3.1, decided by the user on 2026-12-20): backpack.json (on the body), base_boxes.json (boxes), base_furniture.json (furniture).
## The parts crate that appears when furniture is taken apart (decided by the user on 2026-12-21): where it is is recorded in parts_boxes in base_furniture.json, and the parts inside it are recorded in base_boxes.json like those of a box; it is not furniture and cannot be taken apart, and once it is emptied it is removed.
## When reading a save we first check the whole data in temporary variables and only swap it in after it passes (brief 3.4); the unique IDs of items must not repeat across the three files together.
## Who uses it: the host GameFlow (map change, save, load), the base map BaseMap (placing furniture and boxes), the BuildController (registering new furniture), and the tests.


# ============================================================
# Constants
# ============================================================
const SAVE_VERSION := 2  # The version number of these three saves; add 1 whenever the shape of the save changes (on 2026-12-21 the parts crate was added, making it 2; a version 1 save has no parts crate and is read as usual)
const LOAD_OK := ""  # The result for each file in load_save_data(): read fine (or there was no such file to begin with)
const LOAD_BAD := "bad_save"  # The result for each file in load_save_data(): the content is wrong, this file is treated as "corrupt", and GameFlow renames it and keeps it
const LOADOUT_KEY := "slots"  # The field in backpack.json that holds "slot -> item"
const BOXES_KEY := "boxes"  # The field in base_boxes.json that holds "box -> items"
const FURNITURE_KEY := "pieces"  # The field in base_furniture.json that holds the furniture list
const NEXT_NUMBER_KEY := "next_number"  # The "number of the next piece of furniture" in base_furniture.json
const FURNITURE_KEY_PREFIX := "built_"  # The start of a new piece of furniture's name; the number follows: built_1, built_2 ..., and its box uses this same name in base_boxes.json too
const PARTS_BOXES_KEY := "parts_boxes"  # The field in base_furniture.json that holds the list of parts crates
const PARTS_KEY_PREFIX := "parts_"  # The start of a parts crate's name, followed by a number (it shares the numbering with furniture, so names never repeat)
const QUARTER_TURNS := 4  # Furniture can only face four directions (0, 90, 180, 270 degrees)


# ============================================================
# Member variables: state used inside the script (a leading underscore = used only inside this script)
# ============================================================
var _loadout: Dictionary = {}  # What the main character is wearing: slot name (string) -> the plain data of that piece of gear (in the shape ItemCodec uses). Only settle_loadout() and loading a save replace it
var _boxes: Dictionary = {}  # What is in each base box: the box's name -> the plain data of the box item. Only settle_box() and loading a save change it
var _furniture: Array = []  # The furniture built in the base: one dictionary per piece {"key", "recipe", "x", "y", "z", "turns"}. Only add_furniture() and loading a save change it
var _next_furniture_number := 1  # The number the next piece of furniture (or parts crate) gets; it only goes up, and numbers of deleted ones are not reused
var _parts_boxes: Array = []  # The parts crates in the base: one dictionary each {"key", "x", "y", "z"}. Only add_parts_box(), remove_parts_box() and loading a save change it


# ============================================================
# Feature functions: handover when the map changes
# ============================================================
## A new game (no save) and the tests call this: it clears all three things, as if playing for the first time.
func reset() -> void:
	_loadout = {}  # Nothing is worn on the body
	_boxes = {}  # The boxes are all empty
	_furniture = []  # No furniture has been built in the base
	_parts_boxes = []  # And no parts crates either
	_next_furniture_number = 1  # Furniture numbering starts from 1


## The host GameFlow calls this after it has put the main character into a map: it hands back what the main character should be wearing (slot name -> a copy of the plain data), and GameFlow uses ItemCodec to build the items again and put them on.
func get_loadout() -> Dictionary:
	return _loadout.duplicate(true)  # We hand over a copy: changing it outside cannot reach here


## The host GameFlow calls this before leaving a map (sortie, extraction) and before saving: what the main character is wearing now, replacing the old one as a whole.
## loadout is "slot name -> plain data copied out by ItemCodec.encode()", and empty slots are not put in.
func settle_loadout(loadout: Dictionary) -> void:
	_loadout = loadout.duplicate(true)  # We keep a copy of our own, so however it is changed outside it can never touch it


## The base map BaseMap calls this when placing a box: it hands back what is in this box (a copy of the box item's plain data), and if it was never recorded it hands back an empty dictionary (a newly built box is empty).
func get_box(key: String) -> Dictionary:
	return _boxes.get(key, {}).duplicate(true)  # Hand over a copy


## The host GameFlow calls this before leaving the base and before saving: it records what a box holds now, replacing the old one.
func settle_box(key: String, box_data: Dictionary) -> void:
	_boxes[key] = box_data.duplicate(true)  # Keep a copy of our own


## The base map BaseMap calls this when placing furniture: it hands back all the furniture built in the base (copies), one dictionary per piece.
func get_furniture() -> Array:
	return _furniture.duplicate(true)  # Hand over a copy


## The BuildController calls this after it puts down a piece of furniture: it registers a new piece (recipe ID, where it is, how many 90-degree turns) and hands back its name.
## Whether it can be placed and whether the materials are enough are asked first by BuildController (the rule 3 query points are there), and here we only register.
func add_furniture(recipe_id: StringName, place: Vector3, turns: int) -> String:
	var key := FURNITURE_KEY_PREFIX + str(_next_furniture_number)  # First we give it a new name
	_next_furniture_number += 1  # The number goes up, so the next piece will not have the same name
	_furniture.append({"key": key, "recipe": String(recipe_id), "x": place.x, "y": place.y, "z": place.z, "turns": posmod(turns, QUARTER_TURNS)})  # Then we record this piece of furniture; saving and placing furniture when we go back to the base both follow it
	return key  # We hand back the name; if it is a box, BaseMap uses this name to get what is inside the box


## The BuildController calls this when it takes apart a piece of furniture: it removes this piece and the contents of its box from the records (before taking it apart, BuildController has already confirmed the box is empty), and hands back its recipe ID so the materials can be refunded; if there is no such piece it hands back an empty &"".
func remove_furniture(key: String) -> StringName:
	for index in _furniture.size():  # We look one by one
		if _furniture[index]["key"] == key:  # We found it,
			var recipe_id := StringName(_furniture[index]["recipe"])  # Note which kind it is
			_furniture.remove_at(index)  # Remove it from the furniture records
			_boxes.erase(key)  # If it was a box, its box record is removed too
			return recipe_id  # Hand back the recipe ID
	return &""  # There is no such piece

## The base map BaseMap calls this when placing things: it hands back all the parts crates in the base (copies), one dictionary each {"key", "x", "y", "z"}.
func get_parts_boxes() -> Array:
	return _parts_boxes.duplicate(true)  # Hand over a copy


## The BuildController calls this after it takes apart a piece of furniture: it registers a new parts crate at place and hands back its name; BaseMap places the parts inside it after laying it out, and they are handed back with the boxes at save time (settle_box()).
func add_parts_box(place: Vector3) -> String:
	var key := PARTS_KEY_PREFIX + str(_next_furniture_number)  # First we give it a new name (sharing the numbering with furniture)
	_next_furniture_number += 1  # The number goes up
	_parts_boxes.append({"key": key, "x": place.x, "y": place.y, "z": place.z})  # Record where it is; saving and going back to the base both place it by this
	return key  # Hand back the name


## The base map BaseMap calls this after a parts crate has been emptied and closed: it removes its record and the record of what is inside it. If there is none, it does nothing.
func remove_parts_box(key: String) -> void:
	for index in _parts_boxes.size():  # We look one by one
		if _parts_boxes[index]["key"] == key:  # We found it,
			_parts_boxes.remove_at(index)  # Remove its position record
			break  # Once found we need not look further
	_boxes.erase(key)  # The record of what is inside is removed too


# ============================================================
# Feature functions: save (Assignment 10 brief, section 3)
# ============================================================
## GameFlow calls this when saving: it hands back what goes into backpack.json (GameFlow adds the version number and the save number in front).
func loadout_save_data() -> Dictionary:
	return {LOADOUT_KEY: _loadout.duplicate(true)}  # Slot name -> item; JSON keys are strings anyway, so this fits


## GameFlow calls this when saving: it hands back what goes into base_boxes.json.
func boxes_save_data() -> Dictionary:
	return {BOXES_KEY: _boxes.duplicate(true)}  # The box's name -> the box item


## GameFlow calls this when saving: it hands back what goes into base_furniture.json.
func furniture_save_data() -> Dictionary:
	return {NEXT_NUMBER_KEY: _next_furniture_number, FURNITURE_KEY: _furniture.duplicate(true), PARTS_BOXES_KEY: _parts_boxes.duplicate(true)}  # The number of the next piece, every piece of furniture, every parts crate


## GameFlow calls this when loading a save: the dictionaries read from the three files are handed in (null if there is no such file, or the file was already judged corrupt), and we check them one by one.
## Each one is first built in temporary variables and only swapped in after it passes; one that fails is treated as empty, LOAD_BAD is written in the result, and GameFlow renames that file and keeps it.
## The unique IDs of items must not repeat across the three together, so we check in the order body -> boxes, using the same table of "numbers seen".
## It hands back {"loadout": result, "boxes": result, "furniture": result, "skipped_items": the number of items skipped because they were not recognized, "skipped_furniture": the number of furniture pieces not recognized}.
func load_save_data(loadout_file: Variant, boxes_file: Variant, furniture_file: Variant) -> Dictionary:
	reset()  # First we clear everything: a file that fails the check is just empty
	var result := {"loadout": LOAD_OK, "boxes": LOAD_OK, "furniture": LOAD_OK, "skipped_items": 0, "skipped_furniture": 0}  # First we assume all are fine
	var used_uids := {}  # The unique IDs seen across the three files together
	var biggest_uid := 0  # The biggest number seen; after reading we hand it to the item catalog, and new items are numbered after it
	if loadout_file is Dictionary:  # If there is the body file,
		var checked := _check_items(loadout_file.get(LOADOUT_KEY), used_uids, true)  # We check it, building it in temporary variables
		if checked.is_empty():  # If it fails the check,
			result["loadout"] = LOAD_BAD  # this file is treated as corrupt, and the body is empty
		else:  # If it passes,
			_loadout = checked["items"]  # we swap it in
			result["skipped_items"] += checked["skipped"]  # We note how many unrecognized ones were skipped
			biggest_uid = maxi(biggest_uid, checked["max_uid"])  # We note the biggest number
	if boxes_file is Dictionary:  # If there is the boxes file,
		var checked := _check_items(boxes_file.get(BOXES_KEY), used_uids, false)  # We check it the same way (compared together with the numbers on the body, they must not repeat)
		if checked.is_empty():  # If it fails the check,
			result["boxes"] = LOAD_BAD  # this file is treated as corrupt, and the boxes are all empty
		else:
			_boxes = checked["items"]  # we swap it in
			result["skipped_items"] += checked["skipped"]  # We note how many unrecognized ones were skipped
			biggest_uid = maxi(biggest_uid, checked["max_uid"])  # We note the biggest number
	if furniture_file is Dictionary:  # If there is the furniture file,
		var checked := _check_furniture(furniture_file)  # We check it
		if checked.is_empty():  # If it fails the check,
			result["furniture"] = LOAD_BAD  # this file is treated as corrupt, and there is no furniture in the base
		else:
			_furniture = checked["pieces"]  # we swap it in
			_parts_boxes = checked["parts_boxes"]  # The parts crates are swapped in too
			_next_furniture_number = checked["next_number"]  # The number of the next piece of furniture
			result["skipped_furniture"] = checked["skipped"]  # We note how many unrecognized pieces of furniture were skipped
	ItemCatalog.ensure_uid_above(biggest_uid)  # Finally we tell the item catalog: new items are numbered after the biggest number in the save
	return result  # We hand it to GameFlow: it renames the broken files, and reminds the player if things were skipped


## Called by load_save_data(): it checks a table of "name -> plain data of an item" (the one on the body or the boxes), trying to build each item once with ItemCodec.decode().
## When is_loadout is true, the name must be an equipment slot and the item must be wearable in that slot. If all are right it hands back {"items": only the recognized ones, "skipped": how many were skipped, "max_uid": the biggest number}; if one is bad it hands back an empty dictionary.
## The unique IDs are recorded into used_uids only after the whole table has been checked: if this table is bad, its numbers should not block the next file.
func _check_items(raw: Variant, used_uids: Dictionary, is_loadout: bool) -> Dictionary:
	if not raw is Dictionary:  # This table has to be a dictionary
		return {}  # This table is bad
	var seen := used_uids.duplicate()  # We note numbers in a copy, and swap it back only after everything is right
	var items := {}  # The recognized ones
	var skipped := 0  # How many were skipped
	var biggest := 0  # The biggest number
	for key: Variant in raw:  # We look one by one
		if not key is String:  # The name has to be a string
			return {}  # This table is bad
		if is_loadout and not StringName(key) in HumanEquipment.SLOTS:  # On the body file the name has to be an equipment slot
			return {}  # This table is bad
		var decoded := ItemCodec.decode(raw[key], seen)  # Try building it once
		if decoded.get("reason", "") == ItemCodec.UNKNOWN:  # If the whole item is not recognized (this kind of item was deleted later),
			skipped += 1  # we skip it and note it (definition not found = a warning, read as usual, decided by the user on 2026-12-20)
			continue
		if decoded.has("reason"):  # If it is broken,
			return {}  # the whole table counts as broken
		var item: ItemInstance = decoded["item"]  # The item that was built
		if is_loadout and item.data.equip_slot != StringName(key):  # On the body file: this item must really be wearable in this slot
			return {}  # This table is bad
		skipped += int(decoded["skipped"])  # The ones skipped inside it count too
		items[key] = ItemCodec.encode(item)  # We keep it (copied out again: the unrecognized things inside have already been removed)
		biggest = maxi(biggest, ItemCodec.max_uid(items[key]))  # We note the biggest number
	used_uids.merge(seen, true)  # The whole table is right: we record this table's numbers into the total table
	return {"items": items, "skipped": skipped, "max_uid": biggest}  # We hand back the recognized ones, how many were skipped, and the biggest number


## Called by load_save_data(): it checks the furniture file. Each piece of furniture must have a unique name, its position must be numbers, and its turn must be an integer 0-3; furniture whose recipe is not recognized is skipped and counted.
## Parts crates (parts_boxes; a version 1 save has no such field, which counts as none): names must be unique (also not repeating the furniture's), and the position must be numbers.
## If right it hands back {"pieces": the recognized furniture, "parts_boxes": the parts crates, "next_number": the number of the next piece, "skipped": how many were skipped}; if wrong it hands back an empty dictionary.
func _check_furniture(raw: Dictionary) -> Dictionary:
	var next_number: Variant = ItemCodec.as_int(raw.get(NEXT_NUMBER_KEY))  # The number of the next piece
	var pieces: Variant = raw.get(FURNITURE_KEY)  # Every piece of furniture
	if next_number == null or next_number < 1 or not pieces is Array:  # If it is missing or the type is wrong,
		return {}  # this file is bad
	var result: Array = []  # The recognized furniture
	var keys := {}  # The names seen
	var skipped := 0  # How many were skipped
	for piece: Variant in pieces:  # We look one by one
		if not piece is Dictionary:  # It has to be a dictionary
			return {}  # this file is bad
		var key: Variant = piece.get("key")  # The name
		var recipe: Variant = piece.get("recipe")  # The recipe
		var turns: Variant = ItemCodec.as_int(piece.get("turns"))  # How many 90-degree turns
		if not key is String or keys.has(key) or not recipe is String or turns == null or turns < 0 or turns >= QUARTER_TURNS:  # The name, recipe and turn must be right, and the name must not repeat
			return {}  # this file is bad
		for axis: String in ["x", "y", "z"]:  # The three numbers of the position
			var value: Variant = piece.get(axis)  # The number in this direction
			if not (value is float or value is int) or not is_finite(value):  # It has to be a normal number
				return {}  # this file is bad
		keys[key] = true  # Note this name
		var number_text: String = key.trim_prefix(FURNITURE_KEY_PREFIX)  # The number after the name
		if number_text.is_valid_int():  # If the name is of the built_<number> kind,
			next_number = maxi(next_number, number_text.to_int() + 1)  # the number of the next piece must be bigger than it, so new furniture does not repeat its name
		if BuildRecipeData.find(StringName(recipe)) == null:  # If the recipe of this kind of furniture is gone,
			skipped += 1  # we skip it and note it
			continue
		result.append({"key": key, "recipe": recipe, "x": float(piece["x"]), "y": float(piece["y"]), "z": float(piece["z"]), "turns": turns})  # We keep it
	var parts: Variant = raw.get(PARTS_BOXES_KEY, [])  # The parts crates; if there is no such field (version 1) there are none
	if not parts is Array:  # It has to be a list
		return {}  # this file is bad
	var parts_result: Array = []  # The parts crates that passed the check
	for box: Variant in parts:  # We look one by one
		if not box is Dictionary or not box.get("key") is String or keys.has(box["key"]):  # It has to be a dictionary, have a name, and the name must not repeat
			return {}  # this file is bad
		for axis: String in ["x", "y", "z"]:  # The three numbers of the position
			var value: Variant = box.get(axis)  # The number in this direction
			if not (value is float or value is int) or not is_finite(value):  # It has to be a normal number
				return {}  # this file is bad
		keys[box["key"]] = true  # Note this name
		var parts_number: String = String(box["key"]).trim_prefix(PARTS_KEY_PREFIX)  # The number after the name
		if parts_number.is_valid_int():  # If the name is of the parts_<number> kind,
			next_number = maxi(next_number, parts_number.to_int() + 1)  # the next number must be bigger than it
		parts_result.append({"key": box["key"], "x": float(box["x"]), "y": float(box["y"]), "z": float(box["z"])})  # We keep it
	return {"pieces": result, "parts_boxes": parts_result, "next_number": next_number, "skipped": skipped}  # We hand back the recognized furniture, the parts crates, the number of the next piece, and how many were skipped
