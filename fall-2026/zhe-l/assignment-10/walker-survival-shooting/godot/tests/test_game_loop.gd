# ============================================================
# Class declaration: what we extend and what this whole script does
# ============================================================
extends SceneTree  # we extend SceneTree: it runs directly with --script, and GameFlow switches the scenes
## Headless test of the Assignment 10 resource loop: boot → start screen (sitting on the steps, press start to stand up) → base → sortie choice → raid map → unlock the exit door → extract back to base → build furniture (materials on the body, materials in the base crate) → restart the game and read it back → dismantle (parts go into a parts crate in place) → autosave.
## The recipes' material counts are all 0 now (decided by the user on 2026-12-21); to check "materials spent" and "materials refunded", the start of section 5 temporarily changes the small crate's recipe in memory to 2 wood boards + 2 nuts (the test's own numbers, not a design, never written back to the file).
## It is also the test for brief 3.8 item 10, "when we save": one save on departure and one on extracting back to base; things changed in the raid map without extracting leave the file unchanged; the autosave only saves when its time is up.
## Run (in the working folder): ./scripts/run-test.sh test_game_loop.gd 60
## Saves are written under walker_save_tests/test_game_loop/ in the system temp folder, never touching the player's real save.
## It only reads what can be seen (brief section 2): the current scene's scene_file_path, the player's position, the transcript the backend hands back, the items in the backpack, the control holding focus, the save files on disk.
## The player is placed directly at the target position (not walked there), so this cannot prove: whether walking gets there, whether the drone can see us, whether the picture looks right. Those need a real playthrough.

# ============================================================
# Constants
# ============================================================
const TEST_DIR := "walker_save_tests/test_game_loop"  # the level we use under the temp folder
const BOOT := "res://game/boot/boot.tscn"  # the boot screen (the project's main scene)
const SEAT := Vector3(2.0, -0.77, 56.81)  # where the player sits on the start screen (TitleSeat in the base map)
const BASE := "res://maps/base/base_map.tscn"  # the base
const RAID := "res://maps/drone_test/drone_test_layout.tscn"  # raid map 1
const SPAWN := Vector3(5.0842423, -1.3134437, 66.3416)  # the spawn point of both maps (SouthRight tunnel)

# ============================================================
# Member variables
# ============================================================
var _passes := 0  # how many checks passed
var _failures := 0  # how many checks failed
var _flow: Node  # the host GameFlow (autoload)
var _gear: Node  # the backend GearService (autoload)
var _dir := ""  # the save folder for this test run
var _small_box_recipe: BuildRecipeData  # the small crate's recipe: the test changes its material counts in memory, and holding it stops it from being reloaded

# ============================================================
# Engine callbacks
# ============================================================
## Godot calls this once when this script starts as a SceneTree.
func _initialize() -> void:
	_run()

# ============================================================
# Feature functions
# ============================================================
## Called by _initialize(): we check in the order of one loop, then delete the temp folder, print the summary and exit.
func _run() -> void:
	TranslationServer.set_locale("zh_CN")
	await process_frame
	_flow = root.get_node("GameFlow")
	_gear = root.get_node("GearService")
	_dir = OS.get_temp_dir().path_join(TEST_DIR)
	_remove_tree(_dir)
	DirAccess.make_dir_recursive_absolute(_dir)
	_flow.save_dir = _dir  # saves are written to the temp folder
	await _check_start_menu()
	await _check_base_arrival()
	await _check_sortie()
	await _check_raid_and_extract()
	await _check_build()
	await _check_reload()
	await _check_dismantle()
	await _check_autosave()
	_remove_tree(_dir)
	_finish()


## Start screen: the main scene is the boot screen; it opens the base, the player sits on the steps and cannot move, the start screen's camera is filming, "Start game" holds focus;
## after pressing it the player stands up and the camera turns over, and after about 1 second the screen is removed and the player camera takes over again.
func _check_start_menu() -> void:
	print("== 1. Start screen ==")
	_check("The project's main scene is the boot screen", ProjectSettings.get_setting("application/run/main_scene") == BOOT)
	change_scene_to_file(BOOT)
	await _frames(10)
	_check("After boot we arrived at the base", current_scene.scene_file_path == BASE)
	var player := _player()
	var brain := _brain(player)
	_check("The start screen covers the picture", brain.get_overlay() is StartMenu)
	var focused := root.gui_get_focus_owner()
	_check("\"Start game\" has focus", focused != null and focused.name == "Start")
	_check("The player sits in the seat on the steps", player.is_seated() and player.global_position.distance_to(SEAT) < 0.05)
	_check("The start screen's camera is filming", root.get_camera_3d() != null and root.get_camera_3d().name == "TitleCamera")
	var down := InputEventAction.new()  # hold "move forward"
	down.action = &"move_forward"
	down.pressed = true
	Input.parse_input_event(down)
	await _frames(20)
	_check("Pressing move forward while seated does not move us", player.global_position.distance_to(SEAT) < 0.05)
	down.pressed = false
	Input.parse_input_event(down)
	(focused as Button).pressed.emit()  # press it (the keyboard Enter key does exactly this)
	await _frames(30)
	_check("Halfway through the turn: the screen is still there", brain.get_overlay() is StartMenu)
	_check("Halfway through the turn: still standing up", player.is_seated())
	await _frames(40)
	_check("Turn finished: the screen is removed", brain.get_overlay() == null)
	_check("Turn finished: standing up", not player.is_seated())
	_check("Turn finished: the player camera is filming", root.get_camera_3d() != null and root.get_camera_3d().name == "PlayerCamera")


## Arriving at the base: the scene is the base, GameFlow knows we are in the base; a new game starts with nothing on the body.
func _check_base_arrival() -> void:
	print("== 2. Arriving at the base ==")
	_check("The base is shown", current_scene.scene_file_path == BASE)
	var player := _player()
	_check("There is a player", player != null)
	_check("GameFlow knows we are in the base", _flow.is_in_base())
	_check("A new game wears nothing", _gear.get_loadout().is_empty())
	_check("The base has no static player scale reference", current_scene.get_node_or_null("Layout/Visual/PlayerScaleReference") == null)


## Sortie: walking into the SouthLeft tunnel shows the "sortie" prompt; pressing F (the body sends interacted) pops up the sortie choice, and the first button holds focus; Esc cancels; opening it again and choosing a map → save, switch to the raid map, and what we wear follows us.
func _check_sortie() -> void:
	print("== 3. Sortie ==")
	var player := _player()
	var sortie: SortiePoint = current_scene.get_node("SortiePoint")
	_check("We cannot sortie while at the spawn point", not sortie.can_interact(player))
	player.global_position = Vector3(-5.0, -1.5, 64.0)  # place us inside the SouthLeft tunnel
	await _frames(2)
	_check("Walking into the tunnel lets us sortie", sortie.can_interact(player))
	_check("The prompt says \"sortie\"", tr(sortie.get_interact_prompt(player)) == "出击")  # DATA STRING: compared with the zh_CN UI text
	var pack := ItemCatalog.make_instance(&"school_pack")  # wear a school pack on the body and put one screw in it
	player.get_equipment().equip(HumanEquipment.SLOT_BACKPACK, pack)
	var screw := ItemCatalog.make_instance(&"screw_item")
	player.get_equipment().auto_store(screw)
	var brain := _brain(player)
	player.interacted.emit(sortie)  # the body finished interacting with F (the brain listens to this signal)
	await _frames(2)
	var overlay: Node = brain.get_overlay()
	_check("The sortie choice screen popped up", overlay is MapSelect)
	var focused := root.gui_get_focus_owner()
	_check("The first button holds focus and reads \"Raid map 1\"", focused is Button and (focused as Button).text == "出击地图 1")  # DATA STRING: compared with the zh_CN UI text
	var cancel := InputEventAction.new()  # press Esc
	cancel.action = &"ui_cancel"
	cancel.pressed = true
	root.push_input(cancel)
	await _frames(2)
	_check("Esc cancels, the screen is closed", brain.get_overlay() == null)
	_check("There is no save before departure", not FileAccess.file_exists(_dir.path_join(_flow.BACKPACK_FILE)))
	player.interacted.emit(sortie)
	await _frames(2)
	(root.gui_get_focus_owner() as Button).pressed.emit()  # Enter picks the first map
	await _frames(5)
	_check("We saved on departure (save moment 1)", FileAccess.file_exists(_dir.path_join(_flow.BACKPACK_FILE)))
	_check("The raid map is shown", current_scene.scene_file_path == RAID)
	var raider := _player()
	_check("The player is at the raid map's spawn point", raider != null and raider.global_position.distance_to(SPAWN) < 0.5)
	var worn: ItemInstance = raider.get_equipment().get_equipped(HumanEquipment.SLOT_BACKPACK) if raider != null else null
	_check("The school pack came along (same unique ID)", worn != null and worn.uid == pack.uid)
	_check("The screw in the school pack is there too", worn != null and worn.get_placements().any(func(p) -> bool: return p.item.uid == screw.uid))
	_check("In the raid map GameFlow knows we are not in the base", not _flow.is_in_base())


## Raid map: picking things up does not save; standing in the extraction point with the door locked does not count down; with the door open, standing in it starts counting, walking out restarts the count; after a full 10 seconds we extract to base automatically, it saved, and what we picked up is on the body.
func _check_raid_and_extract() -> void:
	print("== 4. Raid map and extraction ==")
	var player := _player()
	var bytes := FileAccess.get_file_as_bytes(_dir.path_join(_flow.BACKPACK_FILE))  # what was saved on departure
	var nut := ItemCatalog.make_instance(&"nut_item")  # pick up a nut in the raid map
	player.get_equipment().auto_store(nut)
	await _frames(30)
	_check("Picked up something in the raid map: the save did not change", FileAccess.get_file_as_bytes(_dir.path_join(_flow.BACKPACK_FILE)) == bytes)
	var exit: ExtractionPoint = current_scene.get_node("Extraction/ExtractionPoint")
	var lock: KeypadLock = current_scene.get_node("Extraction/ExitDoor/Lock")
	_check("The map has an exit door lock that Locke can detect", lock.is_in_group(KeypadLock.LOCKE_GROUP))
	_check("The extraction point does not need F", not exit.can_interact(player))
	player.global_position = Vector3(-5.0, -1.5, 68.0)  # place us inside the extraction point behind the door
	await _frames(60)
	_check("Door locked: standing in the extraction point still cannot extract", not exit.can_extract(player))
	_check("Door locked: no countdown", is_equal_approx(exit.get_seconds_left(), exit.extract_seconds))
	_check("The exit door blocks the way", _blocked(Vector3(-5.0, -0.5, 64.0), Vector3(-5.0, -0.5, 68.0)))
	_check("The walls on both sides of the door block too", _blocked(Vector3(-6.5, -0.5, 64.0), Vector3(-6.5, -0.5, 68.0)) and _blocked(Vector3(-3.5, -0.5, 64.0), Vector3(-3.5, -0.5, 68.0)))
	for digit: String in lock.code:  # type in the code
		lock.press_key(int(digit))
	lock.try_open()  # turn the door handle
	await _frames(2)
	_check("The door lock opened", lock.is_open())
	_check("With the door open the way is clear", not _blocked(Vector3(-5.0, -0.5, 64.0), Vector3(-5.0, -0.5, 68.0)))
	_check("Door open, standing in the extraction point: we can extract", exit.can_extract(player))
	await _frames(120)  # wait another 2 seconds
	var left := exit.get_seconds_left()
	_check("After about 2 seconds: about 8 seconds left", left > 7.5 and left < 8.5)
	_check("The screen shows \"Extracting... 8 seconds left\"", _countdown_text(exit) == "撤离中……还有 8 秒")  # DATA STRING: compared with the zh_CN UI text
	_check("Not 10 seconds yet: still in the raid map", current_scene.scene_file_path == RAID)
	player.global_position = Vector3(-5.0, -1.5, 63.0)  # walk out of the door
	await _frames(2)
	_check("Door open but standing outside it: cannot extract", not exit.can_extract(player))
	_check("Walked out: the count restarts", is_equal_approx(exit.get_seconds_left(), exit.extract_seconds))
	_check("Walked out: the countdown is hidden", _countdown_text(exit) == "")
	player.global_position = Vector3(-5.0, -1.5, 68.0)  # walk back in
	var number_before := _save_number(_flow.BACKPACK_FILE)
	await _frames(560)  # wait 9.3 seconds: not there yet
	_check("A bit over 9 seconds: not extracted yet", current_scene.scene_file_path == RAID)
	await _frames(60)  # 1 more second: past 10 seconds
	await _frames(5)
	_check("After a full 10 seconds we automatically went back to the base", current_scene.scene_file_path == BASE)
	_check("The player is at the SouthRight spawn point", _player().global_position.distance_to(SPAWN) < 0.5)
	_check("We saved on coming back from extraction (save moment 2)", _save_number(_flow.BACKPACK_FILE) == number_before + 1)
	var backpack: Dictionary = _gear.get_loadout().get("backpack", {})
	_check("The nut we picked up was saved", JSON.stringify(backpack).contains("\"nut_item\""))


## Building: pressing B pops up the menu, and the first button that can be pressed holds focus; with enough materials, placing on open ground succeeds, the materials are spent, and the backend records it; placing on a column fails (the rails have had no collision since 2026-12-21, so placing on the rails works); without materials it fails.
func _check_build() -> void:
	print("== 5. Building ==")
	var all_zero := true  # whether the material counts in the recipe files are all 0
	for recipe: BuildRecipeData in BuildRecipeData.list_all():  # every recipe
		for id: StringName in recipe.costs:  # every material
			all_zero = all_zero and recipe.costs[id] == 0  # a single non-0 count makes it wrong
	_check("The recipes' material counts are all 0 (decided by the user on 2026-12-21)", all_zero)
	_small_box_recipe = BuildRecipeData.find(&"small_box")  # hold the small crate's recipe: while someone holds it, it stays in memory and is not read from the file again
	_small_box_recipe.costs = {&"wood_board_item": 2, &"nut_item": 2}  # the test's own numbers: changed temporarily in memory so the checks below can see materials being spent
	var player := _player()
	var equipment: HumanEquipment = player.get_equipment()
	for id: StringName in [&"wood_board_item", &"wood_board_item", &"nut_item"]:  # the small crate needs 2 wood boards + 2 nuts (we already have 1 nut from extraction)
		_check("Put into the school pack: " + String(id), equipment.auto_store(ItemCatalog.make_instance(id)) == HumanEquipment.EQUIP_OK)
	var controller: BuildController = current_scene.get_node("BuildController")
	var brain := _brain(player)
	controller.open_menu()
	await _frames(2)
	_check("Pressing B pops up the build menu", brain.get_overlay() is BuildMenu)
	var focused := root.gui_get_focus_owner()
	_check("Focus is on a button that can be pressed", focused is Button and not (focused as Button).disabled)
	(brain.get_overlay() as BuildMenu).cancelled.emit()  # cancel
	await _frames(2)
	_check("After cancelling the menu is closed", brain.get_overlay() == null)
	var small_box := BuildRecipeData.find(&"small_box")
	player.global_position = Vector3(0.0, 0.0, 13.0)  # stand on the central platform, column Column_07 is 2 metres ahead (z 15)
	brain.look_toward(PI)  # the camera faces +Z: the ghost is placed 2 metres in front of the player, right on the column
	await _frames(2)
	controller.start_placing(small_box)
	await _frames(3)
	_check("Cannot place on the column (overlaps the column)", not controller.can_place_here())
	_check("When it cannot be placed, pressing does nothing", not controller.try_place())
	player.global_position = await _find_clear_spot(controller, small_box)  # find a patch of open ground where it fits
	await _frames(3)
	_check("It can be placed on open ground", controller.can_place_here())
	var before: Dictionary = BuildCost.count_materials(equipment)
	_check("Placing succeeded", controller.try_place())
	await _frames(2)
	var after: Dictionary = BuildCost.count_materials(equipment)
	_check("2 wood boards were spent", before.get(&"wood_board_item", 0) - after.get(&"wood_board_item", 0) == 2)
	_check("2 nuts were spent", before.get(&"nut_item", 0) - after.get(&"nut_item", 0) == 2)
	_check("The backend recorded 1 piece of furniture", _gear.get_furniture().size() == 1)
	var boxes: Dictionary = (current_scene as BaseMap).get_boxes()
	_check("The base has one more crate", boxes.size() == 1)
	_check("After placing the ghost was put away", not controller.is_placing())
	controller.start_placing(small_box)  # out of materials, try one more
	await _frames(3)
	_check("No materials: cannot place", not controller.can_place_here())
	_check("No materials: pressing does nothing", not controller.try_place())
	controller.cancel_placing()
	var box: StorageBox = boxes.values()[0]  # the first crate
	for id: StringName in [&"wood_board_item", &"wood_board_item", &"nut_item", &"nut_item"]:  # put the materials in the crate, none on the body
		_check("Put into the crate: " + String(id), _put_in(box.get_container(), ItemCatalog.make_instance(id)))
	_check("There are no wood boards on the body", BuildCost.count_materials(equipment).get(&"wood_board_item", 0) == 0)
	player.global_position = await _find_clear_spot(controller, small_box)  # find another patch of open ground
	await _frames(3)
	_check("Materials in a base crate: it can be placed", controller.can_place_here())
	_check("Placing with the crate's materials succeeded", controller.try_place())
	await _frames(2)
	_check("The materials in the crate were used up", box.get_container().get_placements().is_empty())
	_check("The backend recorded 2 pieces of furniture", _gear.get_furniture().size() == 2)
	_check("The base has two crates", (current_scene as BaseMap).get_boxes().size() == 2)
	var screw := ItemCatalog.make_instance(&"screw_item")  # put a screw into the first crate, the next section checks whether it was kept
	_check("The screw went into the first crate", _put_in(box.get_container(), screw))
	_check("Saving succeeded", _flow.save_game())


## Restarting the game (reading the save): the crates we built are still in place with the screw inside; what we wear is still there.
func _check_reload() -> void:
	print("== 6. Reloading the save ==")
	var piece: Dictionary = _gear.get_furniture()[0]
	_flow.start_game()  # like reopening the game and clicking "start"
	await _frames(5)
	_check("Back in the base", current_scene.scene_file_path == BASE)
	var boxes: Dictionary = (current_scene as BaseMap).get_boxes()
	_check("The crate is still there", boxes.has(piece["key"]))
	var box: StorageBox = boxes.get(piece["key"])
	_check("The crate is in its old position", box != null and box.get_parent().global_position.distance_to(Vector3(piece["x"], piece["y"], piece["z"])) < 0.01)
	_check("The screw in the crate is still there", box != null and box.get_container().get_placements().any(func(p) -> bool: return p.item.data.id == &"screw_item"))
	var worn: ItemInstance = _player().get_equipment().get_equipped(HumanEquipment.SLOT_BACKPACK)
	_check("The school pack on the body is still there", worn != null)
	_check("Both pieces of furniture were read back", boxes.size() == 2)


## Dismantling: a crate with things inside in front of us cannot be dismantled; once emptied it can, the furniture is gone, a parts crate appears in its place, and the refunded materials are inside it (not on the body);
## nothing can be put into the parts crate; after saving and reading again it is still there; once emptied, putting the tablet down makes it disappear; an empty refund also makes one appear, and walking out of range makes it disappear.
func _check_dismantle() -> void:
	print("== 7. Dismantling ==")
	var map := current_scene as BaseMap
	var controller: BuildController = map.get_node("BuildController")
	var player := _player()
	var piece: Dictionary = _gear.get_furniture()[0]  # the crate with the screw in it
	var key: String = piece["key"]
	var place := Vector3(piece["x"], piece["y"], piece["z"])
	player.global_position = place - controller._flat_forward(player) * 1.5  # stand 1.5 metres in front of it, facing it
	await _frames(2)
	controller.start_dismantling()
	await _frames(2)
	_check("While dismantling, what is in front of us is this crate", controller.get_dismantle_target() == key)
	_check("The crate has a screw: cannot dismantle", not controller.can_dismantle(key))
	_check("When it cannot be dismantled, pressing does nothing", not controller.try_dismantle())
	var box: StorageBox = map.get_boxes()[key]
	for placement in box.get_container().get_placements().duplicate():  # empty the crate
		box.get_container().take_out(placement.item)
	_check("The crate is empty: it can be dismantled", controller.can_dismantle(key))
	var center := controller._footprint_center(map.get_pieces()[key])  # the middle of the place the furniture occupies
	var equipment: HumanEquipment = player.get_equipment()
	var before: Dictionary = BuildCost.count_materials(equipment)
	_check("Dismantled", controller.try_dismantle())
	await _frames(2)
	_check("The materials on the body did not change (refunds do not go on the body)", BuildCost.count_materials(equipment) == before)
	_check("The base no longer has this crate", not map.get_pieces().has(key) and not map.get_boxes().has(key))
	_check("The backend has only 1 piece of furniture left", _gear.get_furniture().size() == 1)
	_check("After dismantling the dismantle look ended", controller.get_dismantle_target() == "")
	var parts: Dictionary = map.get_parts_boxes()
	_check("1 parts crate appeared in place", parts.size() == 1)
	var parts_key: String = parts.keys()[0] if parts.size() == 1 else ""
	var parts_box: StorageBox = parts.get(parts_key)
	_check("The parts crate is in the middle of the place the furniture occupied", parts_box != null and parts_box.global_position.distance_to(center) < 0.01)
	_check("The parts crate is not furniture (dismantling cannot select it)", not map.get_pieces().has(parts_key))
	_check("The parts crate has a 10 x 100 grid", parts_box != null and parts_box.get_container().data.grid[0].width == 10 and parts_box.get_container().data.grid[0].height == 100)
	var inside := _count_in(parts_box.get_container())
	_check("The parts crate holds the 2 refunded wood boards", inside.get(&"wood_board_item", 0) == 2)
	_check("The parts crate holds the 2 refunded nuts", inside.get(&"nut_item", 0) == 2)
	_check("The backend recorded this parts crate", _gear.get_parts_boxes().size() == 1)
	var source: PlayerInventorySource = _brain(player)._inventory_source
	player.global_position = parts_box.global_position + Vector3(0.0, 0.0, 1.1)  # stand next to the parts crate (within reach)
	await _frames(2)
	source.open_box(parts_box)
	var screw := ItemCatalog.make_instance(&"screw_item")
	equipment.auto_store(screw)
	var into := {"kind": "grid", "owner": parts_box.get_container().uid, "block": 0, "x": 5, "y": 50, "rotated": false}
	_check("Things on the body cannot be put into the parts crate", source.query_move(screw.uid, into) == PlayerInventorySource.TAKE_ONLY)
	_check("Really putting one in does not work either", source.request_move(screw.uid, into) == PlayerInventorySource.TAKE_ONLY)
	var nut_in_box: ItemInstance = parts_box.get_container().get_placements().filter(func(p) -> bool: return p.item.data.id == &"nut_item")[0].item
	_check("It cannot be merged into a stack in the parts crate either", source.query_move(screw.uid, {"kind": "stack", "uid": nut_in_box.uid}) == PlayerInventorySource.TAKE_ONLY)
	_check("Saving succeeded", _flow.save_game())
	_flow.start_game()  # read the save again
	await _frames(5)
	map = current_scene as BaseMap
	player = _player()
	controller = map.get_node("BuildController")  # reading the save switched the map: the build controller is new too
	_check("After reading the save, the dismantled one is still gone", not map.get_pieces().has(key))
	_check("After reading the save, the other one is still there", map.get_pieces().size() == 1)
	parts_box = map.get_parts_boxes().get(parts_key)
	_check("After reading the save, the parts crate is still there", parts_box != null)
	_check("After reading the save, the parts crate is in place", parts_box != null and parts_box.global_position.distance_to(center) < 0.01)
	_check("After reading the save, the parts are still inside", parts_box != null and _count_in(parts_box.get_container()) == inside)
	source = _brain(player)._inventory_source
	player.global_position = parts_box.global_position + Vector3(0.0, 0.0, 1.1)  # stand next to the parts crate
	await _frames(2)
	source.open_box(parts_box)
	for placement in parts_box.get_container().get_placements().duplicate():  # collect them onto the body stack by stack (Ctrl+click)
		_check("Collected from the parts crate onto the body: " + String(placement.item.data.id), source.request_quick_move(placement.item.uid) == PlayerInventorySource.OK)
	await _frames(2)
	_check("Emptied but not closed yet: the parts crate is still there", is_instance_valid(parts_box) and map.get_parts_boxes().has(parts_key))
	source.tablet_put_down()  # put the tablet down
	await _frames(2)
	_check("Tablet put down: the empty parts crate disappeared", not is_instance_valid(parts_box) and not map.get_parts_boxes().has(parts_key))
	_check("The backend removed it too", _gear.get_parts_boxes().is_empty() and _gear.get_box(parts_key).is_empty())
	_small_box_recipe.costs = {&"wood_board_item": 0, &"nut_item": 0}  # change back to 0: the refund is empty
	var other: String = map.get_pieces().keys()[0]  # the one piece left
	player.global_position = map.get_pieces()[other].global_position - controller._flat_forward(player) * 1.5
	await _frames(2)
	controller.start_dismantling()
	await _frames(2)
	_check("Dismantled the other one", controller.get_dismantle_target() == other and controller.try_dismantle())
	await _frames(2)
	var empty_box: StorageBox = map.get_parts_boxes().values()[0] if map.get_parts_boxes().size() == 1 else null
	_check("The refund is empty: a parts crate still appeared", empty_box != null and empty_box.is_empty())
	_check("The empty one was never opened: it stays", is_instance_valid(empty_box))
	player.global_position = empty_box.global_position + Vector3(0.0, 0.0, 1.1)
	await _frames(2)
	source.open_box(empty_box)
	await _frames(2)
	player.global_position = empty_box.global_position + Vector3(0.0, 0.0, 5.0)  # walk out of range
	await _frames(3)
	_check("Walked out of range: the empty parts crate disappeared", not is_instance_valid(empty_box) and map.get_parts_boxes().is_empty())


## Called by _check_dismantle(): counts how many of each kind of thing are in a container.
func _count_in(container: ItemInstance) -> Dictionary:
	var counts := {}
	for placement in container.get_placements():
		counts[placement.item.data.id] = counts.get(placement.item.data.id, 0) + placement.item.get_count()
	return counts


## Autosave: the interval is set to 1 second; before the time is up it does not save, once it is up it saves once.
func _check_autosave() -> void:
	print("== 8. Autosave ==")
	_flow.autosave_seconds = 1.0
	_flow.start_game()  # enter the base again, the countdown starts from 1 second
	await _frames(5)
	var first := _save_number(_flow.BACKPACK_FILE)
	await _frames(30)  # half a second
	_check("Before the time is up it does not save", _save_number(_flow.BACKPACK_FILE) == first)
	await _frames(45)  # another 0.75 seconds
	_check("When the time is up it saved once", _save_number(_flow.BACKPACK_FILE) == first + 1)
	_flow.autosave_seconds = 600.0


# ============================================================
# Feature functions: small helpers
# ============================================================
## Waits a number of frames.
func _frames(count: int) -> void:
	for i in count:
		await physics_frame


## The player in the current scene.
func _player() -> Humanoid:
	for body: Node in get_nodes_in_group(PlayerController.PLAYER_GROUP):
		if current_scene != null and current_scene.is_ancestor_of(body):
			return body
	return null


## The player's brain.
func _brain(player: Humanoid) -> PlayerController:
	for child: Node in player.get_children():
		if child is PlayerController:
			return child
	return null


## Whether something blocks the way between two points (world layer).
func _blocked(from: Vector3, to: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(from, to, PhysicsLayers.WORLD)
	return not current_scene.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


## For the build test: holding the ghost of recipe, finds a standing spot on the central platform where it fits (hands back the position the player should stand at).
func _find_clear_spot(controller: BuildController, recipe: BuildRecipeData) -> Vector3:
	if not controller.is_placing():  # if we are not holding a ghost yet,
		controller.start_placing(recipe)  # we take it out first
	var player := _player()
	for z in range(30, 0, -2):  # try from north to south
		player.global_position = Vector3(0.0, 0.0, float(z))
		await _frames(2)
		if controller.can_place_here():
			return player.global_position
	return Vector3(0.0, 0.0, 30.0)


## Puts one item into a container: if it can stack, it stacks onto an existing pile; if not, it looks for a free spot. Hands back true if it went in.
func _put_in(container: ItemInstance, item: ItemInstance) -> bool:
	var stack := container.find_stack_for(item)
	if stack != null:
		return stack.merge_from(item) == ItemInstance.MERGE_OK
	var spot := container.find_free_spot(item)
	return not spot.is_empty() and container.place(item, spot["block"], spot["x"], spot["y"], spot["rotated"]) == ItemInstance.PLACE_OK


## The text of the extraction countdown on the screen (empty while hidden).
func _countdown_text(exit: ExtractionPoint) -> String:
	for label: Node in exit.find_children("*", "Label", true, false):
		return (label as Label).text if (label as Label).visible else ""
	return ""


## The save number in a save file (-1 if it cannot be read).
func _save_number(file_name: String) -> int:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(_dir.path_join(file_name)))
	return int(data.get(SaveStore.SAVE_NUMBER_KEY, -1)) if data is Dictionary else -1


## Deletes a folder and everything in it (only used inside the temp folder).
func _remove_tree(dir: String) -> void:
	if not DirAccess.dir_exists_absolute(dir):
		return
	for sub: String in DirAccess.get_directories_at(dir):
		_remove_tree(dir.path_join(sub))
	for file_name: String in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(file_name))
	DirAccess.remove_absolute(dir)


## Every check calls this: records a pass or a failure and prints it.
func _check(what: String, ok: bool) -> bool:
	if ok:
		_passes += 1
		print("  PASS  ", what)
	else:
		_failures += 1
		print("  FAIL  ", what)
	return ok


## Called last by _run(): prints the summary and uses the exit code to tell run-test.sh whether anything failed.
func _finish() -> void:
	print("== %s: %d passed, %d failed ==" % ["ALL PASS" if _failures == 0 else "FAILED", _passes, _failures])
	quit(1 if _failures > 0 else 0)
