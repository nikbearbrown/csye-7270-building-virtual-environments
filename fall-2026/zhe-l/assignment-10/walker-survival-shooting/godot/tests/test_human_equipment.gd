# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
extends SceneTree  # Extends SceneTree: we run it directly with --script, no scene needed
## Headless test for backpack step 2: the humanoid body's equipment slot component HumanEquipment (four slots: rig, belt, backpack, safe box; see game-map/inventory.md).
## The item table has no IDs yet, so all the equipment the test uses is made up here on the spot (names start with test_), and the numbers are only examples, not design values.
## Run: ./scripts/run-test.sh test_human_equipment.gd 60
## What it cannot prove: how smooth it is to drag onto a slot in the interface (no interface yet); equipment taken off dropping to the ground (step 3); the safe box rules on death (not made yet).


# ============================================================
# Constants
# ============================================================
const HUMANOID_SCENE := "res://characters/human/humanoid/humanoid.tscn"  # The player character's body; the equipment slot component hangs inside it


# ============================================================
# Member variables
# ============================================================
var _failures := 0  # How many checks failed; at the end we turn it into the exit code
var _passes := 0  # How many checks passed; we print it in the summary
var _next_uid := 1  # The unique ID handed out when the test creates a new item, one per item, counting up from 1


# ============================================================
# Engine callbacks: functions Godot calls automatically at set times (entry points)
# ============================================================
## Godot calls this once when the script starts as the SceneTree. We start the whole test from here.
func _initialize() -> void:
	_run()


# ============================================================
# Feature functions
# ============================================================
## _initialize() calls this: runs each group of checks in order, and finally prints the summary and quits.
func _run() -> void:
	_test_body_has_equipment()  # The player character's body really has the equipment slot component
	_test_right_slot()  # Each piece of equipment can only be worn in its own slot
	_test_slot_taken_and_unequip()  # A slot holds only one piece; take it off and wear it again
	_test_one_place_at_a_time()  # Worn equipment cannot be put into a container at the same time, and what is in a container cannot be worn directly
	_test_contents_stay()  # When taken off, what is inside is still there
	print("== %s: %d passed, %d failed ==" % ["ALL PASS" if _failures == 0 else "FAILED", _passes, _failures])  # Print the summary
	quit(1 if _failures > 0 else 0)  # If anything failed we use exit code 1, so run-test.sh knows


## Every check calls this: if the condition holds it counts one pass, if not it counts one failure, and it prints the result.
func _check(name: String, ok: bool) -> bool:
	if ok:  # If the condition holds,
		_passes += 1  # we add one to the pass count
		print("  PASS  ", name)  # and print pass
	else:  # Otherwise,
		_failures += 1  # we add one to the failure count
		print("  FAIL  ", name)  # and print failure
	return ok  # We hand the result back, so the caller can go on to judge it if needed


## Used to make test data: creates a new item. slot is the slot it can be worn in (empty means it cannot be worn); blocks are its grid blocks, each written as [width, height].
func _make(id: StringName, w: int, h: int, slot: StringName = &"", blocks: Array = []) -> ItemInstance:
	var data := ItemData.new()  # A new kind of item
	data.id = id  # The item ID
	data.display_name = String(id)  # The name is just the ID; it only has to be readable in the test
	data.width = w  # How many cells wide it takes
	data.height = h  # How many cells high it takes
	data.equip_slot = slot  # Which slot it can be worn in
	for b in blocks:  # For each grid block it has:
		var block := GridBlockData.new()  # A new block
		block.width = b[0]  # The width
		block.height = b[1]  # The height
		data.grid.append(block)  # Add it to this kind of item's grid
	var item := ItemInstance.new(_next_uid, data)  # Create one copy from this definition, with the next ID
	_next_uid += 1  # The ID counts up, so the next item will not repeat
	return item  # Hand out this item


## Group 1: loads the player character's body, and sees whether it has an equipment slot component named Equipment, and whether all four slots start empty.
func _test_body_has_equipment() -> void:
	print("== 1. The player character's body has the equipment slot component ==")
	var body: Node = load(HUMANOID_SCENE).instantiate()  # The player character's body (not put into the scene tree, we only look at the nodes)
	var equipment := body.get_node_or_null("Equipment") as HumanEquipment  # Look for the equipment slot component
	if _check("humanoid.tscn has an Equipment node, and its script is HumanEquipment", equipment != null):  # If it is there, we look at the slots next
		var all_empty := true  # First we assume all four slots are empty
		for slot in HumanEquipment.SLOTS:  # We look at the four slots one by one:
			if equipment.get_equipped(slot) != null:  # If one of them is wearing something,
				all_empty = false  # then they are not all empty
		_check("At the start all four slots are empty", all_empty)
	body.free()  # When we are done we delete the body, so it does not report unreleased memory on exit


## Group 2: each piece of equipment can only be worn in its own slot; a slot that does not exist, or an item that cannot be worn, fails.
func _test_right_slot() -> void:
	print("== 2. Each piece of equipment can only be worn in its own slot ==")
	var eq := HumanEquipment.new()  # An empty equipment slot component
	var rig := _make(&"test_rig", 3, 3, HumanEquipment.SLOT_RIG, [[1, 2], [1, 2]])  # Rig
	var belt := _make(&"test_belt", 3, 1, HumanEquipment.SLOT_BELT, [[1, 1], [1, 1]])  # Belt
	var bag := _make(&"test_bag", 5, 5, HumanEquipment.SLOT_BACKPACK, [[5, 5]])  # Backpack
	var safe := _make(&"test_safe", 2, 2, HumanEquipment.SLOT_SAFE_BOX, [[2, 2]])  # Safe box
	var screw := _make(&"test_screw", 1, 1)  # A screw, which cannot be worn
	_check("The order of the four slots is rig, belt, backpack, safe box", HumanEquipment.SLOTS == [&"rig", &"belt", &"backpack", &"safe_box"])
	_check("Wearing the rig in the backpack slot -> wrong_slot", eq.equip(HumanEquipment.SLOT_BACKPACK, rig) == HumanEquipment.WRONG_SLOT)
	_check("The backpack slot is still empty (nothing was changed since it was not worn)", eq.get_equipped(HumanEquipment.SLOT_BACKPACK) == null)
	_check("Wearing a screw in the rig slot -> wrong_slot", eq.can_equip(HumanEquipment.SLOT_RIG, screw) == HumanEquipment.WRONG_SLOT)
	_check("Wearing in the non-existent hat slot -> no_such_slot", eq.can_equip(&"hat", rig) == HumanEquipment.NO_SUCH_SLOT)
	_check("Rig in the rig slot -> worn", eq.equip(HumanEquipment.SLOT_RIG, rig) == HumanEquipment.EQUIP_OK)
	_check("Belt in the belt slot -> worn", eq.equip(HumanEquipment.SLOT_BELT, belt) == HumanEquipment.EQUIP_OK)
	_check("Backpack in the backpack slot -> worn", eq.equip(HumanEquipment.SLOT_BACKPACK, bag) == HumanEquipment.EQUIP_OK)
	_check("Safe box in the safe box slot -> worn", eq.equip(HumanEquipment.SLOT_SAFE_BOX, safe) == HumanEquipment.EQUIP_OK)
	_check("What the rig slot wears is that rig", eq.get_equipped(HumanEquipment.SLOT_RIG) == rig)
	_check("What the safe box slot wears is that safe box", eq.get_equipped(HumanEquipment.SLOT_SAFE_BOX) == safe)
	eq.free()  # Delete it when done


## Group 3: a slot wears only one piece, so we must take it off before wearing another; taking off an empty slot does nothing.
func _test_slot_taken_and_unequip() -> void:
	print("== 3. A slot wears only one piece; take it off and wear it again ==")
	var eq := HumanEquipment.new()  # An empty equipment slot component
	var bag_a := _make(&"test_bag", 5, 5, HumanEquipment.SLOT_BACKPACK, [[5, 5]])  # Backpack A
	var bag_b := _make(&"test_bag", 5, 5, HumanEquipment.SLOT_BACKPACK, [[5, 5]])  # Backpack B (the same kind, another copy)
	_check("Put on backpack A -> worn", eq.equip(HumanEquipment.SLOT_BACKPACK, bag_a) == HumanEquipment.EQUIP_OK)
	_check("Put on backpack B as well -> slot_taken", eq.equip(HumanEquipment.SLOT_BACKPACK, bag_b) == HumanEquipment.SLOT_TAKEN)
	_check("The backpack slot is still backpack A", eq.get_equipped(HumanEquipment.SLOT_BACKPACK) == bag_a)
	_check("Wearing the same backpack A once more -> slot_taken", eq.can_equip(HumanEquipment.SLOT_BACKPACK, bag_a) == HumanEquipment.SLOT_TAKEN)
	_check("Take off the backpack slot, and what is handed out is backpack A", eq.unequip(HumanEquipment.SLOT_BACKPACK) == bag_a)
	_check("The backpack slot is empty", eq.get_equipped(HumanEquipment.SLOT_BACKPACK) == null)
	_check("The backpack A that was taken off has nowhere to stay", not bag_a.is_placed())
	_check("Taking off an empty slot once more -> null", eq.unequip(HumanEquipment.SLOT_BACKPACK) == null)
	_check("Taking off the non-existent hat slot -> null", eq.unequip(&"hat") == null)
	_check("Now wearing backpack B -> worn", eq.equip(HumanEquipment.SLOT_BACKPACK, bag_b) == HumanEquipment.EQUIP_OK)
	eq.free()  # Delete it when done


## Group 4: one thing is in only one place at a time. Worn equipment cannot be put into a container, and cannot be worn by a second person; what is in a container must be taken out before it can be worn.
func _test_one_place_at_a_time() -> void:
	print("== 4. One thing is in only one place at a time ==")
	var eq := HumanEquipment.new()  # The player character's equipment slots
	var eq2 := HumanEquipment.new()  # Another person's equipment slots
	var box := _make(&"test_box", 5, 5, &"", [[10, 10]])  # A big box on the ground (cannot be worn)
	var safe := _make(&"test_safe", 2, 2, HumanEquipment.SLOT_SAFE_BOX, [[2, 2]])  # Safe box
	_check("Put the safe box into the box -> placed", box.place(safe, 0, 0, 0) == ItemInstance.PLACE_OK)
	_check("Wearing the safe box that is in the box directly -> already_placed", eq.equip(HumanEquipment.SLOT_SAFE_BOX, safe) == ItemInstance.ALREADY_PLACED)
	_check("Take it out of the box", box.take_out(safe))
	_check("Wear it after taking it out -> worn", eq.equip(HumanEquipment.SLOT_SAFE_BOX, safe) == HumanEquipment.EQUIP_OK)
	_check("Put the worn safe box into the box -> already_placed", box.can_place(safe, 0, 0, 0) == ItemInstance.ALREADY_PLACED)
	_check("Have the worn safe box worn by another person as well -> already_placed", eq2.can_equip(HumanEquipment.SLOT_SAFE_BOX, safe) == ItemInstance.ALREADY_PLACED)
	eq.unequip(HumanEquipment.SLOT_SAFE_BOX)  # Take it off
	_check("Put it into the box after taking it off -> placed", box.place(safe, 0, 0, 0) == ItemInstance.PLACE_OK)
	eq.free()  # Delete it when done
	eq2.free()  # Delete it when done


## Group 5: when a backpack holding things is taken off, the things are still in the backpack; when it is worn again they are still there.
func _test_contents_stay() -> void:
	print("== 5. When taken off, what is inside is still there ==")
	var eq := HumanEquipment.new()  # The player character's equipment slots
	var bag := _make(&"test_bag", 5, 5, HumanEquipment.SLOT_BACKPACK, [[5, 5]])  # Backpack
	var screw := _make(&"test_screw", 1, 1)  # A screw
	eq.equip(HumanEquipment.SLOT_BACKPACK, bag)  # Put on the backpack
	_check("Put a screw into the worn backpack -> placed", bag.place(screw, 0, 2, 3) == ItemInstance.PLACE_OK)
	var taken := eq.unequip(HumanEquipment.SLOT_BACKPACK)  # Take off the backpack
	_check("After taking it off, (2,3) is still that screw", taken.get_item_at(0, 2, 3) == screw)
	_check("Wear it again -> worn", eq.equip(HumanEquipment.SLOT_BACKPACK, taken) == HumanEquipment.EQUIP_OK)
	_check("After wearing it again, the screw is still there", eq.get_equipped(HumanEquipment.SLOT_BACKPACK).get_item_at(0, 2, 3) == screw)
	eq.free()  # Delete it when done
