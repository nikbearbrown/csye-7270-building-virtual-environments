# ============================================================
# 类声明：继承什么、整个脚本做什么
# ============================================================
extends SceneTree  # 继承 SceneTree：我们用 --script 直接运行它，不需要场景；它自己去加载 base.tscn
## 洛克接进平板的测试：加载真正的 base.tscn（真的玩家、真的平板系统、真的测试门），看整条路通不通：
##   1 测试门的密码在场景里空着，锁自己随机了一个 4 位密码；
##   2 玩家那边的数据入口：站远了附近没有锁，站到锁前面有一把（编号、锁名），走近走远都会通知；
##     采集交回录音、不带密码，按正确切法读得出锁的密码；不在身边的锁采不到；
##   3 平板系统：软件文件夹里双击洛克，开出一个洛克窗口，任务栏写着洛克的名字；再双击不开第二个；
##   4 洛克里：站远时列表空，走到锁前面出现"找到 门锁 01"，点它 → 加载 → 解密界面；锁在面板上打开 → 解锁成功；
##     再解一次，加载中走开 → 解锁失败（离开范围）；点 × 关窗口。
## 运行：./scripts/run-test.sh test_locke_in_tablet.gd 60
## 它不能证明的：画面上看起来对不对（headless 不画）；玩家真的能在单手 / 双手平板上点到这些按钮（这里直接按按钮、直接请锁开）。

# ============================================================
# 常量：场景、时间
# ============================================================
const BASE_SCENE := "res://maps/test_all/base.tscn"  # 真正的主场景，和游戏运行的是同一个
const DOOR_SCENE := "res://world/doors/test_door.tscn"  # 测试门的场景，看里面的密码是不是空着
const SETTLE_FRAMES := 20  # 挪了玩家以后等多少帧，让他落地、范围检查更新
const STEP_FRAMES := 3  # 每个动作以后等几帧
const FAR_AWAY := 3.0  # 把玩家挪开多远（米），一定在锁的范围外面
const FPS := 60  # 测试按每秒 60 个物理帧跑，秒数换成帧数时用

var _failures := 0  # 有多少条检查失败了；最后我们把它变成退出码
var _passes := 0  # 有多少条检查通过了
var _player: Humanoid  # 真正的玩家身体
var _brain: PlayerController  # 真正的玩家大脑
var _lock: KeypadLock  # 测试门上的锁
var _source: LockeLockSource  # 玩家那边的洛克数据入口
var _os: Control  # 画布上的平板系统
var _fs: Node  # 后台（FileService 自动加载）
var _changed_count := 0  # 数据入口发了几次 nearby_locks_changed
var _opened_ids: Array[String] = []  # 数据入口每发一次 lock_opened 记一个编号


# ============================================================
# 引擎回调
# ============================================================
## 当脚本作为 SceneTree 启动时，Godot 调用一次。我们从这里开始整个测试。
func _initialize() -> void:
	_run()


# ============================================================
# 功能函数：测试的各个部分
# ============================================================
## _initialize() 调用：搭场景，然后一段一段地测，最后打印总结退出。
func _run() -> void:
	var scene := (load(BASE_SCENE) as PackedScene).instantiate()  # 首先加载真正的主场景
	root.add_child(scene)  # 放进场景树
	await _frames(2)  # 等它准备好
	_player = get_nodes_in_group(&"players")[0] as Humanoid  # 玩家的身体在 players 组里
	_brain = _player.get_node("PlayerController") as PlayerController  # 大脑是身体的子节点
	_lock = scene.get_node("TestDoor/Lock") as KeypadLock  # 测试门上的锁
	_source = _brain._locke_source  # 大脑下面的洛克数据入口
	_os = _brain._tablet_os  # 平板系统
	_fs = root.get_node("FileService")  # 后台
	_source.nearby_locks_changed.connect(func() -> void: _changed_count += 1)  # 数通知了几次
	_source.lock_opened.connect(func(lock_id: String) -> void: _opened_ids.append(lock_id))  # 记下开了哪把锁

	_test_random_code()
	await _test_source()
	var locke := await _test_open_window()
	await _test_crack_flow(locke)
	print("PASS %d  FAIL %d" % [_passes, _failures])
	quit(1 if _failures > 0 else 0)  # 有失败就用退出码 1


## 1：测试门场景里密码空着，锁自己随机了一个。
func _test_random_code() -> void:
	var door := (load(DOOR_SCENE) as PackedScene).instantiate()  # 照着测试门场景再造一扇（不放进场景树，只看检查器里填的值）
	_check((door.get_node("Lock") as KeypadLock).code == "", "测试门场景里的密码空着")
	door.free()  # 看完就删
	_check(_lock.code.length() == 4 and _lock.code.is_valid_int(), "场景里那扇门自己随机了一个 4 位密码（这次是 %s）" % _lock.code)


## 2：数据入口说附近有哪些锁、采集、不在身边采不到。
func _test_source() -> void:
	await _stand_far()  # 先站远
	_check(_source.get_nearby_locks().is_empty(), "站远了附近没有锁")
	var before := _changed_count  # 记下现在通知了几次
	await _stand_at_lock()  # 走到锁前面
	var locks := _source.get_nearby_locks()
	_check(locks.size() == 1 and locks[0]["id"] == _lock.get_lock_id() and locks[0]["name"] == _door_lock_01(),
			"站到锁前面附近有一把锁，编号和锁名对（%s）" % [locks])
	_check(_lock.get_lock_kind() == "LOCK_KIND_DOOR" and _lock._lock_number == 1, "世界生成时地图给测试门的锁发了 门锁 的第 1 号")
	_check(_changed_count > before, "走近时数据入口通知了洛克")
	var recording := _source.capture(_lock.get_lock_id())  # 像洛克一样采集
	_check(recording.has(KeypadLock.KEY_SAMPLES) and recording[KeypadLock.KEY_DIGIT_COUNT] == 4 and not recording.has("code"), "采集交回录音、说 4 位、不带密码")
	var rate: int = recording[KeypadLock.KEY_SAMPLE_RATE]
	_check(_read_code(recording[KeypadLock.KEY_SAMPLES], rate, _lock._symbol_seconds, 4) == _lock.code, "按正确的切法读得出这把锁的随机密码")
	_check(_source.capture("/root/NoSuchLock").is_empty(), "不在身边的锁采不到")


## 3：软件文件夹里双击洛克，开出洛克窗口；再双击不开第二个。交回窗口里的洛克外壳。
func _test_open_window() -> LockeApp:
	await _stand_far()  # 先站远，洛克打开时列表应该是空的
	var tablet: int = _fs.get_test_tablet_uid()  # 测试平板
	var locke_uid := 0  # 软件文件夹里洛克的编号
	for entry: Dictionary in _fs.get_entries_in(_fs.get_software_uid(tablet)):  # 把软件文件夹里的东西一样一样看
		if entry["def_id"] == &"LOCKE_UNLOCK_APP":  # 找到洛克
			locke_uid = entry["uid"]
	_check(locke_uid != 0, "测试平板的软件文件夹里预装了洛克")
	var icon: Texture2D = AppInfo.find_icon({"def_id": &"LOCKE_UNLOCK_APP"}, _os.app_infos)  # 平板系统给洛克挑的图标（桌面和此电脑用的是同一个功能）
	_check(icon != null and icon.resource_path == "res://assets/ui/locke_app.png", "洛克显示自己的图标 locke_app.png，不是通用文件图标")
	_os._on_file_open_requested(locke_uid)  # 像双击一样请平板系统打开它
	await _frames(STEP_FRAMES)
	var windows := _locke_windows()
	_check(windows.size() == 1, "双击洛克开出一个洛克窗口")
	_check(_os._taskbar_button_of[windows[0]].text == "LOCKE_UNLOCK_APP_NAME", "任务栏按钮写着洛克的名字（翻译键）")
	_os._on_file_open_requested(locke_uid)  # 再双击一次
	await _frames(STEP_FRAMES)
	_check(_locke_windows().size() == 1, "再双击不开第二个洛克窗口")
	return windows[0].get_node("Layout/Locke") as LockeApp


## 4：在洛克里走一遍：列表、加载、解密、成功；再来一次加载中走开、失败；最后关窗口。
func _test_crack_flow(locke: LockeApp) -> void:
	_check(locke._lock_list.get_child_count() == 0, "站远时洛克的列表是空的")
	await _stand_at_lock()  # 走到锁前面
	_check(locke._lock_list.get_child_count() == 1, "走到锁前面，洛克列出一把锁")
	var button := locke._lock_list.get_child(0) as Button
	_check(button.text.contains(_door_lock_01()), "按钮上写着锁名 门锁 01（%s）" % button.text)
	button.pressed.emit()  # 点这把锁
	await _frames(STEP_FRAMES)
	_check(locke.get_current_tab_control() == locke._loading_page, "点锁以后在加载")
	await _frames(int(locke.load_seconds * FPS) + STEP_FRAMES)  # 等加载完
	_check(locke.get_current_tab_control() == locke._analyzer, "加载完翻到解密界面")
	for digit in _lock.code:  # 像玩家在锁的面板上一样一位位输入密码
		_lock.press_key(int(digit))
	_lock.try_open()  # 拧门把手
	await _frames(STEP_FRAMES)
	_check(_opened_ids == [_lock.get_lock_id()], "锁开了，数据入口转告了这把锁的编号")
	_check(locke.get_current_tab_control() == locke._result_page and locke._result_label.text == tr("UI_LOCKE_SUCCESS"), "洛克显示解锁成功")
	await _frames(int(locke.result_seconds * FPS) + STEP_FRAMES)  # 等倒数完
	_check(locke.get_current_tab_control() == locke._search_page, "几秒后回到搜索界面")
	_check(_source.get_nearby_locks().is_empty() and locke._lock_list.get_child_count() == 0, "门开着时，站在锁前面洛克也不列这把锁")
	_check(_source.capture(_lock.get_lock_id()).is_empty(), "门开着时采不到这把锁")
	_lock.close()  # 把门关上（又锁上了）
	await _frames(STEP_FRAMES)
	_check(locke._lock_list.get_child_count() == 1, "门关上以后，洛克又列出这把锁")
	(locke._lock_list.get_child(0) as Button).pressed.emit()  # 再解一次
	await _frames(STEP_FRAMES)
	await _stand_far()  # 加载中走开
	_check(locke.get_current_tab_control() == locke._result_page and locke._reason_label.text == tr("UI_LOCKE_FAIL_OUT_OF_RANGE"), "加载中走开，洛克显示解锁失败（离开范围）")
	var window := _locke_windows()[0]
	(window.get_node("Layout/TitleBar/CloseButton") as Button).pressed.emit()  # 点 ×
	await _frames(STEP_FRAMES)
	_check(_locke_windows().is_empty() and not _os._taskbar_button_of.has(window), "点 × 关掉了洛克窗口和它的任务栏按钮")


# ============================================================
# 小工具
# ============================================================
## 平板系统窗口层里现在开着的洛克窗口（最小化的也算）。
func _locke_windows() -> Array[Node]:
	return _os._window_layer.get_children().filter(func(window: Node) -> bool: return window is LockeWindow and not window.is_queued_for_deletion())


## 测试门的锁在洛克上应该叫什么：门锁的第 1 号，翻成现在的语言（中文"门锁 01"）。
func _door_lock_01() -> String:
	return tr("LOCK_NAME_FORMAT") % [tr("LOCK_KIND_DOOR"), 1]  # 和锁的 get_lock_name() 用同一个格式拼


## 把玩家放到锁前面半米、站在地上，再等他落稳、范围检查更新。
func _stand_at_lock() -> void:
	var spot := _lock.global_position + _lock.global_basis.z * 0.5  # 锁正前方半米（锁的正面朝自己的 +Z）
	_player.global_position = Vector3(spot.x, _lock.get_parent().global_position.y + 0.05, spot.z)  # 高度放在门的地面上一点点
	_player.velocity = Vector3.ZERO  # 不带着之前的速度
	await _frames(SETTLE_FRAMES)


## 把玩家放到锁正前方远处，一定在范围外面。
func _stand_far() -> void:
	var spot := _lock.global_position + _lock.global_basis.z * FAR_AWAY  # 锁正前方 3 米
	_player.global_position = Vector3(spot.x, _lock.get_parent().global_position.y + 0.05, spot.z)
	_player.velocity = Vector3.ZERO
	await _frames(SETTLE_FRAMES)


## 用洛克的傅里叶读录音的第一圈：每一位切一段，看哪个频率最高，换回数字（10 Hz 是 0）。和 test_keypad_lock_panel.gd 里的一样。
func _read_code(samples: PackedFloat32Array, rate: int, symbol: int, count: int) -> String:
	var result := ""  # 从空的开始
	for i in count:  # 一位一位读
		var best_hz := 0  # 这一段里最高的频率
		var best := -1.0  # 它的高度
		for hz in range(LockeSignal.LOWEST_HZ, LockeSignal.HIGHEST_HZ + 1):  # 1 到 10 Hz 都看
			var amplitude := LockeMath.amplitude_at(samples, i * symbol * rate, symbol * rate, rate, hz)  # 这一段在这个频率上有多高
			if amplitude > best:  # 比目前最高的还高
				best = amplitude
				best_hz = hz
		result += str(0 if best_hz == LockeSignal.ZERO_DIGIT_HZ else best_hz)  # 10 Hz 是 0，其他频率就是数字本身
	return result


## 等 count 个物理帧，再等一个画面帧。
func _frames(count: int) -> void:
	for i in count:  # 等这么多个物理帧
		await physics_frame
	await process_frame  # 再等一个画面帧


## 记一条检查：通过就数一个通过，不通过就数一个失败，都打印出来。
func _check(ok: bool, what: String) -> void:
	if ok:  # 如果通过了，
		_passes += 1  # 数一个通过
		print("PASS  ", what)
	else:  # 其他情况下，
		_failures += 1  # 数一个失败
		print("FAIL  ", what)
