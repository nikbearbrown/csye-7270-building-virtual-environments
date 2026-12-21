# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name RaidMapData  # Global class name: one map we can sortie to
extends Resource  # Data file: one .tres per raid map
## The definition of one raid map (Assignment 10 brief, section 1): each row listed on the sortie selection screen is one of these.
## For now there is only one, "Raid map 1", which is the Assignment 9 drone test map drone_test_layout.tscn (decided by the user on 2026-12-20: use it directly, no rename, no move).
## Adding a raid map later = putting one more .tres in game/maps/raid_maps/.


# ============================================================
# Constants
# ============================================================
const MAP_DIR := "res://game/maps/raid_maps/"  # The .tres files of the raid maps all live in this folder


# ============================================================
# Exported variables (@export)
# ============================================================
@export var id: StringName = &""  # Map ID
@export var display_name: String = ""  # The translation key of the name shown on the selection screen, e.g. MAP_RAID_1_NAME
@export_file("*.tscn") var scene_path: String = ""  # The scene we switch to when sortieing


# ============================================================
# Feature functions
# ============================================================
## The sortie selection screen calls this when it opens: it hands back all raid maps, sorted by file name.
static func list_all() -> Array[RaidMapData]:
	var result: Array[RaidMapData] = []  # We prepare an empty list
	var names := Array(ResourceLoader.list_directory(MAP_DIR))  # List the files in the folder
	names.sort()  # Sort by name so the order is the same every time
	for file_name: String in names:  # We look at them one by one
		if file_name.ends_with(".tres"):  # We only want map files
			var map_data := load(MAP_DIR + file_name) as RaidMapData  # Read it in
			if map_data != null:  # Only if it could be read do we put it in
				result.append(map_data)
	return result
