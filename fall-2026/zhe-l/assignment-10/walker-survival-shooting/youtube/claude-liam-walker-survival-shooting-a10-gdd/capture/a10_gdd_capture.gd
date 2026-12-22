extends Node
## A10 Film 2 (godot-gdd) capture: SCRIPTED-INPUT recording (NOT a human playtest).
## Runs only in the isolated copy of course-repo commit ea8df69b (assignment-10/walker-survival-shooting/godot),
## added as an autoload by the copy's override.cfg (project.godot unchanged). The game starts at its own main
## scene (boot -> base + start screen) and is played through the normal input path:
##   keys  -> Input.parse_input_event(InputEventKey) with the physical keycodes the InputMap binds
##   view  -> Input.parse_input_event(InputEventMouseMotion)
##   the lock's door handle -> one InputEventMouseButton pushed into the viewport at the handle's projected screen point
## The driver READS positions, scenes, the drone's state and the lock's code (to choose the next input); it never
## sets a position, never calls a gameplay function, never changes state. The code is typed on the numeric keypad:
## the driver read it from the lock instead of decoding the signal with Locke (said on screen).
## Real mouse events are dropped during the capture.
## Run: godot --path <copy> --write-movie <dir>/frame.png --fixed-fps 30 -- take=loop log=<dir>

const MOUSE_DEVICE := 77
const KEY_DEVICE := 16
const SENS := 0.0025
const MAX_TURN := deg_to_rad(4.0)
const BASE := "res://maps/base/base_map.tscn"
const RAID := "res://maps/drone_test/drone_test_layout.tscn"
const STATES := ["PATROL", "SUSPICIOUS", "DISCOVERED"]

var _take := "loop"
var _plan: Array = []
var _step := 0
var _step_frame := 0
var _frame := 0
var _held := {}
var _log: FileAccess
var _ev: FileAccess
var _player: Node3D
var _ctrl: Node
var _pivot: Node3D
var _scene_path := ""
var _yaw_goal := 0.0
var _pitch_goal := deg_to_rad(-8.0)
var _look := "move"
var _done := false
var _marks := {}
var _code_i := 0


func _ready() -> void:
	process_priority = -1000
	if not " ".join(OS.get_cmdline_user_args()).contains("take="):
		_done = true  # no take= argument: a test run, the driver stays inert
		set_process(false)
		set_process_input(false)
		return
	var dir := "user://"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("take="):
			_take = a.substr(5)
		elif a.begins_with("log="):
			dir = a.substr(4)
	_log = FileAccess.open(dir.path_join("capture-%s.tsv" % _take), FileAccess.WRITE)
	_ev = FileAccess.open(dir.path_join("capture-%s-inputs.jsonl" % _take), FileAccess.WRITE)
	_plan = _make_plan(_take)
	_out("# take=%s renderer=%s adapter=%s godot=%s" % [_take, RenderingServer.get_current_rendering_method(),
		RenderingServer.get_video_adapter_name(), Engine.get_version_info().string])
	_out("frame\tt\tstep\tscene\tpx\tpy\tpz\tcam_yaw\tseated\toverlay\tdrone\tstate\textract_left\tkeys")


# step kinds:
#  ["wait", frames]                 stand still
#  ["key", KEY]                     tap a key
#  ["until", what, timeout]         stand still until what is true
#  ["walk", x, z, run]              walk/run to x,z (camera follows the walk direction)
#  ["face", yaw_deg, frames]        turn the view to a yaw and hold
#  ["code"]                         type the lock's code on the numeric keypad, one digit every 12 frames
#  ["handle"]                       click the lock's door handle once
#  ["mark", name]
func _make_plan(take: String) -> Array:
	match take:
		"probe":
			return [["until", "title", 300], ["wait", 30], ["key", KEY_ENTER], ["until", "stood", 200],
				["walk", 2.0, 52.0, false], ["walk", 1.6, 40.5, true], ["walk", -1.6, 40.5, true], ["walk", -2.0, 52.0, true], ["walk", -2.0, 58.5, false], ["walk", -4.75, 59.0, true], ["walk", -5.0, 64.0, false], ["face", 180.0, 20],
				["key", KEY_F], ["until", "overlay", 60], ["wait", 30], ["key", KEY_ENTER], ["until", "raid", 300], ["wait", 20],
				["key", KEY_F3], ["walk", 4.75, 58.5, true], ["walk", 2.0, 58.5, true], ["walk", 2.0, 52.0, true], ["walk", 1.6, 40.5, true], ["walk", -1.6, 40.5, true], ["walk", -2.0, 52.0, true], ["walk", -2.0, 58.5, true], ["walk", -5.37, 59.0, true], ["walk", -5.37, 65.15, false],
				["face", 180.0, 20], ["key", KEY_F], ["until", "panel", 60], ["wait", 30], ["code"], ["wait", 20], ["handle"],
				["until", "door_open", 60], ["wait", 60], ["walk", -5.0, 68.2, false], ["until", "base", 900], ["wait", 30],
				["walk", 4.75, 59.0, true], ["face", 0.0, 20], ["key", KEY_B], ["until", "overlay", 60], ["wait", 45],
				["key", KEY_ENTER], ["wait", 60], ["key", KEY_ENTER], ["wait", 60]]
		"loop":
			return [
				["until", "title", 300], ["mark", "title"], ["wait", 110],
				["key", KEY_ENTER], ["mark", "start_pressed"], ["until", "stood", 200], ["mark", "stood"], ["wait", 20],
				["walk", 2.0, 52.0, false], ["walk", 1.6, 40.5, true], ["walk", -1.6, 40.5, true], ["walk", -2.0, 52.0, true], ["walk", -2.0, 58.5, false], ["walk", -4.75, 59.0, true], ["walk", -5.0, 64.0, false], ["face", 180.0, 25],
				["mark", "deploy_prompt"], ["wait", 30],
				["key", KEY_F], ["until", "overlay", 60], ["mark", "map_select"], ["wait", 75],
				["key", KEY_ENTER], ["until", "raid", 300], ["mark", "raid"], ["wait", 25],
				["key", KEY_F3], ["mark", "f3"], ["wait", 30],
				["walk", 4.75, 58.5, false], ["walk", 2.0, 58.5, true], ["walk", 2.0, 52.0, true], ["walk", 1.6, 40.5, true], ["walk", -1.6, 40.5, true], ["walk", -2.0, 52.0, true], ["walk", -2.0, 58.5, true], ["walk", -5.37, 59.0, true], ["walk", -5.37, 65.15, false],
				["face", 180.0, 25], ["mark", "lock_prompt"], ["wait", 20],
				["key", KEY_F], ["until", "panel", 60], ["mark", "panel"], ["wait", 30], ["code"], ["wait", 25], ["handle"],
				["until", "door_open", 60], ["mark", "door_open"], ["wait", 70],
				["walk", -5.0, 68.2, false], ["until", "counting", 120], ["mark", "counting"], ["until", "base", 900], ["mark", "base"],
				["wait", 40], ["walk", 4.75, 59.0, true], ["face", 0.0, 25],
				["key", KEY_B], ["until", "overlay", 60], ["mark", "build_menu"], ["wait", 60],
				["key", KEY_ENTER], ["mark", "ghost"], ["wait", 75], ["key", KEY_ENTER], ["mark", "placed"], ["wait", 75]]
	return [["wait", 30]]


func _process(_delta: float) -> void:
	if _done:
		return
	_bind()
	if _step >= _plan.size():
		_finish(0)
		return
	_repress_dropped()
	var s: Array = _plan[_step]
	var finished := _run_step(s)
	_turn_view()
	_log_frame()
	_frame += 1
	_step_frame += 1
	if finished:
		_note({"frame": _frame, "event": "step_done", "step": _step, "what": str(s)})
		_step += 1
		_step_frame = 0
	if _frame > 30 * 300:
		_out("# FAIL: frame limit")
		_finish(1)


func _bind() -> void:
	var cs := get_tree().current_scene
	var path := cs.scene_file_path if cs != null else ""
	if path != _scene_path or (_player != null and not is_instance_valid(_player)):
		_scene_path = path
		_player = null
		_note({"frame": _frame, "event": "scene", "path": path})
	if _player == null and cs != null:
		for b in get_tree().get_nodes_in_group(PlayerController.PLAYER_GROUP):
			if cs.is_ancestor_of(b) and b is Humanoid:
				_player = b
				_ctrl = b.get_node("PlayerController")
				_pivot = _ctrl.get_node("CameraPivot")
				_yaw_goal = _pivot.global_rotation.y
				for k in _held.keys():
					if _held[k]:
						_key(k, false)
				break


func _run_step(s: Array) -> bool:
	match s[0]:
		"mark":
			_marks[s[1]] = _frame
			_note({"frame": _frame, "event": "mark", "name": s[1]})
			return true
		"wait":
			_move_to(null, false)
			return _step_frame >= s[1]
		"key":
			if _step_frame == 0:
				_key(s[1], true)
			elif _step_frame == 2:
				_key(s[1], false)
				return true
			return false
		"until":
			_move_to(null, false)
			if _check(s[1]):
				return true
			if _step_frame > s[2]:
				_out("# FAIL: timeout waiting for %s (step %d)" % [s[1], _step])
				_finish(2)
			return false
		"walk":
			if _player == null:
				return false
			var arrived := _move_to(Vector2(s[1], s[2]), s[3])
			if _step_frame > 30 * 25:
				_out("# FAIL: walk timeout (step %d)" % _step)
				_finish(3)
			return arrived
		"face":
			_move_to(null, false)
			_yaw_goal = deg_to_rad(s[1])
			return _step_frame >= s[2]
		"code":
			var lock := _lock()
			if lock == null:
				return true
			if _step_frame % 12 == 0:
				if _code_i >= lock.code.length():
					return true
				var digit := int(lock.code[_code_i])
				_key(KEY_KP_0 + digit, true)
				_code_i += 1
			elif _step_frame % 12 == 2:
				for k in range(10):
					if _held.get(KEY_KP_0 + k, false):
						_key(KEY_KP_0 + k, false)
			return false
		"handle":
			if _step_frame == 0:
				_click_handle(true)
			elif _step_frame == 2:
				_click_handle(false)
				return true
			return false
	return true


func _lock() -> KeypadLock:
	var cs := get_tree().current_scene
	if cs == null:
		return null
	return cs.get_node_or_null("Extraction/ExitDoor/Lock") as KeypadLock


func _click_handle(down: bool) -> void:
	var lock := _lock()
	var cam := get_viewport().get_camera_3d()
	if lock == null or cam == null:
		return
	var aabb := AABB()
	var first := true
	for part in lock.model.get_node(KeypadLock.HANDLE_NODE_PATH).get_children():
		if part is MeshInstance3D:
			var box: AABB = (part as MeshInstance3D).global_transform * (part as MeshInstance3D).get_aabb()
			aabb = box if first else aabb.merge(box)
			first = false
	var pos := cam.unproject_position(aabb.get_center())
	var ev := InputEventMouseButton.new()
	ev.device = MOUSE_DEVICE
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = down
	ev.position = pos
	ev.global_position = pos
	get_viewport().push_input(ev, true)
	_note({"frame": _frame, "event": "mouse_button", "down": down, "pos": str(pos)})


func _check(what: String) -> bool:
	var cs := get_tree().current_scene
	var path := cs.scene_file_path if cs != null else ""
	match what:
		"title":
			return _player != null and _ctrl.get_overlay() is StartMenu
		"stood":
			return _player != null and _ctrl.get_overlay() == null and not _player.is_seated()
		"overlay":
			return _player != null and _ctrl.get_overlay() != null
		"raid":
			return path == RAID and _player != null
		"base":
			return path == BASE and _player != null
		"panel":
			return _player != null and get_viewport().get_camera_3d() != null and _lock() != null \
				and get_viewport().get_camera_3d().global_position.distance_to(_lock().get_panel_view().global_position) < 0.05
		"door_open":
			return _lock() != null and _lock().is_open()
		"counting":
			var ep := cs.get_node_or_null("Extraction/ExtractionPoint") if cs != null else null
			return ep != null and ep.get_seconds_left() < ep.extract_seconds - 0.05
	return false


func _move_to(target, run: bool, tol := 0.3) -> bool:
	if _player == null or _pivot == null:
		return target == null
	var p := Vector2(_player.global_position.x, _player.global_position.z)
	var want := Vector2.ZERO
	var arrived := true
	if target != null:
		var to: Vector2 = target - p
		if to.length() > tol:
			want = to.normalized()
			arrived = false
			_yaw_goal = atan2(-want.x, -want.y)
	var keys := {KEY_W: false, KEY_S: false, KEY_A: false, KEY_D: false}
	if want != Vector2.ZERO:
		var yaw := _pivot.global_rotation.y
		var fwd := Vector2(-sin(yaw), -cos(yaw))
		var right := Vector2(cos(yaw), -sin(yaw))
		var ang := atan2(want.dot(right), want.dot(fwd))
		var sector := int(round(ang / (PI / 4.0)))
		match sector:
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
	return arrived


func _turn_view() -> void:
	if _pivot == null or not is_instance_valid(_pivot):
		return
	var yaw := _pivot.global_rotation.y
	var dy := clampf(angle_difference(yaw, _yaw_goal) * 0.3, -MAX_TURN, MAX_TURN)
	var dp := clampf((_pitch_goal - _pivot.rotation.x) * 0.3, -MAX_TURN, MAX_TURN)
	if absf(dy) < 0.0005 and absf(dp) < 0.0005:
		return
	var ev := InputEventMouseMotion.new()
	ev.device = MOUSE_DEVICE
	ev.relative = Vector2(-dy / SENS, -dp / SENS)
	Input.parse_input_event(ev)


## If the window loses focus, Godot releases every pressed key; press our held keys again (logged).
func _repress_dropped() -> void:
	for k in _held.keys():
		if _held[k] and not Input.is_physical_key_pressed(k):
			_key(k, true)
			_note({"frame": _frame, "event": "repress_after_focus_release", "key": OS.get_keycode_string(k)})


func _hold(code: Key, down: bool) -> void:
	if bool(_held.get(code, false)) == down:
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
	_note({"frame": _frame, "event": "key", "key": OS.get_keycode_string(code), "down": down})


func _input(event: InputEvent) -> void:
	if event is InputEventMouse and event.device != MOUSE_DEVICE:
		get_viewport().set_input_as_handled()


func _log_frame() -> void:
	var cs := get_tree().current_scene
	var path := (cs.scene_file_path.get_file() if cs != null else "-")
	var p := _player.global_position if _player != null else Vector3.ZERO
	var seated: bool = _player != null and _player.is_seated()
	var ov := ""
	if _player != null and _ctrl.get_overlay() != null:
		ov = _ctrl.get_overlay().get_class() if _ctrl.get_overlay().get_script() == null else str(_ctrl.get_overlay().get_script().get_global_name())
	var drone := "-"
	var state := "-"
	var left := "-"
	if cs != null and cs.has_node("PatrolDrone"):
		var d: Node3D = cs.get_node("PatrolDrone")
		drone = "%.2f,%.2f" % [d.global_position.x, d.global_position.z]
		var b := d.get_node_or_null("Brain")
		if b != null:
			state = STATES[int(b.get_state())]
	if cs != null and cs.has_node("Extraction/ExtractionPoint"):
		left = "%.2f" % cs.get_node("Extraction/ExtractionPoint").get_seconds_left()
	var keys := []
	for k in _held:
		if _held[k]:
			keys.append(OS.get_keycode_string(k))
	_out("%d\t%.3f\t%d\t%s\t%.2f\t%.2f\t%.2f\t%.1f\t%s\t%s\t%s\t%s\t%s\t%s" % [_frame, _frame / 30.0, _step, path, p.x, p.y, p.z,
		rad_to_deg(_pivot.global_rotation.y) if _pivot != null and is_instance_valid(_pivot) else 0.0, seated, ov, drone, state, left, "+".join(keys)])


func _note(d: Dictionary) -> void:
	if _ev != null:
		_ev.store_line(JSON.stringify(d))


func _out(line: String) -> void:
	if _log != null:
		_log.store_line(line)
	if line.begins_with("#"):
		print(line)


func _finish(code: int) -> void:
	_done = true
	for k in _held.keys():
		if _held[k]:
			_key(k, false)
	_out("# END take=%s frames=%d code=%d marks=%s" % [_take, _frame, code, _marks])
	_log.close()
	_ev.close()
	_log = null
	_ev = null
	get_tree().quit(code)
