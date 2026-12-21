# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name GridBlockData  # Global class name: one block of grid inside an item that can hold things
extends Resource  # Data file: saved as a .tres together with the item definition
## The definition of one block of grid, matching one row of the item spreadsheet's "container slots" sheet (the way of splitting the sheet decided by the user on 2026-12-18, see game-map/inventory.md).
## A backpack can be put together from several blocks: each block has its own width, height, its position in the whole layout, and which tags of items it can hold.
## It belongs to the "definition": all backpacks of one kind share one; what a particular backpack actually holds is recorded in the item instance ItemInstance.


# ============================================================
# Exported variables (@export): later filled in by the spreadsheet conversion script, not edited by hand in Godot
# ============================================================
@export var width: int = 1  # How many cells wide this block is (the "width (cells)" in the sheet)
@export var height: int = 1  # How many cells tall this block is (the "height (cells)" in the sheet)
@export var layout_x: int = 0  # The horizontal coordinate of this block's top-left corner in the whole layout, X grows to the right (the "layout X" in the sheet); only used by the UI to draw, it does not affect whether something fits
@export var layout_y: int = 0  # The vertical coordinate of this block's top-left corner, Y grows downward (the "layout Y" in the sheet); only used by the UI to draw
@export var allowed_tags: PackedStringArray = PackedStringArray()  # Only items with these tags can be put in (the "allowed tags" in the sheet); empty means anything can go in


# ============================================================
# Feature functions
# ============================================================
## The item instance's can_place() calls this: it asks whether this block accepts an item with these tags.
## The rule: a block with no tags accepts anything; if tags are written, an item is accepted as soon as it has any one of them (decided by the user on 2026-12-18).
func allows(item_tags: PackedStringArray) -> bool:
	if allowed_tags.is_empty():  # If this block does not limit tags,
		return true  # we accept anything
	for tag in item_tags:  # Otherwise we look one by one at the item's tags:
		if allowed_tags.has(tag):  # If this tag is on the block's list,
			return true  # we accept it
	return false  # None of the item's tags is on the list, so we do not accept it
