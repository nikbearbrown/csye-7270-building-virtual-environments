class_name BestTime
extends RefCounted
## A10 persistence (CHANGE-BRIEF section 3 and the revision 2026-12-12): the best time to defeat the great wolf, in whole
## physics ticks at 60 Hz, saved as JSON {"version": 1, "best_ticks": <int>}.
##
## Session state lives in static variables (no autoload, so project.godot is unchanged); a static variable lasts for
## the whole run of the game, across scene changes.
## - Saving is opt-in: `path` is empty unless something sets it. Only the title screen's game start will set it to
##   DEFAULT_PATH (not built yet); a scene a test loads directly has no path, reads nothing and saves nothing. A test
##   that saves sets `path` to a file in a scratch folder.
## - The boss room calls load_best() when it starts and record() with the fight's ticks on the wolf's DEAD tick. The
##   behaviour tree knows nothing about any of this.
##
## Reading (load_best), in this order: read the file; parse it; read "version" before any other field.
##   missing file          -> no best time, no warning;
##   corrupt               -> warn once; no best time; the file is kept, renamed best_time.corrupt.json the first time
##                            a new best is saved (not JSON, not an object, version missing or not an integer or < 1,
##                            best_ticks missing, not an integer or not positive);
##   newer (version > 1)   -> warn; no best time shown; never overwritten for the rest of the session;
##   unreadable            -> warn; no best time;
##   valid                 -> the whole file is validated first; only then does the live best time change.
## A JSON number with no fraction (5 or 5.0) counts as an integer: Godot's parser returns every number as a float.
## Writing (record): only when the fight's time beats the best (or there is none) and the file is not a newer version:
## write best_time.json.tmp, then rename it over best_time.json. If that fails (unwritable): warn, keep the new best in
## memory for this session, remove the temporary file.

const VERSION := 1
const DEFAULT_PATH := "user://best_time.json"
const TICKS_PER_SECOND := 60

## The save file. Empty: this session reads and saves nothing.
static var path := ""

## The live best time in ticks for `path`, 0 for none. Read-only for everyone else.
static var best_ticks := 0
## What the last read found: "off" (no path), "missing", "valid", "corrupt", "newer" or "unreadable".
static var status := "off"
## The current warning, shown on the HUD ("" for none).
static var warning := ""

## Per path, for this session: a newer version was seen (never write it again); the best kept in memory; warnings
## already logged.
static var _newer_seen := {}
static var _memory_best := {}
static var _logged := {}
static var _corrupt_on_disk := false


## Reads the save file at `path` (every call reads it again) and merges this session's in-memory best.
static func load_best() -> void:
	best_ticks = 0
	warning = ""
	_corrupt_on_disk = false
	if path.is_empty():
		status = "off"
		return
	var file_best := 0
	if not FileAccess.file_exists(path):
		status = "missing"
	else:
		var text := FileAccess.get_file_as_string(path)
		if text.is_empty() and FileAccess.get_open_error() != OK:
			status = "unreadable"
			_warn("Cannot read the save file: no best time this session.")
		else:
			file_best = _parse(text)
	if status == "newer":
		_newer_seen[path] = true
	if _newer_seen.has(path):
		status = "newer"
		_warn("The save file is from a newer version: best time not shown, and it will not be overwritten.")
		return
	var mem: int = _memory_best.get(path, 0)
	best_ticks = file_best
	if mem > 0 and (best_ticks == 0 or mem < best_ticks):
		best_ticks = mem
	if status == "corrupt":
		_warn("The save file is damaged: no best time. It will be kept as best_time.corrupt.json on the next save.")
	elif _memory_best.has(path) and mem == best_ticks and mem != file_best:
		_warn("Cannot save the best time: it is kept for this session only.")


## The fight's time in ticks (from the boss room). Returns what happened, for the HUD:
## {"ticks", "best" (0: none to show), "new_best", "saved"}.
static func record(fight_ticks: int) -> Dictionary:
	var result := {"ticks": fight_ticks, "best": 0, "new_best": false, "saved": false}
	if path.is_empty() or fight_ticks <= 0:
		return result
	if _newer_seen.has(path):
		return result
	if best_ticks > 0 and fight_ticks >= best_ticks:
		result.best = best_ticks
		return result
	best_ticks = fight_ticks
	result.best = fight_ticks
	result.new_best = true
	result.saved = _write(fight_ticks)
	if not result.saved:
		_memory_best[path] = fight_ticks
		_warn("Cannot save the best time: it is kept for this session only.")
	else:
		_memory_best.erase(path)
		if status in ["missing", "corrupt", "valid"]:
			status = "valid"
			warning = ""
	return result


## A10 run 3, for the title screen: the best time at `p`, in ticks (0 for none), without setting `path`.
## If `p` is this session's path, the live best (the file merged with a best kept in memory); otherwise the file's
## best if the whole file is valid. Reading a file that is not this session's changes no state and warns nothing.
static func peek(p: String) -> int:
	if p.is_empty():
		return 0
	if p == path:
		load_best()
		return best_ticks
	if not FileAccess.file_exists(p):
		return 0
	var keep_status := status
	var keep_corrupt := _corrupt_on_disk
	var ticks := _parse(FileAccess.get_file_as_string(p))
	var valid := status == "valid"
	status = keep_status
	_corrupt_on_disk = keep_corrupt
	return ticks if valid else 0


## Seconds with two decimals, e.g. 242 ticks -> "4.03 s".
static func format_ticks(ticks: int) -> String:
	return "%.2f s" % (float(ticks) / TICKS_PER_SECOND)


# --- Internals ---

## Validates the whole text; sets `status`; returns the best ticks if valid, else 0.
static func _parse(text: String) -> int:
	var json := JSON.new()
	if json.parse(text) != OK or typeof(json.data) != TYPE_DICTIONARY:
		status = "corrupt"
		_corrupt_on_disk = true
		return 0
	var d: Dictionary = json.data
	# The version first, before any other field.
	var version: Variant = _as_int(d.get("version"))
	if version == null or int(version) < 1:
		status = "corrupt"
		_corrupt_on_disk = true
		return 0
	if int(version) > VERSION:
		status = "newer"
		return 0
	var ticks: Variant = _as_int(d.get("best_ticks"))
	if ticks == null or int(ticks) <= 0:
		status = "corrupt"
		_corrupt_on_disk = true
		return 0
	status = "valid"
	return int(ticks)


## An int, or a float with no fraction, as an int; anything else (missing, string, bool, 2.5) as null.
static func _as_int(v: Variant) -> Variant:
	if typeof(v) == TYPE_INT:
		return v
	if typeof(v) == TYPE_FLOAT and is_finite(v) and v == floorf(v) and absf(v) < 1.0e15:
		return int(v)
	return null


## best_time.json.tmp, then a rename over best_time.json. A corrupt file is first renamed best_time.corrupt.json (or
## best_time.corrupt.2.json, ... if that exists). Returns whether the new file is in place.
static func _write(ticks: int) -> bool:
	var target := ProjectSettings.globalize_path(path)
	var tmp := target + ".tmp"
	if _corrupt_on_disk and FileAccess.file_exists(target):
		var keep := target.get_basename() + ".corrupt." + target.get_extension()
		var n := 2
		while FileAccess.file_exists(keep):
			keep = "%s.corrupt.%d.%s" % [target.get_basename(), n, target.get_extension()]
			n += 1
		if DirAccess.rename_absolute(target, keep) != OK:
			return false
		_corrupt_on_disk = false
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify({"version": VERSION, "best_ticks": ticks}, "", false))   # keys in this order
	var write_error := f.get_error()
	f.close()
	if write_error != OK or DirAccess.rename_absolute(tmp, target) != OK:
		if FileAccess.file_exists(tmp):
			DirAccess.remove_absolute(tmp)
		return false
	return true


## The HUD's warning, and the log's, once per path and message this session.
static func _warn(text: String) -> void:
	warning = text
	var key := path + "|" + text
	if not _logged.has(key):
		_logged[key] = true
		push_warning("BestTime (%s): %s" % [path, text])
