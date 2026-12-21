# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name BuildCost  # Global class name: building furniture costs materials
extends RefCounted  # We only use its static functions
## Where the materials for building furniture come from, whether they are enough, and how they are deducted (Assignment 10 brief, section 1 "Building").
## Materials are counted in two places (decided by the user on 2026-12-20): what is carried in the equipment the protagonist wears (going layer by layer into the small bags inside), and the crates in the base (storage, handed in by BuildController). When deducting, we take from what we carry first, and only then from the crates.
## can_afford() is a query point (rule 3); spend() deducts only through the item's fixed entries (rule 4): splitting some off a stack (split_off) or taking a whole stack out of a container (take_out).
## Who uses it: BuildController (the menu shows whether it is enough, and materials are deducted when furniture is placed), and the tests.


# ============================================================
# Feature functions
# ============================================================
## BuildController and the tests call this: count how many of each material we have, and hand back item ID -> count.
static func count_materials(equipment: HumanEquipment, storage: Array[ItemInstance] = []) -> Dictionary[StringName, int]:
	var counts: Dictionary[StringName, int] = {}  # We prepare a table
	for stack: ItemInstance in _stacks_on(equipment, storage):  # Each stack of things on the body and in the crates
		counts[stack.data.id] = counts.get(stack.data.id, 0) + stack.get_count()  # For this kind, add the count of this stack
	return counts  # Hand back the count of each material


## BuildController calls this before opening the menu and before placing furniture (a query point): are the materials on the body and in the crates enough to build this piece? It only answers and changes nothing.
static func can_afford(equipment: HumanEquipment, recipe: BuildRecipeData, storage: Array[ItemInstance] = []) -> bool:
	var counts := count_materials(equipment, storage)  # First we count what is on the body and in the crates
	for id: StringName in recipe.costs:  # Each kind the recipe needs
		if counts.get(id, 0) < recipe.costs[id]:  # If there is not enough,
			return false  # it is not enough
	return true  # Every kind is enough


## BuildController calls this when furniture is placed: first ask whether it is enough, and only if it is do we deduct the materials by the recipe and hand back true; if it is not enough we deduct nothing and hand back false.
## We deduct from the body first, then from the crates (in the order _stacks_with_owner() hands back); if a whole stack must be used up we take the whole stack away, and when the last stack is needed only in part we split some off, and the part split off counts as used.
static func spend(equipment: HumanEquipment, recipe: BuildRecipeData, storage: Array[ItemInstance] = []) -> bool:
	if not can_afford(equipment, recipe, storage):  # First we ask whether it is enough (a query point)
		return false  # If not enough, we deduct nothing
	for id: StringName in recipe.costs:  # Then we deduct kind by kind
		var need: int = recipe.costs[id]  # How many more we still need to deduct
		var stacks: Array = []  # Every stack of this kind, together with the container that holds it
		for pair: Array in _stacks_with_owner(equipment, storage):  # Each stack on the body and in the crates (the ones on the body come first)
			if pair[0].data.id == id:  # If it is of this kind,
				stacks.append(pair)  # we note it down
		for pair: Array in stacks:  # We deduct stack by stack
			if need <= 0:  # If we have deducted enough,
				break
			var stack: ItemInstance = pair[0]  # This stack
			var owner: ItemInstance = pair[1]  # The container that holds it
			if stack.get_count() <= need:  # If the whole stack must be used up,
				need -= stack.get_count()  # we need to deduct this much less
				owner.take_out(stack)  # we take the whole stack away through the container's fixed entry (taking it away means it is used)
			else:  # In other cases only part of it is used,
				stack.split_off(need, ItemCatalog.issue_uid())  # we split off need pieces (nobody wants the part split off, so it counts as used)
				need = 0  # We have deducted enough
	return true  # We tell the caller: the deduction is done


## Called by count_materials(): every stack of things on the body and in the crates (not counting the equipment and the crates themselves), looked up layer by layer.
static func _stacks_on(equipment: HumanEquipment, storage: Array[ItemInstance]) -> Array[ItemInstance]:
	var result: Array[ItemInstance] = []  # We prepare a list
	for pair: Array in _stacks_with_owner(equipment, storage):  # Each stack and the container that holds it
		result.append(pair[0])  # We only want the stack
	return result  # Hand back every stack


## Called by spend() and _stacks_on(): every stack of things on the body and in the crates together with the container holding it, handing back [[that stack, container], ...]; everything on the body (including inside small bags) comes before the crates, so we deduct from the body first.
static func _stacks_with_owner(equipment: HumanEquipment, storage: Array[ItemInstance]) -> Array:
	var worn: Array[ItemInstance] = []  # Every piece of equipment on the body
	for slot: StringName in HumanEquipment.SLOTS:  # Each slot
		var item := equipment.get_equipped(slot)  # What is worn in this slot
		if item != null:  # If something is worn,
			worn.append(item)  # we note it down
	return _stacks_in(worn) + _stacks_in(storage)  # First those on the body, then those in the crates


## Called by _stacks_with_owner(): in several containers (looking layer by layer inward), every stack of things together with the container holding it.
static func _stacks_in(roots: Array[ItemInstance]) -> Array:
	var result: Array = []  # We prepare a list
	var containers: Array[ItemInstance] = roots.duplicate()  # The containers we still have to look inside
	while not containers.is_empty():  # While there are containers we have not looked at, we keep looking
		var container: ItemInstance = containers.pop_front()  # Take one out in order
		for placement in container.get_placements():  # Each item inside it
			result.append([placement.item, container])  # Note down this item and the container holding it
			if placement.item.data.is_container():  # If it can itself hold things (a small bag),
				containers.append(placement.item)  # we will look inside it later too
	return result  # Hand back every stack and the container holding it
