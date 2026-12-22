extends Node
## A10 film capture: SCRIPTED-INPUT recording (NOT a human playtest).
## Runs only in the isolated copy of course-repo commit ea8df69b (assignment-10/walker-survival-shooting/godot),
## added as an autoload by the film's override.cfg (the game's project.godot is unchanged).
## The game boots normally (main scene res://game/boot/boot.tscn -> GameFlow.open_title()); this node only sends input:
##   keys  -> Input.parse_input_event(InputEventKey), device 16 (Godot's keyboard device; F and F3 are bound to it)
##   view  -> Input.parse_input_event(InputEventMouseMotion) (relative motion turns the camera while the mouse is captured)
##   mouse -> Input.parse_input_event(InputEventMouseButton / Motion) at window positions; the game itself casts the ray
##            from its camera into the tablet screen or the lock, exactly as for a real mouse.
##   close -> the window-close notification the OS sends when the X is clicked (NOTIFICATION_WM_CLOSE_REQUEST)
## The driver READS positions, the drone's state, which Locke page is showing, the Locke spectrum bars and Control
## rectangles to choose its next input (closed loop). It never sets a position, never calls a gameplay function,
## never changes game data. Real mouse events are dropped during a take.
## User args (after --): take=<name>

const MOUSE_DEVICE := 77
const KEY_DEVICE := 16
const MAX_TURN := deg_to_rad(4.0)
const STATES := ["PATROL", "SUSPICIOUS", "DISCOVERED"]
const LEVELS := ["NONE", "SUSPICIOUS", "DISCOVERED"]

var _take := ""
var _plan: Array = []
var _step := 0
var _step_frame := 0
var _frame := 0
var _phys := 0
var _held := {}
var _log: FileAccess
var _ev: FileAccess
var _dir := ""
var _done := false
var _marks := {}
var _pitch_goal := deg_to_rad(-10.0)
var _yaw_goal := 0.0
var _turn_on := true
var _mouse_win := Vector2(-1, -1)  # last pointer position sent (window pixels); -1 = none
var _mask := 0  # mouse buttons held down now (for a drag)
var _mouse_vp := Vector2(-1, -1)  # same in 3840 x 2160 picture pixels (for the drawn pointer in the film)
var _last := {}
var _filter: Node
var _scratch := {}  # per-step scratch values
var _code_read := ""
var _shots := 0
var _drone_connected: Node = null


class Filter extends Node:
	## Drops every mouse event that did not come from the driver (real mouse movement over the window).
	func _input(event: InputEvent) -> void:
		if event is InputEventMouse and event.device != 77:
			get_viewport().set_input_as_handled()


func _ready() -> void:
	process_priority = -1000
	process_physics_priority = 1000
	for a in OS.get_cmdline_user_args():
		if a.begins_with("take="):
			_take = a.substr(5)
	if _take == "":
		set_process(false)
		set_physics_process(false)
		return
	_dir = OS.get_environment("A10_CAPTURE_LOG_DIR")
	if _dir == "":
		_dir = "user://"
	_log = FileAccess.open(_dir.path_join("capture-%s.tsv" % _take), FileAccess.WRITE)
	_ev = FileAccess.open(_dir.path_join("capture-%s-inputs.jsonl" % _take), FileAccess.WRITE)
	_filter = Filter.new()
	get_tree().root.add_child.call_deferred(_filter)
	_plan = _make_plan(_take)
	_out("# take=%s renderer=%s adapter=%s window=%s root_vp=%s godot=%s locale=%s user_dir=%s" % [_take,
		RenderingServer.get_current_rendering_method(), RenderingServer.get_video_adapter_name(), get_window().size,
		get_viewport().get_visible_rect().size, Engine.get_version_info().string, TranslationServer.get_locale(), OS.get_user_data_dir()])
	_out("# settings stretch=%s %s base=%sx%s win_override=%sx%s content_scale_mode=%s size=%s factor=%s" % [ProjectSettings.get_setting("display/window/stretch/mode"), ProjectSettings.get_setting("display/window/stretch/aspect"), ProjectSettings.get_setting("display/window/size/viewport_width"), ProjectSettings.get_setting("display/window/size/viewport_height"), ProjectSettings.get_setting("display/window/size/window_width_override"), ProjectSettings.get_setting("display/window/size/window_height_override"), get_window().content_scale_mode, get_window().content_scale_size, get_window().content_scale_factor])
	_out("frame\tt\tphys\tstep\tscene\tpx\tpy\tpz\tyaw\thold\toverlay\tlock_panel\tprompt\tdrone\tlevel\tdist\tlights\tlocke\tmx\tmy\tkeys\tdx\tdy\tdz\tshots")


# ================================================================ plans
# Positions (metres, x/z): base and raid map share the subway layout. Central platform x -3..3 (top y 0), tracks
# x -7..-3 and 3..7 (y -1.5), the central end strip x -1..1 z 54.5..60 is platform height, the two centre access
# stairs (x -3..-1 and 1..3, z 54.5..60) lead down to track level, the south tunnels start at z 60.25.
const BASE_TO_TUNNEL := [
	["walk", 2.0, 53.4, {}],
	["walk", -2.0, 53.4, {}],
	["walk", -2.0, 59.2, {}],
	["walk", -5.0, 59.6, {}],
]

func _make_plan(take: String) -> Array:
	match take:
		"map":
			return [["until_title", 600], ["wait", 5], ["heightmap", "base"]]
		"probe":
			return [
				["until_title", 600],
				["wait", 30],
				["dump", "title"],
				["key", KEY_ENTER],
				["until_free", 300],
				["wait", 20],
				["tablet", "long"],
				["wait", 60],
				["ui_click", "text:This PC", "double"],
				["wait", 30],
				["dump", "thispc"],
				["ui_click", "item:home", "double"],
				["wait", 30],
				["dump", "home"],
				["ui_click", "item:Software", "double"],
				["wait", 30],
				["dump", "software"],
				["ui_click", "item:Locke", "double"],
				["wait", 30],
				["dump", "locke"],
			]
		"run1":
			return _plan_run1()
		"run2":
			return _plan_run2()
		"layers":
			return _plan_layers()
		"run3":
			return _plan_run3()
		"run4":
			return _plan_run4()
	return [["wait", 30]]


func _plan_run1() -> Array:
	var p: Array = [
		# --- launch and start screen (keyboard only)
		["until_title", 900], ["mark", "title"],
		["wait", 150],
		["key", KEY_DOWN], ["wait", 30], ["key", KEY_UP], ["wait", 30],
		["mark", "press_start"], ["key", KEY_ENTER],
		["until_free", 300], ["mark", "free"],
		["wait", 30],
		# --- the tablet: one hand, two hands (desktop), put away
		["tablet", "short"], ["mark", "one_hand"], ["wait", 50],
		["tablet", "long"], ["mark", "two_hand"], ["wait", 70],
		["tablet", "long"], ["mark", "put_away"], ["wait", 20],
		# --- walk to the SouthLeft tunnel and deploy
		["walk", 2.0, 53.4, {}], ["walk", -2.0, 53.4, {}], ["walk", -2.0, 59.2, {}], ["walk", -5.0, 59.8, {}],
		["walk", -5.0, 64.0, {"look": "yaw:0" if false else "move"}],
		["until", "prompt", 60], ["mark", "deploy_prompt"], ["wait", 40],
		["key", KEY_F], ["until", "overlay", 60], ["mark", "map_select"], ["wait", 50],
		["key", KEY_DOWN], ["wait", 25], ["key", KEY_ESCAPE], ["until", "no_overlay", 30], ["mark", "map_cancel"], ["wait", 30],
		["key", KEY_F], ["until", "overlay", 60], ["wait", 30],
		["mark", "map_enter"], ["key", KEY_ENTER],
		["until_scene", "drone_test_layout", 600], ["mark", "raid"],
		["wait", 30],
		["key", KEY_F3], ["mark", "f3"], ["wait", 30],
		# --- the schoolbag next to the spawn
		["walk", 5.0, 62.9, {}], ["until", "prompt", 60], ["mark", "bag_prompt"], ["wait", 30],
		["key", KEY_F], ["mark", "bag_picked"], ["wait", 40 + _arg_int("wait1", 300)],
		# --- up onto the central platform, toward the drone
		["walk", 4.75, 58.8, {}], ["walk", 2.0, 58.8, {}], ["walk", 2.0, 52.0, {}], ["walk", 2.0, 44.0, {}],
		["until_walk", "suspicious", 1800, null, null, {"look": "drone"}], ["mark", "seen"],
		["wait", 50, "drone"],
		["approach", "discovered", 1200, 8.5], ["mark", "discovered"],
		["wait", 110, "drone"],
		["hide", 5.0], ["until_walk", "level_none", 300, null, null, {"look": "drone"}], ["mark", "hidden"],
		["until_walk", "suspicious", 720, null, null, {"look": "drone"}], ["mark", "checking"],
		["until_walk", "patrol", 900, null, null, {"look": "drone"}], ["mark", "back_to_patrol"],
		["wait", 40, "drone"],
		# --- pick up screws (x -2, z 11..12.5)
		["walk", -2.0, 14.5, {}], ["walk", -2.0, 13.3, {}],
		["until", "prompt", 60], ["mark", "screw_prompt"], ["wait", 15], ["key", KEY_F], ["wait", 20],
		["walk", -2.0, 13.0, {}], ["key", KEY_F], ["wait", 20],
		["walk", -2.0, 12.7, {}], ["key", KEY_F], ["mark", "screws_picked"], ["wait", 30],
		# --- look in the backpack on the tablet
		["tablet", "long"], ["ui_click", "text:Backpack", "double"], ["mark", "backpack_open"], ["wait", 120],
		["ui_click", "text:×"], ["wait", 20],
		["tablet", "long"], ["wait", 20],
		# --- the light switch on column 09 (0, 35.5): lights off, then on
		["walk", -1.2, 30.0, {}], ["walk", -1.2, 38.0, {}], ["walk", 0.0, 38.0, {}], ["walk", 0.0, 36.15, {"tol": 0.1}], ["face", 0.0],
		["until", "prompt", 60], ["mark", "switch_prompt"], ["wait", 20],
		["key", KEY_F], ["mark", "lights_off"], ["wait", 150, "drone"],
		["face", 0.0], ["key", KEY_F], ["mark", "lights_on"], ["wait", 60],
		# --- to the exit door in the SouthLeft tunnel
		["walk", -2.0, 44.0, {}], ["walk", -2.0, 53.4, {}], ["walk", -2.0, 59.2, {}], ["walk", -5.0, 59.8, {}],
		["walk", -5.37, 65.3, {"tol": 0.1}], ["face", 180.0],
		["until", "prompt", 60], ["mark", "at_door"], ["wait", 40],
		# --- Locke: open it from This PC > home > Software
		["tablet", "long"], ["mark", "locke_tablet"], ["wait", 15],
		["ui_click", "text:This PC", "double"], ["wait", 20],
		["ui_click", "item:home", "double"], ["wait", 20],
		["ui_click", "item:Software", "double"], ["wait", 20],
		["ui_click", "item:Locke", "double"],
		["until", "locke_search", 120], ["mark", "locke_found"], ["wait", 45],
		["ui_click", "lockbtn"], ["mark", "capture_1"],
		["until", "locke_analyzer", 150], ["mark", "analyzer_1"], ["wait", 45],
		# --- failure: one hand, walk out of range while Locke is working on the lock
		["tablet", "short"], ["mark", "one_hand_walk"], ["wait", 10],
		["walk", -5.2, 61.5, {"look": "yaw:180"}],
		["until", "locke_result", 150], ["mark", "unlock_failed"],
		["wait", 30],
		["walk", -5.37, 65.3, {"look": "yaw:180", "tol": 0.1}],
		["until", "locke_back", 150], ["mark", "back_to_search"], ["wait", 20],
		# --- recovery: two hands, capture again, decode
		["tablet", "long"], ["until", "locke_search", 120], ["wait", 30],
		["ui_click", "lockbtn"], ["mark", "capture_2"],
		["until", "locke_analyzer", 150], ["mark", "analyzer_2"], ["wait", 45],
		["ui_click", "period:auto"], ["mark", "period"], ["wait", 50],
		["ui_click", "box:2"], ["mark", "cycle_2"], ["wait", 50],
		["ui_click", "box:1"], ["wait", 30],
	]
	for i in 4:
		p += [["ui_click", "digit:%d" % i], ["read_digit"], ["wait", 30]]
	p += [
		["mark", "code_read"], ["wait", 20],
		["tablet", "long"], ["mark", "tablet_away"], ["wait", 10],
		["key", KEY_F], ["until", "lock_panel", 60], ["mark", "keypad"], ["wait", 30],
		["numpad_code"], ["mark", "code_typed"], ["wait", 25],
		["click_3d", "handle"], ["until", "lock_open", 60], ["mark", "door_open"],
		["until", "no_lock_panel", 120], ["wait", 50],
		["walk", -5.0, 68.3, {}], ["mark", "in_zone"],
		["until_scene", "base_map", 900], ["mark", "back_in_base"], ["wait", 60],
		# --- build in the base (B): a computer desk and a small crate on the central platform
		["walk", 4.75, 58.8, {}], ["walk", 2.0, 58.8, {}], ["walk", 2.0, 54.0, {}], ["walk", 1.0, 52.5, {}], ["face", 0.0],
		["key", KEY_B], ["until", "overlay", 60], ["mark", "build_menu"], ["wait", 50],
		["key", KEY_DOWN], ["wait", 25], ["key", KEY_ENTER], ["until", "placing", 60], ["mark", "ghost_desk"], ["wait", 50],
		["key", KEY_ENTER], ["until", "not_placing", 60], ["mark", "placed_desk"], ["wait", 40],
		["face", 50.0],
		["key", KEY_B], ["until", "overlay", 60], ["wait", 25],
		["key", KEY_DOWN], ["wait", 12], ["key", KEY_DOWN], ["wait", 12], ["key", KEY_DOWN], ["wait", 25],
		["key", KEY_ENTER], ["until", "placing", 60], ["mark", "ghost_box"], ["wait", 30],
		["key", KEY_R], ["wait", 30],
		["key", KEY_ENTER], ["until", "not_placing", 60], ["mark", "placed_box"], ["wait", 60],
		["face", 20.0], ["wait", 40],
		# --- close the window in the base: the game saves, then quits
		["mark", "close"], ["close_window"], ["wait", 30],
	]
	return p


func _plan_run2() -> Array:
	# A second engine run with the same save folder as run1: the start screen, the furniture built in run1, moving in the
	# base (run, jump, aim), the backpack after the save, and a new thought-pad memo with a red-pen stroke, saved.
	var squiggle := [[120, 200], [190, 150], [260, 215], [330, 150], [400, 215], [470, 150], [540, 215]]
	return [
		["until_title", 900], ["mark", "title"], ["log_save"],
		["wait", 210],
		["mark", "press_start"], ["key", KEY_ENTER],
		["until_free", 300], ["mark", "free"], ["wait", 30],
		["walk", 2.0, 55.0, {}], ["walk", 1.6, 54.2, {"tol": 0.1}], ["face", 0.0], ["mark", "furniture_view"], ["wait", 120],
		# --- moving in the base: run (Shift), jump (Space), aim (right mouse button)
		["walk", 2.6, 53.6, {}], ["walk", 2.6, 46.0, {"run": true}], ["mark", "ran"], ["wait", 20],
		["face", 180.0], ["wait", 10],
		["key", KEY_SPACE, 4], ["mark", "jump"], ["wait", 60],
		["rmb", 75], ["mark", "aimed"], ["wait", 30],
		["walk", 2.6, 53.0, {}], ["face", 30.0], ["wait", 30],
		# --- what the backpack holds after the save (the schoolbag and screws from run1's raid)
		["tablet", "long"], ["ui_click", "text:Backpack", "double"], ["mark", "backpack_open"], ["wait", 120],
		["ui_click", "text:×"], ["wait", 20],
		# --- the thought pad: a new memo with typed text and a red-pen stroke, saved
		["ui_click", "text:Introduction.mome", "double"], ["mark", "pad_open"], ["wait", 60],
		["ui_click", "text:New"], ["wait", 40],
		["ui_click", "name:TextEdit"], ["wait", 10],
		["type", "Door code 7100. Drone circles the columns."], ["mark", "memo_typed"], ["wait", 30],
		["ui_click", "text:Red pen"], ["wait", 15],
		["ui_drag", "name:TextEdit", squiggle], ["mark", "red_pen"], ["wait", 30],
		["ui_click", "text:Save"], ["mark", "memo_saved"], ["wait", 40],
		["dump", "after_save"],
		["ui_click", "text:×"], ["wait", 20],
		["ui_click", "text:×"], ["wait", 20],
		["tablet", "long"], ["wait", 30],
		["mark", "close"], ["close_window"], ["wait", 30],
	]


func _plan_run3() -> Array:
	# A third engine run with the same save folder: open the crate built in run1, dismantle it into a parts crate,
	# reopen the memo written in run2 (eraser, Clear ink, the save question), rename it from the right-click menu.
	var swipe := [[100, 140], [260, 190], [420, 140], [580, 190], [740, 140]]
	return [
		["until_title", 900], ["mark", "title"], ["log_save"], ["wait", 60],
		["key", KEY_ENTER], ["until_free", 300], ["mark", "free"], ["wait", 20],
		# --- the small crate built in run1: F opens it on the tablet
		["walk", 2.6, 55.0, {}], ["walk", 2.6, 53.4, {}], ["walk", -0.4, 53.4, {}], ["walk", -0.4, 52.6, {"tol": 0.1}], ["face", 0.0],
		["until", "prompt", 60], ["mark", "crate_prompt"], ["wait", 25],
		["key", KEY_F], ["mark", "crate_open"], ["wait", 120],
		["tablet", "long"], ["wait", 25],
		["walk", -0.4, 53.6, {"look": "yaw:0", "tol": 0.1}], ["face", 0.0],
		# --- dismantle it: B, Dismantle, Enter; a parts crate takes its place
		["key", KEY_B], ["until", "overlay", 60], ["mark", "build_menu"], ["wait", 30],
		["key", KEY_DOWN], ["wait", 10], ["key", KEY_DOWN], ["wait", 10], ["key", KEY_DOWN], ["wait", 10], ["key", KEY_DOWN], ["wait", 25],
		["key", KEY_ENTER], ["mark", "dismantle_mode"], ["wait", 60],
		["key", KEY_ENTER], ["mark", "dismantled"], ["wait", 100],
		["log_save"],
		# --- the memo from run2: eraser, Clear ink, then close without saving
		["tablet", "long"], ["wait", 20],
		["ui_click", "text:×"], ["wait", 20],
		["ui_click", "text:This PC", "double"], ["wait", 25],
		["ui_click", "item:home", "double"], ["wait", 25],
		["ui_click", "item:new_file", "double"], ["wait", 25],
		["ui_click", "item:New Memo", "double"], ["mark", "memo_open"], ["wait", 100],
		["ui_click", "text:Eraser"], ["wait", 10],
		["ui_drag", "name:TextEdit", swipe], ["mark", "erased"], ["wait", 30],
		["ui_click", "text:Clear ink"], ["mark", "cleared"], ["wait", 45],
		["ui_click", "text:×"], ["wait", 30], ["mark", "save_ask"],
		["ui_click", "text:Don't save"], ["wait", 30],
		# --- rename it from the right-click menu in This PC
		["ui_click", "item:New Memo", "right"], ["wait", 25],
		["dump", "run3_menu"],
		["ui_click", "popup:Rename"], ["wait", 25],
		["dump", "run3_rename"],
		["type", "Door code"], ["wait", 10], ["key", KEY_ENTER], ["mark", "renamed"], ["wait", 60],
		["dump", "run3_after"],
		["tablet", "long"], ["wait", 30],
		["mark", "close"], ["close_window"], ["wait", 30],
	]


func _plan_run4() -> Array:
	# The start screen's Quit button, by keyboard.
	return [
		["until_title", 900], ["mark", "title"], ["wait", 90],
		["key", KEY_DOWN], ["mark", "quit_focus"], ["wait", 40],
		["mark", "quit"], ["key", KEY_ENTER], ["wait", 120],
	]


func _plan_layers() -> Array:
	# The A3/A5/A6 test room (maps/test_all/base.tscn), started directly: it is not reachable from the game's menus.
	return [
		["until_free", 300], ["mark", "room"], ["wait", 60],
		["key", KEY_SPACE, 4], ["mark", "jump_1"], ["wait", 70],
		["key", KEY_SPACE, 4], ["mark", "jump_2"], ["wait", 70],
		["walk", 2.0, 3.0, {}], ["walk", 2.0, 3.85, {"tol": 0.1}], ["face", 180.0],
		["until", "prompt", 60], ["mark", "switch_prompt"], ["wait", 30],
		["key", KEY_F], ["mark", "lights_off"], ["wait", 150],
		["face", 180.0], ["key", KEY_F], ["mark", "lights_on"], ["wait", 150],
		["face", 0.0, -10.0], ["mark", "room_view"], ["wait", 120],
	]


# ================================================================ per frame
func _process(_delta: float) -> void:
	if _done:
		return
	if is_instance_valid(_filter) and _filter.is_inside_tree() and _filter.get_index() != get_tree().root.get_child_count() - 1:
		get_tree().root.move_child(_filter, -1)  # keep the filter last, so its _input runs first
	_watch_drone()
	if _step >= _plan.size():
		_finish(0)
		return
	var s: Array = _plan[_step]
	var finished := _run_step(s)
	if _turn_on:
		_turn_view()
	_log_frame()
	_frame += 1
	_step_frame += 1
	if finished:
		_note({"event": "step_done", "step": _step, "what": str(s)})
		_step += 1
		_step_frame = 0
		_scratch = {}
	if _frame > 30 * 900:
		_fail("frame limit")


func _physics_process(_delta: float) -> void:
	_phys += 1
	var d := _drone_brain()
	if d != null:
		var st: String = STATES[int(d.get_state())]
		if st != _last.get("state"):
			_note({"event": "drone_state", "state": st})
			_last["state"] = st
		var sight = d.get_sight()
		if _phys % 30 == 0 and int(d.get_state()) == 1:
			var intent = d.get("_intent")
			_note({"event": "drone_debug", "facing": snappedf(rad_to_deg(_drone().get_facing_yaw()), 0.01), "look_yaw": snappedf(rad_to_deg(intent.look_yaw), 0.01), "move": str(intent.move), "target": str(d.get("_last_suspicious_position")), "look_left": d.get("_look_frames_left")})
		var lv: String = LEVELS[0 if sight == null else int(sight.level)]
		if lv != _last.get("level"):
			_note({"event": "drone_level", "level": lv, "dist": 0.0 if sight == null else snappedf(sight.distance, 0.01)})
			_last["level"] = lv
	var scene := _scene_name()
	if scene != _last.get("scene"):
		_note({"event": "scene", "scene": scene})
		_last["scene"] = scene
	var p := _player()
	if p != null:
		var hold := int(p.get_tablet_hold())
		if hold != _last.get("hold", -1):
			_note({"event": "tablet_hold", "hold": ["NONE", "ONE_HAND", "TWO_HAND"][hold]})
			_last["hold"] = hold
	var lp := _locke_page()
	if lp != _last.get("locke", ""):
		_note({"event": "locke_page", "page": lp, "text": _locke_result_text()})
		_last["locke"] = lp


# ================================================================ steps
func _run_step(s: Array) -> bool:
	match s[0]:
		"wait":
			_stand(s[2] if s.size() > 2 else "keep")
			return _step_frame >= s[1]
		"approach":  # walk -z along x = 1.5 toward the drone until <what> or within stop_dist (horizontal)
			var pl := _player()
			var dr := _drone()
			var d2 := Vector2(dr.global_position.x, dr.global_position.z)
			var p2 := Vector2(pl.global_position.x, pl.global_position.z)
			if p2.distance_to(d2) <= s[3] or p2.y < d2.y + 1.0:
				_stand("drone")
			else:
				_move_to(Vector2(1.5, p2.y - 2.0), false, "move")
			return _check_timeout(_check(s[1]), s[2], "approach " + s[1])
		"hide":  # go behind the nearest central column as seen from the drone, then back away along its shadow
			if _step_frame == 0:
				_scratch["pts"] = _plan_hide(s[1])
				_note({"event": "hide_plan", "points": str(_scratch["pts"])})
			var pts: Array = _scratch["pts"]
			while not pts.is_empty():
				if _move_to(pts[0], false, "drone", 0.2):
					pts.pop_front()
					continue
				return false
			_stand("drone")
			return true
		"mark":
			_marks[s[1]] = _frame
			_note({"event": "mark", "name": s[1]})
			return true
		"key":  # tap a key: down now, up after hold frames (default 2)
			var hold: int = s[2] if s.size() > 2 else 2
			_stand()
			if _step_frame == 0:
				_key(s[1], true)
			elif _step_frame == hold:
				_key(s[1], false)
				return true
			return false
		"type":  # type a text into whatever has keyboard focus, one key every 3 frames
			var text: String = s[1]
			var i := _step_frame / 3
			if _step_frame % 3 == 0 and i < text.length():
				_type_char(text[i], true)
			elif _step_frame % 3 == 1 and i < text.length():
				_type_char(text[i], false)
			return i >= text.length()
		"tablet":  # Tab short (3 frames) or long (20 movie frames = 0.67 s > 0.4 s)
			var frames := 3 if s[1] == "short" else 20
			_stand()
			if _step_frame == 0:
				_key(KEY_TAB, true)
			elif _step_frame == frames:
				_key(KEY_TAB, false)
			return _step_frame >= frames + 25
		"walk":
			var o: Dictionary = s[3]
			return _move_to(Vector2(s[1], s[2]), o.get("run", false), o.get("look", "move"), o.get("tol", 0.3))
		"face":  # stand and turn the view to a yaw (degrees, 0 = -Z) until it is there
			_stand()
			_yaw_goal = deg_to_rad(s[1])
			if s.size() > 2:
				_pitch_goal = deg_to_rad(s[2])
			var p := _player()
			return p != null and absf(angle_difference(_pivot().global_rotation.y, _yaw_goal)) < 0.03 and _step_frame > 5
		"pitch":
			_pitch_goal = deg_to_rad(s[1])
			return true
		"until_title":
			return _check_timeout(_title_menu() != null, s[1], "title")
		"until_free":  # the start screen is gone and the player can move
			_stand()
			var p := _player()
			return _check_timeout(p != null and _brain().get_overlay() == null and not p.is_seated(), s[1], "free")
		"until_scene":
			_stand()
			return _check_timeout(_scene_name() == s[1] and _player() != null and _step_frame > 2, s[2], "scene " + s[1])
		"until":
			_stand()
			return _check_timeout(_check(s[1]), s[2], s[1])
		"until_walk":  # walk to x,z (or stand) until a condition
			var o2: Dictionary = s[5] if s.size() > 5 else {}
			if s[3] == null:
				_stand(o2.get("look", "keep"))
			else:
				_move_to(Vector2(s[3], s[4]), o2.get("run", false), o2.get("look", "move"))
			return _check_timeout(_check(s[1]), s[2], s[1])
		"ui_click":  # click a Control on the tablet (two hands), found by a finder string
			return _ui_click(s[1], s.size() > 2 and s[2] == "double", MOUSE_BUTTON_RIGHT if s.size() > 2 and s[2] == "right" else MOUSE_BUTTON_LEFT)
		"ui_drag":  # press on a Control and drag through points (canvas offsets from its top-left), then release
			if _step_frame == 0:
				var c := _find_ui(s[1])
				if c == null:
					_fail("ui not found: " + s[1])
					return false
				var pts: Array = []
				for q in s[2]:
					pts.append(_canvas_to_vp(c.get_global_rect().position + Vector2(q[0], q[1])))
				_scratch["pts"] = pts
				_note({"event": "ui_drag", "finder": s[1], "node": str(c.get_path()), "points_vp": pts.map(func(v): return [snappedf(v.x, 0.1), snappedf(v.y, 0.1)])})
			var pts2: Array = _scratch["pts"]
			if _step_frame <= 12:
				if _step_frame == 0:
					_scratch["from"] = _mouse_vp if _mouse_vp.x >= 0 else Vector2(1920, 1300)
				_mouse_vp = (_scratch["from"] as Vector2).lerp(pts2[0], smoothstep(0.0, 1.0, _step_frame / 12.0))
				_send_motion(_vp_to_win(_mouse_vp))
				return false
			var f := _step_frame - 13
			if f == 0:
				_send_button(_vp_to_win(_mouse_vp), true)
				return false
			var seg := f / 4
			if seg < pts2.size() - 1:
				_mouse_vp = (pts2[seg] as Vector2).lerp(pts2[seg + 1], (f % 4 + 1) / 4.0)
				_send_motion(_vp_to_win(_mouse_vp))
				return false
			_send_button(_vp_to_win(_mouse_vp), false)
			return true
		"rmb":  # hold the right mouse button (aim) for n frames, looking straight ahead
			_stand()
			if _step_frame == 0:
				_send_button(_vp_to_win(_mouse_vp if _mouse_vp.x >= 0 else Vector2(1024, 576)), true, false, MOUSE_BUTTON_RIGHT)
			elif _step_frame == s[1]:
				_send_button(_vp_to_win(_mouse_vp if _mouse_vp.x >= 0 else Vector2(1024, 576)), false, false, MOUSE_BUTTON_RIGHT)
				return true
			return false
		"click_3d":  # click a point in the 3D world (the lock panel's door handle)
			return _click_world(_world_point(s[1]))
		"numpad_code":  # type the code read from Locke on the keypad lock's panel
			var j := _step_frame / 8
			if _step_frame % 8 == 0 and j < _code_read.length():
				_key(KEY_KP_0 + int(_code_read[j]), true)
			elif _step_frame % 8 == 2 and j < _code_read.length():
				_key(KEY_KP_0 + int(_code_read[j]), false)
			return j >= _code_read.length() and _step_frame % 8 == 7
		"read_digit":  # after a digit button: read the tallest bar of the spectrum on the tablet (as a player reads it)
			if _step_frame < 6:
				return false
			var bars: PackedFloat32Array = _locke_node("%Spectrum").get("_bars") if _locke_node("%Spectrum") != null else PackedFloat32Array()
			var best := 0
			for k in bars.size():
				if bars[k] > bars[best]:
					best = k
			var hz := best + 1
			_code_read += str(hz % 10)
			_note({"event": "read_digit", "hz": hz, "bars": Array(bars).map(func(v): return snappedf(v, 0.001)), "code_so_far": _code_read})
			return true
		"close_window":
			_note({"event": "wm_close_request"})
			get_tree().root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
			return true
		"dump":
			_dump(s[1])
			return true
		"log_save":  # read (only read) what the backend loaded from the save folder
			_note({"event": "save_loaded", "furniture": Autoloads.gear_service().get_furniture(), "user_dir": OS.get_user_data_dir()})
			return true
		"mouse_probe":
			return _mouse_probe()
		"heightmap":
			_heightmap(s[1])
			return true
	return true


func _arg_int(name: String, def: int) -> int:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(name + "="):
			return int(a.substr(name.length() + 1))
	return def


func _check_timeout(ok: bool, timeout: int, what: String) -> bool:
	if ok:
		return true
	if _step_frame > timeout:
		_fail("timeout waiting for " + what)
	return false


const COLUMNS := [Vector2(0, 15), Vector2(0, 25), Vector2(0, 35)]
const PLATFORM_X := 2.3


func _plan_hide(retreat: float) -> Array:
	var pl := _player()
	var dr := _drone()
	var p := Vector2(pl.global_position.x, pl.global_position.z)
	var d := Vector2(dr.global_position.x, dr.global_position.z)
	var best: Vector2 = COLUMNS[0]
	for c in COLUMNS:
		if c.distance_to(p) < best.distance_to(p):
			best = c
	var dir := (best - d).normalized()
	var n := Vector2(-dir.y, dir.x)
	var side := best + n * 1.3 if (best + n * 1.3).distance_to(p) < (best - n * 1.3).distance_to(p) else best - n * 1.3
	var pts := [side + dir * 1.0, best + dir * 0.95]
	var k := 1.0
	while k <= retreat:
		var q := best + dir * (0.95 + k)
		if absf(q.x) > PLATFORM_X:
			break
		pts.append(q)
		k += 1.0
	return pts


func _check(what: String) -> bool:
	var d := _drone_brain()
	match what:
		"suspicious": return d != null and int(d.get_state()) == 1
		"discovered": return d != null and int(d.get_state()) == 2
		"patrol": return d != null and int(d.get_state()) == 0
		"level_none":
			var sg = d.get_sight() if d != null else null
			return sg == null or int(sg.level) == 0
		"prompt": return _prompt_text() != ""
		"locke_search": return _locke_page() == "SearchPage" and _locke_lock_button() != null
		"locke_analyzer": return _locke_page() == "LockeAnalyzer"
		"locke_result": return _locke_page() == "ResultPage"
		"locke_back": return _locke_page() == "SearchPage"
		"lock_open": return _exit_lock() != null and _exit_lock().is_open()
		"lock_panel": return _brain() != null and _brain().get("_lock_panel") != null
		"no_lock_panel": return _brain() != null and _brain().get("_lock_panel") == null
		"overlay": return _brain() != null and _brain().get_overlay() != null
		"no_overlay": return _brain() != null and _brain().get_overlay() == null
		"placing": return _build() != null and _build().is_placing()
		"not_placing": return _build() != null and not _build().is_placing()
		"never": return false
	return false


# ================================================================ moving
func _stand(look := "keep") -> void:
	for k in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_SHIFT]:
		_hold(k, false)
	if look == "drone":
		_look_at_drone()


func _move_to(target: Vector2, run: bool, look: String, tol := 0.3) -> bool:
	var pl := _player()
	if pl == null:
		return false
	var p := Vector2(pl.global_position.x, pl.global_position.z)
	var to := target - p
	var want := Vector2.ZERO
	if to.length() > tol:
		want = to.normalized()
	if look == "drone":
		_look_at_drone()
	elif look.begins_with("yaw:"):
		_yaw_goal = deg_to_rad(float(look.substr(4)))
	elif look == "move" and want != Vector2.ZERO:
		_yaw_goal = atan2(-want.x, -want.y)
	var keys := {KEY_W: false, KEY_S: false, KEY_A: false, KEY_D: false}
	if want != Vector2.ZERO:
		var yaw := _pivot().global_rotation.y
		var fwd := Vector2(-sin(yaw), -cos(yaw))
		var right := Vector2(cos(yaw), -sin(yaw))
		var ang := atan2(want.dot(right), want.dot(fwd))
		match int(round(ang / (PI / 4.0))):
			0: keys[KEY_W] = true
			1: keys[KEY_W] = true; keys[KEY_D] = true
			2: keys[KEY_D] = true
			3: keys[KEY_S] = true; keys[KEY_D] = true
			4, -4: keys[KEY_S] = true
			-3: keys[KEY_S] = true; keys[KEY_A] = true
			-2: keys[KEY_A] = true
			-1: keys[KEY_W] = true; keys[KEY_A] = true
	for k in keys:
		_hold(k, keys[k])
	_hold(KEY_SHIFT, run and want != Vector2.ZERO)
	return want == Vector2.ZERO


func _look_at_drone() -> void:
	var pl := _player()
	var dr := _drone()
	if pl == null or dr == null:
		return
	var dd := Vector2(dr.global_position.x - pl.global_position.x, dr.global_position.z - pl.global_position.z)
	_yaw_goal = atan2(-dd.x, -dd.y)


func _turn_view() -> void:
	var pv := _pivot()
	if pv == null or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	var sens: float = _brain().mouse_sensitivity
	var dy := clampf(angle_difference(pv.global_rotation.y, _yaw_goal) * 0.3, -MAX_TURN, MAX_TURN)
	var dp := clampf((_pitch_goal - pv.rotation.x) * 0.3, -MAX_TURN, MAX_TURN)
	if absf(dy) < 0.0005 and absf(dp) < 0.0005:
		return
	var ev := InputEventMouseMotion.new()
	ev.device = MOUSE_DEVICE
	ev.relative = Vector2(-dy / sens, -dp / sens)
	Input.parse_input_event(ev)


# ================================================================ mouse into the tablet and the world
## The window pixel that shows a given picture pixel (3840 x 2160 base, viewport stretch).
func _vp_to_win(vp: Vector2) -> Vector2:
	var scale := float(get_window().size.x) / get_viewport().get_visible_rect().size.x  # picture coordinates are the 2048 x 1152 UI layout
	return vp * scale


## Where on the picture (3840 x 2160) a point on the tablet canvas (1280 x 768) shows, for the tablet held in two hands.
func _canvas_to_vp(canvas: Vector2) -> Vector2:
	var br := _brain()
	var tablet = _player().get_tablet()
	var screen: MeshInstance3D = tablet.get_screen()
	var vps: Vector2 = Vector2(br.get("_tablet_os_viewport").size)
	var uv := canvas / vps
	var sz: Vector2 = (screen.mesh as QuadMesh).size
	var local := Vector3((uv.x - 0.5) * sz.x, (0.5 - uv.y) * sz.y, 0.0)
	var cam: Camera3D = br.get("_camera")
	return cam.unproject_position(screen.global_transform * local)


func _send_motion(win: Vector2) -> void:
	var ev := InputEventMouseMotion.new()
	ev.device = MOUSE_DEVICE
	ev.position = win
	ev.global_position = win
	ev.relative = win - _mouse_win if _mouse_win.x >= 0 else Vector2.ZERO
	ev.button_mask = _mask
	Input.parse_input_event(ev)
	_mouse_win = win


func _send_button(win: Vector2, down: bool, dbl := false, button := MOUSE_BUTTON_LEFT) -> void:
	var ev := InputEventMouseButton.new()
	ev.device = MOUSE_DEVICE
	ev.position = win
	ev.global_position = win
	ev.button_index = button
	ev.pressed = down
	ev.double_click = dbl
	var bit := 1 << (button - 1)
	_mask = (_mask | bit) if down else (_mask & ~bit)
	ev.button_mask = _mask
	Input.parse_input_event(ev)
	_note({"event": "mouse_button", "down": down, "double": dbl, "win": [snappedf(win.x, 0.1), snappedf(win.y, 0.1)], "vp": [snappedf(_mouse_vp.x, 0.1), snappedf(_mouse_vp.y, 0.1)]})


## Glide the pointer to a picture point over 12 frames, then click (and for a double click, click again).
func _click_vp(vp: Vector2, dbl := false, button := MOUSE_BUTTON_LEFT) -> bool:
	var glide := 12
	if _step_frame == 0:
		_scratch["from"] = _mouse_vp if _mouse_vp.x >= 0 else Vector2(1920, 1300)
	var from: Vector2 = _scratch["from"]
	if _step_frame <= glide:
		var w := smoothstep(0.0, 1.0, float(_step_frame) / glide)
		_mouse_vp = from.lerp(vp, w)
		_send_motion(_vp_to_win(_mouse_vp))
		return false
	var f := _step_frame - glide
	var win := _vp_to_win(vp)
	if f == 2:
		_send_button(win, true, false, button)
	elif f == 4:
		_send_button(win, false, false, button)
	elif dbl and f == 7:
		_send_button(win, true, true)
	elif dbl and f == 9:
		_send_button(win, false)
	return f >= (12 if dbl else 8)


func _ui_click(finder: String, dbl: bool, button := MOUSE_BUTTON_LEFT) -> bool:
	if _step_frame == 0 and finder.begins_with("popup:"):  # an item of an open right-click menu (a PopupMenu on the tablet canvas)
		var pm := _popup_point(finder.substr(6))
		if pm.x < 0:
			_fail("popup item not found: " + finder)
			return false
		_scratch["target"] = _canvas_to_vp(pm)
		_note({"event": "ui_target", "finder": finder, "canvas": [pm.x, pm.y], "vp": [_scratch["target"].x, _scratch["target"].y]})
	elif _step_frame == 0:
		var c := _find_ui(finder)
		if c == null:
			if not _scratch.has("tries"):
				_scratch["tries"] = 0
			_scratch["tries"] += 1
			if _scratch["tries"] > 90:
				_fail("ui not found: " + finder)
			_step_frame = -1
			return false
		var r := c.get_global_rect()
		var at := r.get_center()
		if finder.begins_with("item:"):  # an entry in an ItemList (This PC): the middle of that entry
			at = _item_point(c as ItemList, finder.substr(5))
		if finder.begins_with("box:"):  # a cycle box on Locke's overview plot: the middle of cycle n
			at = _overview_point(c, int(finder.substr(4)))
		_scratch["target"] = _canvas_to_vp(at)
		_note({"event": "ui_target", "finder": finder, "node": str(c.get_path()), "canvas": [at.x, at.y], "vp": [_scratch["target"].x, _scratch["target"].y]})
	return _click_vp(_scratch["target"], dbl, button)


func _click_world(p: Vector3) -> bool:
	if _step_frame == 0:
		var cam: Camera3D = _brain().get("_camera")
		_scratch["target"] = cam.unproject_position(p)
		_note({"event": "world_target", "point": [p.x, p.y, p.z], "vp": [_scratch["target"].x, _scratch["target"].y]})
	return _click_vp(_scratch["target"])


func _world_point(what: String) -> Vector3:
	var lock := _exit_lock()
	match what:
		"handle":
			var h: Node3D = lock.model.get_node(KeypadLock.HANDLE_NODE_PATH)
			var best := h.global_position
			for m in h.find_children("*", "MeshInstance3D", true, false):
				best = (m as MeshInstance3D).global_transform * (m as MeshInstance3D).get_aabb().get_center()
				break
			return best
	return Vector3.ZERO


func _overview_point(c: Control, cycle: int) -> Vector2:
	var period: float = _locke_node("%LockeAnalyzer").get("_period")
	var from: float = c.get("_from_seconds")
	var to: float = c.get("_to_seconds")
	var r := c.get_global_rect()
	var t := (cycle - 0.5) * period
	var plot_h: float = r.size.y - float(c.get("axis_height"))
	return Vector2(r.position.x + (t - from) / (to - from) * r.size.x, r.position.y + plot_h * 0.5)


## Finders: "text:<button text>", "name:<node name>", "lockbtn" (Locke's found-lock button), "period:<n>", "digit:<i>", "box:<n>".
## The middle of a menu item (shown text) in the open PopupMenu on the tablet canvas; (-1, -1) if none.
func _popup_point(text: String) -> Vector2:
	var root: Node = _brain().get("_tablet_os_viewport")
	for n in root.find_children("*", "PopupMenu", true, false):
		var pm := n as PopupMenu
		if not pm.visible:
			continue
		for i in pm.item_count:
			if pm.atr(pm.get_item_text(i)) == text:
				var h := (pm.size.y - 8.0) / pm.item_count
				return Vector2(pm.position.x + pm.size.x * 0.5, pm.position.y + 4.0 + h * (i + 0.5))
	return Vector2(-1, -1)


func _find_ui(finder: String) -> Control:
	var root: Node = _brain().get("_tablet_os_viewport")
	if finder == "lockbtn":
		return _locke_lock_button()
	if finder == "period:auto":  # the hypothesis the player settles on: seconds per digit x digits (read from the lock, see CAPTURE.md)
		var lk := _exit_lock()
		finder = "period:%d" % (int(lk.get("_symbol_seconds")) * lk.digit_count)
		_note({"event": "period_choice", "seconds": int(lk.get("_symbol_seconds")) * lk.digit_count})
	if finder.begins_with("period:"):
		var row = _locke_node("%PeriodButtons")
		return null if row == null or row.get_child_count() < int(finder.substr(7)) else row.get_child(int(finder.substr(7)) - 1)
	if finder.begins_with("digit:"):
		var row2 = _locke_node("%DigitButtons")
		return null if row2 == null or row2.get_child_count() <= int(finder.substr(6)) else row2.get_child(int(finder.substr(6)))
	if finder.begins_with("box:"):
		return _locke_node("%Overview")
	if finder.begins_with("item:"):
		for n in root.find_children("*", "ItemList", true, false):
			var il := n as ItemList
			if il.is_visible_in_tree() and _item_index(il, finder.substr(5)) >= 0:
				return il
		return null
	for n in root.find_children("*", "Control", true, false):
		var c := n as Control
		if not c.is_visible_in_tree():
			continue
		if finder.begins_with("name:") and c.name == finder.substr(5):
			return c
		if finder.begins_with("text:"):
			var t = c.get("text")
			if t is String and (t == finder.substr(5) or c.atr(t) == finder.substr(5)):
				return c
		if finder.begins_with("label:") and c.has_method("get_display_name") and c.get_display_name() == finder.substr(6):
			return c
	return null


func _item_index(il: ItemList, text: String) -> int:
	for i in il.item_count:
		var t := il.get_item_text(i)
		if t == text or il.atr(t) == text or t.begins_with(text):
			return i
	return -1


func _item_point(il: ItemList, text: String) -> Vector2:
	var i := _item_index(il, text)
	var r := il.get_item_rect(i)
	return il.get_global_rect().position + r.get_center()


func _mouse_probe() -> bool:
	# moves the pointer to the canvas centre and logs what the game computes for it
	if _step_frame == 0:
		var vps: Vector2 = Vector2(_brain().get("_tablet_os_viewport").size)
		_scratch["target"] = _canvas_to_vp(vps * 0.5)
	if _step_frame <= 14:
		_click_vp(_scratch["target"])
	var cam: Camera3D = _brain().get("_camera")
	var tablet = _player().get_tablet()
	var vp: Vector2 = _scratch["target"]
	var uv = tablet.get_screen_uv(cam.project_ray_origin(vp), cam.project_ray_normal(vp))
	_note({"event": "mouse_probe", "vp": [vp.x, vp.y], "uv_from_game_math": str(uv), "win": str(_vp_to_win(vp)), "window": str(get_window().size)})
	return _step_frame >= 14


# ================================================================ keys
func _hold(code: Key, down: bool) -> void:
	if bool(_held.get(code, false)) == down:
		# if the engine dropped a held key (window focus lost releases every pressed input), press it again
		if down and not Input.is_physical_key_pressed(code):
			_note({"event": "key_repress", "key": OS.get_keycode_string(code)})
			_key(code, true)
		return
	_key(code, down)


func _key(code: Key, down: bool) -> void:
	_held[code] = down
	var ev := InputEventKey.new()
	ev.device = KEY_DEVICE
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = down
	Input.parse_input_event(ev)
	_note({"event": "key", "key": OS.get_keycode_string(code), "down": down})


func _type_char(ch: String, down: bool) -> void:
	var ev := InputEventKey.new()
	ev.device = KEY_DEVICE
	var code := OS.find_keycode_from_string(ch.to_upper()) if ch != " " else KEY_SPACE
	if ch == ".":
		code = KEY_PERIOD
	if ch == ":":
		code = KEY_SEMICOLON
	ev.keycode = code
	ev.physical_keycode = code
	ev.unicode = ch.unicode_at(0) if down else 0
	ev.shift_pressed = ch != ch.to_lower() or ch == ":"
	ev.pressed = down
	Input.parse_input_event(ev)
	if down:
		_note({"event": "type", "char": ch})


# ================================================================ observers (read only)
func _scene_name() -> String:
	var cs := get_tree().current_scene
	return "" if cs == null else cs.scene_file_path.get_file().get_basename()


func _player() -> Humanoid:
	for n in get_tree().get_nodes_in_group(PlayerController.PLAYER_GROUP):
		if n is Humanoid and n.is_inside_tree():
			return n
	return null


func _brain() -> PlayerController:
	var p := _player()
	if p == null:
		return null
	for c in p.get_children():
		if c is PlayerController:
			return c
	return null


func _pivot() -> Node3D:
	var b := _brain()
	return null if b == null else b.get("_camera_pivot")


func _title_menu() -> Node:
	var b := _brain()
	return null if b == null or not (b.get_overlay() is StartMenu) else b.get_overlay()


func _drone() -> Node3D:
	var cs := get_tree().current_scene
	return null if cs == null else cs.get_node_or_null("PatrolDrone")


func _drone_brain() -> Node:
	var d := _drone()
	return null if d == null else d.get_node_or_null("Brain")


func _dpos() -> Vector3:
	var d := _drone()
	return Vector3.ZERO if d == null else d.global_position


func _watch_drone() -> void:
	var d := _drone()
	if d != null and d != _drone_connected and d.has_signal("shot_fired"):
		d.shot_fired.connect(func(_a, _b, _c): _shots += 1)
		_drone_connected = d


func _exit_lock() -> KeypadLock:
	var cs := get_tree().current_scene
	return null if cs == null else cs.get_node_or_null("Extraction/ExitDoor/Lock")


func _build() -> BuildController:
	var cs := get_tree().current_scene
	return null if cs == null else cs.get_node_or_null("BuildController")


func _locke_app() -> Node:
	var b := _brain()
	if b == null:
		return null
	var root: Node = b.get("_tablet_os_viewport")
	for n in root.find_children("*", "TabContainer", true, false):
		if n is LockeApp and n.is_inside_tree():
			return n
	return null


func _locke_node(path: String) -> Node:
	var app := _locke_app()
	if app == null:
		return null
	if path == "%LockeAnalyzer":
		return app.get_node_or_null(path)
	var an := app.get_node_or_null("%LockeAnalyzer")
	var n: Node = app.get_node_or_null(path)
	if n == null and an != null:
		n = an.get_node_or_null(path)
	return n


func _locke_page() -> String:
	var app := _locke_app()
	if app == null:
		return ""
	var c: Control = app.get_current_tab_control()
	return "" if c == null else String(c.name)


func _locke_result_text() -> String:
	var l := _locke_node("%ResultLabel")
	var r := _locke_node("%ReasonLabel")
	return ("%s | %s" % [l.text, r.text]) if l != null and r != null else ""


func _locke_lock_button() -> Button:
	var list := _locke_node("%LockList")
	if list == null:
		return null
	for c in list.get_children():
		if c is Button and not c.is_queued_for_deletion():
			return c
	return null


func _prompt_text() -> String:
	var b := _brain()
	if b == null:
		return ""
	var ip = b.get("_interact_prompt")
	if ip == null:
		return ""
	for n in ip.find_children("*", "Label", true, false):
		if (n as Label).is_visible_in_tree() and (n as Label).text != "":
			return (n as Label).text
	return ""


func _dump(tag: String) -> void:
	var f := FileAccess.open(_dir.path_join("dump-%s-%s.txt" % [_take, tag]), FileAccess.WRITE)
	f.store_line("window %s vp %s" % [get_window().size, get_viewport().get_visible_rect().size])
	var b := _brain()
	if b != null:
		var root: Node = b.get("_tablet_os_viewport")
		f.store_line("tablet viewport %s" % root.size)
		for n in root.find_children("*", "Control", true, false):
			var c := n as Control
			var t = c.get("text")
			f.store_line("%s\t%s\t%s\t%s\t%s" % [c.get_path(), c.get_class(), c.is_visible_in_tree(), c.get_global_rect(), t if t is String else ""])
			if c is ItemList:
				for i in (c as ItemList).item_count:
					f.store_line("    item %d '%s' rect %s" % [i, (c as ItemList).get_item_text(i), (c as ItemList).get_item_rect(i)])
	f.close()


func _heightmap(tag: String) -> void:
	var space: PhysicsDirectSpaceState3D = (get_tree().current_scene as Node3D).get_world_3d().direct_space_state
	var f := FileAccess.open(_dir.path_join("heightmap-%s.txt" % tag), FileAccess.WRITE)
	f.store_line("rows z from 70 down to -5 step 0.5; cols x -11..11 step 0.5. char: . = y<-1.2 floor, _ = y~0, ^ other (digit = round(y)), # = body blocked, space = no floor")
	var box := BoxShape3D.new()
	box.size = Vector3(0.5, 1.2, 0.5)
	var z := 70.0
	while z >= -5.0:
		var line := "%6.1f " % z
		var x := -11.0
		while x <= 11.0:
			var q := PhysicsRayQueryParameters3D.create(Vector3(x, 2.2, z), Vector3(x, -3.0, z), 1)
			var hit: Dictionary = space.intersect_ray(q)
			var ch := " "
			if not hit.is_empty():
				var y: float = hit["position"].y
				ch = "." if y < -1.2 else ("_" if absf(y) < 0.2 else str(clampi(roundi(y), -9, 9)).right(1))
				var sq := PhysicsShapeQueryParameters3D.new()
				sq.shape = box
				sq.collision_mask = 1
				sq.transform = Transform3D(Basis.IDENTITY, Vector3(x, y + 0.75, z))
				if not space.intersect_shape(sq, 1).is_empty():
					ch = "#"
			line += ch
			x += 0.5
		f.store_line(line)
		z -= 0.5
	f.close()


func _log_frame() -> void:
	var p := _player()
	var b := _brain()
	var pos := Vector3.ZERO if p == null else p.global_position
	var d := _drone_brain()
	var st := ""
	var lv := ""
	var dist := ""
	if d != null:
		st = STATES[int(d.get_state())]
		var sg = d.get_sight()
		if sg != null:
			lv = LEVELS[int(sg.level)]
			dist = "%.2f" % sg.distance
	var lights := ""
	var cs := get_tree().current_scene
	var cl = cs.get_node_or_null("CeilingLights") if cs != null else null
	if cl != null:
		lights = str(cl.is_lights_on())
	var keys := []
	for k in _held:
		if _held[k]:
			keys.append(OS.get_keycode_string(k))
	_out("%d\t%.3f\t%d\t%d\t%s\t%.2f\t%.2f\t%.2f\t%.1f\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%.0f\t%.0f\t%s\t%.2f\t%.2f\t%.2f\t%d" % [_frame, _frame / 30.0, _phys, _step,
		_scene_name(), pos.x, pos.y, pos.z, rad_to_deg(_pivot().global_rotation.y) if _pivot() != null else 0.0,
		"" if p == null else ["NONE", "ONE", "TWO"][int(p.get_tablet_hold())],
		"" if b == null or b.get_overlay() == null else b.get_overlay().get_class() + ":" + String(b.get_overlay().name),
		"" if b == null or b.get("_lock_panel") == null else "open",
		_prompt_text(), st, lv, dist, lights, _locke_page(), _mouse_vp.x, _mouse_vp.y, "+".join(keys),
		_dpos().x, _dpos().y, _dpos().z, _shots])
	if _frame % 30 == 0:
		_log.flush()
		_ev.flush()


func _note(d: Dictionary) -> void:
	d["frame"] = _frame
	d["phys"] = _phys
	if _ev != null:
		_ev.store_line(JSON.stringify(d))


func _out(line: String) -> void:
	if _log != null:
		_log.store_line(line)
	if line.begins_with("#"):
		print(line)


func _fail(why: String) -> void:
	_out("# FAIL: %s (step %d %s)" % [why, _step, str(_plan[_step]) if _step < _plan.size() else ""])
	_finish(2)


func _finish(code: int) -> void:
	if _done:
		return
	_done = true
	for k in _held.keys():
		if _held[k]:
			_key(k, false)
	_out("# END take=%s frames=%d phys=%d code=%d shots=%d code_read=%s marks=%s" % [_take, _frame, _phys, code, _shots, _code_read, _marks])
	_log.close()
	_ev.close()
	get_tree().quit(code)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		if _take != "" and not _done:
			_note({"event": "focus", "in": what == NOTIFICATION_APPLICATION_FOCUS_IN})
	if what == NOTIFICATION_WM_CLOSE_REQUEST and _take != "" and not _done:
		# the game quits on this notification (GameFlow saves first in the base); close our logs cleanly
		_out("# END take=%s frames=%d phys=%d code=0 shots=%d code_read=%s marks=%s (window closed)" % [_take, _frame, _phys, _shots, _code_read, _marks])
		_done = true
		_log.close()
		_ev.close()


## Godot calls this when the tree is torn down (the game quit by itself, e.g. the start screen's Quit): close our logs.
func _exit_tree() -> void:
	if _take != "" and not _done:
		_out("# END take=%s frames=%d phys=%d code=0 shots=%d code_read=%s marks=%s (game quit)" % [_take, _frame, _phys, _shots, _code_read, _marks])
		_done = true
		_log.close()
		_ev.close()
