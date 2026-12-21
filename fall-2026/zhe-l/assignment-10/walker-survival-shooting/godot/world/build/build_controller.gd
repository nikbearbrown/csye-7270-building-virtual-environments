# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name BuildController  # Global class name: building in the base
extends Node  # It only handles the flow and has no position of its own; the ghost is something it creates and hangs on the map
## Building furniture by pressing B in the base (Assignment 10 brief, section 1; no crafting table, decided by the user on 2026-12-20). It lives only in the base map base_map.tscn, so pressing B in the raid map does nothing.
## The flow: press B -> build menu (BuildMenu, also usable by keyboard) -> choose one kind -> a ghost of that furniture appears in front of the protagonist, green = it fits, red = it does not fit,
## we walk and turn the view to move it, R turns it 90 degrees, left click or Enter places it, Esc or B stops placing.
## The conditions for it to fit (query point can_place_here()): there is flat ground under our feet, about the same height as the protagonist, there is ground under all four corners, it does not overlap a wall / furniture / character, and the materials on the body and in the base crates are enough (BuildCost.can_afford()).
## When we place it, first we deduct the materials (BuildCost.spend(), the body first), then ask the backend GearService to register it, and finally ask the base map BaseMap to put it out; the save happens at the next save moment.
## Dismantling (decided by the user on 2026-12-20: dismantling refunds all the materials): choose "Dismantle" in the menu -> the nearest piece of furniture in front of the protagonist lights up (yellow = can be dismantled, red = there are still things in the crate, so it cannot), left click or Enter dismantles it, Esc or B stops dismantling.
## The refunded materials go into a parts crate that appears on the spot (decided by the user on 2026-12-21: the backpack may already be full, so we do not put them on the body); the parts crate takes up 2 x 2 cells, can only be taken from, and disappears when it is emptied and closed. Even when the refund is empty, one still appears.
## This node must be last in the map: Godot hands keys nobody caught first to the nodes later in the order, so that while placing the ghost, Esc and left click reach us first and are not taken by the player brain to release the mouse.


# ============================================================
# Constants
# ============================================================
const BUILD_ACTION := &"build"  # The action name of "Build" in the input map (B)
const MENU_SCENE_PATH := "res://world/build/build_menu.tscn"  # The build menu; loaded only when used (the menu's script also needs to know BuildController, and if both read each other at the start they would read in a circle)
const VALID_COLOR := Color(0.3, 1.0, 0.4, 0.45)  # The colour of the ghost when it fits (translucent green)
const INVALID_COLOR := Color(1.0, 0.3, 0.3, 0.45)  # The colour of the ghost when it does not fit (translucent red)
const DISMANTLE_COLOR := Color(1.0, 0.85, 0.2, 0.4)  # When dismantling, the piece of furniture in front that can be dismantled lights up in this colour (translucent yellow)


# ============================================================
# Exported variables (@export): feel parameters
# ============================================================
@export var place_distance: float = 2.0  # How far in front of the protagonist the ghost is placed (metres, measured from the soles to the furniture's origin)
@export var snap_step: float = 0.1  # The grid the position snaps to (metres): the same as the map's furniture grid (the map's build_grid_cell_size_m)
@export var floor_tolerance: float = 0.4  # At most how much the ground under the furniture may differ in height from the protagonist's soles (metres): to stop it being placed on a floor above or below
@export var corner_tolerance: float = 0.05  # At most how much the ground under the four corners may differ in height from the middle (metres): to stop it hanging half in the air
@export var clearance: float = 0.03  # When checking for overlap, the box is raised and shrunk inward by this much (metres); touching the ground does not count as overlap
@export var dismantle_range: float = 3.0  # When dismantling, how far from the protagonist a piece of furniture may be to count as "the one in front" (metres, horizontal distance)
@export_range(0.0, 90.0) var dismantle_half_angle_degrees: float = 45.0  # When dismantling, within how many degrees left and right of the camera direction a piece of furniture counts as "in front"


# ============================================================
# Member variables
# ============================================================
var _menu: BuildMenu = null  # The build menu that is open; null when not open
var _recipe: BuildRecipeData = null  # The furniture being placed; null when not placing
var _ghost: Node3D = null  # The ghost; null when not placing
var _ghost_box := AABB()  # The size of the ghost model (relative to its own origin)
var _turns := 0  # How many 90-degree turns the ghost has made
var _can_place := false  # Whether the ghost fits right now; worked out every physics frame by can_place_here()
var _ghost_material: StandardMaterial3D = null  # The translucent material the ghost uses, switching between green and red
var _hint: CanvasLayer = null  # The operation hint at the bottom of the screen while placing the ghost or dismantling
var _dismantling := false  # Whether we are in the dismantling mode; turned on by start_dismantling(), turned off when we finish dismantling or cancel
var _target_key := ""  # The name of the piece of furniture in front while dismantling; empty = there is none in front
var _target_material: StandardMaterial3D = null  # The translucent colour laid over the piece in front while dismantling


# ============================================================
# Engine callbacks
# ============================================================
## Godot calls this when the input was not caught by the interface or the nodes after us: when not placing, B opens the menu; when placing, R turns, left click / Enter places, Esc / B stops placing.
func _unhandled_input(event: InputEvent) -> void:
	if _ghost != null or _dismantling:  # If we are placing a ghost or dismantling,
		_placing_input(event)  # we hand it to the key handling for placing a ghost / dismantling
	elif _menu == null and event.is_action_pressed(BUILD_ACTION):  # In other cases, if no menu is open and B was pressed,
		open_menu()  # we open the build menu


## Godot calls this every physics frame: while placing a ghost it moves it in front of the protagonist and works out whether it fits; while dismantling it finds the piece of furniture in front of the protagonist.
func _physics_process(_delta: float) -> void:
	if _dismantling:  # If we are dismantling,
		_update_target()  # we find the one in front and make it light up
		return
	if _ghost == null:  # If we are not placing,
		return  # we do nothing
	_move_ghost()  # Move it in front of the protagonist
	_can_place = can_place_here()  # Work out whether it fits
	_ghost_material.albedo_color = VALID_COLOR if _can_place else INVALID_COLOR  # Green when it fits, red when it does not


# ============================================================
# Feature functions
# ============================================================
## Called when B is pressed (_unhandled_input()) and by the tests: if the player can open the menu now (not looking at a lock, no other screen open, not holding the tablet), the build menu pops up.
func open_menu() -> void:
	var player := _player()  # The protagonist on this machine
	if player == null:  # If there is no protagonist,
		return
	var brain := _brain(player)  # The protagonist's brain
	if brain == null or not brain.can_open_overlay() or player.get_tablet_hold() != Humanoid.TabletHold.NONE:  # If it cannot open a screen now, or the tablet is in hand (R and the mouse must be left to the tablet),
		return  # we do not open it
	_menu = (load(MENU_SCENE_PATH) as PackedScene).instantiate()  # Create a new menu
	_menu.setup(BuildCost.count_materials(player.get_equipment(), _storage()))  # Tell it what materials are on the body and in the crates
	_menu.recipe_chosen.connect(_on_recipe_chosen)  # Once one is chosen, the ghost appears
	_menu.dismantle_chosen.connect(_on_dismantle_chosen)  # If "Dismantle" is chosen, we enter the dismantling mode
	_menu.cancelled.connect(_close_menu)  # If cancelled, we close it
	brain.open_overlay(_menu)  # Ask the player brain to put it on the screen (the brain stops the character and releases the mouse)


## Called when the menu is cancelled and after a choice is made: asks the player brain to close the menu.
func _close_menu() -> void:
	var player := _player()  # The protagonist on this machine
	if player != null and _brain(player) != null:  # If there is a protagonist,
		_brain(player).close_overlay()  # we ask the brain to close it (it deletes the menu and locks the mouse again)
	_menu = null  # The menu is gone


## Called by the menu's recipe_chosen signal: close the menu and start placing this kind of furniture.
func _on_recipe_chosen(recipe: BuildRecipeData) -> void:
	_close_menu()  # First we close the menu
	start_placing(recipe)  # Then the ghost appears


## Called by the menu's dismantle_chosen signal: close the menu and enter the dismantling mode.
func _on_dismantle_chosen() -> void:
	_close_menu()  # First we close the menu
	start_dismantling()  # Then we start looking for the furniture in front


## Called by _on_recipe_chosen() and the tests: show the ghost of this kind of furniture and start placing.
func start_placing(recipe: BuildRecipeData) -> void:
	cancel_placing()  # If we are still placing something else, we clear it away first
	_recipe = recipe  # Note which kind we are placing
	_turns = 0  # Start with no turn
	_ghost = recipe.scene.instantiate()  # Create the model as the ghost (it has no collision, so it does not block anyone)
	_ghost_box = BaseMap.measure_model(_ghost)  # Measure how big it is
	_ghost_material = StandardMaterial3D.new()  # A translucent material
	_ghost_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA  # Turn transparency on
	_ghost_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED  # Not affected by lighting, so it is clear in the dark too
	for mesh: Node in _ghost.find_children("*", "MeshInstance3D", true, false):  # Every mesh
		(mesh as MeshInstance3D).material_override = _ghost_material  # Replace it with the translucent one
	get_parent().add_child(_ghost)  # Put it into the map
	_move_ghost()  # Move it at once in front of the protagonist
	_show_hint(true)  # Show the operation hint


## Called on Esc / B and by the tests: clear away the ghost and stop placing.
func cancel_placing() -> void:
	if _ghost != null:  # If there is a ghost,
		_ghost.queue_free()  # we delete it
	_ghost = null  # There is no ghost any more
	_recipe = null  # We are not placing any furniture
	_can_place = false  # It does not fit (we are not placing)
	_show_hint(false)  # Hide the operation hint


## Called by the tests: are we placing a ghost now.
func is_placing() -> bool:
	return _ghost != null  # If there is a ghost, we are placing


## Called by the tests: hands back the ghost (the tests need to move it to a given place to check).
func get_ghost() -> Node3D:
	return _ghost  # Hand out the ghost


## Called on left click / Enter and by the tests: if it fits, deduct materials, register and put it out, handing back true; if it does not fit, change nothing and hand back false.
func try_place() -> bool:
	var player := _player()  # The protagonist on this machine
	if _ghost == null or player == null or not can_place_here():  # If we are not placing, or it does not fit (a query point, asked again at this moment),
		return false  # we change nothing
	if not BuildCost.spend(player.get_equipment(), _recipe, _storage()):  # First deduct the materials (the body first, then the crates); if they cannot be deducted (not enough),
		return false  # we change nothing
	var place := _ghost.global_position  # We place it at the ghost's position
	var key: String = Autoloads.gear_service().add_furniture(_recipe.id, place, _turns)  # Ask the backend to register it, and get its name
	var piece := {"key": key, "recipe": String(_recipe.id), "x": place.x, "y": place.y, "z": place.z, "turns": _turns}  # The same as what the backend noted down
	(get_parent() as BaseMap).spawn_piece(piece)  # Ask the base map to put it out
	cancel_placing()  # It is placed, so we clear away the ghost
	return true  # Tell the caller: it is placed


## Called by _physics_process() and try_place() (a query point, rule 3): does the ghost fit at its current position. It only answers.
func can_place_here() -> bool:
	var player := _player()  # The protagonist on this machine
	if _ghost == null or player == null:  # If we are not placing,
		return false  # it does not fit
	if not BuildCost.can_afford(player.get_equipment(), _recipe, _storage()):  # If the materials on the body and in the crates are not enough,
		return false  # it does not fit
	var space := _ghost.get_world_3d().direct_space_state  # The physics world
	var center := _ghost.global_position  # The ghost's origin (the bottom of the furniture)
	var floor_hit := _floor_at(space, center)  # The ground under the origin
	if floor_hit.is_empty() or absf(floor_hit["position"].y - player.global_position.y) > floor_tolerance:  # If there is no ground, or it differs too much from the protagonist's soles,
		return false  # it does not fit
	if floor_hit["normal"].y < 0.9:  # If the ground is sloped (stairs),
		return false  # it does not fit
	for corner: Vector3 in _corners():  # The four corners
		var hit := _floor_at(space, corner)  # The ground below
		if hit.is_empty() or absf(hit["position"].y - center.y) > corner_tolerance:  # If there is no ground, or it is uneven,
			return false  # it does not fit
	var shape := BoxShape3D.new()  # The box used to check for overlap: as big as the furniture, shrunk a little inward
	shape.size = (_ghost_box.size - Vector3.ONE * clearance * 2.0).max(Vector3.ONE * 0.01)  # The size: the furniture's size shrunk by clearance on each side, and at least 1 cm
	var query := PhysicsShapeQueryParameters3D.new()  # A query "does this shape touch anything"
	query.shape = shape  # Use this box
	query.transform = _ghost.global_transform * Transform3D(Basis.IDENTITY, _ghost_box.get_center() + Vector3.UP * clearance)  # Place it in the middle of the furniture, raised a little
	query.collision_mask = PhysicsLayers.WORLD | PhysicsLayers.CHARACTER_BODY  # Compare against walls, furniture and characters
	return space.intersect_shape(query, 1).is_empty()  # It fits only if it touches nothing


## Called by _physics_process() and start_placing(): move the ghost place_distance metres in front of the protagonist, snap it to the grid, drop it onto the ground, and turn it _turns times 90 degrees.
func _move_ghost() -> void:
	var player := _player()  # The protagonist on this machine
	if player == null:  # If there is no protagonist,
		return
	var forward := _flat_forward(player)  # The camera's horizontal direction
	var target := player.global_position + forward * place_distance  # In front of the protagonist
	target.x = snappedf(target.x, snap_step)  # Snap to the grid
	target.z = snappedf(target.z, snap_step)  # Snap to the grid
	var hit := _floor_at(_ghost.get_world_3d().direct_space_state, target)  # Drop to the ground
	target.y = hit["position"].y if not hit.is_empty() else player.global_position.y  # Drop onto the ground; if there is no ground below, use the same height as the protagonist
	_ghost.global_position = target  # Move it there
	_ghost.rotation = Vector3(0.0, _turns * PI * 0.5, 0.0)  # Turn it


## Called by can_place_here() and _move_ghost(): cast a line down from above a point and hand back the ground it hit ({"position", "normal"}); if it hits nothing, hand back an empty dictionary.
func _floor_at(space: PhysicsDirectSpaceState3D, point: Vector3) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(point + Vector3.UP * 1.5, point + Vector3.DOWN * 3.0, PhysicsLayers.WORLD)  # Cast from 1.5 metres above to 3 metres below, looking only at the world layer
	return space.intersect_ray(query)  # Hand back where it hit (an empty dictionary if it hits nothing)


## Called by can_place_here(): the positions in the world of the four corners of the ghost's bottom (shrunk a little inward, so they do not land exactly on a seam).
func _corners() -> Array[Vector3]:
	var result: Array[Vector3] = []  # We prepare a list
	var low := _ghost_box.position + Vector3(clearance, 0.0, clearance)  # The smallest corner of the bottom
	var high := _ghost_box.end - Vector3(clearance, 0.0, clearance)  # The largest corner of the bottom
	for x: float in [low.x, high.x]:  # The left and right sides of the bottom
		for z: float in [low.z, high.z]:  # The front and back sides of the bottom
			result.append(_ghost.global_transform * Vector3(x, 0.0, z))  # Convert into the world
	return result  # Hand back the four corners


## Called by _unhandled_input() while placing a ghost: R turns 90 degrees; left click or Enter places it; Esc or B stops placing. Space does not count as placing (space is jump).
func _placing_input(event: InputEvent) -> void:
	if _dismantling:  # If we are dismantling,
		_dismantling_input(event)  # we hand it to the dismantling key handling
		return
	if event.is_action_pressed(&"inventory_rotate"):  # R,
		_turns = (_turns + 1) % Autoloads.gear_service().QUARTER_TURNS  # turn 90 degrees
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:  # Left click,
		try_place()  # place it (if it does not fit, we do nothing)
	elif event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER):  # Enter,
		try_place()  # place it (if it does not fit, we do nothing)
	elif event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(BUILD_ACTION):  # Esc or B,
		cancel_placing()  # stop placing
	else:
		return  # We ignore other keys and leave them to the player brain
	get_viewport().set_input_as_handled()  # A key we used up does not reach the player brain (Esc will not release the mouse)


## Called by _placing_input() while dismantling: left click or Enter dismantles the piece in front; Esc or B stops dismantling.
func _dismantling_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:  # Left click,
		try_dismantle()  # dismantle (if it cannot be dismantled, we do nothing)
	elif event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER):  # Enter,
		try_dismantle()  # dismantle
	elif event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(BUILD_ACTION):  # Esc or B,
		cancel_dismantling()  # stop dismantling
	else:
		return  # We ignore other keys and leave them to the player brain
	get_viewport().set_input_as_handled()  # A key we used up does not reach the player brain


## Called when placing a ghost or dismantling starts and ends: show or hide the operation hint at the bottom of the screen.
func _show_hint(shown: bool) -> void:
	if not shown:  # If we want to hide it,
		if _hint != null:  # if there is a hint,
			_hint.queue_free()  # we delete it
		_hint = null  # There is no hint any more
		return
	if _hint != null:  # If there already is one,
		return
	_hint = CanvasLayer.new()  # Create a new layer
	var label := Label.new()  # One line of text
	label.text = tr("UI_BUILD_DISMANTLE_HINT" if _dismantling else "UI_BUILD_PLACING_HINT")  # When dismantling, "Left click / Enter: dismantle ..."; when placing, "Left click / Enter: place  R: rotate ..."
	label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)  # Place it at the bottom middle of the screen
	label.offset_top = -80.0  # 80 pixels from the bottom edge
	label.add_theme_font_size_override("font_size", 24)  # Make the text big enough
	label.add_theme_constant_override("outline_size", 6)  # An outline, so it is readable in bright places too
	label.add_theme_color_override("font_outline_color", Color.BLACK)  # The outline is black
	_hint.add_child(label)  # Put the text into this layer
	add_child(_hint)  # Put this layer into the picture


## Called from various places: the body of the protagonist on this machine in this map.
func _player() -> Humanoid:
	for body: Node in get_tree().get_nodes_in_group(PlayerController.PLAYER_GROUP):  # In the players group
		if get_parent().is_ancestor_of(body) and body is Humanoid:  # The one that is in this map
			return body
	return null


## Called by open_menu() and _close_menu(): the protagonist's brain (PlayerController).
func _brain(player: Humanoid) -> PlayerController:
	for child: Node in player.get_children():  # Among the body's children
		if child is PlayerController:  # The one that is the brain
			return child
	return null


## Called from various places: the crate item of every crate in the base (the materials for building can also be deducted from them).
func _storage() -> Array[ItemInstance]:
	var result: Array[ItemInstance] = []  # We prepare a list
	var map := get_parent() as BaseMap  # The base map
	if map == null:  # If we are not in the base,
		return result  # there are no crates
	for box: StorageBox in map.get_boxes().values():  # Each crate
		if box.get_container() != null:  # If the crate has been built,
			result.append(box.get_container())  # we put the crate item into the list
	return result


# ============================================================
# Feature functions: dismantling (decided by the user on 2026-12-20: dismantling refunds all the materials)
# ============================================================
## Called after "Dismantle" is chosen in the menu and by the tests: enter the dismantling mode and start looking for furniture in front of the protagonist.
func start_dismantling() -> void:
	cancel_placing()  # If we are still placing a ghost, we clear it away first
	_dismantling = true  # Enter the dismantling mode; _physics_process() looks for the one in front every frame
	_target_material = StandardMaterial3D.new()  # The translucent colour laid over the piece in front
	_target_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA  # Turn transparency on
	_target_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED  # Not affected by lighting
	_update_target()  # Look once at once
	_show_hint(true)  # Show the operation hint


## Called on Esc / B, after dismantling is done, and by the tests: leave the dismantling mode, and the piece in front no longer lights up.
func cancel_dismantling() -> void:
	_set_target("")  # The piece in front no longer lights up
	_dismantling = false  # Leave the dismantling mode
	_show_hint(false)  # Hide the operation hint


## Called by the tests: the name of the piece of furniture in front while dismantling (empty = there is none, or we are not dismantling).
func get_dismantle_target() -> String:
	return _target_key  # Hand out the name


## Called every frame while dismantling and before dismantling (a query point, rule 3): can this piece of furniture be dismantled. The furniture must exist; if it is a crate, it must be empty (things do not vanish together with the furniture). It only answers.
func can_dismantle(key: String) -> bool:
	var map := get_parent() as BaseMap  # The base map
	if map == null or not map.get_pieces().has(key):  # If there is no such piece of furniture,
		return false  # it cannot be dismantled
	var box: StorageBox = map.get_boxes().get(key)  # Its crate (null if it is not a crate)
	return box == null or box.get_container() == null or box.get_container().get_placements().is_empty()  # Either it is not a crate, or the crate is empty


## Called on left click / Enter and by the tests: dismantle the piece in front and refund all the materials, handing back true; if there is none in front or it cannot be dismantled, change nothing and hand back false.
func try_dismantle() -> bool:
	var player := _player()  # The protagonist on this machine
	var key := _target_key  # The piece in front
	if player == null or key == "" or not can_dismantle(key):  # If there is no protagonist, nothing in front, or it cannot be dismantled (a query point, asked again at this moment),
		return false  # we change nothing
	cancel_dismantling()  # First we leave the dismantling mode (the piece in front no longer lights up)
	var map := get_parent() as BaseMap  # The base map
	var spot := _footprint_center(map.get_pieces()[key])  # Note the middle of the spot this furniture occupies (on its bottom): the parts crate will appear here
	var recipe := BuildRecipeData.find(Autoloads.gear_service().remove_furniture(key))  # Ask the backend to remove this furniture's record, and get its recipe
	map.remove_piece(key)  # Ask the base map to delete it
	var parts_key: String = Autoloads.gear_service().add_parts_box(spot)  # Ask the backend to register a parts crate
	var parts_box := map.spawn_parts_box({"key": parts_key, "x": spot.x, "y": spot.y, "z": spot.z})  # Ask the base map to put it out on the spot
	if recipe != null:  # If the recipe still exists,
		_refund(parts_box, recipe)  # we put all the refunded parts into the parts crate
	return true  # Tell the caller: it is dismantled


## Called by try_dismantle(): refund all the materials by the recipe: create new stacks by how many fit in one cell, and put them into free spots of the parts crate (the parts crate has 10 x 100 cells, decided by the user on 2026-12-21, which is enough).
func _refund(parts_box: StorageBox, recipe: BuildRecipeData) -> void:
	var container := parts_box.get_container()  # The parts crate as an item
	for id: StringName in recipe.costs:  # Each kind of material
		var data := ItemCatalog.get_data(id) if ItemCatalog.data_path(id) != "" else null  # The definition of this material (null if it was deleted from the item table)
		if data == null:  # If this material no longer exists,
			continue  # we skip it
		var left: int = recipe.costs[id]  # How many more we still have to refund
		while left > 0:  # While we have not finished refunding, we go on refunding one stack
			var item := ItemCatalog.make_instance(id, mini(left, data.max_stack))  # Create a new stack, at most a full cell
			left -= item.get_count()  # We have this much less to refund
			var free := container.find_free_spot(item)  # Ask the parts crate for the first free spot
			if free.is_empty():  # If by chance it no longer fits (the cells are full),
				push_warning("The parts crate cannot fit %s" % id)  # we give a reminder, and this stack is not put in
				continue
			container.place(item, free["block"], free["x"], free["y"], free["rotated"])  # Put it in through the container's fixed entry


## Called by try_dismantle(): the middle of the spot a piece of furniture occupies, on its bottom face (world coordinates). We measure its model (Visual), and it is also right if the furniture has been turned.
func _footprint_center(piece: Node3D) -> Vector3:
	var visual := piece.get_node_or_null("Visual") as Node3D  # The furniture's model
	if visual == null:  # If there is no model (this does not happen, it is just a safeguard),
		return piece.global_position  # we use the furniture's origin
	var size := BaseMap.measure_model(visual)  # Measure how big the model is (relative to the model itself)
	var center := visual.global_transform * size.get_center()  # The middle of the model, converted to world coordinates
	return Vector3(center.x, piece.global_position.y, center.z)  # For the height we use the bottom of the furniture


## Called every frame by _physics_process() while dismantling: find the nearest piece of furniture in front of the protagonist (close enough, within dismantle_half_angle_degrees degrees left and right of the camera direction) and make it light up.
func _update_target() -> void:
	var player := _player()  # The protagonist on this machine
	var map := get_parent() as BaseMap  # The base map
	if player == null or map == null:  # If there is no protagonist or we are not in the base,
		_set_target("")  # there is nothing in front
		return
	var forward := _flat_forward(player)  # The camera's horizontal direction
	var best_key := ""  # The nearest piece
	var best_distance := INF  # How far it is
	var pieces := map.get_pieces()  # Every piece of furniture
	for key: String in pieces:  # We look at them one by one
		var to_piece := pieces[key].global_position - player.global_position  # From the protagonist to the furniture
		to_piece.y = 0.0  # We only look at the horizontal direction
		var distance := to_piece.length()  # How far
		if distance > dismantle_range or distance < 0.001:  # If it is too far (or exactly under our feet, so we cannot tell the direction),
			continue  # it does not count
		if forward.angle_to(to_piece) > deg_to_rad(dismantle_half_angle_degrees):  # If it is not in front,
			continue  # it does not count
		if distance < best_distance:  # If it is closer than the one found,
			best_key = key  # we note it down
			best_distance = distance
	_set_target(best_key)  # Make it light up (if there is none, it is empty)


## Called by _update_target() and cancel_dismantling(): change the piece in front: the old one no longer lights up, and the new one gets the colour (yellow if it can be dismantled, red if it cannot).
func _set_target(key: String) -> void:
	var map := get_parent() as BaseMap  # The base map
	if map != null and _target_key != "" and _target_key != key:  # If the piece has changed,
		_paint(map.get_pieces().get(_target_key), null)  # the old one no longer lights up
	_target_key = key  # Note down the new one
	if map != null and key != "":  # If there is a new one,
		_target_material.albedo_color = DISMANTLE_COLOR if can_dismantle(key) else INVALID_COLOR  # Yellow if it can be dismantled, red if it cannot
		_paint(map.get_pieces().get(key), _target_material)  # Lay the colour over it


## Called by _set_target(): lay a layer of colour over every mesh of a piece of furniture (material_overlay, the original material stays unchanged); hand in null to take it off.
func _paint(piece: Node, material: Material) -> void:
	if piece == null:  # If the furniture is already gone,
		return
	for mesh: Node in piece.find_children("*", "MeshInstance3D", true, false):  # Every mesh
		(mesh as MeshInstance3D).material_overlay = material  # Lay it over (or take it off)


## Called by _move_ghost() and _update_target(): which way the camera faces on the horizontal plane (length 1); with no camera, we take it as facing -Z.
func _flat_forward(player: Humanoid) -> Vector3:
	var camera := player.get_viewport().get_camera_3d()  # The camera that is shooting the picture
	var forward := -camera.global_basis.z if camera != null else Vector3.FORWARD  # Which way the camera faces
	forward.y = 0.0  # We only want the horizontal direction
	return forward.normalized() if not forward.is_zero_approx() else Vector3.FORWARD  # Make it length 1; when it points exactly up or down, we take it as facing forward
