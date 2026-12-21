# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
extends Node  # The host module that is autoloaded, named GameFlow; there is only one in the whole game
## The host layer's "how one run of the game goes on" (rule 7c: only the host manages the game window and changing scenes): start menu -> base -> raid map -> extract back to the base -> ... (the resource loop in section 1 of the Assignment 10 brief).
## It does three things:
##   1. Changing maps: before leaving a map, it copies what the main character wears (and what is in the base boxes) into plain data for the backend GearService; once the new map is ready (WorldMap._ready() calls map_ready()), it takes it back from the backend and puts it on the new main character.
##   2. Save moments (brief 3.1, decided by the user on 2026-12-20): when sortieing from the base, when extracting successfully back to the base, in the base every autosave_seconds seconds, and when the window is closed in the base. No saving in the raid map.
##   3. Loading: when the game starts it reads four saves; broken ones are renamed and kept, newer ones are neither read nor written, and if the files were not saved in the same save we warn once; every problem sends save_problem, which the SaveNotice in the corner of the screen shows, and also calls push_warning.
## The shape and rules of the save are in section 3 of submission-a10/CHANGE-BRIEF.md; reading and writing files is left to SaveStore, and checking the content is left to FileService and GearService.


# ============================================================
# Constants
# ============================================================
const SAVE_DIR_DEFAULT := "user://save"  # The folder the save goes in when running in the editor (on Windows it is in AppData on the C drive); the tests swap save_dir for a temporary folder (brief 3.3)
const SAVE_DIR_NAME := "save"  # The name of the save folder in the exported version: it sits in the folder the exe is in (decided by the user on 2026-12-21)
const TABLET_FILES := "tablet_files.json"  # The files in the tablet (FileService)
const BACKPACK_FILE := "backpack.json"  # What the main character wears (GearService)
const BOXES_FILE := "base_boxes.json"  # What is in the base boxes (GearService)
const FURNITURE_FILE := "base_furniture.json"  # The furniture built in the base (GearService)
const BASE_SCENE := "res://maps/base/base_map.tscn"  # The base map
const START_MENU_SCENE := preload("res://game/start_menu/start_menu.tscn")  # The start menu: laid over the base view, with the main character sitting on the steps (storyboard panel 1)
const TITLE_SEAT := ^"TitleSeat"  # In the base map, the place where the main character sits on the start screen (Marker3D)
const TITLE_CAMERA := ^"TitleCamera"  # In the base map, the place of the start screen camera (Marker3D)
const ARRIVING_NONE := &""  # Not changing maps (the scene was opened directly, e.g. F6 debugging): map_ready() does nothing
const ARRIVING_BASE := &"base"  # On the way to the base
const ARRIVING_TITLE := &"title"  # On the way to the base, and when we arrive we show the start screen first (when the game has just started)
const ARRIVING_RAID := &"raid"  # On the way to a raid map


# ============================================================
# Signals
# ============================================================
signal save_problem(message: String)  # Something went wrong with the save (one sentence, already translated); the SaveNotice in the corner of the screen listens to it and shows it. It only tells the player and decides nothing


# ============================================================
# Exported variables (@export)
# ============================================================
@export var autosave_seconds: float = 600.0  # Feel value: how many seconds between autosaves in the base (decided by the user on 2026-12-20: ten minutes)


# ============================================================
# Member variables: state used inside the script (a leading underscore = used only inside this script)
# ============================================================
var save_dir := SAVE_DIR_DEFAULT  # The save folder; _ready() decides it by "editor or exported version", and the tests change it to a temporary folder
var _save_number := 0  # Which save this is; it goes up by 1 each save, and the four files written at once all carry the same number (brief 3.1)
var _blocked_files: Dictionary[String, bool] = {}  # Files saved by a newer version of the game: we neither read nor write them this run, so we do not overwrite a newer save (brief 3.4)
var _write_warned := false  # Whether we have already warned that "it cannot be written"; we warn only on the first failure, and count again after one successful write (decided by the user on 2026-12-20)
var _arriving := ARRIVING_NONE  # Which kind of map we are heading for; decided before changing scene, map_ready() looks at it to decide what to do, and after that it goes back to ARRIVING_NONE
var _save_on_arrival := false  # Whether to save at once after arriving at the base (true when we come back from a successful extraction)
var _current_map: WorldMap = null  # The map we are in now (the one GameFlow switched in); null if it was not one we switched in
var _in_base := false  # Whether we are in the base now: only in the base do we autosave and save when the window closes
var _autosave_left := 0.0  # How many seconds until the next autosave


# ============================================================
# Engine callbacks: functions Godot calls automatically at specific moments (like the program's entry point, GDScript has no main)
# ============================================================
## Godot calls this once when the game starts (autoload): we take over "closing the window", so we can save before it closes.
func _ready() -> void:
	save_dir = _default_save_dir()  # First we decide where the save goes: the exported version follows the exe, in the editor it is still user://save
	get_tree().auto_accept_quit = false  # When the player clicks the window's X, Godot should not quit directly, but notify us first (_notification())


## Godot calls this every frame: while in the base we count down the autosave timer, and save once when it runs out.
func _process(delta: float) -> void:
	if not _in_base:  # If we are not in the base (no saving in the raid map),
		return  # we do not count
	_autosave_left -= delta  # The countdown goes down
	if _autosave_left <= 0.0:  # If the time is up,
		save_game()  # we save once
		_autosave_left = autosave_seconds  # and start counting again


## Godot calls this when it receives a window notification: the player clicked the window's X, and if we are in the base we save first, then quit.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:  # If it is "the player wants to close the window",
		quit_game()  # in the base we save first, then quit


# ============================================================
# Feature functions: how one run goes on
# ============================================================
## When the game starts, the main scene (the Boot screen) calls this: read the save, go to the base, and when we arrive, put the start screen over it (the main character sits on the steps).
func open_title() -> void:
	load_game()  # First we read the save (no save means a new game): the base behind the start screen is already as it is in the save
	_go_to(BASE_SCENE, ARRIVING_TITLE)  # Then we go to the base, and show the start screen on arrival


## The tests call this (like reopening the game and going straight into the base): read the save, then go to the base, without showing the start screen.
func start_game() -> void:
	load_game()  # First we read the save (no save means a new game)
	_go_to(BASE_SCENE, ARRIVING_BASE)  # Then we go to the base


## The start screen's "Quit" and closing the window call this: in the base we save first, then quit the game.
func quit_game() -> void:
	if _in_base:  # In the base,
		save_game()  # we save first
	get_tree().quit()  # Then we quit


## When the sortie selection screen has chosen a map (passed on by the player brain), this is called: first we hand what is on the body and in the boxes to the backend, save once (the sortie save moment), then switch to the raid map.
func deploy(map_data: RaidMapData) -> void:
	if map_data == null or not ResourceLoader.exists(map_data.scene_path):  # If the map is wrong,
		push_warning("The raid map does not exist: %s" % [map_data.scene_path if map_data != null else "null"])  # we give a warning
		return  # and do not sortie
	_settle_current_map()  # First we hand what is on the body and in the boxes to the backend
	save_game()  # Then we save (save moment: sortie from the base)
	_in_base = false  # We have left the base, so no more autosaves
	_go_to(map_data.scene_path, ARRIVING_RAID)  # Switch to the raid map


## The extraction point (ExtractionPoint) calls this when the player presses F to extract: it hands what is on the body to the backend and goes back to the base; once at the base it saves once more (save moment: successful extraction).
func extract() -> void:
	_settle_current_map()  # First we hand what is on the body to the backend (there are no base boxes in the raid map)
	_save_on_arrival = true  # We save after arriving at the base: by then the base boxes have been placed too
	_go_to(BASE_SCENE, ARRIVING_BASE)  # Back to the base


## The root node of each map, WorldMap, calls this in _ready(): everything in the map is ready.
## If this map was one we switched in, we put the gear stored in the backend onto this map's main character; at the base we start the autosave countdown, and if we came back from an extraction we save at once.
## If it was not one we switched in (opened directly with F6, created directly in a test), we do nothing and the map runs as it is.
func map_ready(map: WorldMap) -> void:
	if _arriving == ARRIVING_NONE:  # If it was not one we switched in,
		return  # we do nothing
	_current_map = map  # Note which map we are in now
	var player := _find_player(map)  # The main character of this map
	_dress_player(player)  # Put the gear stored in the backend onto the main character
	_in_base = _arriving == ARRIVING_BASE or _arriving == ARRIVING_TITLE  # If we arrived at the base (the start screen is also in the base), we start the things that go on in the base
	if _arriving == ARRIVING_TITLE:  # If the game has just started,
		_show_start_menu(map, player)  # we put the start screen over it, and the main character sits on the steps
	_arriving = ARRIVING_NONE  # Changing the map is done
	if _in_base:  # If we arrived at the base,
		_autosave_left = autosave_seconds  # the autosave counts from the start
		if _save_on_arrival:  # If we came back from an extraction,
			_save_on_arrival = false  # this wish is used up
			save_game()  # we save once (save moment: back at the base after a successful extraction)


## Closing the window, the start menu and the tests call this: it asks whether we are in the base now (we only save in the base).
func is_in_base() -> bool:
	return _in_base  # It is true only in the base


## map_ready() calls this when the game has just started: it creates the start screen, tells it where the main character sits and where the camera is, then asks the main character's brain to put it on the screen (while it is on, the character does not move and the mouse goes to the interface).
func _show_start_menu(map: WorldMap, player: Humanoid) -> void:
	var brain := _find_brain(player)  # The main character's brain
	if brain == null:  # If there is no main character or brain,
		return  # we do not show it
	var menu: StartMenu = START_MENU_SCENE.instantiate()  # Create the start screen
	menu.setup(map.get_node_or_null(TITLE_SEAT), map.get_node_or_null(TITLE_CAMERA))  # We hand it the marker points for the seat and the camera (if the map has none, they are null, and it does not sit and does not change the camera)
	brain.open_overlay(menu)  # We ask the brain to put it on; the start screen's _ready() makes the main character sit down, switches to the camera, and gives focus to "Start game"


## Called by _show_start_menu(): the player brain under the body.
func _find_brain(player: Humanoid) -> PlayerController:
	if player == null:  # If there is no main character,
		return null
	for child: Node in player.get_children():  # Among the children of the body
		if child is PlayerController:  # the one that is the brain
			return child
	return null


## Called by open_title(), deploy(), extract() and start_game(): change the scene. Godot does the scene change at the end of this frame; once the new scene is ready, its WorldMap calls map_ready().
func _go_to(scene_path: String, arriving: StringName) -> void:
	_arriving = arriving  # Note which kind of map we are heading for, map_ready() looks at it
	_current_map = null  # The old map is about to be deleted
	get_tree().change_scene_to_file(scene_path)  # Ask Godot to change the scene


## Called by map_ready(): in a map, find the body of the local main character (the one in the players group that is under this map).
func _find_player(map: Node) -> Humanoid:
	for body: Node in map.get_tree().get_nodes_in_group(PlayerController.PLAYER_GROUP):  # We look at each one in the players group
		if map.is_ancestor_of(body) and body is Humanoid:  # The one that is in this map
			return body  # is it
	return null  # There is no main character in this map


## Called by map_ready(): it builds the gear stored in the backend back, piece by piece, and puts it on the main character. What was worn before (what the scene came with) is taken off first.
func _dress_player(player: Humanoid) -> void:
	if player == null:  # If there is no main character,
		return  # we do nothing
	var equipment := player.get_equipment()  # The main character's equipment slots
	for slot: StringName in HumanEquipment.SLOTS:  # First we take off every slot
		equipment.unequip(slot)  # Take off this slot
	var loadout := GearService.get_loadout()  # Then we take the copy the backend stores (plain data)
	for slot: String in loadout:  # We look slot by slot
		var decoded := ItemCodec.decode(loadout[slot], {})  # Build the item back (the backend already checked it when loading the save, so it cannot be broken here)
		if decoded.has("item"):  # If it was built,
			equipment.equip(StringName(slot), decoded["item"])  # we put it on through the equipment slot's fixed entry point (rule 4)


## Called by deploy(), extract() and save_game(): it copies what the main character wears in this map and what is in the base boxes into plain data and hands it to the backend.
func _settle_current_map() -> void:
	if _current_map == null:  # If the current map is not one we switched in,
		return  # there is nothing to hand over (what is in the backend is still from last time)
	var player := _find_player(_current_map)  # The main character
	if player != null:  # If there is a main character,
		var loadout := {}  # We copy down what each slot is wearing
		for slot: StringName in HumanEquipment.SLOTS:  # Each slot
			var worn := player.get_equipment().get_equipped(slot)  # What this slot is wearing
			if worn != null:  # If something is worn,
				loadout[String(slot)] = ItemCodec.encode(worn)  # we copy it into plain data
		GearService.settle_loadout(loadout)  # and hand it to the backend
	if _current_map is BaseMap:  # If we are in the base,
		var boxes: Dictionary = _current_map.get_boxes()  # Each box in the base (name -> box node)
		for key: String in boxes:  # We look one by one
			GearService.settle_box(key, ItemCodec.encode(boxes[key].get_container()))  # We copy what is in the box to the backend


# ============================================================
# Feature functions: saving and loading (brief section 3)
# ============================================================
## Called at save moments: first we hand what is in the map to the backend, then we write the four saves together (first all as .tmp, and only when all are fine are they swapped in). It hands back true if the write succeeded.
## When it cannot be written we warn only the first time (decided by the user on 2026-12-20); the data in memory is unchanged, and we try again at the next save moment.
func save_game() -> bool:
	_settle_current_map()  # First we hand what is on the body and in the boxes to the backend
	_save_number += 1  # Which save this is
	var bodies := {  # The content of each file (apart from the version number and the save number)
		TABLET_FILES: [FileService.SAVE_VERSION, FileService.to_save_data()],
		BACKPACK_FILE: [GearService.SAVE_VERSION, GearService.loadout_save_data()],
		BOXES_FILE: [GearService.SAVE_VERSION, GearService.boxes_save_data()],
		FURNITURE_FILE: [GearService.SAVE_VERSION, GearService.furniture_save_data()],
	}
	var files := {}  # The files to write: path -> content
	for file_name: String in bodies:  # We put them together one by one
		if _blocked_files.has(file_name):  # If this one was saved by a newer version of the game,
			continue  # we do not write it, so we do not overwrite it
		files[_path(file_name)] = SaveStore.ordered(bodies[file_name][0], _save_number, bodies[file_name][1])  # The version number is first, and the save number second
	var failure := SaveStore.write_all(files)  # Write them all together
	if failure == "":  # If the write succeeded,
		_write_warned = false  # we will warn again the next time it fails
		return true  # We tell the caller: saved
	if not _write_warned:  # If it could not be written, and we have not warned yet,
		_write_warned = true  # we warn only this once
		_warn(tr("SAVE_WARN_WRITE_FAILED") % failure)  # We tell the player
	return false  # We tell the caller: not saved


## start_game() and the tests call this: it reads the four saves and, after checking, hands them to their own backends (brief 3.4). No save means a new game.
func load_game() -> void:
	_blocked_files.clear()  # This run has no "newer version" files yet
	_save_number = 0  # The save number carries on from the biggest one read
	GearService.reset()  # The backend is cleared first, so the things that have no save are empty
	var reads := {}  # The dictionary read from each file; missing, broken and newer ones are not put in
	var numbers := {}  # The save number read from each file
	for file_name: String in [TABLET_FILES, BACKPACK_FILE, BOXES_FILE, FURNITURE_FILE]:  # We read them one by one
		var current_version: int = FileService.SAVE_VERSION if file_name == TABLET_FILES else GearService.SAVE_VERSION  # The version the game knows
		var read := SaveStore.read(_path(file_name), current_version)  # Read this one (steps 1-4)
		match read["status"]:  # We look at which kind of result the read gave
			SaveStore.STATUS_CORRUPT:  # Broken,
				_quarantine(file_name)  # rename it and keep it, and warn
			SaveStore.STATUS_NEWER:  # Saved by a newer version of the game,
				_blocked_files[file_name] = true  # we neither read nor write it this run
				_warn(tr("SAVE_WARN_NEWER") % file_name)  # We warn
			SaveStore.STATUS_OK:  # It was read,
				reads[file_name] = read["data"]  # we note the dictionary that was read, to hand to the backend for checking in a moment
				var number: Variant = ItemCodec.as_int(read["data"].get(SaveStore.SAVE_NUMBER_KEY))  # Its save number
				numbers[file_name] = number if number != null else -1  # One with no number counts as -1, which can never match
	if reads.has(TABLET_FILES) and FileService.load_save_data(reads[TABLET_FILES]) != "":  # The tablet file is handed to FileService to check (steps 5 and 6); if it fails the check,
		reads.erase(TABLET_FILES)  # this one does not count as read
		numbers.erase(TABLET_FILES)  # and its number does not count either
		_quarantine(TABLET_FILES)  # rename it and keep it, and warn; FileService is still as it was at the start of the game
	var gear := GearService.load_save_data(reads.get(BACKPACK_FILE), reads.get(BOXES_FILE), reads.get(FURNITURE_FILE))  # The other three are handed to GearService to check
	for pair: Array in [["loadout", BACKPACK_FILE], ["boxes", BOXES_FILE], ["furniture", FURNITURE_FILE]]:  # We look at the result of each of the three
		if gear[pair[0]] == GearService.LOAD_BAD and reads.has(pair[1]):  # The one that failed the check,
			numbers.erase(pair[1])  # does not count as read
			_quarantine(pair[1])  # rename it and keep it, and warn
	var skipped: int = gear["skipped_items"] + gear["skipped_furniture"]  # How many unrecognized things there were
	if skipped > 0:  # If there are some,
		_warn(tr("SAVE_WARN_UNKNOWN") % skipped)  # we warn once and read as usual (decided by the user on 2026-12-20)
	var distinct := {}  # How many different save numbers were read
	for file_name: String in numbers:  # Each file that was read
		distinct[numbers[file_name]] = true  # Note this number
		_save_number = maxi(_save_number, numbers[file_name])  # The next save carries on from the biggest
	if distinct.size() > 1:  # If they were not saved in the same save,
		_warn(tr("SAVE_WARN_MISMATCH"))  # we warn once and read as usual (brief 3.1)


## Called by load_game(): when one save is broken, it is renamed to .corrupt and kept, and the player is warned; the next save writes a new one.
func _quarantine(file_name: String) -> void:
	var kept := SaveStore.quarantine(_path(file_name))  # Rename
	_warn(tr("SAVE_WARN_CORRUPT") % [file_name, kept.get_file() if kept != "" else "-"])  # We tell the player where the broken one was kept


## Called when saving or loading goes wrong: it warns in the output panel and sends save_problem, which the SaveNotice in the corner of the screen shows.
func _warn(message: String) -> void:
	push_warning(message)  # The output panel
	save_problem.emit(message)  # On the screen


## _ready() calls this once when the game starts: it decides which folder the save goes in and hands it back to be stored in save_dir; after that save_game() and load_game() read and write there.
## The exported version puts it in the save folder next to the exe (decided by the user on 2026-12-21: not on the C drive, the whole game folder follows wherever it is moved to, and it only recognizes the game's own folder).
## Every start asks again where the exe is, so if the game folder is moved or renamed, the save is still in its own save folder.
func _default_save_dir() -> String:
	if OS.has_feature("editor"):  # If we are running in the editor (F5 / F6, or running a test),
		return SAVE_DIR_DEFAULT  # we still use user://save, and do not write a save into the project folder
	return OS.get_executable_path().get_base_dir().path_join(SAVE_DIR_NAME)  # Otherwise (the exported version), it is the save folder under the folder the exe is in


## Called when saving and loading: the full path of one save file.
func _path(file_name: String) -> String:
	return save_dir.path_join(file_name)  # The save folder + the file name
