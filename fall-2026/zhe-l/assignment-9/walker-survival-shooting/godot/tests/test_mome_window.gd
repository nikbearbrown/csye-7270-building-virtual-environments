# ============================================================
# 类声明：继承自谁、整个脚本是做什么的
# ============================================================
extends SceneTree  # 我们从 SceneTree 继承：用 --script 直接运行，不需要场景；后台 FileService 是 Autoload，会自己先进树
## 思路本第 7–9 步（保存、关闭时问保存、新建）和第 13–16 步（红笔、橡皮、清屏、红笔层保存）的无界面测试：用真正的思路本窗口，接替身入口和真正的后台 FileService 各试一遍。
## 运行（在工作文件夹里）：./scripts/run-test.sh test_mome_window.gd 60
## 能证明的：保存按钮灰不灰、存进去的字对不对、新备忘录第一次保存建在 home/new_file 里、名字来自物品 ID 表、重名加 (2)、有改动时点 × 先问、三个按钮各自的结果、"新建"开出新窗口。
## 证明不了的：画面看起来怎么样（无界面模式不画画面）；真的用鼠标点、用键盘打字的手感。这些靠 F6 跑 debug/thought_pad/mome_demo.tscn 亲手看。

# ============================================================
# 常量：测试要对照的东西
# ============================================================
const MOME_SCENE := "res://computer_system/apps/thought_pad/mome_window.tscn"  # 思路本窗口的场景
const DEMO_SCENE := "res://debug/thought_pad/mome_demo.tscn"  # 思路本的演示场景（代替平板系统管窗口）
const STAND_IN_SCRIPT := "res://debug/thought_pad/debug_mome_source.gd"  # 调试用的替身入口
const MOME_TRANSLATIONS: Array[String] = [  # 思路本自己的翻译表（按钮文字）：项目设置里还没登记（第 10 步接进平板时再登记），测试自己登记
	"res://computer_system/apps/thought_pad/mome_text.en.translation",
	"res://computer_system/apps/thought_pad/mome_text.zh_CN.translation",
]
const READ_ONLY_UID := 1  # 替身里只读的"介绍"
const WRITABLE_UID := 2  # 替身里可以写的"我的笔记"
const NO_FILE := 0  # "没有文件"（窗口和数据入口都用 0）
const NO_SUCH_DEVICE := 999999  # 一台不存在的平板：后台对它什么都建不成，用来试"没存上"
const NEW_NAME_ZH := "新建备忘录"  # 新备忘录的中文名
const NEW_NAME_EN := "New Memo"  # 新备忘录的英文名
const NEW_DEF_ID := &"MOME_DOCUMENT_NEW"  # 新备忘录指回的底稿
const MOME_EXTENSION := ".mome"  # 备忘录的后缀
const TYPED := "加一句"  # 测试里"打"进去的字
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
## _initialize() 调用它来跑完整个测试：先等后台建好、登记翻译表，再按顺序检查，最后打印总结退出。
func _run() -> void:
	for i in START_FRAMES:  # 首先我们等几帧
		await process_frame  # 让 FileService 的 _ready() 跑完
	_fs = root.get_node_or_null("FileService")  # 然后找到真正的后台
	if not _check("FileService 是 Autoload，已经在树里", _fs != null):  # 如果找不到它，后面接后台的检查没法测
		_finish()  # 我们直接打印总结退出
		return
	_tablet = _fs.get_test_tablet_uid()  # 记下测试平板的编号
	for path in MOME_TRANSLATIONS:  # 登记思路本自己的翻译表
		TranslationServer.add_translation(load(path))  # 这样按钮文字和"新建备忘录"才能翻译
	TranslationServer.set_locale("zh_CN")  # 先用中文
	await _check_save_existing()  # 第一部分（7.4）：已有的可写文档，保存和"有没有改动"
	await _check_read_only()  # 第二部分（7.4）：只读文档，保存是灰的、存不进去
	await _check_new_memo_stand_in()  # 第三部分（7.5）：新备忘录接替身入口，第一次保存建文件、以后存回同一份、重名加 (2)
	await _check_new_memo_backend()  # 第四部分（7.5）：新备忘录接真正的后台，建在测试平板的 new_file 里；换成英文起英文名
	await _check_close_flow()  # 第五部分（8）：点 × 时问不问、保存 / 不保存 / 取消各自的结果、没存上就不关
	await _check_new_button()  # 第六部分（9）："新建"按钮发出 new_requested
	await _check_demo_new_window()  # 第七部分（9）：演示场景收到"新建"开出新窗口，关掉它只少一个
	await _check_ink_tools()  # 第八部分（13–15）：红笔、橡皮、清屏，按钮灰不灰
	await _check_ink_saved()  # 第九部分（16）：红笔层跟着保存、重新打开还在、只读文档没有红笔
	_finish()  # 最后打印总结、退出


## _run() 调用它：打开替身里可写的"我的笔记"，检查保存按钮能点、打字后有改动、保存后没有改动、替身里存的字对、打了又删回去算没改动。
func _check_save_existing() -> void:
	var source := _new_stand_in()  # 一个新的替身入口
	var window := await _new_window()  # 一个新的思路本窗口
	window.open(1, source, WRITABLE_UID)  # 打开可写的"我的笔记"
	var text_edit := _text_edit(window)  # 窗口里的文字框
	_check("可写文档：保存能点", not _button(window, "Layout/Toolbar/SaveButton").disabled)
	_check("可写文档：新建能点", not _button(window, "Layout/Toolbar/NewButton").disabled)
	_check("刚打开：没有改动", not window._has_unsaved_changes())
	text_edit.insert_text_at_caret(TYPED)  # 假装玩家打了几个字
	_check("打字以后：有改动", window._has_unsaved_changes())
	_button(window, "Layout/Toolbar/SaveButton").pressed.emit()  # 假装玩家点了"保存"
	_check("点保存以后：没有改动", not window._has_unsaved_changes())
	_check("点保存以后：替身里存的字和文字框一样", source.get_document(1, WRITABLE_UID)["content"] == text_edit.text)
	text_edit.insert_text_at_caret("x")  # 再打一个字
	text_edit.backspace()  # 又删掉
	_check("打了又删回原样：算没有改动", not window._has_unsaved_changes())
	_free_all([window, source])  # 用完拿掉


## _run() 调用它：打开替身里只读的"介绍"，检查保存是灰的、新建能点、硬要保存也存不进去。
func _check_read_only() -> void:
	var source := _new_stand_in()  # 一个新的替身入口
	var window := await _new_window()  # 一个新的思路本窗口
	window.open(1, source, READ_ONLY_UID)  # 打开只读的"介绍"
	var before: String = source.get_document(1, READ_ONLY_UID)["content"]  # 记下原来的字
	_check("只读文档：保存是灰的", _button(window, "Layout/Toolbar/SaveButton").disabled)
	_check("只读文档：新建能点", not _button(window, "Layout/Toolbar/NewButton").disabled)
	_check("只读文档：刚打开没有改动", not window._has_unsaved_changes())
	_check("只读文档：硬要保存交回 false", not window._save())
	_check("只读文档：字没变", source.get_document(1, READ_ONLY_UID)["content"] == before)
	_free_all([window, source])  # 用完拿掉


## _run() 调用它：新备忘录接替身入口。第一次保存建出"新建备忘录"，以后存回同一份、不再多建；另一个新备忘录重名变成"新建备忘录 (2)"。
func _check_new_memo_stand_in() -> void:
	var source := _new_stand_in()  # 一个新的替身入口
	var window := await _new_window()  # 一个新的思路本窗口
	window.open_new(1, source)  # 开一份空白的新备忘录
	_check("新备忘录：标题是 新建备忘录.mome", _title(window) == NEW_NAME_ZH + MOME_EXTENSION)
	_check("新备忘录：文字是空的、可以打字", _text_edit(window).text == "" and _text_edit(window).editable)
	_check("新备忘录：保存能点", not _button(window, "Layout/Toolbar/SaveButton").disabled)
	_check("新备忘录：还没有文件", window._file_uid == NO_FILE)
	_check("新备忘录：一个字没写，没有改动", not window._has_unsaved_changes())
	_text_edit(window).insert_text_at_caret(TYPED)  # 打几个字
	_check("新备忘录第一次保存：交回 true", window._save())
	var uid: int = window._file_uid  # 窗口记住的新文件编号
	_check("第一次保存后：窗口记住了新文件的编号", uid != NO_FILE)
	var document: Dictionary = source.get_document(1, uid)  # 替身里这份新文件的抄本
	_check("第一次保存后：替身里多了 新建备忘录，字对", document.get("name") == NEW_NAME_ZH and document.get("content") == TYPED)
	_check("第一次保存后：没有改动", not window._has_unsaved_changes())
	var count_before: int = source._documents.size()  # 记下替身里现在有几份文档
	_text_edit(window).insert_text_at_caret(TYPED)  # 再打几个字
	window._save()  # 再保存
	_check("第二次保存：还是同一份文件，没有多建", window._file_uid == uid and source._documents.size() == count_before)
	_check("第二次保存：字存回了同一份", source.get_document(1, uid)["content"] == TYPED + TYPED)
	var second := await _new_window()  # 再开一个新备忘录窗口
	second.open_new(1, source)  # 空白的
	_text_edit(second).insert_text_at_caret(TYPED)  # 打字
	second._save()  # 保存
	var expected := "%s (2)" % NEW_NAME_ZH  # 期望的名字："新建备忘录 (2)"
	_check("第二个新备忘录：重名变成 新建备忘录 (2)", source.get_document(1, second._file_uid).get("name") == expected)
	_check("第二个新备忘录：标题跟着变成 (2)", _title(second) == expected + MOME_EXTENSION)
	_free_all([window, second, source])  # 用完拿掉


## _run() 调用它：新备忘录接真正的后台。第一次保存建在测试平板 home 里的 new_file 文件夹，指回底稿、字对，桌面上不多东西；换成英文时起英文名。
func _check_new_memo_backend() -> void:
	var desktop_before: int = _fs.get_folder_entries(_tablet, _fs.get_desktop_uid(_tablet)).size()  # 记下桌面上原来有几项
	var window := await _new_window()  # 一个新的思路本窗口
	window.open_new(_tablet, _fs)  # 接真正的后台，开一份新备忘录
	_check("接后台：还没保存时标题是 新建备忘录.mome（名字从物品 ID 表来）", _title(window) == NEW_NAME_ZH + MOME_EXTENSION)
	_text_edit(window).insert_text_at_caret(TYPED)  # 打字
	_check("接后台：第一次保存交回 true", window._save())
	var uid: int = window._file_uid  # 新文件的编号
	var folder_uid: int = _fs.get_new_file_folder_uid(_tablet)  # 测试平板的 new_file 文件夹
	var entry := _find_entry(folder_uid, uid)  # 在 new_file 里找这份新文件
	_check("接后台：新文件在测试平板的 new_file 里", not entry.is_empty())
	_check("接后台：桌面上没有多东西", _fs.get_folder_entries(_tablet, _fs.get_desktop_uid(_tablet)).size() == desktop_before)
	_check("接后台：名字 新建备忘录、后缀 .mome、指回底稿", entry.get("name") == NEW_NAME_ZH and entry.get("extension") == MOME_EXTENSION and entry.get("def_id") == NEW_DEF_ID)
	_check("接后台：后台存的字对", _fs.get_document(_tablet, uid).get("content") == TYPED)
	TranslationServer.set_locale("en")  # 换成英文
	var english := await _new_window()  # 再开一个新备忘录窗口
	english.open_new(_tablet, _fs)  # 接后台
	_check("英文：还没保存时标题是 New Memo.mome", _title(english) == NEW_NAME_EN + MOME_EXTENSION)
	english._save()  # 一个字没写也能保存，建出一份空的
	_check("英文：建出的文件叫 New Memo", _find_entry(folder_uid, english._file_uid).get("name") == NEW_NAME_EN)
	TranslationServer.set_locale("zh_CN")  # 换回中文
	_check("换回中文：已经建好的英文名不跟着变", _find_entry(folder_uid, english._file_uid).get("name") == NEW_NAME_EN)
	_free_all([window, english])  # 用完拿掉


## _run() 调用它：点 × 时的流程。没改动直接关；有改动先问；取消、不保存、保存各自的结果；保存失败时不关、字还在。
func _check_close_flow() -> void:
	var source := _new_stand_in()  # 一个新的替身入口
	var window := await _new_window()  # 一个新的思路本窗口
	window.open(1, source, WRITABLE_UID)  # 打开可写的"我的笔记"
	var original: String = source.get_document(1, WRITABLE_UID)["content"]  # 原来的字
	var closes := [0]  # 窗口发了几次 close_requested（放在数组里，下面的小函数才能改它）
	window.close_requested.connect(func() -> void: closes[0] += 1)  # 每发一次就加 1
	var ask: Control = window.get_node("SaveAsk")  # "要保存吗？"那一层
	var close_button := _button(window, "Layout/TitleBar/CloseButton")  # 标题栏的 ×
	_check("问话框平时藏着", not ask.visible)
	_check("问话框盖住时挡住鼠标", ask.mouse_filter == Control.MOUSE_FILTER_STOP)
	close_button.pressed.emit()  # 没改动时点 ×
	_check("没改动点 ×：直接关（发出 1 次关闭），不问", closes[0] == 1 and not ask.visible)
	_text_edit(window).insert_text_at_caret(TYPED)  # 打字
	close_button.pressed.emit()  # 有改动时点 ×
	_check("有改动点 ×：露出问话框，不关", ask.visible and closes[0] == 1)
	_button(window, "SaveAsk/Center/Box/Layout/Buttons/AskCancelButton").pressed.emit()  # 点"取消"
	_check("取消：问话框收起，不关，字还在、仍然有改动", not ask.visible and closes[0] == 1 and window._has_unsaved_changes())
	close_button.pressed.emit()  # 再点 ×
	_button(window, "SaveAsk/Center/Box/Layout/Buttons/AskDontSaveButton").pressed.emit()  # 点"不保存"
	_check("不保存：问话框收起，关（第 2 次），文件还是原来的字", not ask.visible and closes[0] == 2 and source.get_document(1, WRITABLE_UID)["content"] == original)
	close_button.pressed.emit()  # 窗口还没被拿掉（测试里没人关它），再点 ×
	_button(window, "SaveAsk/Center/Box/Layout/Buttons/AskSaveButton").pressed.emit()  # 点"保存"
	_check("保存：存进去了，关（第 3 次），没有改动", closes[0] == 3 and source.get_document(1, WRITABLE_UID)["content"] == _text_edit(window).text and not window._has_unsaved_changes())
	var broken := await _new_window()  # 再开一个窗口，接后台但用一台不存在的平板：什么都建不成
	var broken_closes := [0]  # 它发了几次关闭
	broken.close_requested.connect(func() -> void: broken_closes[0] += 1)  # 每发一次就加 1
	broken.open_new(NO_SUCH_DEVICE, _fs)  # 开一份新备忘录
	_text_edit(broken).insert_text_at_caret(TYPED)  # 打字
	_button(broken, "Layout/TitleBar/CloseButton").pressed.emit()  # 点 ×
	_button(broken, "SaveAsk/Center/Box/Layout/Buttons/AskSaveButton").pressed.emit()  # 点"保存"
	_check("保存失败：不关，问话框收起，字还在、仍然有改动", broken_closes[0] == 0 and not broken.get_node("SaveAsk").visible and _text_edit(broken).text == TYPED and broken._has_unsaved_changes())
	_check("保存失败：窗口仍然没有文件", broken._file_uid == NO_FILE)
	_free_all([window, broken, source])  # 用完拿掉


## _run() 调用它：点"新建"按钮，窗口发出 1 次 new_requested；只读文档的窗口也一样。
func _check_new_button() -> void:
	var source := _new_stand_in()  # 一个新的替身入口
	var window := await _new_window()  # 一个新的思路本窗口
	window.open(1, source, READ_ONLY_UID)  # 打开只读的"介绍"
	var news := [0]  # 发了几次 new_requested
	window.new_requested.connect(func() -> void: news[0] += 1)  # 每发一次就加 1
	_button(window, "Layout/Toolbar/NewButton").pressed.emit()  # 点"新建"
	_check("点新建：发出 1 次 new_requested", news[0] == 1)
	_free_all([window, source])  # 用完拿掉


## _run() 调用它：演示场景收到"新建"以后开出第二个窗口（在右下方、显示新备忘录），关掉这个新窗口后只剩原来那个。
func _check_demo_new_window() -> void:
	var demo: Control = load(DEMO_SCENE).instantiate()  # 做出演示场景
	root.add_child(demo)  # 放进树里；它会自己打开一份测试文档
	await process_frame  # 等一帧
	var first: MomeWindow = demo.get_node("MomeWindow")  # 场景里本来就有的窗口
	_button(first, "Layout/Toolbar/NewButton").pressed.emit()  # 点它的"新建"
	var windows := _windows_in(demo)  # 现在演示场景里的所有思路本窗口
	_check("演示：点新建后有 2 个窗口", windows.size() == 2)
	if windows.size() == 2:  # 如果真的有两个，再检查新的那个
		var second: MomeWindow = windows[1]  # 新开的窗口
		_check("演示：新窗口在右下方", second.position == first.position + Vector2(32, 32))
		_check("演示：新窗口是空白的新备忘录", _title(second) == NEW_NAME_ZH + MOME_EXTENSION and second._file_uid == NO_FILE)
		_button(second, "Layout/TitleBar/CloseButton").pressed.emit()  # 新窗口没改动，点 × 直接关
		await process_frame  # 等它被删掉
		_check("演示：关掉新窗口后剩 1 个，是原来那个", _windows_in(demo) == [first])
	demo.queue_free()  # 用完拿掉（不点最后一个窗口的 ×，那会结束整个测试）
	await process_frame  # 等它被删掉


## _run() 调用它（第 13–15 步）：可写文档的红笔、橡皮、清屏能点；拿起红笔画一笔，红笔层有东西、算没保存的改动；
## 红笔和橡皮不能同时拿；橡皮擦掉一段；没存过的红笔点清屏，全没了、也不算改动（撤销 2026-12-07 换成了清屏）。
func _check_ink_tools() -> void:
	var source := _new_stand_in()  # 一个新的替身入口
	var window := await _new_window()  # 一个新的思路本窗口
	window.open(1, source, WRITABLE_UID)  # 打开可写的"我的笔记"
	var ink: InkLayer = window.get_node("Layout/TextEdit/InkLayer")  # 红笔层
	var pen := _button(window, "Layout/Toolbar/PenButton")  # 红笔按钮
	var eraser := _button(window, "Layout/Toolbar/EraserButton")  # 橡皮按钮
	var clear := _button(window, "Layout/Toolbar/ClearButton")  # 清屏按钮
	_check("可写文档：红笔、橡皮、清屏能点，红笔层不收鼠标", not pen.disabled and not eraser.disabled and not clear.disabled and ink.mouse_filter == Control.MOUSE_FILTER_IGNORE)
	_check("工具栏上没有撤销按钮了", window.get_node_or_null("Layout/Toolbar/UndoButton") == null)
	pen.button_pressed = true  # 按下红笔
	_check("按下红笔：红笔层收鼠标（文字框不能打字选字）", ink.mouse_filter == Control.MOUSE_FILTER_PASS)
	_drag(ink, Vector2(10, 10), Vector2(120, 10))  # 横着画一笔
	_check("画一笔：红笔层有东西，算没保存的改动", not ink.get_ink().is_empty() and window._has_unsaved_changes())
	eraser.button_pressed = true  # 按下橡皮
	_check("按下橡皮：红笔弹起（不能同时拿）", not pen.button_pressed)
	_drag(ink, Vector2(50, 10), Vector2(70, 10))  # 擦中间一段
	_check("橡皮擦掉一段：中间那一点变回透明，两头还是红的", ink._image.get_pixel(60, 10).a == 0.0 and ink._image.get_pixel(20, 10).a > 0.0 and ink._image.get_pixel(110, 10).a > 0.0)
	var text_before: String = window.get_node("Layout/TextEdit").text  # 清屏前的字
	clear.pressed.emit()  # 点"清屏"
	_check("清屏：红笔一下子全没了，不先问（没有弹出问话框）", ink.get_ink().is_empty() and not window.get_node("SaveAsk").visible)
	_check("清屏：字没动；原来没存过红笔，所以不算改动", window.get_node("Layout/TextEdit").text == text_before and not window._has_unsaved_changes())
	_check("清屏以后还能接着画", _drag_and_report(ink, Vector2(10, 40), Vector2(80, 40)))
	eraser.button_pressed = false  # 弹起橡皮
	_check("什么都不拿：红笔层不收鼠标", ink.mouse_filter == Control.MOUSE_FILTER_IGNORE)
	_free_all([window, source])  # 用完拿掉


## _run() 调用它（第 16 步）：画了以后保存，替身里存着这一层；重新打开还在、不算改动、红笔放下了；只读文档的红笔、橡皮、撤销都是灰的，没有红笔层；
## 接真正的后台：新备忘录画一笔再第一次保存，后台里这份文件带着这一层。
func _check_ink_saved() -> void:
	var source := _new_stand_in()  # 一个新的替身入口
	var window := await _new_window()  # 一个新的思路本窗口
	window.open(1, source, WRITABLE_UID)  # 打开"我的笔记"
	var ink: InkLayer = window.get_node("Layout/TextEdit/InkLayer")  # 红笔层
	_button(window, "Layout/Toolbar/PenButton").button_pressed = true  # 按下红笔
	_drag(ink, Vector2(20, 30), Vector2(90, 30))  # 画一笔
	var drawn := ink.get_ink()  # 画好的样子
	_check("画了以后保存：替身里存着这一层", window._save() and source.get_document(1, WRITABLE_UID)["ink"] == drawn)
	window.open(1, source, READ_ONLY_UID)  # 换成只读的"介绍"
	_check("只读文档：红笔、橡皮、清屏都是灰的，没有红笔层", _button(window, "Layout/Toolbar/PenButton").disabled and _button(window, "Layout/Toolbar/EraserButton").disabled and _button(window, "Layout/Toolbar/ClearButton").disabled and ink.get_ink().is_empty())
	_check("只读文档：标题是\"名字.后缀 (只读)\"，字和普通的一样亮", _title(window).ends_with(".mome (只读)") and window.get_node("Layout/TextEdit").get_theme_color(&"font_readonly_color") == window.get_node("Layout/TextEdit").get_theme_color(&"font_color"))
	window.open(1, source, WRITABLE_UID)  # 再打开"我的笔记"
	_check("重新打开：红笔还在，红笔放下了，不算改动", ink.get_ink() == drawn and not _button(window, "Layout/Toolbar/PenButton").button_pressed and not window._has_unsaved_changes())
	_check("可写文档：标题后面没有\"(只读)\"", not _title(window).contains("(只读)"))
	_button(window, "Layout/Toolbar/ClearButton").pressed.emit()  # 存过红笔以后点"清屏"
	_check("存过红笔再清屏：算没保存的改动（点\"保存\"才算数）", ink.get_ink().is_empty() and window._has_unsaved_changes() and source.get_document(1, WRITABLE_UID)["ink"] == drawn)
	_button(window, "Layout/TitleBar/CloseButton").pressed.emit()  # 点 ×
	_check("清屏以后点 ×：问要不要保存", window.get_node("SaveAsk").visible)
	_button(window, "SaveAsk/Center/Box/Layout/Buttons/AskDontSaveButton").pressed.emit()  # 点"不保存"
	_check("选\"不保存\"：替身里还是原来那层红笔", source.get_document(1, WRITABLE_UID)["ink"] == drawn)
	window.open(1, source, WRITABLE_UID)  # 再打开这份（测试里窗口没被删，直接让它重新打开）
	_check("没保存就重新打开：原来的红笔还在", ink.get_ink() == drawn)
	var fresh := await _new_window()  # 再开一个窗口
	fresh.open_new(_tablet, _fs)  # 接真正的后台，开一份新备忘录
	var fresh_ink: InkLayer = fresh.get_node("Layout/TextEdit/InkLayer")  # 它的红笔层
	_button(fresh, "Layout/Toolbar/PenButton").button_pressed = true  # 按下红笔
	_drag(fresh_ink, Vector2(5, 5), Vector2(60, 40))  # 画一笔
	_check("新备忘录只画了一笔：也算改动", fresh._has_unsaved_changes())
	_check("接后台第一次保存：后台里这份文件带着红笔层", fresh._save() and _fs.get_document(_tablet, fresh.get_file_uid())["ink"] == fresh_ink.get_ink())
	_free_all([window, fresh, source])  # 用完拿掉


## 清屏的检查调用它：画一笔，交回红笔层是不是有东西了。
func _drag_and_report(ink: InkLayer, from: Vector2, to: Vector2) -> bool:
	_drag(ink, from, to)  # 画一笔（手里拿的是什么就画什么；这里拿的是橡皮时什么都画不出来）
	ink.set_tool(InkLayer.Tool.PEN)  # 换成红笔
	_drag(ink, from, to)  # 再画一笔
	return not ink.get_ink().is_empty()  # 有东西就交回 true


## 红笔的检查调用它：在红笔层上按下左键，拖到另一点，再松开（像玩家画一笔）。
func _drag(ink: InkLayer, from: Vector2, to: Vector2) -> void:
	var press := InputEventMouseButton.new()  # 按下左键
	press.button_index = MOUSE_BUTTON_LEFT  # 左键
	press.pressed = true  # 按下
	press.position = from  # 在起点
	ink._gui_input(press)  # 交给红笔层
	var motion := InputEventMouseMotion.new()  # 拖动
	motion.position = to  # 拖到终点
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT  # 左键一直按着
	ink._gui_input(motion)  # 交给红笔层
	var release := InputEventMouseButton.new()  # 松开左键
	release.button_index = MOUSE_BUTTON_LEFT  # 左键
	release.pressed = false  # 松开
	release.position = to  # 在终点
	ink._gui_input(release)  # 交给红笔层


## 各部分调用它：做出一个新的替身入口，放进树里。
func _new_stand_in() -> Node:
	var source := Node.new()  # 一个空节点
	source.set_script(load(STAND_IN_SCRIPT))  # 装上替身入口的脚本
	root.add_child(source)  # 放进树里
	return source  # 交回去


## 各部分调用它：做出一个新的思路本窗口，放进树里，等一帧让它的 _ready() 跑完。
func _new_window() -> MomeWindow:
	var window: MomeWindow = load(MOME_SCENE).instantiate()  # 照着场景做出窗口
	root.add_child(window)  # 放进树里
	await process_frame  # 等一帧
	return window  # 交回去


## 各部分调用它：拿掉用完的节点。
func _free_all(nodes: Array) -> void:
	for node: Node in nodes:  # 每一个
		node.queue_free()  # 拿掉


## 各部分调用它：按路径找窗口里的按钮。
func _button(window: Node, path: String) -> Button:
	return window.get_node(path)  # 交回那个按钮


## 各部分调用它：窗口里的文字框。
func _text_edit(window: Node) -> TextEdit:
	return window.get_node("Layout/TextEdit")  # 交回文字框


## 各部分调用它：窗口标题栏上显示的文件名。
func _title(window: Node) -> String:
	return window.get_node("Layout/TitleBar/TitleLabel").text  # 交回标题文字


## _check_new_memo_backend() 调用它：在后台某个文件夹里找某个编号的那一项，找不到交回空的。
func _find_entry(folder_uid: int, uid: int) -> Dictionary:
	for item: Dictionary in _fs.get_folder_entries(_tablet, folder_uid):  # 我们把文件夹里的东西一项一项拿出来
		if item["uid"] == uid:  # 如果正好是这一项
			return item  # 交回它
	return {}  # 都看完了也没有


## _check_demo_new_window() 调用它：列出演示场景里还在的思路本窗口（正在被删的不算）。
func _windows_in(demo: Node) -> Array:
	return demo.get_children().filter(func(child: Node) -> bool: return child is MomeWindow and not child.is_queued_for_deletion())  # 只留下思路本窗口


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
	print("test_mome_window: %d PASS, %d FAIL" % [_passes, _failures])  # 打印总结
	quit(1 if _failures > 0 else 0)  # 结束 Godot
