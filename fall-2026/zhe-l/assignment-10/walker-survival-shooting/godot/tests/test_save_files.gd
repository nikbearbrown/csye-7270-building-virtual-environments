# ============================================================
# Class declaration: what we extend and what this whole script does
# ============================================================
extends SceneTree  # we extend SceneTree: it runs directly with --script, no scene needed
## Headless test of the Assignment 10 save rules (items 1-8 and 11 of submission-a10/CHANGE-BRIEF.md 3.8; item 10, "when we save", has to switch maps, so it is in test_game_loop.gd).
## Run (in the working folder): ./scripts/run-test.sh test_save_files.gd 60
## Saves are written only under walker_save_tests/test_save_files/ in the system temp folder (brief 3.7), never touching the player's real save; run-test.sh checks the real save folder once before and once after.
## It only reads what can be seen (brief section 2): the files on disk, the transcripts the backend hands back (to_save_data(), get_loadout()...), the warnings GameFlow sends out.

# ============================================================
# Constants
# ============================================================
const TEST_ROOT := "walker_save_tests/test_save_files"  # the level we use under the temp folder
const FILE_SERVICE_SCRIPT := "res://computer_system/backend/files/file_service.gd"  # the backend for tablet files (used to make a "second backend" that reads the save back)

# ============================================================
# Member variables
# ============================================================
var _passes := 0  # how many checks passed
var _failures := 0  # how many checks failed
var _warnings: Array[String] = []  # the warnings GameFlow sent out, recorded in order
var _root_dir := ""  # the temp folder for this test run
var _flow: Node  # the host GameFlow (autoload); a script run with --script does not know the autoload names at compile time, so we take it from the scene tree
var _fs: Node  # the backend FileService (autoload)
var _gear: Node  # the backend GearService (autoload)

# ============================================================
# Engine callbacks
# ============================================================
## Godot calls this once when this script starts as a SceneTree.
func _initialize() -> void:
	_run()

# ============================================================
# Feature functions
# ============================================================
## Called by _initialize(): we check item by item in the order of 3.8, then delete the temp folder, print the summary and exit.
func _run() -> void:
	TranslationServer.set_locale("zh_CN")  # the warnings are in Chinese
	await process_frame  # wait for the autoload backends to be ready
	_flow = root.get_node("GameFlow")  # take the three autoloads from the scene tree
	_fs = root.get_node("FileService")
	_gear = root.get_node("GearService")
	_root_dir = OS.get_temp_dir().path_join(TEST_ROOT)  # the temp folder
	_remove_tree(_root_dir)  # first delete whatever the last run did not clean up
	_flow.save_problem.connect(func(message: String) -> void: _warnings.append(message))  # record every warning
	await _check_round_trip()  # 1. a round trip
	_check_no_save()  # 2. no save
	_check_corrupt()  # 3. corrupt
	_check_newer()  # 4. newer version, 5. read the version first
	_check_cannot_write()  # 6. cannot write
	_check_temp_files()  # 7. temp files
	await _check_no_path()  # 8. no path given means no reading and no writing
	_check_all_or_nothing()  # 11. several files written together
	_check_mismatch_and_unknown()  # 3.1 numbers do not match, 3.4 definition not found
	_remove_tree(_root_dir)  # delete it when we are done
	_finish()


## Item 1: we save the tablet files, the body, the crates and the furniture once, then read them back with a new backend, and every table is the same; newly issued numbers carry on from there.
func _check_round_trip() -> void:
	print("== 1. A round trip ==")
	var dir := _fresh_dir("round_trip")  # the folder this item uses
	var device = _fs.get_test_tablet_uid()  # the test tablet
	var folder = _fs.create_folder(device, _fs.get_desktop_uid(device), "Save test")  # make a new folder on the desktop
	var doc = _fs.create_document(device, folder, &"MOME_DOCUMENT_NEW", "Memo", "Hello, save")  # a memo inside it
	var image := Image.create(4, 4, false, Image.FORMAT_RGBA8)  # a small image used as the red-pen layer
	image.fill(Color.RED)
	var ink := image.save_png_to_buffer()  # the PNG bytes
	_check("The red-pen layer was stored in the backend", _fs.save_ink(device, doc, ink))
	var trashed = _fs.create_document(device, folder, &"MOME_DOCUMENT_NEW", "To delete", "x")  # one more, deleted into the trash
	_check("Deleted into the trash", _fs.delete_to_trash(device, trashed))
	var drive = _fs.create_removable_drive("USB stick")  # a USB stick
	_check("Plugged in the USB stick", _fs.connect_drive(device, drive))
	var pack := ItemCatalog.make_instance(&"school_pack")  # on the body: a screw in the school pack
	var screw := ItemCatalog.make_instance(&"screw_item")
	var spot := pack.find_free_spot(screw)
	pack.place(screw, spot["block"], spot["x"], spot["y"], spot["rotated"])
	_gear.reset()
	_gear.settle_loadout({"backpack": ItemCodec.encode(pack)})
	var box := ItemCatalog.make_instance(&"small_box")  # the crate: one wood board in a small crate
	var board := ItemCatalog.make_instance(&"wood_board_item")
	var box_spot := box.find_free_spot(board)
	box.place(board, box_spot["block"], box_spot["x"], box_spot["y"], box_spot["rotated"])
	var key = _gear.add_furniture(&"small_box", Vector3(1.5, 0.0, 20.3), 1)  # the furniture: one small crate
	_gear.settle_box(key, ItemCodec.encode(box))
	_flow.save_dir = dir  # the save folder is switched to the temp one
	_check("Saving succeeded", _flow.save_game())
	for file_name: String in [_flow.TABLET_FILES, _flow.BACKPACK_FILE, _flow.BOXES_FILE, _flow.FURNITURE_FILE]:
		_check("Wrote " + file_name, FileAccess.file_exists(dir.path_join(file_name)))
	var text := FileAccess.get_file_as_string(dir.path_join(_flow.TABLET_FILES))  # the text in the file
	_check("The first field in the file is version", text.strip_edges().begins_with("{") and text.find("\"version\"") < text.find("\"save_number\"") and text.find("\"save_number\"") < text.find("\"next_uid\""))
	var read := SaveStore.read(dir.path_join(_flow.TABLET_FILES), _fs.SAVE_VERSION)  # read it back
	var second: Node = (load(FILE_SERVICE_SCRIPT) as GDScript).new()  # a new backend (it starts with the preset content)
	root.add_child(second)
	await process_frame
	_check("The new backend can read it in", second.load_save_data(read["data"]) == "")
	_check("Every table of the new backend is the same as the original", JSON.stringify(second.to_save_data()) == JSON.stringify(_fs.to_save_data()))
	var doc_back: Dictionary = second.get_document(device, doc)  # the memo read back
	_check("The memo's text is the same", doc_back.get("content", "") == "Hello, save")
	_check("The red-pen bytes are the same", doc_back.get("ink", PackedByteArray()) == ink)
	_check("The one in the trash is still there", second.get_trash_entries(device).any(func(e: Dictionary) -> bool: return e["uid"] == trashed))
	_check("The USB stick is still plugged in", second.get_folder_entries(device, device).any(func(e: Dictionary) -> bool: return e["uid"] == drive))
	var new_uid: int = second.create_folder(device, folder, "New")  # issue a new number
	_check("The new number is larger than all those in the save", new_uid > drive and new_uid > trashed)
	second.queue_free()
	var before_loadout = _gear.get_loadout()  # the transcripts of the body, the crate and the furniture
	var before_box = _gear.get_box(key)
	var before_furniture = _gear.get_furniture()
	var gear_files := []  # the three files read back
	for file_name: String in [_flow.BACKPACK_FILE, _flow.BOXES_FILE, _flow.FURNITURE_FILE]:
		gear_files.append(SaveStore.read(dir.path_join(file_name), _gear.SAVE_VERSION)["data"])
	var result = _gear.load_save_data(gear_files[0], gear_files[1], gear_files[2])
	_check("All three were read in", result["loadout"] == "" and result["boxes"] == "" and result["furniture"] == "")
	_check("What is on the body is the same", JSON.stringify(_gear.get_loadout()) == JSON.stringify(before_loadout))
	_check("What is in the crate is the same", JSON.stringify(_gear.get_box(key)) == JSON.stringify(before_box))
	_check("The furniture is the same", JSON.stringify(_gear.get_furniture()) == JSON.stringify(before_furniture))
	_check("The number of a new item is larger than those in the save", ItemCatalog.make_instance(&"nut_item").uid > board.uid)
	_check("The next piece of furniture does not reuse an old name", _gear.add_furniture(&"small_box", Vector3.ZERO, 0) != key)


## Item 2: with no save we use the starting state and give no warning; after saving once the files appear.
func _check_no_save() -> void:
	print("== 2. No save ==")
	var dir := _fresh_dir("no_save")
	_flow.save_dir = dir
	_warnings.clear()
	_flow.load_game()  # read: there is not a single file
	_check("No warning", _warnings.is_empty())
	_check("There is nothing on the body", _gear.get_loadout().is_empty())
	_check("There are no files yet", not FileAccess.file_exists(dir.path_join(_flow.TABLET_FILES)))
	_flow.save_game()
	_check("After saving once all four are there", _all_files_exist(dir))


## Item 3: for each kind of corruption one file: the backend is the same as before the read, there is a warning, and the bad file is renamed to .corrupt and kept.
func _check_corrupt() -> void:
	print("== 3. Corrupt ==")
	var good := SaveStore.ordered(_fs.SAVE_VERSION, 1, _fs.to_save_data())  # a good one
	var good_text := JSON.stringify(good, "\t", false)
	var cases := {  # how it is broken → the text in the file
		"Not JSON": "This is not JSON {",
		"Only half written": good_text.substr(0, good_text.length() / 2),
		"version is text": JSON.stringify(_with(good, "version", "1"), "\t", false),
		"Parent does not exist": JSON.stringify(_with_entry(good, 1, "parent_uid", 99999), "\t", false),
		"Parents go in a circle": JSON.stringify(_cycle(good), "\t", false),
		"Duplicate numbers": JSON.stringify(_duplicate_uid(good), "\t", false),
		"Red-pen layer cannot be decoded": JSON.stringify(_bad_ink(good), "\t", false),
		"The number is 3.5": JSON.stringify(_with_entry(good, 0, "uid", 3.5), "\t", false),
	}
	for label: String in cases:  # check them one by one
		var dir := _fresh_dir("corrupt")
		var path := dir.path_join(_flow.TABLET_FILES)
		_write(path, cases[label])
		_flow.save_dir = dir
		var before := JSON.stringify(_fs.to_save_data())  # what the backend looked like before the read
		_warnings.clear()
		_flow.load_game()
		_check(label + ": the backend did not change", JSON.stringify(_fs.to_save_data()) == before)
		_check(label + ": there is a warning", _warnings.size() == 1)
		_check(label + ": renamed to .corrupt and kept", FileAccess.file_exists(path + SaveStore.CORRUPT_SUFFIX) and not FileAccess.file_exists(path))
	var dir := _fresh_dir("corrupt_twice")  # when a .corrupt already exists, the new one overwrites the old
	var path := dir.path_join(_flow.TABLET_FILES)
	_write(path + SaveStore.CORRUPT_SUFFIX, "Old bad file")
	_write(path, "New bad file")
	_flow.save_dir = dir
	_flow.load_game()
	_check("The new .corrupt overwrites the old one", FileAccess.get_file_as_string(path + SaveStore.CORRUPT_SUFFIX) == "New bad file")


## Items 4 and 5: version newer than the game: we do not read it, do not rename it, never touch it however many times we save afterwards, and there is a warning; with version 2 and other fields also broken, it is still recognised as "newer version" (read the version first).
func _check_newer() -> void:
	print("== 4, 5. Newer version, read the version first ==")
	for label: String in ["version 2", "version 2 + other fields broken"]:
		var dir := _fresh_dir("newer")
		var path := dir.path_join(_flow.TABLET_FILES)
		var data := SaveStore.ordered(2, 1, _fs.to_save_data())  # a save of the newer version
		if label.ends_with("broken"):  # item 5: then we also break the other fields
			data["entries"] = "broken"
			data["next_uid"] = "also broken"
		_write(path, JSON.stringify(data, "\t", false))
		var bytes := FileAccess.get_file_as_bytes(path)  # the original bytes
		_flow.save_dir = dir
		var before := JSON.stringify(_fs.to_save_data())
		_warnings.clear()
		_flow.load_game()
		_check(label + ": not read (the backend did not change)", JSON.stringify(_fs.to_save_data()) == before)
		_check(label + ": there is a warning", _warnings.size() == 1)
		_check(label + ": not renamed to .corrupt", not FileAccess.file_exists(path + SaveStore.CORRUPT_SUFFIX))
		_flow.save_game()
		_flow.save_game()
		_check(label + ": after saving twice, not a single byte of the file changed", FileAccess.get_file_as_bytes(path) == bytes)
		_check(label + ": the other files are written as usual", FileAccess.file_exists(dir.path_join(_flow.BACKPACK_FILE)))


## Item 6: the level above the save folder is an ordinary file (no system can write there): saving fails, it warns only once, the backend's data does not change, and the game carries on as usual.
func _check_cannot_write() -> void:
	print("== 6. Cannot write ==")
	var dir := _fresh_dir("cannot_write")
	_write(dir.path_join("blocker"), "I am a file, not a folder")
	_flow.save_dir = dir.path_join("blocker").path_join("save")  # the level above is a file
	_flow.load_game()  # read: none of them exist
	var before := JSON.stringify(_fs.to_save_data())
	_warnings.clear()
	_check("The first save fails", not _flow.save_game())
	_check("It warned once", _warnings.size() == 1)
	_check("The second one fails too", not _flow.save_game())
	_check("It did not warn again", _warnings.size() == 1)
	_check("The backend's data did not change", JSON.stringify(_fs.to_save_data()) == before)
	var device = _fs.get_test_tablet_uid()
	_check("Afterwards we can still make a new folder as usual (the game did not get stuck)", _fs.create_folder(device, _fs.get_desktop_uid(device), "After cannot write") > 0)


## Item 7: after writing, the .tmp is gone; when there is already an old save, it was replaced by the new one.
func _check_temp_files() -> void:
	print("== 7. Temp files ==")
	var dir := _fresh_dir("temp_files")
	_flow.save_dir = dir
	_flow.load_game()
	_flow.save_game()
	var first := _save_number(dir.path_join(_flow.BACKPACK_FILE))  # the number of the first save
	_flow.save_game()
	_check("No .tmp was left behind", not _any_temp(dir))
	_check("The old save was replaced by the new one (number plus 1)", _save_number(dir.path_join(_flow.BACKPACK_FILE)) == first + 1)


## Item 8: when the game has not started (start_game() was not run), we do file operations and wait a few seconds, and nothing appears in the save folder.
func _check_no_path() -> void:
	print("== 8. No path given means no reading and no writing ==")
	var dir := _fresh_dir("no_path")
	_flow.save_dir = dir
	var device = _fs.get_test_tablet_uid()
	_fs.create_folder(device, _fs.get_desktop_uid(device), "No path given")
	for i in 120:  # wait two seconds (at 60 frames)
		await process_frame
	_check("GameFlow is not in the base", not _flow.is_in_base())
	_check("There is nothing in the folder", DirAccess.get_files_at(dir).is_empty())


## Item 11: one save writes out all the files with the same number; when the .tmp of one file cannot be written, none is replaced (they stay as at the last save), and there is a warning.
func _check_all_or_nothing() -> void:
	print("== 11. Several files written together ==")
	var dir := _fresh_dir("all_or_nothing")
	_flow.save_dir = dir
	_flow.load_game()
	_flow.save_game()
	var numbers := _all_numbers(dir)
	_check("The four files have the same save number", numbers.size() == 4 and numbers.all(func(n: int) -> bool: return n == numbers[0]))
	DirAccess.make_dir_recursive_absolute(dir.path_join(_flow.BOXES_FILE + SaveStore.TEMP_SUFFIX))  # we put a folder where the crate file's .tmp goes: it cannot be written
	var before := {}  # the original bytes of each file
	for file_name: String in [_flow.TABLET_FILES, _flow.BACKPACK_FILE, _flow.BOXES_FILE, _flow.FURNITURE_FILE]:
		before[file_name] = FileAccess.get_file_as_bytes(dir.path_join(file_name))
	_warnings.clear()
	_check("This save fails", not _flow.save_game())
	var unchanged := true
	for file_name: String in before:
		unchanged = unchanged and FileAccess.get_file_as_bytes(dir.path_join(file_name)) == before[file_name]
	_check("None was replaced (all are from the last save)", unchanged)
	_check("There is a warning", _warnings.size() == 1)
	_check("No finished .tmp file was left behind", not FileAccess.file_exists(dir.path_join(_flow.TABLET_FILES + SaveStore.TEMP_SUFFIX)) and not FileAccess.file_exists(dir.path_join(_flow.BACKPACK_FILE + SaveStore.TEMP_SUFFIX)))
	DirAccess.remove_absolute(dir.path_join(_flow.BOXES_FILE + SaveStore.TEMP_SUFFIX))  # take away the folder in the way (if it is still there)
	_check("The next save succeeds", _flow.save_game())
	numbers = _all_numbers(dir)
	_check("The four files have the same number again", numbers.size() == 4 and numbers.all(func(n: int) -> bool: return n == numbers[0]))


## Brief 3.1 and 3.4: files that were not saved in the same save → warn once, read as usual; the save holds an item the game no longer has → skip it, warn once, read the rest as usual.
func _check_mismatch_and_unknown() -> void:
	print("== Numbers do not match, definition not found ==")
	var dir := _fresh_dir("mismatch")
	_flow.save_dir = dir
	_flow.load_game()
	var pack := ItemCatalog.make_instance(&"school_pack")
	_gear.settle_loadout({"backpack": ItemCodec.encode(pack)})
	_flow.save_game()
	var path := dir.path_join(_flow.BOXES_FILE)
	var boxes: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	boxes[SaveStore.SAVE_NUMBER_KEY] = 999  # we change the number of the crate file
	_write(path, JSON.stringify(boxes, "\t", false))
	_warnings.clear()
	_flow.load_game()
	_check("Numbers do not match: warns once", _warnings.size() == 1)
	_check("Numbers do not match: read as usual (the school pack is still there)", _gear.get_loadout().has("backpack"))
	var loadout_path := dir.path_join(_flow.BACKPACK_FILE)
	var loadout: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(loadout_path))
	loadout["slots"]["backpack"]["contents"] = [{"block": 0, "x": 0, "y": 0, "rotated": false, "item": {"uid": 900001, "id": "removed_item", "count": 1, "contents": []}}]  # we put an item the game does not have into the school pack
	_write(loadout_path, JSON.stringify(loadout, "\t", false))
	_warnings.clear()
	_flow.load_game()
	_check("An item it does not recognise: there is a warning", _warnings.any(func(w: String) -> bool: return w.contains("1")))
	_check("An item it does not recognise: the school pack is read in as usual, empty inside", _gear.get_loadout().get("backpack", {}).get("contents", [0]).is_empty())
	_check("An item it does not recognise: not treated as corrupt", not FileAccess.file_exists(loadout_path + SaveStore.CORRUPT_SUFFIX))


# ============================================================
# Feature functions: small helpers
# ============================================================
## Every item calls this: makes a clean small folder inside the temp folder and hands back its path.
func _fresh_dir(label: String) -> String:
	var dir := _root_dir.path_join(label)
	_remove_tree(dir)  # if there is an old one, delete it first
	DirAccess.make_dir_recursive_absolute(dir)
	return dir


## Deletes a folder and everything in it (only used inside the temp folder).
func _remove_tree(dir: String) -> void:
	if not DirAccess.dir_exists_absolute(dir):
		return
	for sub: String in DirAccess.get_directories_at(dir):
		_remove_tree(dir.path_join(sub))
	for file_name: String in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(file_name))
	DirAccess.remove_absolute(dir)


## Writes a text file.
func _write(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


## Whether all four save files are there.
func _all_files_exist(dir: String) -> bool:
	for file_name: String in [_flow.TABLET_FILES, _flow.BACKPACK_FILE, _flow.BOXES_FILE, _flow.FURNITURE_FILE]:
		if not FileAccess.file_exists(dir.path_join(file_name)):
			return false
	return true


## Whether there is a .tmp file in the folder.
func _any_temp(dir: String) -> bool:
	return Array(DirAccess.get_files_at(dir)).any(func(f: String) -> bool: return f.ends_with(SaveStore.TEMP_SUFFIX))


## The save number in a save file (-1 if it cannot be read).
func _save_number(path: String) -> int:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return int(data.get(SaveStore.SAVE_NUMBER_KEY, -1)) if data is Dictionary else -1


## The save numbers of each of the four save files.
func _all_numbers(dir: String) -> Array:
	var result := []
	for file_name: String in [_flow.TABLET_FILES, _flow.BACKPACK_FILE, _flow.BOXES_FILE, _flow.FURNITURE_FILE]:
		result.append(_save_number(dir.path_join(file_name)))
	return result


## Copies a save dictionary and replaces one field.
func _with(data: Dictionary, key: String, value: Variant) -> Dictionary:
	var copy := data.duplicate(true)
	copy[key] = value
	return copy


## Copies a save dictionary and replaces one field of entry number index.
func _with_entry(data: Dictionary, index: int, key: String, value: Variant) -> Dictionary:
	var copy := data.duplicate(true)
	copy["entries"][index][key] = value
	return copy


## Copies a save dictionary and makes two folders each other's parent (a circle).
func _cycle(data: Dictionary) -> Dictionary:
	var copy := data.duplicate(true)
	var folders: Array = copy["entries"].filter(func(e: Dictionary) -> bool: return e["kind"] == _fs.KIND_FOLDER)
	folders[0]["parent_uid"] = folders[1]["uid"]
	folders[1]["parent_uid"] = folders[0]["uid"]
	return copy


## Copies a save dictionary and makes the second entry use the same number as the first.
func _duplicate_uid(data: Dictionary) -> Dictionary:
	var copy := data.duplicate(true)
	copy["entries"][1]["uid"] = copy["entries"][0]["uid"]
	return copy


## Copies a save dictionary and replaces the red-pen layer of one file with text that cannot be decoded as a PNG.
func _bad_ink(data: Dictionary) -> Dictionary:
	var copy := data.duplicate(true)
	for entry: Dictionary in copy["entries"]:
		if entry["kind"] == _fs.KIND_FILE:
			entry["ink"] = Marshalls.raw_to_base64("Not an image".to_utf8_buffer())
			break
	return copy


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
