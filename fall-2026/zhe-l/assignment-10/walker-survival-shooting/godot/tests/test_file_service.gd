# ============================================================
# 类声明：继承自谁、整个脚本是做什么的
# ============================================================
extends SceneTree  # 我们从 SceneTree 继承：用 --script 直接运行，不需要场景；后台 FileService 是 Autoload，会自己先进树
## 思路本第 6 步（后台接上定义并预装）的无界面测试：用游戏里真正的后台 FileService 和真正的两个窗口，检查开局的预置内容、
## 后台交给界面的每一项、打开文档、看不见的东西打不开、定义找不到时不乱放。
## 运行（在工作文件夹里）：./scripts/run-test.sh test_file_service.gd 60
## 能证明的：后台交出去的数据对；项目设置里登记了翻译表，名字能翻成中文和英文；此电脑、思路本两个窗口接上后台能显示对的文字。
## 证明不了的：画面看起来怎么样（无界面模式不画画面）；玩家在平板里点来点去的手感。这些靠在游戏里亲手看。

# ============================================================
# 常量：测试要对照的东西
# ============================================================
const THIS_PC_SCENE := "res://computer_system/apps/this_pc/this_pc_window.tscn"  # 此电脑窗口的场景
const MOME_SCENE := "res://computer_system/apps/thought_pad/mome_window.tscn"  # 思路本窗口的场景
const INTRO_ID := &"MOME_DOCUMENT_INTRO"  # 桌面上预置的"介绍"的 def_id
const APP_ID := &"MOME_APP"  # 软件文件夹里预装的思路本的 def_id
const LOCKE_ID := &"LOCKE_UNLOCK_APP"  # 软件文件夹里测试期间预装的洛克的 def_id（正式游戏不预装，到时候这里和预装清单一起删）
const BAGPACK_ID := &"BAGPACK_APP"  # 平板系统自带的背包的 def_id：每台平板的桌面和软件文件夹里各一份（用户 2026-12-18 定），排在最前面
const BAGPACK_ZH := "背包"  # 背包的中文名（file_text.csv）
const MISSING_ID := &"NO_SUCH_THING"  # 一个故意写错、不存在的 def_id
const NO_SUCH_UID := 999999  # 一个不存在的编号
const MOME_EXTENSION := ".mome"  # 备忘录的后缀
const INTRO_ZH := "介绍"  # "介绍"的中文名（document_text.csv）
const INTRO_EN := "Introduction"  # "介绍"的英文名
const APP_ZH := "思路本"  # 思路本的中文名（file_text.csv）
const APP_EN := "ThoughtPad"  # 思路本的英文名
const INTRO_CONTENT_ZH := "我将我的节操，弃置于此"  # "介绍"里的文字（中文）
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
## _initialize() 调用它来跑完整个测试：先等后台建好预置内容，再按顺序检查，最后打印总结退出。
## 前面几项只读、不改后台；会往后台里放东西的检查放在最后，免得影响前面的结果。
func _run() -> void:
	for i in START_FRAMES:  # 首先我们等几帧
		await process_frame  # 让 FileService 的 _ready() 跑完，测试平板和预装的文件都建好
	_fs = root.get_node_or_null("FileService")  # 然后找到真正的后台
	if not _check("FileService 是 Autoload，已经在树里", _fs != null):  # 如果找不到它，后面全都没法测
		_finish()  # 我们直接打印总结退出
		return
	_tablet = _fs.get_test_tablet_uid()  # 记下测试平板的编号，后面每次提问都要带上它
	TranslationServer.set_locale("zh_CN")  # 先用中文检查名字
	_check_preset_layout()  # 第一部分：开局的文件夹和预装的文件
	_check_translations()  # 第二部分：项目设置里登记的翻译表
	_check_get_document()  # 第三部分：打开文档，以及打不开的情况
	_check_open_with()  # 第三部分之二：每种文件用哪个软件打开
	_check_windows()  # 第四部分：真正的此电脑、思路本窗口接上后台
	_check_drive_visibility()  # 第五部分（会往基地电脑的盘里放东西）：没连上的盘里的文件打不开
	_check_missing_definition()  # 第六部分（会试着往桌面放东西）：定义找不到时什么都不放
	_finish()  # 最后打印总结、退出


## _run() 调用它：检查测试平板开局的样子：根目录 → home → 桌面、软件、new_file；桌面上是自带的背包和"介绍.mome"，软件里是自带的背包和思路本，new_file 是空的。
func _check_preset_layout() -> void:
	var root_items: Array = _fs.get_folder_entries(_tablet, _tablet)  # 首先列出测试平板的根目录
	_check("根目录里只有 home", _names(root_items) == ["home"])  # 一开始没连任何盘，所以只有 home
	var home_items: Array = _fs.get_folder_entries(_tablet, root_items[0]["uid"])  # 然后列出 home 里面
	_check("home 里是 桌面、软件、new_file 三个文件夹", _names(home_items) == ["FOLDER_DESKTOP", "FOLDER_SOFTWARE", "new_file"])  # 桌面、软件存的是翻译键，new_file 存的是文字
	_check("文件夹没有后缀", home_items.all(func(item): return item["extension"] == ""))  # 文件夹的 extension 是空的
	var desktop: Array = _fs.get_folder_entries(_tablet, _fs.get_desktop_uid(_tablet))  # 再列出桌面
	_check("桌面上是两项：自带的背包，然后是\"介绍\"", _def_ids(desktop) == [BAGPACK_ID, INTRO_ID])  # 背包是 create_tablet() 放的（系统自带），介绍是预装清单 PRESET_DESKTOP_FILES 放的
	_check("\"介绍\"的名字是定义里的翻译键，后缀是 .mome",
			desktop[1]["name"] == "MOME_DOCUMENT_INTRO_NAME" and desktop[1]["extension"] == MOME_EXTENSION)  # 名字抄自定义的 display_name，后缀来自文档类型
	var software: Array = _fs.get_folder_entries(_tablet, _fs.get_software_uid(_tablet))  # 最后列出软件文件夹
	_check("软件文件夹里是自带的背包、思路本和测试期间预装的洛克，都没有后缀",
			_def_ids(software) == [BAGPACK_ID, APP_ID, LOCKE_ID] and software.all(func(item): return item["extension"] == ""))  # 软件不是文档，没有后缀
	_check("每一项交出去都是十个键", desktop[0].keys().size() == 10 and desktop[0].has_all(["uid", "parent_uid", "kind", "name", "def_id", "extension", "read_only", "open_with", "drive_type", "protected"]))  # 文件操作加了 read_only、open_with、drive_type；2026-12-09 加了 protected（系统文件夹）
	_check("\"介绍\"交出去时标着只读、用思路本打开", desktop[1]["read_only"] == true and desktop[1]["open_with"] == APP_ID)  # 右键菜单、图标靠它们
	var other: int = _fs.create_tablet()  # 再建一台新平板
	_check("开局 new_file 是空的，get_new_file_folder_uid() 交回的就是 home 里那个 new_file",
			_fs.get_folder_entries(_tablet, _fs.get_new_file_folder_uid(_tablet)).is_empty()
			and _fs.get_new_file_folder_uid(_tablet) == home_items[2]["uid"])  # 新建的文件第一次保存时才放进来
	_check("新建的平板桌面和软件里都只有自带的背包",
			_def_ids(_fs.get_folder_entries(other, _fs.get_desktop_uid(other))) == [BAGPACK_ID]
			and _def_ids(_fs.get_folder_entries(other, _fs.get_software_uid(other))) == [BAGPACK_ID])  # 别的预装只有开局那台测试平板有
	_check("新建的平板也有自己的 new_file，和测试平板的不是同一个",
			_fs.get_new_file_folder_uid(other) != 0 and _fs.get_new_file_folder_uid(other) != _fs.get_new_file_folder_uid(_tablet))  # 每台平板各有各的


## _run() 调用它：检查 file_text.csv、document_text.csv 在项目设置里登记了，名字能按语言翻译。
func _check_translations() -> void:
	_check("中文：介绍、思路本", tr("MOME_DOCUMENT_INTRO_NAME") == INTRO_ZH and tr("MOME_APP_NAME") == APP_ZH)  # 现在是中文
	TranslationServer.set_locale("en")  # 我们换成英文
	_check("英文：Introduction、ThoughtPad", tr("MOME_DOCUMENT_INTRO_NAME") == INTRO_EN and tr("MOME_APP_NAME") == APP_EN)  # 同一个键，换了语言就换了文字
	TranslationServer.set_locale("zh_CN")  # 再换回中文，后面的检查都按中文对照
	_check("get_definition_name()：新备忘录底稿的名字是物品 ID 表的键，翻成 新建备忘录",
			_fs.get_definition_name(&"MOME_DOCUMENT_NEW") == "MOME_DOCUMENT_NEW_NAME" and tr("MOME_DOCUMENT_NEW_NAME") == "新建备忘录")  # 名字只写在物品 ID 表一个地方
	_check("get_definition_name()：不存在的种类交回空的", _fs.get_definition_name(MISSING_ID) == "")  # 找不到定义


## _run() 调用它：检查 get_document()：能打开"介绍"，打不开软件、文件夹、不存在的编号和别人平板上的文件。
func _check_get_document() -> void:
	var intro_uid: int = _find_uid(_fs.get_desktop_uid(_tablet), INTRO_ID)  # 首先找到桌面上"介绍"的编号
	var doc: Dictionary = _fs.get_document(_tablet, intro_uid)  # 然后请后台把它交出来
	_check("\"介绍\"交出来五个键", doc.keys().size() == 5 and doc.has_all(["name", "extension", "content", "read_only", "ink"]))  # 和思路本替身入口交的一样（红笔层 ink 是第五个）
	_check("\"介绍\"是只读的 .mome", doc["read_only"] == true and doc["extension"] == MOME_EXTENSION)  # 只读看定义
	_check("\"介绍\"的文字翻出来对", tr(doc["content"]) == INTRO_CONTENT_ZH)  # 存的是翻译键，思路本用 tr() 显示
	var app_uid: int = _find_uid(_fs.get_software_uid(_tablet), APP_ID)  # 再找到思路本的编号
	_check("软件不能当文档打开", _fs.get_document(_tablet, app_uid).is_empty())  # 它的定义是 SoftwareData，不是 DocumentData
	_check("文件夹不能当文档打开", _fs.get_document(_tablet, _fs.get_desktop_uid(_tablet)).is_empty())  # 文件夹不是文件
	_check("不存在的编号打不开", _fs.get_document(_tablet, NO_SUCH_UID).is_empty())  # 后台里没有这一项
	var other: int = _fs.create_tablet()  # 再建一台别人的平板
	_check("别人的平板打不开这份\"介绍\"", _fs.get_document(other, intro_uid).is_empty())  # 它在测试平板上，别的平板看不见
	_check("定义读一次就记下", _fs._definitions.has(INTRO_ID) and _fs._definitions.has(APP_ID))  # 读过的定义都记在后台里，下次不用再读文件


## _run() 调用它：检查 get_open_with()：备忘录和思路本自己都由思路本打开；文件夹、不存在的编号、别人平板上的文件交回空的。
func _check_open_with() -> void:
	var intro_uid: int = _find_uid(_fs.get_desktop_uid(_tablet), INTRO_ID)  # 桌面上"介绍"的编号
	var app_uid: int = _find_uid(_fs.get_software_uid(_tablet), APP_ID)  # 软件文件夹里思路本的编号
	_check("\"介绍.mome\"用思路本打开", _fs.get_open_with(_tablet, intro_uid) == APP_ID)  # 定义里的打开方式
	_check("双击思路本本身：打开的就是思路本", _fs.get_open_with(_tablet, app_uid) == APP_ID)  # 软件交回它自己的 id
	_check("文件夹不用软件打开", _fs.get_open_with(_tablet, _fs.get_desktop_uid(_tablet)) == &"")  # 文件夹交回空的
	_check("不存在的编号交回空的", _fs.get_open_with(_tablet, NO_SUCH_UID) == &"")  # 后台里没有这一项
	_check("别的平板看不见这份\"介绍\"，交回空的", _fs.get_open_with(_fs.create_tablet(), intro_uid) == &"")  # 它在测试平板上


## _run() 调用它：检查真正的此电脑窗口能一路点进 home → 桌面 看到"背包"和"介绍.mome"，真正的思路本窗口能打开它。
func _check_windows() -> void:
	var pc: Control = load(THIS_PC_SCENE).instantiate()  # 首先造一个此电脑窗口
	root.add_child(pc)  # 放进树里，它的 _ready() 才会跑
	pc.open(_tablet, _fs)  # 然后让它显示测试平板，数据入口是真正的后台
	var entry_list: ItemList = pc.find_child("EntryList", true, false)  # 找到窗口里列文件的那个列表
	entry_list.item_activated.emit(0)  # 我们像玩家双击一样点第一行：home
	entry_list.item_activated.emit(0)  # 再点第一行：桌面
	_check("此电脑点进 home → 桌面，列出\"背包\"和\"介绍.mome\"",
			entry_list.item_count == 2 and entry_list.get_item_text(0) == BAGPACK_ZH and entry_list.get_item_text(1) == INTRO_ZH + MOME_EXTENSION)  # 窗口显示"翻译过的名字 + 后缀"；软件没有后缀
	_check("路径栏写着 此电脑 / home / 桌面", pc.find_child("PathLabel", true, false).text.ends_with("home / 桌面"))  # 路径栏的开头是"此电脑"的翻译，这里只对照后半段
	pc.queue_free()  # 用完就删掉
	var mome: Control = load(MOME_SCENE).instantiate()  # 再造一个思路本窗口
	root.add_child(mome)  # 放进树里
	mome.open(_tablet, _fs, _find_uid(_fs.get_desktop_uid(_tablet), INTRO_ID))  # 让它从真正的后台打开桌面上的"介绍"
	_check("思路本标题是\"介绍.mome (只读)\"", mome.find_child("TitleLabel", true, false).text == INTRO_ZH + MOME_EXTENSION + " (只读)")  # 标题 = 名字 + 后缀，只读文档后面跟着"(只读)"
	var text_edit: TextEdit = mome.find_child("TextEdit", true, false)  # 找到放文字的地方
	_check("思路本里的文字对，而且不能打字", text_edit.text == INTRO_CONTENT_ZH and not text_edit.editable)  # 只读文档：文字翻译过，不能编辑
	_check("只读文档的字和普通的字一样亮", text_edit.get_theme_color(&"font_readonly_color") == text_edit.get_theme_color(&"font_color"))  # 用户 2026-12-07 定：不把只读的字变暗
	mome.queue_free()  # 用完就删掉


## _run() 调用它：在基地电脑的盘里放一份"介绍"，检查没连上时平板打不开它，连上能打开，断开又打不开。
## 这里用了后台内部的 _add_file()：现在还没有"往电脑里放文件"的请求，测试只是借它摆一个文件。
func _check_drive_visibility() -> void:
	var drive: int = _fs.get_computer_drive_uid()  # 首先找到基地电脑的盘
	var file_uid: int = _fs._add_file(drive, INTRO_ID)  # 在盘里放一份"介绍"
	_check("没连上的盘里的文件打不开", _fs.get_document(_tablet, file_uid).is_empty())  # 盘还没挂到测试平板上
	_fs.connect_drive(_tablet, drive)  # 然后把盘连到测试平板
	_check("连上以后能打开", not _fs.get_document(_tablet, file_uid).is_empty())  # 现在看得见了
	_fs.disconnect_drive(_tablet, drive)  # 再断开
	_check("断开以后又打不开", _fs.get_document(_tablet, file_uid).is_empty())  # 盘里的记录还在，只是这台平板看不见了


## _run() 调用它：检查定义找不到时 _add_file() 什么都不放（输出里会有一条"找不到定义"的提醒，这是预料之中的）。
func _check_missing_definition() -> void:
	var desktop_uid: int = _fs.get_desktop_uid(_tablet)  # 首先找到桌面
	var before: int = _fs.get_folder_entries(_tablet, desktop_uid).size()  # 记下桌面上原来有几项
	var result: int = _fs._add_file(desktop_uid, MISSING_ID)  # 然后试着放一个定义不存在的文件
	_check("定义找不到：交回 0，桌面上不多东西",
			result == _fs.NO_PARENT and _fs.get_folder_entries(_tablet, desktop_uid).size() == before)  # 什么都没放


## _check_preset_layout() 调用它：把一串交给界面的项变成它们的 def_id，按原来的先后。
func _def_ids(items: Array) -> Array:
	return items.map(func(item: Dictionary) -> StringName: return item["def_id"])  # 只留下 def_id


## 各个检查调用它：在某个文件夹里找第一个 def_id 是这个的文件，交回它的编号；找不到交回 0。
func _find_uid(folder_uid: int, def_id: StringName) -> int:
	for item: Dictionary in _fs.get_folder_entries(_tablet, folder_uid):  # 我们把文件夹里的东西一项一项拿出来
		if item["def_id"] == def_id:  # 如果正好是要找的那种文件
			return item["uid"]  # 交回它的编号
	return 0  # 都看完了也没有


## 各个检查调用它：把一列项的名字抄出来，方便和期望的名单对照。
func _names(items: Array) -> Array:
	return items.map(func(item): return item["name"])  # 每一项只留下名字


## 每一条检查调用它：打印 PASS 或 FAIL，记进计数，再把结果交回去（有的检查失败了后面就没法测）。
func _check(what: String, ok: bool) -> bool:
	print("  %s  %s" % ["PASS" if ok else "FAIL", what])  # 打印这一条的结果
	if ok:  # 如果通过了
		_passes += 1  # 通过数加 1
	else:  # 其他情况下
		_failures += 1  # 失败数加 1
	return ok  # 把结果交回调用的人


## _run() 最后调用它：打印总结，有失败就用退出码 1 结束，全部通过用 0；run-test.sh 看这个退出码。
func _finish() -> void:
	print("test_file_service: %d PASS, %d FAIL" % [_passes, _failures])  # 打印总结
	quit(1 if _failures > 0 else 0)  # 结束 Godot
