# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name SaveStore  # Global class name: reading and writing of the save files
extends RefCounted  # We only use its static functions, so there is no need to create one
## Reading and writing of the save files, following the rules in section 3 of the Assignment 10 brief (this is the backend layer, rule 6a):
## Reading: file not there -> no save; text unreadable, not JSON, or the outermost thing is not a dictionary -> corrupt; then **read version first** and only then look at the other fields (step 4 of 3.4).
## Writing: several files are all written as .tmp first, and only if none failed are they renamed into place one by one; if one is not written well, none are swapped in (3.1, 3.6).
## The content of each file (apart from the version) is checked by its own backend: the tablet files belong to FileService, the backpack, boxes and furniture belong to GearService.
## Who uses it: the host GameFlow (reads the save and writes it at save time) and the save tests. It does not know where the save is kept, and the paths are all handed in by the caller (3.3: paths can be injected).


# ============================================================
# Constants
# ============================================================
const STATUS_OK := "ok"  # Result of read(): it was read, and the version is the same as the game's (or older, already handed to the caller to upgrade)
const STATUS_MISSING := "missing"  # Result of read(): the file does not exist (first time playing)
const STATUS_CORRUPT := "corrupt"  # Result of read(): the file is broken
const STATUS_NEWER := "newer"  # Result of read(): the file was saved by a newer version of the game; we do not read it, and this run does not write it either
const VERSION_KEY := "version"  # The name of the first field of every save
const SAVE_NUMBER_KEY := "save_number"  # The second field of every save: "which save this is"; the several files written in one save all carry the same number, and if they do not match when read, we warn (3.1)
const TEMP_SUFFIX := ".tmp"  # The suffix of the temporary file: we write it first, then rename it into place
const CORRUPT_SUFFIX := ".corrupt"  # The suffix a broken file gets after being renamed: kept for people to look at, not deleted (3.5)
const WRITE_FAILED := "write_failed"  # The reason for write_all(): the temporary file could not be written
const RENAME_FAILED := "rename_failed"  # The reason for write_all(): it could not be renamed into place


# ============================================================
# Feature functions
# ============================================================
## GameFlow calls this when reading a save: following steps 1-4 of 3.4 it reads one save and hands back {"status": one of the four above, "data": the dictionary read}.
## Whether the content is right (step 5) is not checked here, but left to each backend. current_version is the version the game knows now.
static func read(path: String, current_version: int) -> Dictionary:
	if not FileAccess.file_exists(path):  # Step 1: if the file does not exist,
		return {"status": STATUS_MISSING, "data": {}}  # there is no save
	var text := FileAccess.get_file_as_string(path)  # Step 2: read out the text
	if FileAccess.get_open_error() != OK:  # If it cannot be read,
		return {"status": STATUS_CORRUPT, "data": {}}  # it is corrupt
	var json := JSON.new()  # Step 3: parse the JSON
	if json.parse(text) != OK or not json.data is Dictionary:  # If it cannot be parsed, or the outermost thing is not a dictionary,
		return {"status": STATUS_CORRUPT, "data": {}}  # it is corrupt
	var data: Dictionary = json.data  # The dictionary that was read
	var version: Variant = ItemCodec.as_int(data.get(VERSION_KEY))  # Step 4: before looking at any other field, we read the version number first
	if version == null or version < 1:  # If there is no version number, it is not an integer, or it is less than version 1 (there is no such version),
		return {"status": STATUS_CORRUPT, "data": {}}  # it is corrupt
	if version > current_version:  # If it is newer than what the game knows,
		return {"status": STATUS_NEWER, "data": {}}  # newer version: we do not read it and do not even glance at the other fields
	return {"status": STATUS_OK, "data": data}  # Otherwise we hand it to the caller; when it is older than the game, the caller upgrades it version by version (for now there is only version 1)


## GameFlow calls this when it finds a save broken: it renames the broken file to <original name>.corrupt and keeps it (if a .corrupt already exists, the old one is overwritten), and hands back the new path; if it cannot be renamed it hands back an empty string.
static func quarantine(path: String) -> String:
	var target := path + CORRUPT_SUFFIX  # The new name of the broken file
	if _replace_file(path, target):  # If the rename succeeded,
		return target  # we hand back the new path, and the message tells the player where the broken save was kept
	return ""  # It cannot be renamed


## GameFlow calls this at save time: it writes several saves together. files is "path -> the dictionary to write" (version must be first in the dictionary, see ordered()).
## First each one is written as a .tmp; if one cannot be written we delete the .tmp files already written, swap none in, and hand back WRITE_FAILED. When all are written, they are renamed into place one by one; if a rename fails we hand back RENAME_FAILED. If everything succeeds we hand back an empty string.
static func write_all(files: Dictionary) -> String:
	for path: String in files:  # First we write the temporary files one by one
		var folder := path.get_base_dir()  # The folder it is in
		if not DirAccess.dir_exists_absolute(folder) and DirAccess.make_dir_recursive_absolute(folder) != OK:  # If the folder is not there and cannot be created,
			_remove_temps(files)  # we delete the temporary files already written
			return WRITE_FAILED  # and swap none in
		var file := FileAccess.open(path + TEMP_SUFFIX, FileAccess.WRITE)  # Open the temporary file
		if file == null:  # If it cannot be opened (for example, the level above is an ordinary file),
			_remove_temps(files)  # we delete the temporary files already written
			return WRITE_FAILED  # and swap none in
		file.store_string(JSON.stringify(files[path], "\t", false))  # Write it in; fields are not sorted, so version stays first
		var failed := file.get_error() != OK  # Whether there was an error while writing
		file.close()  # Close the file
		if failed:  # If there was an error,
			_remove_temps(files)  # we delete the temporary files already written
			return WRITE_FAILED  # and swap none in
	for path: String in files:  # Then we rename them into place one by one
		if not _replace_file(path + TEMP_SUFFIX, path):  # If one cannot be swapped in,
			return RENAME_FAILED  # we tell the caller; the data in memory is unchanged, and we try again at the next save time
	return ""  # Everything was written


## Each backend calls this when assembling the save dictionary: it hands back a dictionary with version first, save_number second, and then the fields of body following.
## A Godot dictionary remembers the order fields were put in, and when JSON.stringify() does not sort, it writes in that order, so version is always first in the file.
static func ordered(version: int, save_number: int, body: Dictionary) -> Dictionary:
	var result := {VERSION_KEY: version, SAVE_NUMBER_KEY: save_number}  # First we put in the version number and which save this is
	for key: String in body:  # Then we add the content one by one after them
		result[key] = body[key]  # Add it after
	return result  # Hand back the ordered dictionary


## Called when write_all() fails: it deletes the temporary files written this time, leaving no garbage.
static func _remove_temps(files: Dictionary) -> void:
	for path: String in files:  # Each one
		if FileAccess.file_exists(path + TEMP_SUFFIX):  # If a temporary file was written,
			DirAccess.remove_absolute(path + TEMP_SUFFIX)  # delete it


## write_all() and quarantine() call this: it renames from to to, overwriting if to already exists.
## First we rename directly; on some systems a rename cannot overwrite an existing file, and then we delete the old one first and rename (the "to verify" of step 4 of brief 3.6, measured in the tests to see which kind it is).
static func _replace_file(from: String, to: String) -> bool:
	var from_path := ProjectSettings.globalize_path(from)  # Turn user:// into the real path
	var to_path := ProjectSettings.globalize_path(to)  # Turn the target into the real path too
	if DirAccess.rename_absolute(from_path, to_path) == OK:  # If the direct rename succeeded (it overwrote the old one, or there was no old one),
		return true  # it is done
	if FileAccess.file_exists(to_path) and DirAccess.remove_absolute(to_path) == OK:  # Otherwise, if the old one is there and can be deleted,
		return DirAccess.rename_absolute(from_path, to_path) == OK  # we rename once more
	return false  # It cannot be renamed
