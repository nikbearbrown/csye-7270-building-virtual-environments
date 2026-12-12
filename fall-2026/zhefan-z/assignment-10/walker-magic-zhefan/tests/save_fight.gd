extends RefCounted
## A10, shared by the save tests (preloaded; no global class): one real boss fight through the game loop, and the
## scratch-folder helpers.
##
## A fight loads res://game/boss_room.tscn (test_mode, the default seed) and kills the great wolf with input only, using
## one of Assignment 9's two input-only kills from test_boss_rules.gd (no HP fixture):
##   "fast" ten_hits:    player 265, wolf 500, a cast every 48 ticks from tick 4 aimed 30 px ahead (DEAD on tick 451);
##   "slow" far_shooter: player 60, wolf 500, a cast every 48 ticks from tick 4 (DEAD on tick 498).
## Run 4 (CHANGE-BRIEF revision 4, approved): with the boss room's fireball interval doubled (42 ticks), a cast every
## 24 ticks loses every other click, so both recipes cast every 48; before, "fast" fell on tick 235 and "slow" on 282.
## Run 3 (CHANGE-BRIEF revision 3, the rock stops the great wolf): the recipes are named by role. Before, "far" (now
## "slow") fell on tick 242 and "ten" (now "fast") on 247; with the rock in its way the far-side wolf is stopped and
## shot at the rock (282), and from behind the rock it falls sooner (235), so the two swapped places.
## Input only through Input.parse_input_event (mouse motion and left clicks). Reads only the wolf's read-only getter
## ai_state, the wolf's position (to aim) and the HUD's visible text. Never calls the save code: the room does.
##
## Scratch folder: user://a10-save-tests/<name>/. Every save test first checks that the save-test backstop is on
## (APPDATA moved user:// away from the real folder, CLAUDE.md "Save tests") and writes nothing if it is not.

const GROUND_TOP := 327.0
const RECIPES := {
	"fast": {"player_x": 265.0, "wolf_x": 500.0, "lead": 30.0, "casts": 20},
	"slow": {"player_x": 60.0, "wolf_x": 500.0, "lead": 0.0, "casts": 20},
}
## Run 4 (CHANGE-BRIEF revision 4, the boss room's fireball interval doubled to 42 ticks): a cast every 48 ticks
## (was 24, which now loses every other click), 20 casts (were 14 and 12), up to 1000 ticks (was 420).
const CAST_EVERY := 48
const MAX_TICKS := 1000


class Sampler extends Node:
	var ticks := 0
	var dead_tick := -1
	var wolf: GreatWolf

	func _init() -> void:
		process_physics_priority = 1000

	func _physics_process(_delta: float) -> void:
		if dead_tick < 0 and wolf.ai_state == GreatWolf.State.DEAD:
			dead_tick = ticks
		ticks += 1


var tree: SceneTree
var _mouse := Vector2.ZERO


func _init(scene_tree: SceneTree) -> void:
	tree = scene_tree


## One fight in a fresh boss room. Returns the HUD's text at the room's first tick and after the fight, the DEAD tick
## (-1 if the wolf did not fall) and whether the room shows the end of the fight.
func fight(recipe: String) -> Dictionary:
	var rc: Dictionary = RECIPES[recipe]
	var room: Node = load("res://game/boss_room.tscn").instantiate()
	room.test_mode = true
	var wolf: GreatWolf = room.get_node("Level/GreatWolf")
	wolf.position.x = rc.wolf_x
	var player: Node2D = room.get_node("Player")
	player.position = Vector2(rc.player_x, GROUND_TOP)
	tree.root.add_child(room)
	var hud: Control = room.get_node("UI/HUD")
	var s := Sampler.new()
	s.wolf = wolf
	tree.root.add_child(s)
	var casts := []
	for i in rc.casts:
		casts.append(4 + CAST_EVERY * i)
	var warning_at_start := ""
	var seen_first := false
	var last_t := -1
	while s.ticks < MAX_TICKS and (s.dead_tick < 0 or s.ticks < s.dead_tick + 3):
		var t := s.ticks
		if t >= 1 and not seen_first:
			seen_first = true
			warning_at_start = hud.call("save_warning_text")
		if t != last_t:
			last_t = t
			for c: int in casts:
				if t == c:
					_aim(wolf, rc.lead)
				elif t == c + 2:
					_click(true)
				elif t == c + 4:
					_click(false)
		await tree.process_frame
	_click(false)
	var out := {"recipe": recipe, "dead_tick": s.dead_tick, "warning_at_start": warning_at_start,
		"message": hud.call("message_text"), "sub": hud.call("sub_text"),
		"warning_at_end": hud.call("save_warning_text")}
	room.queue_free()
	s.queue_free()
	await tree.process_frame
	await tree.process_frame
	return out


func _aim(wolf: GreatWolf, lead: float) -> void:
	_mouse = wolf.global_position + Vector2(wolf.facing * lead, -28.0)
	var motion := InputEventMouseMotion.new()
	motion.position = _mouse
	motion.global_position = _mouse
	Input.parse_input_event(motion)


func _click(pressed: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = pressed
	ev.position = _mouse
	ev.global_position = _mouse
	Input.parse_input_event(ev)


# --- The backstop and the scratch folder ---

## The real user:// folder of this project: REAL_USERDIR if the runner set it, else %USERPROFILE%'s roaming folder.
static func real_user_dir() -> String:
	var env := OS.get_environment("REAL_USERDIR")
	if not env.is_empty():
		return env.replace("\\", "/").trim_suffix("/")
	return OS.get_environment("USERPROFILE").replace("\\", "/") + "/AppData/Roaming/Godot/app_userdata/walker-magic"


## Whether user:// is somewhere other than the real folder (APPDATA was overridden).
static func backstop_on() -> bool:
	var here := OS.get_user_data_dir().replace("\\", "/").trim_suffix("/").to_lower()
	return not here.is_empty() and here != real_user_dir().to_lower()


## An empty scratch folder user://a10-save-tests/<name>/ (its files removed, and its subfolders' files one level
## down). Only called after backstop_on().
static func scratch(name: String) -> String:
	var dir := "user://a10-save-tests/" + name
	DirAccess.make_dir_recursive_absolute(dir)
	clear(dir)
	return dir


static func clear(dir: String) -> void:
	for f in DirAccess.get_files_at(dir):
		var p := dir + "/" + f
		if FileAccess.get_read_only_attribute(p):
			FileAccess.set_read_only_attribute(p, false)
		DirAccess.remove_absolute(p)
	for d in DirAccess.get_directories_at(dir):
		clear(dir + "/" + d)
		DirAccess.remove_absolute(dir + "/" + d)


static func put(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


static func text_of(path: String) -> String:
	return FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else "<missing>"


## The save file as the test reads it: {"version": int, "best_ticks": int} or {} if it is not exactly that.
static func parsed(path: String) -> Dictionary:
	var data: Variant = JSON.parse_string(text_of(path))
	if typeof(data) != TYPE_DICTIONARY or data.keys().size() != 2 or not data.has("version") \
		or not data.has("best_ticks"):
		return {}
	return {"version": int(data.version), "best_ticks": int(data.best_ticks)}


## Every file under `dir` (recursive), relative path -> SHA-256, skipping top-level folders named in `skip`.
static func hashes(dir: String, skip: Array = []) -> Dictionary:
	var out := {}
	_walk(dir, "", skip, out)
	return out


static func _walk(root: String, rel: String, skip: Array, out: Dictionary) -> void:
	var here := root if rel.is_empty() else root + "/" + rel
	for f in DirAccess.get_files_at(here):
		var r := f if rel.is_empty() else rel + "/" + f
		out[r] = FileAccess.get_sha256(here + "/" + f)
	for d in DirAccess.get_directories_at(here):
		if rel.is_empty() and d in skip:
			continue
		_walk(root, d if rel.is_empty() else rel + "/" + d, skip, out)
