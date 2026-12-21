# ============================================================
# 类声明：继承自谁、整个脚本是做什么的
# ============================================================
extends SceneTree  # 我们从 SceneTree 继承：用 --script 直接运行，不需要场景；后台 FileService 是 Autoload，会自己先进树
## 思路本第 10 步（接进平板系统）的无界面测试：用真正的平板系统 TabletOS、此电脑、思路本窗口和后台 FileService，像玩家一样双击、点按钮。
## 运行（在工作文件夹里）：./scripts/run-test.sh test_tablet_os.gd 60
## 能证明的：此电脑双击文件会喊；平板系统按后台说的软件开思路本；同一份文件不开第二个窗口；双击思路本本身、点"新建"开新备忘录；
## 任务栏按钮写不带后缀的文件名、名字变了跟着变；关窗口、问保存、15 个窗口上限；打不开的东西不开窗口。
## 证明不了的：画面看起来怎么样（无界面模式不画画面）；在 3D 平板上用鼠标点的手感。这些靠在游戏里亲手试。

# ============================================================
# 常量：测试要对照的东西
# ============================================================
const TABLET_OS_SCENE := "res://computer_system/tablet_os/tablet_os.tscn"  # 平板系统的场景
const THIS_PC_SCENE := "res://computer_system/apps/this_pc/this_pc_window.tscn"  # 此电脑窗口的场景
const MOME_SCENE := "res://computer_system/apps/thought_pad/mome_window.tscn"  # 思路本窗口的场景
const THIS_PC_BUTTON := "UI_THIS_PC"  # 此电脑的任务栏按钮上写的翻译键（按钮显示时自己翻译）
const HOME := "home"  # 列表里 home 那一行
const DESKTOP := "桌面"  # 列表里桌面那一行（中文）
const SOFTWARE := "软件"  # 列表里软件那一行
const NEW_FILE := "new_file"  # 列表里 new_file 那一行
const INTRO_ROW := "介绍.mome"  # 桌面上"介绍"那一行
const INTRO_TITLE := "介绍.mome (只读)"  # 思路本打开"介绍"时标题栏写的：只读文档后面跟着"(只读)"（用户 2026-12-07 定）
const APP_ROW := "思路本"  # 软件文件夹里思路本那一行
const INTRO_NAME := "介绍"  # "介绍"不带后缀的名字（任务栏按钮上写它）
const NEW_NAME := "新建备忘录"  # 新备忘录的名字
const NO_FILE := 0  # "没有文件"
const NO_SUCH_UID := 999999  # 一个不存在的编号
const MAX_OPEN_WINDOWS := 15  # 平板上同时最多开几个窗口（和 tablet_os.gd 一样）
const START_FRAMES := 2  # 开始前等几帧：让 Autoload 的 _ready() 先把预置内容建好

# ============================================================
# 成员变量：测试运行中记录的东西
# ============================================================
var _passes := 0  # 通过了几项；最后打印总结
var _failures := 0  # 失败了几项；有失败就用退出码 1 结束
var _fs: Node  # 游戏里真正的后台 FileService
var _tablet: int  # 开局那台测试平板的设备编号

# ============================================================
# 引擎回调：Godot 在固定时机自动调用的函数（入口）
# ============================================================
## 这个脚本作为 SceneTree 启动时，Godot 调用一次。我们从这里开始整个测试。
func _initialize() -> void:
	_run()  # 我们把整个测试交给 _run()；它里面要等几帧，所以单独放一个函数

# ============================================================
# 功能函数：测试的各个部分
# ============================================================
## _initialize() 调用它来跑完整个测试：先等后台建好，再按顺序检查，最后打印总结退出。
## 后面几部分会往测试平板的 new_file 里存新备忘录，所以只读的检查放在前面。
func _run() -> void:
	for i in START_FRAMES:  # 首先我们等几帧
		await process_frame  # 让 FileService 的 _ready() 跑完
	_fs = root.get_node_or_null("FileService")  # 然后找到真正的后台
	if not _check("FileService 是 Autoload，已经在树里", _fs != null):  # 如果找不到它，后面全都没法测
		_finish()  # 我们直接打印总结退出
		return
	_tablet = _fs.get_test_tablet_uid()  # 记下测试平板的编号
	TranslationServer.set_locale("zh_CN")  # 用中文对照名字
	_check("项目设置里登记了思路本的翻译表", tr("UI_MOME_SAVE") == "保存")  # 10.4：游戏里思路本的按钮能翻译
	await _check_this_pc_signal()  # 第一部分（10.2）：此电脑双击文件只喊，不自己打开
	await _check_mome_window_info()  # 第二部分（10.3）：思路本窗口回答开着哪份文件、叫什么，名字变了会喊
	await _check_open_from_this_pc()  # 第三部分（10.4）：双击备忘录开思路本、同一份不开第二个、双击思路本本身开新备忘录
	await _check_cannot_open()  # 第四部分（10.4）：打不开的东西不开窗口
	await _check_names_and_close()  # 第五部分（10.4）：任务栏按钮跟着名字变、关窗口、有改动先问
	await _check_new_button()  # 第六部分（10.5）：思路本里点"新建"开新窗口，15 个上限
	await _check_reopen_saved()  # 第七部分：new_file 里存过的备忘录，开着就切过去，关了能重新打开、字还在
	_finish()  # 最后打印总结、退出


## _run() 调用它（10.2）：单独一个此电脑窗口接真正的后台。进文件夹不喊；双击文件喊一次、带上它的编号；喊完窗口还停在原地。
func _check_this_pc_signal() -> void:
	var pc: ThisPCWindow = load(THIS_PC_SCENE).instantiate()  # 造一个此电脑窗口
	root.add_child(pc)  # 放进树里
	pc.open(_tablet, _fs)  # 显示测试平板
	var asked: Array[int] = []  # 窗口喊了哪些文件编号
	pc.file_open_requested.connect(func(file_uid: int) -> void: asked.append(file_uid))  # 每喊一次记一个
	_go(pc, [HOME, DESKTOP])  # 双击进 home、桌面
	_check("此电脑：进文件夹时不喊", asked.is_empty())
	_go(pc, [INTRO_ROW])  # 双击"介绍.mome"
	_check("此电脑：双击文件喊一次，带的是它的编号", asked == [_intro_uid()])
	_check("此电脑：喊完还停在桌面", _rows(pc) == ["背包", INTRO_ROW])  # 桌面上还有平板系统自带的背包，排在最前面
	pc.queue_free()  # 用完拿掉
	await process_frame  # 等它被删掉


## _run() 调用它（10.3）：思路本窗口能说出开着哪份文件、叫什么（不带后缀）；新备忘录是 0；第一次保存后名字变了会发 name_changed。
func _check_mome_window_info() -> void:
	var window: MomeWindow = load(MOME_SCENE).instantiate()  # 造一个思路本窗口
	root.add_child(window)  # 放进树里
	await process_frame  # 等它的 _ready()
	window.open(_tablet, _fs, _intro_uid())  # 打开"介绍"
	_check("思路本：开着的是\"介绍\"，名字不带后缀", window.get_file_uid() == _intro_uid() and window.get_document_name() == INTRO_NAME)
	var names: Array[String] = []  # 窗口喊过哪些名字
	window.name_changed.connect(func(document_name: String) -> void: names.append(document_name))  # 每喊一次记一个
	window.open_new(_tablet, _fs)  # 再让它开一份新备忘录
	_check("思路本：新备忘录还没有文件，名字是 新建备忘录，喊了一次", window.get_file_uid() == NO_FILE and window.get_document_name() == NEW_NAME and names == [NEW_NAME])
	window.queue_free()  # 用完拿掉（没保存，不往后台放东西）
	await process_frame  # 等它被删掉


## _run() 调用它（10.4）：在平板系统里双击"介绍.mome"开出思路本；再双击不开第二个（最小化了也拿回来）；双击"软件"里的思路本开空白新备忘录。
func _check_open_from_this_pc() -> void:
	var os: Control = await _new_tablet_os()  # 一个新的平板系统
	var pc := _open_this_pc(os)  # 双击桌面上的"此电脑"图标
	_go(pc, [HOME, DESKTOP, INTRO_ROW])  # 一路双击到"介绍.mome"
	var windows := _windows(os)  # 现在开着的窗口
	_check("双击\"介绍.mome\"：开出思路本窗口，放在最上面", windows.size() == 2 and windows[1] is MomeWindow)
	var intro: MomeWindow = windows[1] if windows.size() == 2 else null  # 那个思路本窗口
	if intro == null:  # 如果没开出来，后面没法测
		os.queue_free()  # 拿掉平板系统
		return
	_check("思路本窗口显示的是\"介绍.mome (只读)\"", intro.get_file_uid() == _intro_uid() and _title(intro) == INTRO_TITLE)
	_check("任务栏：此电脑、介绍（不带后缀）", _buttons(os) == [THIS_PC_BUTTON, INTRO_NAME])
	_check("思路本的任务栏按钮不自动翻译", _button_of(os, intro).auto_translate_mode == Node.AUTO_TRANSLATE_MODE_DISABLED)
	_check("新窗口的任务栏按钮是深色的（正在用）", _button_of(os, intro).has_theme_stylebox_override("normal"))
	os._on_taskbar_button_pressed(pc)  # 点任务栏的"此电脑"，回到此电脑
	_go(pc, [INTRO_ROW])  # 再双击一次"介绍.mome"
	_check("再双击\"介绍\"：不开第二个，原来的拿到最前面", _windows(os).size() == 2 and _windows(os)[1] == intro)
	intro.minimize_requested.emit()  # 把思路本最小化
	_go(pc, [INTRO_ROW])  # 又双击一次
	_check("\"介绍\"最小化了：双击把它拿回来", intro.visible and _windows(os)[1] == intro and _windows(os).size() == 2)
	os._on_taskbar_button_pressed(pc)  # 回到此电脑
	pc.find_child("UpButton", true, false).pressed.emit()  # 返回 home
	_go(pc, [SOFTWARE, APP_ROW])  # 进软件，双击思路本
	var after := _windows(os)  # 现在开着的窗口
	_check("双击\"软件\"里的思路本：开出空白的新备忘录", after.size() == 3 and after[2] is MomeWindow and after[2].get_file_uid() == NO_FILE and _text(after[2]) == "")
	_check("任务栏多一个 新建备忘录", _buttons(os) == [THIS_PC_BUTTON, INTRO_NAME, NEW_NAME])
	_go(pc, [APP_ROW])  # 再双击一次思路本
	_check("再双击思路本：又开一份新备忘录（新备忘录可以开好几个）", _windows(os).size() == 4)
	os.queue_free()  # 用完拿掉（都没保存，不往后台放东西）
	await process_frame  # 等它被删掉


## _run() 调用它（10.4）：打不开的东西不开窗口：不存在的编号、文件夹（文件夹不会被当成文件喊，这里直接问平板系统）。
func _check_cannot_open() -> void:
	var os: Control = await _new_tablet_os()  # 一个新的平板系统
	os._on_file_open_requested(NO_SUCH_UID)  # 假装有人要打开一个不存在的编号
	os._on_file_open_requested(_fs.get_desktop_uid(_tablet))  # 假装有人要打开桌面文件夹
	_check("打不开的东西：不开窗口，任务栏也不多按钮", _windows(os).is_empty() and _buttons(os).is_empty())
	os.queue_free()  # 用完拿掉
	await process_frame  # 等它被删掉


## _run() 调用它（10.4）：两份新备忘录各自保存后，任务栏按钮变成 新建备忘录、新建备忘录 (2)；没改动点 × 窗口和按钮一起没了；有改动点 × 先问、不关。
func _check_names_and_close() -> void:
	var os: Control = await _new_tablet_os()  # 一个新的平板系统
	os._on_file_open_requested(_app_uid())  # 双击思路本本身（和此电脑里双击一样）
	os._on_file_open_requested(_app_uid())  # 再来一次
	var first: MomeWindow = _windows(os)[0]  # 第一份新备忘录
	var second: MomeWindow = _windows(os)[1]  # 第二份
	var first_name := _next_new_name()  # 第一份保存后应该叫什么（new_file 里可能已经有别的测试存的）
	_type_and_save(first, "a")  # 第一份打字、保存
	var second_name := _next_new_name()  # 第二份保存后应该叫什么
	_type_and_save(second, "b")  # 第二份打字、保存
	_check("保存后任务栏按钮跟着名字变：%s、%s" % [first_name, second_name], _buttons(os) == [first_name, second_name] and second_name != first_name)
	second.get_node("Layout/TitleBar/CloseButton").pressed.emit()  # 第二份没有新改动，点 ×
	await process_frame  # 等它被删掉
	_check("没改动点 ×：窗口和按钮一起没了", _windows(os) == [first] and _buttons(os) == [first_name])
	first.get_node("Layout/TextEdit").insert_text_at_caret("c")  # 第一份再打字
	first.get_node("Layout/TitleBar/CloseButton").pressed.emit()  # 点 ×
	await process_frame  # 等一帧
	_check("有改动点 ×：先问要不要保存，窗口不关", _windows(os) == [first] and first.get_node("SaveAsk").visible)
	first.get_node("SaveAsk/Center/Box/Layout/Buttons/AskDontSaveButton").pressed.emit()  # 选"不保存"
	await process_frame  # 等它被删掉
	_check("选不保存：窗口和按钮一起没了", _windows(os).is_empty() and _buttons(os).is_empty())
	os.queue_free()  # 用完拿掉
	await process_frame  # 等它被删掉


## _run() 调用它（10.5）：在思路本里点"新建"开出新窗口（原来的不动）；新窗口里再点也行；开满 15 个再点，不开、弹提示。
func _check_new_button() -> void:
	var os: Control = await _new_tablet_os()  # 一个新的平板系统
	os._on_file_open_requested(_intro_uid())  # 打开"介绍"
	var intro: MomeWindow = _windows(os)[0]  # "介绍"的窗口
	_press_new(intro)  # 在"介绍"里点新建
	var windows := _windows(os)  # 现在开着的窗口
	_check("点新建：开出空白新备忘录，放在最上面", windows.size() == 2 and windows[1] is MomeWindow and windows[1].get_file_uid() == NO_FILE)
	_check("点新建：原来的\"介绍\"没变", intro.get_file_uid() == _intro_uid() and _title(intro) == INTRO_TITLE)
	_check("任务栏：介绍、新建备忘录", _buttons(os) == [INTRO_NAME, NEW_NAME])
	if windows.size() == 2:  # 如果新窗口真的开出来了
		_press_new(windows[1])  # 在新窗口里再点新建
		_check("新开的窗口里点新建：也能开", _windows(os).size() == 3)
	for i in MAX_OPEN_WINDOWS:  # 最多点 15 次新建（点不出窗口时也不会一直点下去）
		if _windows(os).size() >= MAX_OPEN_WINDOWS:  # 如果已经开满
			break  # 就不点了
		_press_new(intro)  # 其他情况下在"介绍"里点一次
	_press_new(intro)  # 再点一次
	_check("开满 15 个再点新建：不开第 16 个，弹出\"窗口太多了\"", _windows(os).size() == MAX_OPEN_WINDOWS and os.get_node("WindowLimitDialog").visible)
	os.queue_free()  # 用完拿掉
	await process_frame  # 等它被删掉


## _run() 调用它：新备忘录保存后在 new_file 里；在此电脑里双击它，窗口还开着就切过去；关掉以后再双击，重新打开，里面是存过的字。
func _check_reopen_saved() -> void:
	var os: Control = await _new_tablet_os()  # 一个新的平板系统
	os._on_file_open_requested(_app_uid())  # 开一份新备忘录
	var memo: MomeWindow = _windows(os)[0]  # 它的窗口
	_type_and_save(memo, "存过的字")  # 打字、保存
	var row := memo.get_document_name() + ".mome"  # 它在列表里那一行
	var pc := _open_this_pc(os)  # 打开此电脑
	_go(pc, [HOME, NEW_FILE])  # 进 home、new_file
	_check("new_file 里有刚存的那一份", _rows(pc).has(row))
	_go(pc, [row])  # 双击它
	_check("它还开着：不开第二个，切过去", _windows(os).size() == 2 and _windows(os)[1] == memo)
	memo.get_node("Layout/TitleBar/CloseButton").pressed.emit()  # 关掉它（没有新改动）
	await process_frame  # 等它被删掉
	_go(pc, [row])  # 再双击它
	var reopened: MomeWindow = _windows(os)[1] if _windows(os).size() == 2 else null  # 重新开出来的窗口
	_check("关了再双击：重新打开，里面是存过的字", reopened != null and reopened != memo and _text(reopened) == "存过的字")
	os.queue_free()  # 用完拿掉
	await process_frame  # 等它被删掉


## 各部分调用它：造一个平板系统放进树里，等一帧让它准备好。
func _new_tablet_os() -> Control:
	var os: Control = load(TABLET_OS_SCENE).instantiate()  # 照着场景造出平板系统
	root.add_child(os)  # 放进树里
	await process_frame  # 等它的 _ready()
	return os  # 交回去


## 各部分调用它：双击平板桌面上的"此电脑"图标，交回开出来的此电脑窗口。
func _open_this_pc(os: Control) -> ThisPCWindow:
	os.get_node("Desktop/ThisPCIcon").activated.emit()  # 像玩家双击图标一样
	return _windows(os).back()  # 新窗口在最上面（最后一个）


## 各部分调用它：在此电脑窗口里按名字一行一行双击下去（例如 home → 桌面 → 介绍.mome）。
func _go(pc: ThisPCWindow, rows: Array[String]) -> void:
	var entry_list: ItemList = pc.find_child("EntryList", true, false)  # 窗口里的列表
	for row in rows:  # 每一个要双击的名字
		var index := _rows(pc).find(row)  # 在列表里找它是第几行
		if index < 0:  # 如果找不到
			_check("此电脑里找得到\"%s\"" % row, false)  # 记一个失败，后面的检查会跟着失败
			return  # 不再往下点
		entry_list.item_activated.emit(index)  # 像玩家双击这一行一样


## 各部分调用它：此电脑窗口里现在列着的每一行文字。
func _rows(pc: ThisPCWindow) -> Array[String]:
	var entry_list: ItemList = pc.find_child("EntryList", true, false)  # 窗口里的列表
	var result: Array[String] = []  # 准备一个空列表
	for i in entry_list.item_count:  # 每一行
		result.append(entry_list.get_item_text(i))  # 抄下它的文字
	return result  # 交回去


## 各部分调用它：平板系统里现在开着的窗口（正在被删的不算），从下往上。
func _windows(os: Control) -> Array:
	return os.get_node("WindowLayer").get_children().filter(func(window: Node) -> bool: return not window.is_queued_for_deletion())  # 窗口层里的子节点


## 各部分调用它：任务栏上每个按钮写的字（正在被删的不算），从左往右。
func _buttons(os: Control) -> Array:
	var buttons: Array = os.get_node("Taskbar/Row/TaskbarButtons").get_children().filter(func(button: Node) -> bool: return not button.is_queued_for_deletion())  # 按钮排里的按钮
	return buttons.map(func(button: Button) -> String: return button.text)  # 只留下字


## _check_open_from_this_pc() 调用它：某个窗口在任务栏上的按钮。
func _button_of(os: Control, window: Control) -> Button:
	return os._taskbar_button_of[window]  # 平板系统自己记着的对照表


## 各部分调用它：思路本窗口标题栏上的字。
func _title(window: MomeWindow) -> String:
	return window.get_node("Layout/TitleBar/TitleLabel").text  # 交回标题


## 各部分调用它：思路本窗口文字框里的字。
func _text(window: MomeWindow) -> String:
	return window.get_node("Layout/TextEdit").text  # 交回文字


## 各部分调用它：在思路本窗口里打字，再点"保存"。
func _type_and_save(window: MomeWindow, text: String) -> void:
	window.get_node("Layout/TextEdit").insert_text_at_caret(text)  # 打字
	window.get_node("Layout/Toolbar/SaveButton").pressed.emit()  # 点"保存"


## 各部分调用它：在思路本窗口里点"新建"。
func _press_new(window: MomeWindow) -> void:
	window.get_node("Layout/Toolbar/NewButton").pressed.emit()  # 像玩家点按钮一样


## _check_names_and_close() 调用它：下一份新备忘录保存后会叫什么（new_file 里已经有"新建备忘录"就是 (2)，以此类推）。
func _next_new_name() -> String:
	var taken: Array = _fs.get_folder_entries(_tablet, _fs.get_new_file_folder_uid(_tablet)).map(func(item: Dictionary) -> String: return item["name"])  # new_file 里已经有的名字
	var candidate := NEW_NAME  # 先试"新建备忘录"
	var number := 2  # 重名时从 (2) 开始
	while taken.has(candidate):  # 只要已经有人用了
		candidate = "%s (%d)" % [NEW_NAME, number]  # 换下一个
		number += 1  # 编号往上加
	return candidate  # 交回第一个没人用的


## 各部分调用它：桌面上"介绍"的编号。
func _intro_uid() -> int:
	return _fs.get_entries_in(_fs.get_desktop_uid(_tablet)).filter(func(item: Dictionary) -> bool: return item["def_id"] == &"MOME_DOCUMENT_INTRO")[0]["uid"]  # 测试平板的桌面上还有自带的背包，所以按 def_id 找


## 各部分调用它："软件"文件夹里思路本的编号。
func _app_uid() -> int:
	return _fs.get_entries_in(_fs.get_software_uid(_tablet)).filter(func(item: Dictionary) -> bool: return item["def_id"] == &"MOME_APP")[0]["uid"]  # 软件文件夹里还有自带的背包，所以按 def_id 找


## 每一条检查调用它：打印 PASS 或 FAIL，记进计数，再把结果交回去。
func _check(what: String, ok: bool) -> bool:
	print("  %s  %s" % ["PASS" if ok else "FAIL", what])  # 打印这一条的结果
	if ok:  # 如果通过了
		_passes += 1  # 通过数加 1
	else:  # 其他情况下
		_failures += 1  # 失败数加 1
	return ok  # 把结果交回调用的人


## _run() 最后调用它：打印总结，有失败就用退出码 1 结束，全部通过用 0；run-test.sh 看这个退出码。
func _finish() -> void:
	print("test_tablet_os: %d PASS, %d FAIL" % [_passes, _failures])  # 打印总结
	quit(1 if _failures > 0 else 0)  # 结束 Godot
