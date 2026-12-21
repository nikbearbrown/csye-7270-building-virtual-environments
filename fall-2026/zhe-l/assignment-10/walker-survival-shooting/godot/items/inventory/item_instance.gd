# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name ItemInstance  # Global class name: one specific item
extends RefCounted  # An ordinary data object: freed automatically when nobody uses it any more; it is not a node and does not go into the scene tree
## One specific item (code rule 2: instance). There can be many screws of the same kind; each is one ItemInstance, with its own unique ID.
## If this item can hold things (its definition has grid blocks), it also remembers which items it holds inside, and which block and which position each one is in.
## Putting something in can only go through place(), and taking something out can only go through take_out() (code rule 4); before putting in, we ask can_place() (the query point of code rule 3).
## For now only the test tests/test_inventory_grid.gd uses it; later the backpack screen, picking things up and medical care will all change what is in the backpack through it.
## An item can be turned 90 degrees and then placed (decided by the user on 2026-12-18: drag the item and press R to turn it): rotated in place() records whether it was turned, and if turned its width and height swap; pressing R is the job of the later interface.
## A stackable item (max_stack in the definition greater than 1) is one "stack" per instance, and remembers how many are in this stack. For merging we first ask can_merge(), then go through merge_from(); for splitting we first ask can_split(), then go through split_off() (see game-map/inventory.md "stacking").
## How heavy this thing is in total (including what it holds) is worked out by get_total_weight(), and both the load and the info panel ask it.


# ============================================================
# Constants: the reasons it cannot be put in. can_place() and place() return one of them; later the interface shows a hint by it
# ============================================================
const PLACE_OK := &""  # It fits
const NOT_A_CONTAINER := &"not_a_container"  # This item has no grid blocks, so it cannot hold things
const NO_SUCH_BLOCK := &"no_such_block"  # There is no such block of grid (the number is out of range)
const ALREADY_PLACED := &"already_placed"  # The item to be put in is already in some container, or being worn, and has to be taken out / taken off first
const INTO_ITSELF := &"into_itself"  # Trying to put a container into itself, or into something it holds
const OUT_OF_BLOCK := &"out_of_block"  # Part of the item would stick out of this block
const TAG_NOT_ALLOWED := &"tag_not_allowed"  # This block does not accept items with this tag
const OVERLAP := &"overlap"  # It overlaps an item already in this block


# ============================================================
# Constants: the reasons it cannot be merged. can_merge() and merge_from() return one of them; later the interface paints the cells red and shows a hint by it
# ============================================================
const MERGE_OK := &""  # It can be merged in (at least 1 can go in)
const SAME_STACK := &"same_stack"  # Trying to merge a stack into itself
const DIFFERENT_KIND := &"different_kind"  # The two stacks are not the same kind of item (the user on 2026-12-19: different kinds are not merged and not swapped either)
const NOT_STACKABLE := &"not_stackable"  # This kind of item cannot stack (max stack is 1)
const STACK_FULL := &"stack_full"  # The stack to merge into is already full (the user on 2026-12-19: if it is full, it cannot be done, and the items go back where they were)
const BAD_SPLIT_COUNT := &"bad_split_count"  # The count to split off is wrong: at least 1 must be split off, and at least 1 must be left for the original stack


# ============================================================
# Inner classes
# ============================================================
## One record in a container: which item is in which block, which cell its top-left corner is in, and whether it was turned 90 degrees. place() creates it and take_out() deletes it.
class Placement:
	var item: ItemInstance  # The item that was put in
	var block: int  # Which block it is in (counted from 0, matching the order of grid in the definition)
	var x: int  # Which column of this block the item's top-left corner is in (counted from 0, growing to the right)
	var y: int  # Which row of this block the item's top-left corner is in (counted from 0, growing downward)
	var rotated: bool  # Whether it was turned 90 degrees when put in; if turned, width and height swap, and the later interface also draws the item lying or standing by it

	## place() calls this: it records where an item is put and whether it was turned.
	func _init(p_item: ItemInstance, p_block: int, p_x: int, p_y: int, p_rotated: bool) -> void:
		item = p_item  # Note which item it is
		block = p_block  # Note which block
		x = p_x  # Note the column of the top-left corner
		y = p_y  # Note the row of the top-left corner
		rotated = p_rotated  # Note whether it was turned

	## _overlaps() and the later backpack screen call this: how many cells wide this item really takes here (if turned, it is the height in the definition).
	func get_width() -> int:
		return item.footprint_width(rotated)  # We leave it to the item itself to work out by whether it is turned

	## _overlaps() and the later backpack screen call this: how many cells tall this item really takes here (if turned, it is the width in the definition).
	func get_height() -> int:
		return item.footprint_height(rotated)  # We leave it to the item itself to work out by whether it is turned


# ============================================================
# Member variables
# ============================================================
var uid: int  # The unique ID of this item: the backpack, drops, the safe and the save all use it to recognize "this very one" (code rule 2)
var data: ItemData  # Which kind of item this is: its size, tags, and whether it has grid blocks are all looked up in the definition
var _count := 1  # How many are in this stack: an item that cannot stack is always 1; a stackable one is at most the max_stack in the definition. It is decided when created, and after that only merge_from() (and later splitting) changes it (rule 4); once fully merged away it is 0
var _placements: Array[Placement] = []  # The things held inside this item, one record each; an item that cannot hold things is always empty
var _is_placed := false  # Whether this item already has a place to stay: in some container, or worn in an equipment slot; place() / the equipment slot's equip() set it to true, and take_out() / unequip() set it back to false


# ============================================================
# Engine callbacks: functions Godot calls automatically at fixed moments
# ============================================================
## Godot calls this when a new item is created with ItemInstance.new(uid, data, count).
## The unique ID is given by whoever creates it: for now that is the tests, and later the backend (in the base) or the host (during a raid) hands out the numbers.
## count is how many are in this stack, and if not given it is 1; if it is outside the range from 1 to max_stack, we pull it back into the range.
func _init(p_uid: int, p_data: ItemData, p_count := 1) -> void:
	uid = p_uid  # Note the unique ID of this item
	data = p_data  # Note which kind of item it is
	_count = clampi(p_count, 1, maxi(data.max_stack, 1))  # Note how many are in this stack: at least 1, at most a full stack; after this the interface, the load and picking things up all ask get_count()


# ============================================================
# Feature functions
# ============================================================
## The backpack screen, the later load, and picking things up call this: it asks how many are in this stack. Read-only.
## Handing back 0 means this stack has been fully merged into other stacks, and the one who called the merge has to take it away from where it was.
func get_count() -> int:
	return _count  # We hand over the count of this stack; an item that cannot stack is always 1


## Query point (code rule 3): the later backpack screen calls this when dragging a stack over another stack, and before pressing F to pick something up to top up an existing stack,
## asking "can the stack source be merged into my stack?". It only answers and changes nothing.
## It returns MERGE_OK if at least 1 can go in; if not, it returns one of the reasons in the merge constants above.
func can_merge(source: ItemInstance) -> StringName:
	if source == self:  # If what is to be merged in is myself,
		return SAME_STACK  # there is nothing to merge
	if source.data.id != data.id:  # If the two stacks are not the same kind of item,
		return DIFFERENT_KIND  # they cannot be merged (decided by the user: positions are not swapped either)
	if not data.is_stackable():  # If this kind of item holds only 1 per cell,
		return NOT_STACKABLE  # it cannot stack
	if _count >= data.max_stack:  # If my stack is already full,
		return STACK_FULL  # not even one can be merged in
	return MERGE_OK  # All conditions passed, so at least 1 can be merged in


## A fixed function that changes state (code rule 4): the later backpack screen calls this when something is let go on a stack of the same kind, and picking something up with F to top up an existing stack calls it too,
## it merges the stack source into my stack as far as it can: as many as fit are merged, what does not fit stays in source, and source stays where it was (decided by the user on 2026-12-19).
## First it checks with can_merge(); if not allowed it changes nothing and hands back the reason. If allowed, it changes the counts of both stacks and hands back MERGE_OK.
## After merging, if source.get_count() is 0, it was fully merged away: the caller has to take it from its original container or from the ground.
func merge_from(source: ItemInstance) -> StringName:
	var reason := can_merge(source)  # First we ask the query point whether it is allowed
	if reason != MERGE_OK:  # If it is not allowed,
		return reason  # we change nothing and hand the reason to the caller (later the interface uses it to show a hint)
	var moved := mini(source._count, data.max_stack - _count)  # Otherwise we work out how many can be merged in: how many source has and how much room I have left, and take the smaller
	_count += moved  # My stack has this many more
	source._count -= moved  # source has this many fewer; what is left stays where it was, and if all merged away it is 0
	return MERGE_OK  # We tell the caller the merge is done; it then looks at source.get_count() to decide whether to take source away


## Query point (code rule 3): after the backpack screen splits off a stack with Shift held and the count is typed in, the data entry calls this, asking "can amount be split off my stack?". It only answers.
## It returns MERGE_OK (an empty string, meaning yes); if it cannot stack it is NOT_STACKABLE; if the count is not between 1 and "my count - 1" it is BAD_SPLIT_COUNT.
func can_split(amount: int) -> StringName:
	if not data.is_stackable():  # If this kind of item cannot stack,
		return NOT_STACKABLE  # then there is no "splitting" either
	if amount < 1 or amount >= _count:  # If none is split off, or all of it is to be taken (taking all just moves the whole stack, which is not splitting),
		return BAD_SPLIT_COUNT  # it is not allowed
	return MERGE_OK  # It can be split off


## A fixed function that changes state (code rule 4): the data entry calls this when the player splits a stack, splitting amount off my stack to become a new stack.
## The new stack's unique ID is given by the caller (the item catalog ItemCatalog.issue_uid() hands out the numbers). It first checks with can_split(); if not allowed it changes nothing and hands back null.
## The new stack does not have a place to stay yet: the caller goes on to put it into a cell, merge it into another stack, or throw it on the ground.
func split_off(amount: int, new_uid: int) -> ItemInstance:
	if can_split(amount) != MERGE_OK:  # We first ask the query point whether it is allowed; if it is not,
		return null  # we change nothing
	_count -= amount  # My stack has this many fewer, and the rest stays where it was
	return ItemInstance.new(new_uid, data, amount)  # The ones split off become a new stack, handed to the caller to place


## Central calculation (code rule 3): the backpack's info panel and the later load call this, asking "how heavy is this thing in total" (kilograms). Read-only.
## The weight of a stack = the weight of one x the count (decided by the user on 2026-12-19); for something that can hold things, the weight of every item inside is added (worked out layer by layer inward).
func get_total_weight() -> float:
	var total := data.weight * _count  # First we work out this stack itself: how heavy one is times how many there are
	for placement in _placements:  # Then we look one by one at what I hold inside
		total += placement.item.get_total_weight()  # We add its weight (if it holds things too, it works inward by itself)
	return total  # We hand over the total weight; the equipment slots add up the four slots to get the weight carried


## The equipment slot HumanEquipment.find_store_spot() calls this when F is pressed to pick up a stackable thing: it asks whether inside me (this layer only) there is a stack that item can be merged into.
## If there is, it hands back that stack (the first found), and if not it hands back null. It only answers and changes nothing.
func find_stack_for(item: ItemInstance) -> ItemInstance:
	for placement in _placements:  # We look one by one at what is placed inside me
		if placement.item.can_merge(item) == MERGE_OK:  # If this stack is the same kind as item, stackable and not yet full,
			return placement.item  # it is the one
	return null  # There is none it can be merged into


## Query point (code rule 3): the later backpack screen calls this when dragging an item and before picking something up, asking "can item be put into my block number block, with its top-left corner at (x, y)?".
## rotated is whether the player pressed R to turn it 90 degrees while dragging; if not given, it was not turned.
## It only answers and changes nothing. It returns PLACE_OK if allowed; if not, it returns one of the reasons in the constants above.
func can_place(item: ItemInstance, block: int, x: int, y: int, rotated := false) -> StringName:
	if not data.is_container():  # If I myself have no grid blocks,
		return NOT_A_CONTAINER  # I cannot hold things
	if block < 0 or block >= data.grid.size():  # If there is no block number block,
		return NO_SUCH_BLOCK  # it cannot be put in
	if item._is_placed:  # If this item is already in some container, or being worn,
		return ALREADY_PLACED  # it has to be taken out / taken off before it can be put elsewhere, so one thing is not in two places at once
	if item == self or item.contains(self):  # If what is to be put in is myself, or I am held inside it,
		return INTO_ITSELF  # putting it in would become "holding itself", which is not allowed
	var grid_block: GridBlockData = data.grid[block]  # We find the block of grid to put it in
	var w := item.footprint_width(rotated)  # Then we work out how many cells wide this item really takes placed this way: if turned, it is the height in its definition
	var h := item.footprint_height(rotated)  # How many cells tall it really takes: if turned, it is the width in its definition
	if x < 0 or y < 0 or x + w > grid_block.width or y + h > grid_block.height:  # If the item's top-left corner is outside the grid, or its right or bottom side sticks out of the grid,
		return OUT_OF_BLOCK  # it does not fit
	if not grid_block.allows(item.data.tags):  # If this block does not accept items with this tag,
		return TAG_NOT_ALLOWED  # we do not let it in
	for placement in _placements:  # Then we look one by one at the items already in this block:
		if placement.block == block and _overlaps(placement, x, y, w, h):  # If one takes the same cell as the new item (by its width and height after turning),
			return OVERLAP  # they overlap, and it does not fit
	return PLACE_OK  # All conditions passed, so it fits


## A fixed function that changes state (code rule 4): the later backpack screen calls this when an item is let go, and picking things up calls it too, putting item into (x, y) of my block number block.
## rotated is whether it was turned 90 degrees when let go; if not given, it was not turned.
## It first checks with can_place(); if not allowed it changes nothing and hands back the reason; if allowed it records that this item is here and whether it was turned.
func place(item: ItemInstance, block: int, x: int, y: int, rotated := false) -> StringName:
	var reason := can_place(item, block, x, y, rotated)  # First we ask the query point whether it is allowed (asking with the same turn)
	if reason != PLACE_OK:  # If it is not allowed,
		return reason  # we change nothing and hand the reason to the caller (later the interface uses it to show a hint)
	_placements.append(Placement.new(item, block, x, y, rotated))  # Otherwise we record which block and which cell this item is placed in, and whether it was turned
	item._is_placed = true  # and mark that it is already in a container; after this it cannot be put anywhere else until it is taken out
	return PLACE_OK  # We tell the caller it was put in


## A fixed function that changes state: the later backpack screen calls this when an item is dragged away, thrown on the ground, or a medical item is used up, taking item out of me.
## After it is taken out it is in no container, and can be put elsewhere again. It returns true if it was taken out; if it was not in me to begin with, it returns false.
func take_out(item: ItemInstance) -> bool:
	for i in _placements.size():  # We look one by one at the records inside me:
		if _placements[i].item == item:  # If we find this item,
			_placements.remove_at(i)  # we delete its record, and the cells it took become free
			item._is_placed = false  # we mark that it is not in a container any more
			return true  # We tell the caller it was taken out
	return false  # We looked all around and it is not there, so it is not in me


## HumanEquipment's can_equip() calls this: it asks whether this item already has a place to stay (in a container, or being worn).
func is_placed() -> bool:
	return _is_placed  # We hand out the mark, only to look at, not to change


## A fixed function that changes state, used only by HumanEquipment's equip() / unequip() of the equipment slot: it is set to true when put on, and back to false when taken off.
## A container's place() / take_out() do not go through here; they change the mark themselves.
func set_placed(placed: bool) -> void:
	_is_placed = placed  # Note whether this item now has a place to stay; after this both can_place() and can_equip() look at it


## can_place() uses it to check "holding itself": it asks whether other is held inside me, including inside a small bag held inside me (looked for layer by layer inward).
func contains(other: ItemInstance) -> bool:
	for placement in _placements:  # We look one by one at what I hold inside:
		if placement.item == other or placement.item.contains(other):  # If it is that one, or it is inside this thing,
			return true  # then it is inside me
	return false  # We looked through every layer and it is not there


## The later backpack screen calls this when drawing cells and clicking cells: it asks which item occupies the cell (x, y) of block number block. If nobody does, it returns null.
func get_item_at(block: int, x: int, y: int) -> ItemInstance:
	for placement in _placements:  # We look one by one at the items inside me:
		if placement.block == block and _overlaps(placement, x, y, 1, 1):  # If it is in this block and covers this cell,
			return placement.item  # it is the one
	return null  # This cell is empty


## When picking something up (the equipment slot HumanEquipment.find_store_spot()) this is called: it asks where inside me item fits. It only answers and changes nothing.
## We go in the order of the blocks, and in each block from top to bottom and from left to right, looking for the first free spot; at each position we first try without turning, then turned 90 degrees.
## If found, it hands back {"block": which block, "x": column, "y": row, "rotated": whether turned}; if it fits nowhere it hands back an empty dictionary.
func find_free_spot(item: ItemInstance) -> Dictionary:
	if not data.is_container():  # If I myself have no grid blocks,
		return {}  # it fits nowhere
	for block in data.grid.size():  # We look block by block
		var grid_block: GridBlockData = data.grid[block]  # This block of grid
		for y in grid_block.height:  # We look row by row from top to bottom
			for x in grid_block.width:  # In each row we look cell by cell from left to right
				for rotated: bool in [false, true]:  # At each position we first try without turning, then turned 90 degrees
					if can_place(item, block, x, y, rotated) == PLACE_OK:  # If it fits,
						return {"block": block, "x": x, "y": y, "rotated": rotated}  # this is the place
	return {}  # We tried every cell one by one, and it does not fit


## When the backpack screen moves things (PlayerInventorySource) this is called: it asks where item is now inside me. Read-only.
## If it is there it hands back that record (which block, top-left corner, whether turned); if it is not inside me (we only look at this layer, not inside small bags) it hands back null.
func find_placement(item: ItemInstance) -> Placement:
	for placement in _placements:  # We look one by one at the records inside me
		if placement.item == item:  # If it is that one,
			return placement  # we hand over this record (the caller only reads and does not change it)
	return null  # It is not inside me


## The later backpack screen calls this when drawing cells: it gets a copy of where all the items inside me are (only for looking; changing it does not change me).
func get_placements() -> Array[Placement]:
	return _placements.duplicate()  # We hand over a copy, so nobody can go around place() / take_out() and change my records directly


## can_place(), Placement and the later backpack screen call this: how many cells wide this item really takes when turned (rotated is true) or not turned.
func footprint_width(rotated: bool) -> int:
	return data.height if rotated else data.width  # If turned 90 degrees, the number of cells it takes lying is the height in the definition; otherwise it is the width in the definition


## can_place(), Placement and the later backpack screen call this: how many cells tall this item really takes when turned or not turned.
func footprint_height(rotated: bool) -> int:
	return data.width if rotated else data.height  # If turned 90 degrees, the number of cells it takes standing is the width in the definition; otherwise it is the height in the definition


## can_place() and get_item_at() use it: whether the item already placed takes the same cell as a rectangle whose top-left corner is at (x, y), with width w and height h.
func _overlaps(placement: Placement, x: int, y: int, w: int, h: int) -> bool:
	var pw := placement.get_width()  # The width the existing item really takes (already swapped if it was turned when placed)
	var ph := placement.get_height()  # The height the existing item really takes
	return x < placement.x + pw and placement.x < x + w and y < placement.y + ph and placement.y < y + h  # Only if they cross both horizontally and vertically do they take the same cell
