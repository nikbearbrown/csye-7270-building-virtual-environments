# ============================================================
# 类声明：继承自谁、整个脚本是做什么的
# ============================================================
extends SceneTree  # 我们从 SceneTree 继承：用 --script 直接运行，不需要场景；后台 FileService 是 Autoload，会自己先进树
## 文件操作在界面这一层的无界面测试：用真正的平板系统（桌面、此电脑、垃圾桶窗口、思路本）、文件右键菜单 FileMenu 和后台，像玩家一样右键、点菜单项、点对话框。
## 运行（在工作文件夹里）：./scripts/run-test.sh test_file_menu.gd 60
## 能证明的：右键菜单在文件、只读文件、文件夹、空白处、垃圾桶里列出哪些项、哪些变灰；点了以后后台的数据和窗口、桌面的显示跟着变；
## 改名框、属性窗口、U 盘删除警告、"没有可以打开它的软件"提示；桌面上的图标、双击、垃圾桶图标；文件改名时思路本的标题和任务栏跟着变。
## 2026-12-09 加：文件夹的菜单（系统文件夹变灰）；永久删除、清空垃圾桶先问（点取消什么都不删）；"此电脑""垃圾桶"图标的右键菜单；
## 剪切了的东西半透明（此电脑和桌面）；所在的文件夹被删了窗口退回根目录；路径栏跟着改名；文件夹属性；复制文件夹时名字翻好；此电脑是一块块的。
## 证明不了的：画面好不好看、菜单弹的位置顺不顺手（无界面模式不画画面），这些靠在游戏里看。

# ============================================================
# 常量：测试要对照的东西
# ============================================================
const TABLET_OS_SCENE := "res://computer_system/tablet_os/tablet_os.tscn"  # 平板系统的场景
const APP_ID := &"MOME_APP"  # 思路本
const START_FRAMES := 2  # 开始前等几帧

# ============================================================
# 成员变量：测试运行中记录的东西
# ============================================================
var _passes := 0  # 通过了几项
var _failures := 0  # 失败了几项
var _fs: Node  # 真正的后台
var _tablet: int  # 测试平板
var _desktop: int  # 测试平板的桌面文件夹
var _os: Control  # 平板系统

# ============================================================
# 引擎回调：Godot 在固定时机自动调用的函数（入口）
# ============================================================
## 这个脚本作为 SceneTree 启动时，Godot 调用一次。
func _initialize() -> void:
	_run()  # 我们把整个测试交给 _run()

# ============================================================
# 功能函数：测试的各个部分
# ============================================================
## _initialize() 调用它：建好平板系统，按顺序检查，最后打印总结退出。
func _run() -> void:
	for i in START_FRAMES:  # 等几帧
		await process_frame  # 让后台建好预置内容
	_fs = root.get_node("FileService")  # 真正的后台
	_tablet = _fs.get_test_tablet_uid()  # 测试平板
	_desktop = _fs.get_desktop_uid(_tablet)  # 它的桌面
	TranslationServer.set_locale("zh_CN")  # 用中文对照
	_os = load(TABLET_OS_SCENE).instantiate()  # 造一个平板系统
	root.add_child(_os)  # 放进树里
	await process_frame  # 等它摆好桌面
	await process_frame  # 再等一帧（桌面是稍后才摆的）
	_check("文件右键菜单的翻译表登记了", tr("UI_FILE_RENAME") == "重命名")
	_check_desktop_icons()  # 第一部分：桌面上的图标
	await _check_menu_items()  # 第二部分：右键菜单列哪些项、哪些变灰
	await _check_new_and_paste()  # 第三部分：新建文件夹、新建备忘录、复制粘贴、剪切粘贴进文件夹
	await _check_rename_dialog()  # 第四部分：改名框
	await _check_delete_trash_window()  # 第五部分：删除、垃圾桶图标、垃圾桶窗口、还原、清空
	await _check_properties_dialog()  # 第六部分：属性窗口
	await _check_usb_delete_warning()  # 第七部分：U 盘上删除先警告
	await _check_desktop_double_click()  # 第八部分：桌面上双击文件夹、文件
	await _check_rename_while_open()  # 第九部分：文件开着时改名，标题和任务栏跟着变
	await _check_no_app_dialog()  # 第十部分：思路本不能用时，"没有可以打开它的软件"
	await _check_desktop_icon_menus()  # 第十一部分："此电脑""垃圾桶"图标的右键菜单
	await _check_cut_dimming()  # 第十二部分：剪切了的东西半透明
	await _check_window_follows_folder()  # 第十三部分：文件夹被删、被改名时窗口跟着变
	await _check_folder_menu_actions()  # 第十四部分：文件夹的属性、复制（翻好名字）、改名
	_check_grid_view()  # 第十五部分：此电脑是一块块的
	await _check_long_desktop_name()  # 第十六部分：桌面上很长的名字两行加省略号，不压到下一个图标
	_finish()  # 打印总结退出


## _run() 调用它：桌面上一开始有"此电脑"、垃圾桶，加上桌面文件夹里自带的"背包"和"介绍.mome"（带锁的图），垃圾桶是空的图。
func _check_desktop_icons() -> void:
	_check("桌面：文件图标是\"背包\"和\"介绍.mome\"", _desktop_names() == ["背包", "介绍.mome"])  # 背包是平板系统自带的（用户 2026-12-18 定），排在最前面
	var intro_icon: DesktopIcon = _desktop_icons()[1]  # "介绍"的图标
	_check("桌面：\"介绍\"用只读备忘录的图（带锁）", intro_icon.get_node("Icon").texture == load("res://computer_system/apps/thought_pad/icons/mome_doc_read_only.png"))
	_check("桌面：垃圾桶是空的图", _os.get_node("Desktop/TrashIcon/Icon").texture == _os.trash_empty_icon)
	_check("桌面：\"介绍\"排在第 4 格（此电脑、垃圾桶、背包后面）", intro_icon.position == _os.desktop_icon_origin + Vector2(0, _os.desktop_cell_size.y * 3))


## _run() 调用它：可写的文件、只读的文件、文件夹、空白处、垃圾桶里，菜单各自列哪些项、哪些变灰。
func _check_menu_items() -> void:
	var menu: FileMenu = _os.get_node("Desktop/DesktopFileMenu")  # 桌面的文件右键菜单
	var memo: int = _fs.create_document(_tablet, _desktop, &"MOME_DOCUMENT_NEW", "笔记", "字")  # 在桌面上建一份可写的备忘录
	await process_frame  # 等桌面刷新
	menu.open_for_entry(_entry(memo), _desktop, Vector2(100, 100))  # 右键它
	_check("可写文件：剪切、复制、重命名、删除、属性，都能点", _items(menu) == ["UI_FILE_CUT", "UI_FILE_COPY", "UI_FILE_RENAME", "UI_FILE_DELETE", "UI_FILE_PROPERTIES"] and _disabled(menu) == [false, false, false, false, false])
	menu.open_for_entry(_entry(_intro()), _desktop, Vector2(100, 100))  # 右键只读的"介绍"
	_check("只读文件：重命名变灰，删除能点", _disabled(menu) == [false, false, true, false, false])
	var home: int = _fs.get_path_entries(_tablet, _desktop)[0]["uid"]  # home 文件夹
	menu.open_for_entry(_entry_in(_tablet, home), _tablet, Vector2(100, 100))  # 右键 home 文件夹
	_check("文件夹：剪切、复制、粘贴、重命名、删除、属性", _items(menu) == ["UI_FILE_CUT", "UI_FILE_COPY", "UI_FILE_PASTE", "UI_FILE_RENAME", "UI_FILE_DELETE", "UI_FILE_PROPERTIES"])
	_check("系统文件夹（home）：剪切、重命名、删除变灰，剪贴板空着时粘贴也灰；复制、属性能点", _disabled(menu) == [true, false, true, true, true, false])
	var plain: int = _fs.create_folder(_tablet, _desktop, "普通文件夹")  # 桌面上建一个普通文件夹
	menu.open_for_entry(_entry(plain), _desktop, Vector2(100, 100))  # 右键它
	_check("普通文件夹：除了粘贴（剪贴板空着）都能点", _disabled(menu) == [false, false, true, false, false, false])
	menu.open_for_entry({"uid": _tablet, "kind": "drive", "read_only": false}, _tablet, Vector2(100, 100))  # 右键一个盘（用平板自己的抄本当例子）
	_check("盘：只有粘贴", _items(menu) == ["UI_FILE_PASTE"])
	_fs.delete_to_trash(_tablet, plain)  # 收拾：删掉普通文件夹
	menu.open_for_blank(_desktop, Vector2(100, 100))  # 右键桌面空白处
	_check("空白处：新建 ▸、粘贴", _items(menu) == ["UI_FILE_NEW", "UI_FILE_PASTE"])
	_check("新建 ▸ 里有 文件夹、备忘录（思路本能用）", _sub_items(menu) == ["UI_FILE_NEW_FOLDER", "DOCUMENT_TYPE_MOME_NAME"])
	menu._menu.hide()  # 收起菜单
	_fs.delete_to_trash(_tablet, memo)  # 把这份删进垃圾桶（后面垃圾桶那部分用不到它）
	_fs.empty_trash(_tablet)  # 清空，恢复干净的样子


## _run() 调用它：在此电脑里右键空白处新建文件夹、新建备忘录；复制粘贴出 (2)；剪切再右键文件夹粘贴进去。
func _check_new_and_paste() -> void:
	var pc := _open_this_pc()  # 开一个此电脑窗口
	_go(pc, ["home", "桌面"])  # 走到桌面
	var menu: FileMenu = pc.get_node("FileMenu")  # 此电脑的文件右键菜单
	pc._on_empty_clicked(Vector2(10, 10), MOUSE_BUTTON_RIGHT)  # 右键空白处
	menu._on_menu_id_pressed(FileMenu.MENU_NEW_FOLDER)  # 点"新建 ▸ 文件夹"
	await process_frame  # 等刷新
	_check("新建文件夹：此电脑列表里出现\"新建文件夹\"，桌面上也有", _rows(pc).has("新建文件夹") and _desktop_names().has("新建文件夹"))
	pc._on_empty_clicked(Vector2(10, 10), MOUSE_BUTTON_RIGHT)  # 再右键空白处
	menu._on_menu_id_pressed(FileMenu.MENU_NEW_DOCUMENT_FIRST)  # 点"新建 ▸ 备忘录"
	await process_frame  # 等刷新
	_check("新建备忘录：列表里出现\"新建备忘录.mome\"", _rows(pc).has("新建备忘录.mome"))
	_right_click_row(pc, "新建备忘录.mome")  # 右键它
	menu._on_menu_id_pressed(FileMenu.MENU_COPY)  # 点"复制"
	pc._on_empty_clicked(Vector2(10, 10), MOUSE_BUTTON_RIGHT)  # 右键空白处
	_check("复制以后空白处的\"粘贴\"能点", _disabled(menu)[1] == false)
	menu._on_menu_id_pressed(FileMenu.MENU_PASTE)  # 点"粘贴"
	await process_frame  # 等刷新
	_check("粘贴到同一个地方：出现\"新建备忘录 (2).mome\"", _rows(pc).has("新建备忘录 (2).mome"))
	_right_click_row(pc, "新建备忘录 (2).mome")  # 右键它
	menu._on_menu_id_pressed(FileMenu.MENU_CUT)  # 点"剪切"
	_right_click_row(pc, "新建文件夹")  # 右键"新建文件夹"
	menu._on_menu_id_pressed(FileMenu.MENU_PASTE)  # 点"粘贴"（放进这个文件夹里）
	await process_frame  # 等刷新
	_check("剪切再右键文件夹粘贴：桌面上没了", not _rows(pc).has("新建备忘录 (2).mome"))
	_go(pc, ["新建文件夹"])  # 双击进"新建文件夹"
	_check("……它在\"新建文件夹\"里面", _rows(pc) == ["新建备忘录 (2).mome"])
	await _close_all_windows()  # 关掉窗口


## _run() 调用它：改名框打开时填好现在的名字；改成新名字就关上、列表跟着变；重名时框不关、红字说"已经有同名的文件"。
func _check_rename_dialog() -> void:
	var pc := _open_this_pc()  # 开此电脑
	_go(pc, ["home", "桌面"])  # 走到桌面
	var menu: FileMenu = pc.get_node("FileMenu")  # 右键菜单
	_right_click_row(pc, "新建备忘录.mome")  # 右键它
	menu._on_menu_id_pressed(FileMenu.MENU_RENAME)  # 点"重命名"
	var dialog: ColorRect = menu.get_node("RenamePanel")  # 改名面板
	var edit: LineEdit = menu.get_node("RenamePanel/Center/Box/Layout/NameEdit")  # 输入框
	_check("改名框弹出来，填好了现在的名字（不带后缀）", dialog.visible and edit.text == "新建备忘录")
	edit.text = "介绍"  # 假装玩家打了"介绍"（和只读的"介绍"重名）
	menu._on_rename_confirmed()  # 点"确定"
	_check("改成\"介绍\"：系统起的名字存的是翻译键，后台只比存着的名字，不算重名，改成了（用户 2026-12-07 定）", _rows(pc).has("介绍.mome") and _rows(pc).count("介绍.mome") == 2)
	_right_click_row(pc, "新建文件夹")  # 先随便右键一下，把菜单换掉
	var renamed: int = _uid_named(_desktop, "介绍")  # 刚改名的那份
	menu.open_for_entry(_entry(renamed), _desktop, Vector2.ZERO)  # 右键它
	menu._on_menu_id_pressed(FileMenu.MENU_RENAME)  # 点"重命名"
	edit.text = "新建文件夹"  # 打一个和文件夹同名的名字（文件夹没有后缀，不算重名）
	menu._on_rename_confirmed()  # 点"确定"
	_check("改成和文件夹同名：不算重名，改好了，改名框关上", not dialog.visible and _rows(pc).has("新建文件夹.mome"))
	var other: int = _fs.create_document(_tablet, _desktop, &"MOME_DOCUMENT_NEW", "占位", "")  # 再建一份"占位"
	menu.open_for_entry(_entry(other), _desktop, Vector2.ZERO)  # 右键"占位"
	menu._on_menu_id_pressed(FileMenu.MENU_RENAME)  # 点"重命名"
	edit.text = "新建文件夹"  # 改成和上一份同名
	menu._on_rename_confirmed()  # 点"确定"
	_check("重名：改名框不关，红字说\"已经有同名的文件\"", dialog.visible and menu.get_node("RenamePanel/Center/Box/Layout/ErrorLabel").visible and menu.get_node("RenamePanel/Center/Box/Layout/ErrorLabel").text == "UI_RENAME_DUPLICATE")
	dialog.hide()  # 关掉改名框
	await _close_all_windows()  # 关掉窗口


## _run() 调用它：删除放进垃圾桶，桌面的垃圾桶图变成"有东西"；垃圾桶窗口里看得到；右键还原；再删、垃圾桶里删除；清空垃圾桶。
func _check_delete_trash_window() -> void:
	var menu: FileMenu = _os.get_node("Desktop/DesktopFileMenu")  # 桌面的右键菜单
	var target: int = _uid_named(_desktop, "占位")  # 要删的那份
	menu.open_for_entry(_entry(target), _desktop, Vector2.ZERO)  # 在桌面上右键它
	menu._on_menu_id_pressed(FileMenu.MENU_DELETE)  # 点"删除"
	await process_frame  # 等刷新
	_check("删除：桌面上没了，垃圾桶变成\"有东西\"的图", not _desktop_names().has("占位.mome") and _os.get_node("Desktop/TrashIcon/Icon").texture == _os.trash_full_icon)
	_os._on_trash_icon_activated()  # 双击垃圾桶图标
	var trash: ThisPCWindow = _windows().back()  # 开出来的垃圾桶窗口
	_check("垃圾桶窗口：标题\"垃圾桶\"，任务栏写\"垃圾桶\"，列出\"占位.mome\"", trash.get_node("Layout/TitleBar/this_pc").text == "UI_TRASH" and _os._taskbar_button_of[trash].text == "UI_TRASH" and _rows(trash) == ["占位.mome"])
	var trash_menu: FileMenu = trash.get_node("FileMenu")  # 垃圾桶窗口的右键菜单
	_right_click_row(trash, "占位.mome")  # 右键它
	_check("垃圾桶里右键：还原、删除", _items(trash_menu) == ["UI_FILE_RESTORE", "UI_FILE_DELETE"])
	trash_menu._on_menu_id_pressed(FileMenu.MENU_RESTORE)  # 点"还原"
	await process_frame  # 等刷新
	_check("还原：垃圾桶窗口空了，桌面上又有了，垃圾桶变回空的图", _rows(trash).is_empty() and _desktop_names().has("占位.mome") and _os.get_node("Desktop/TrashIcon/Icon").texture == _os.trash_empty_icon)
	_fs.delete_to_trash(_tablet, target)  # 再删一次
	await process_frame  # 等刷新
	_right_click_row(trash, "占位.mome")  # 在垃圾桶里右键它
	trash_menu._on_menu_id_pressed(FileMenu.MENU_DELETE_FOREVER)  # 点"删除"
	var warning: ConfirmationDialog = trash_menu.get_node("DeleteWarningDialog")  # 警告框
	_check("垃圾桶里删除：先问\"要永久删除这一项吗\"，还没删", warning.visible and warning.get_node("Row/Message").text == "UI_DELETE_TRASH_ITEM_WARNING" and _fs._entries.has(target))
	warning.canceled.emit()  # 点"取消"
	warning.hide()  # （测试里手动关上）
	_check("点取消：什么都没删", _fs._entries.has(target) and _rows(trash) == ["占位.mome"])
	_right_click_row(trash, "占位.mome")  # 再右键它
	trash_menu._on_menu_id_pressed(FileMenu.MENU_DELETE_FOREVER)  # 点"删除"
	warning.confirmed.emit()  # 点"确定"
	warning.hide()  # （测试里手动关上）
	await process_frame  # 等刷新
	_check("点确定：真的没了", _rows(trash).is_empty() and not _fs._entries.has(target))
	trash._on_empty_clicked(Vector2.ZERO, MOUSE_BUTTON_RIGHT)  # 右键垃圾桶空白处
	_check("垃圾桶空着时：\"清空垃圾桶\"变灰", _items(trash_menu) == ["UI_FILE_EMPTY_TRASH"] and _disabled(trash_menu) == [true])
	_fs.delete_to_trash(_tablet, _uid_named(_desktop, "新建文件夹"))  # 删一份（"新建文件夹.mome"）
	trash._on_empty_clicked(Vector2.ZERO, MOUSE_BUTTON_RIGHT)  # 再右键空白处
	trash_menu._on_menu_id_pressed(FileMenu.MENU_EMPTY_TRASH)  # 点"清空垃圾桶"
	_check("清空垃圾桶：先问一句，还没清", warning.visible and warning.get_node("Row/Message").text == "UI_EMPTY_TRASH_WARNING" and not _fs.get_trash_entries(_tablet).is_empty())
	warning.confirmed.emit()  # 点"确定"
	warning.hide()  # （测试里手动关上）
	await process_frame  # 等刷新
	_check("点确定：清空了", _rows(trash).is_empty() and _fs.get_trash_entries(_tablet).is_empty())
	trash.get_node("Layout/TitleBar/CloseButton").pressed.emit()  # 关掉垃圾桶窗口
	await process_frame  # 等它被删掉
	_check("关掉垃圾桶窗口：窗口都关了", _windows().is_empty())


## _run() 调用它：属性窗口写着名称、类型、位置、大小。
func _check_properties_dialog() -> void:
	var menu: FileMenu = _os.get_node("Desktop/DesktopFileMenu")  # 桌面的右键菜单
	menu.open_for_entry(_entry(_intro()), _desktop, Vector2.ZERO)  # 右键"介绍"
	menu._on_menu_id_pressed(FileMenu.MENU_PROPERTIES)  # 点"属性"
	_check("属性：名称 介绍.mome，类型 备忘录，位置 此电脑 / home / 桌面，大小 0 KB",
			menu.get_node("PropertiesDialog").visible
			and menu.get_node("PropertiesDialog/Grid/NameValue").text == "介绍.mome"
			and menu.get_node("PropertiesDialog/Grid/TypeValue").text == "备忘录"
			and menu.get_node("PropertiesDialog/Grid/LocationValue").text == "此电脑 / home / 桌面"
			and menu.get_node("PropertiesDialog/Grid/SizeValue").text == "0 KB")
	menu.get_node("PropertiesDialog").hide()  # 关掉
	var app: int = _mome_app_uid()  # 思路本
	menu.open_for_entry(_entry_in(_tablet, _fs.get_software_uid(_tablet), app), _fs.get_software_uid(_tablet), Vector2.ZERO)  # 右键"软件"文件夹里的思路本
	menu._on_menu_id_pressed(FileMenu.MENU_PROPERTIES)  # 点"属性"
	_check("属性：思路本的类型是\"软件\"，大小 1024 KB", menu.get_node("PropertiesDialog/Grid/TypeValue").text == "软件" and menu.get_node("PropertiesDialog/Grid/SizeValue").text == "1024 KB")
	menu.get_node("PropertiesDialog").hide()  # 关掉


## _run() 调用它：U 盘上的文件删除时先弹警告；点"确定"才真的删。
func _check_usb_delete_warning() -> void:
	var usb: int = _fs.create_removable_drive("测试 U 盘")  # 建一个 U 盘
	_fs.connect_drive(_tablet, usb)  # 插上
	var file: int = _fs.create_document(_tablet, usb, &"MOME_DOCUMENT_NEW", "U 盘上的", "")  # U 盘里建一份
	var menu: FileMenu = _os.get_node("Desktop/DesktopFileMenu")  # 右键菜单
	menu.open_for_entry(_entry_in(_tablet, usb, file), usb, Vector2.ZERO)  # 右键它
	menu._on_menu_id_pressed(FileMenu.MENU_DELETE)  # 点"删除"
	_check("U 盘上删除：先弹出\"会直接删除，无法找回\"，文件还在", menu.get_node("DeleteWarningDialog").visible and menu.get_node("DeleteWarningDialog/Row/Message").text == "UI_DELETE_FOREVER_WARNING" and _fs._entries.has(file))
	menu._on_delete_warning_confirmed()  # 点"确定"
	menu.get_node("DeleteWarningDialog").hide()  # （测试里手动关上）
	_check("点确定：直接没了，不进垃圾桶", not _fs._entries.has(file) and _fs.get_trash_entries(_tablet).is_empty())
	_fs.disconnect_drive(_tablet, usb)  # 拔掉


## _run() 调用它：桌面上双击文件夹，开出此电脑窗口、一打开就在那个文件夹里；双击备忘录，开出思路本。
func _check_desktop_double_click() -> void:
	var folder_icon: DesktopIcon = _desktop_icon_named("新建文件夹")  # 桌面上的"新建文件夹"
	folder_icon.activated.emit()  # 双击它
	var pc: ThisPCWindow = _windows().back()  # 开出来的窗口
	_check("双击桌面上的文件夹：此电脑在\"此电脑 / home / 桌面 / 新建文件夹\"，能返回上一层", pc.get_node("Layout/Toolbar/PathLabel").text == "此电脑 / home / 桌面 / 新建文件夹" and not pc.get_node("Layout/Toolbar/UpButton").disabled)
	_check("……里面是剪切进来的那份", _rows(pc) == ["新建备忘录 (2).mome"])
	_desktop_icon_named("介绍.mome").activated.emit()  # 双击桌面上的"介绍"
	_check("双击桌面上的\"介绍\"：开出思路本", _windows().back() is MomeWindow and _windows().back().get_document_name() == "介绍")
	await _close_all_windows()  # 关掉窗口


## _run() 调用它：一份备忘录在思路本里开着，在此电脑里给它改名，思路本的标题和任务栏按钮跟着变。
func _check_rename_while_open() -> void:
	var memo: int = _fs.create_document(_tablet, _desktop, &"MOME_DOCUMENT_NEW", "开着的", "")  # 建一份
	_os._on_file_open_requested(memo)  # 打开它
	var window: MomeWindow = _windows().back()  # 思路本窗口
	_fs.rename_entry(_tablet, memo, "改过名的")  # 在别处给它改名
	_check("改名以后：思路本标题和任务栏按钮跟着变", window.get_document_name() == "改过名的" and window.get_node("Layout/TitleBar/TitleLabel").text == "改过名的.mome" and _os._taskbar_button_of[window].text == "改过名的")
	await _close_all_windows()  # 关掉窗口


## _run() 调用它：思路本被删进垃圾桶以后，双击"介绍"弹出"没有可以打开它的软件"，不开窗口；还原以后又能打开。
func _check_no_app_dialog() -> void:
	var app: int = _mome_app_uid()  # 思路本
	_fs.delete_to_trash(_tablet, app)  # 删进垃圾桶
	_os._on_file_open_requested(_intro())  # 双击"介绍"
	_check("思路本不能用：弹出\"没有可以打开它的软件\"，不开窗口", _os.get_node("NoAppDialog").visible and _windows().is_empty())
	_os.get_node("NoAppDialog").hide()  # 关掉提示
	var menu: FileMenu = _os.get_node("Desktop/DesktopFileMenu")  # 右键菜单
	menu.open_for_blank(_desktop, Vector2.ZERO)  # 右键桌面空白处
	_check("思路本不能用：新建 ▸ 里只剩文件夹", _sub_items(menu) == ["UI_FILE_NEW_FOLDER"])
	menu._menu.hide()  # 收起菜单
	_fs.restore_from_trash(_tablet, app, {})  # 还原思路本
	_os._on_file_open_requested(_intro())  # 再双击"介绍"
	_check("还原思路本：又能打开了", _windows().size() == 1 and _windows()[0] is MomeWindow)
	await _close_all_windows()  # 关掉窗口


## _run() 调用它（用户 2026-12-07 定，照 Windows）："此电脑"图标右键是"打开"；垃圾桶图标右键是"打开""清空垃圾桶"（空的时候变灰，清空前先问）。
func _check_desktop_icon_menus() -> void:
	var menu: FileMenu = _os.get_node("Desktop/DesktopFileMenu")  # 桌面的右键菜单
	_os.get_node("Desktop/ThisPCIcon").context_requested.emit(Vector2(30, 30))  # 右键"此电脑"图标
	_check("\"此电脑\"图标右键：只有\"打开\"", _items(menu) == ["UI_FILE_OPEN"] and _disabled(menu) == [false])
	menu._on_menu_id_pressed(FileMenu.MENU_OPEN)  # 点"打开"
	var pc: ThisPCWindow = _windows().back() if not _windows().is_empty() else null  # 开出来的窗口
	_check("点\"打开\"：开出此电脑窗口，在根目录", pc != null and not pc._showing_trash and pc.get_node("Layout/Toolbar/PathLabel").text == "此电脑")
	_os.get_node("Desktop/TrashIcon").context_requested.emit(Vector2(30, 130))  # 右键垃圾桶图标
	_check("垃圾桶图标右键：打开、清空垃圾桶；垃圾桶空着时清空变灰", _items(menu) == ["UI_FILE_OPEN", "UI_FILE_EMPTY_TRASH"] and _disabled(menu) == [false, true])
	menu._on_menu_id_pressed(FileMenu.MENU_OPEN)  # 点"打开"
	_check("点\"打开\"：开出垃圾桶窗口", _windows().back() is ThisPCWindow and _windows().back()._showing_trash)
	var junk: int = _fs.create_document(_tablet, _desktop, &"MOME_DOCUMENT_NEW", "垃圾", "")  # 桌面上建一份
	_fs.delete_to_trash(_tablet, junk)  # 删进垃圾桶
	await process_frame  # 等刷新
	_os.get_node("Desktop/TrashIcon").context_requested.emit(Vector2(30, 130))  # 再右键垃圾桶图标
	_check("垃圾桶有东西：清空垃圾桶能点", _disabled(menu) == [false, false])
	menu._on_menu_id_pressed(FileMenu.MENU_EMPTY_TRASH)  # 点"清空垃圾桶"
	var warning: ConfirmationDialog = menu.get_node("DeleteWarningDialog")  # 桌面菜单的警告框
	_check("图标上清空垃圾桶：先问一句", warning.visible and _fs._entries.has(junk))
	warning.confirmed.emit()  # 点"确定"
	warning.hide()  # （测试里手动关上）
	await process_frame  # 等刷新
	_check("点确定：清空了，垃圾桶窗口也空了，图标变回空的图", not _fs._entries.has(junk) and _rows(_windows().back()).is_empty() and _os.get_node("Desktop/TrashIcon/Icon").texture == _os.trash_empty_icon)
	await _close_all_windows()  # 关掉窗口


## _run() 调用它（用户 2026-12-05 定）：剪切了还没粘贴的东西在此电脑和桌面上都画成半透明；剪贴板换成别的、或者粘贴完，就变回来。
func _check_cut_dimming() -> void:
	var memo: int = _fs.create_document(_tablet, _desktop, &"MOME_DOCUMENT_NEW", "要剪的", "")  # 桌面上建一份
	await process_frame  # 等桌面刷新
	var pc := _open_this_pc()  # 开此电脑
	_go(pc, ["home", "桌面"])  # 走到桌面
	var menu: FileMenu = pc.get_node("FileMenu")  # 此电脑的右键菜单
	_right_click_row(pc, "要剪的.mome")  # 右键它
	menu._on_menu_id_pressed(FileMenu.MENU_CUT)  # 点"剪切"
	await process_frame  # 等桌面刷新
	var entry_list: ItemList = pc.get_node("Layout/EntryList")  # 此电脑的列表
	var row := _rows(pc).find("要剪的.mome")  # 它是第几块
	_check("剪切以后：此电脑里它的图标是半透明", entry_list.get_item_icon_modulate(row).a == pc.cut_item_alpha and entry_list.get_item_icon_modulate(_rows(pc).find("介绍.mome")).a == 1.0)
	_check("剪切以后：桌面上它的图标也是半透明，别的不是", _desktop_icon_named("要剪的.mome").modulate.a == _os.cut_icon_alpha and _desktop_icon_named("介绍.mome").modulate.a == 1.0)
	_right_click_row(pc, "介绍.mome")  # 右键"介绍"
	menu._on_menu_id_pressed(FileMenu.MENU_COPY)  # 点"复制"（剪贴板换掉了）
	await process_frame  # 等刷新
	_check("剪贴板换成别的：变回不透明", entry_list.get_item_icon_modulate(_rows(pc).find("要剪的.mome")).a == 1.0 and _desktop_icon_named("要剪的.mome").modulate.a == 1.0)
	_right_click_row(pc, "要剪的.mome")  # 再右键它
	menu._on_menu_id_pressed(FileMenu.MENU_CUT)  # 再剪切
	_fs.paste_clipboard(_tablet, _fs.get_new_file_folder_uid(_tablet), {})  # 粘贴到 new_file
	await process_frame  # 等刷新
	_check("粘贴完：桌面上没有它了，也没有半透明的", not _desktop_names().has("要剪的.mome") and _desktop_icons().all(func(icon: DesktopIcon) -> bool: return icon.modulate.a == 1.0))
	_fs.set_clipboard_text(_tablet, "")  # 收拾：清掉剪贴板
	await _close_all_windows()  # 关掉窗口


## _run() 调用它：此电脑正在显示的文件夹被删进垃圾桶，窗口退回根目录；路上某一层改了名，路径栏跟着改。
func _check_window_follows_folder() -> void:
	var outer: int = _fs.create_folder(_tablet, _desktop, "外面")  # 桌面上建"外面"
	_fs.create_folder(_tablet, outer, "里面")  # 里面建"里面"
	var pc := _open_this_pc()  # 开此电脑
	_go(pc, ["home", "桌面", "外面", "里面"])  # 一路走进"里面"
	_check("走进去了：路径是 此电脑 / home / 桌面 / 外面 / 里面", pc.get_node("Layout/Toolbar/PathLabel").text == "此电脑 / home / 桌面 / 外面 / 里面")
	_fs.rename_entry(_tablet, outer, "改名的外面")  # 在别处把"外面"改名
	_check("路上的一层改了名：路径栏跟着改", pc.get_node("Layout/Toolbar/PathLabel").text == "此电脑 / home / 桌面 / 改名的外面 / 里面")
	_fs.delete_to_trash(_tablet, outer)  # 在别处把"外面"删进垃圾桶
	_check("所在的文件夹（的外层）被删：窗口退回根目录", pc.get_node("Layout/Toolbar/PathLabel").text == "此电脑" and _rows(pc) == ["home"] and pc.get_node("Layout/Toolbar/UpButton").disabled)
	var computer: int = _fs.get_computer_drive_uid()  # 电脑的盘
	_fs.connect_drive(_tablet, computer)  # 平板插到电脑桌上
	_go(pc, ["基地电脑"])  # 进电脑的盘
	_fs.disconnect_drive(_tablet, computer)  # 平板拿下来
	_check("所在的盘断开：窗口退回根目录", pc.get_node("Layout/Toolbar/PathLabel").text == "此电脑" and _rows(pc) == ["home"])
	_fs.empty_trash(_tablet)  # 收拾
	await _close_all_windows()  # 关掉窗口


## _run() 调用它：文件夹的属性写"文件夹"和里面加起来的大小；复制桌面文件夹时，菜单把名字和里面只读文档的字翻好交给后台；文件夹能用改名面板改名。
func _check_folder_menu_actions() -> void:
	var menu: FileMenu = _os.get_node("Desktop/DesktopFileMenu")  # 桌面的右键菜单
	var software: int = _fs.get_software_uid(_tablet)  # "软件"文件夹
	var home: int = _fs._entries[_desktop].parent_uid  # home
	menu.open_for_entry(_entry_in(_tablet, home, software), home, Vector2.ZERO)  # 右键"软件"文件夹
	menu._on_menu_id_pressed(FileMenu.MENU_PROPERTIES)  # 点"属性"
	_check("文件夹属性：类型\"文件夹\"，位置 此电脑 / home，大小 5120 KB（里面的思路本 1024 + 测试期间预装的洛克 4096，背包是 0）",
			menu.get_node("PropertiesDialog/Grid/NameValue").text == "软件"
			and menu.get_node("PropertiesDialog/Grid/TypeValue").text == "文件夹"
			and menu.get_node("PropertiesDialog/Grid/LocationValue").text == "此电脑 / home"
			and menu.get_node("PropertiesDialog/Grid/SizeValue").text == "5120 KB")
	menu.get_node("PropertiesDialog").hide()  # 关掉
	menu.open_for_entry(_entry_in(_tablet, home, _desktop), home, Vector2.ZERO)  # 右键"桌面"文件夹
	menu._on_menu_id_pressed(FileMenu.MENU_COPY)  # 点"复制"
	var new_file: int = _fs.get_new_file_folder_uid(_tablet)  # new_file
	menu.open_for_entry(_entry_in(_tablet, home, new_file), home, Vector2.ZERO)  # 右键 new_file
	menu._on_menu_id_pressed(FileMenu.MENU_PASTE)  # 点"粘贴"（放进 new_file）
	var copy := 0  # 副本的编号
	for item: Dictionary in _fs.get_entries_in(new_file):  # 在 new_file 里找
		if item["kind"] == "folder" and item["name"] == "桌面":  # 叫"桌面"的文件夹
			copy = item["uid"]  # 就是它
	var intro_copy := 0  # 副本里的"介绍"
	if copy != 0:  # 找到了副本
		for item: Dictionary in _fs.get_entries_in(copy):  # 在副本里找
			if item["name"] == "介绍":  # 名字是翻好的"介绍"
				intro_copy = item["uid"]  # 就是它
	_check("复制桌面文件夹：副本叫\"桌面\"（翻好的字），里面的\"介绍\"也是翻好的字、可以改", copy != 0 and intro_copy != 0 and not _fs.get_document(_tablet, intro_copy)["read_only"] and _fs.get_document(_tablet, intro_copy)["content"] == tr("MOME_DOCUMENT_INTRO_CONTENT"))
	menu.open_for_entry(_entry_in(_tablet, new_file, copy), new_file, Vector2.ZERO)  # 右键副本
	_check("复制出来的文件夹是普通文件夹：剪切、重命名、删除都能点", _disabled(menu)[0] == false and _disabled(menu)[3] == false and _disabled(menu)[4] == false)
	menu._on_menu_id_pressed(FileMenu.MENU_RENAME)  # 点"重命名"
	var edit: LineEdit = menu.get_node("RenamePanel/Center/Box/Layout/NameEdit")  # 输入框
	_check("文件夹改名面板：填好了\"桌面\"", menu.get_node("RenamePanel").visible and edit.text == "桌面")
	edit.text = "桌面的备份"  # 打新名字
	menu._on_rename_confirmed()  # 点"确定"
	_check("文件夹改名：改好了，面板关上", not menu.get_node("RenamePanel").visible and _fs._entries[copy].name == "桌面的备份")
	menu.open_for_entry(_entry_in(_tablet, new_file, copy), new_file, Vector2.ZERO)  # 再右键副本
	menu._on_menu_id_pressed(FileMenu.MENU_DELETE)  # 点"删除"
	_check("删除文件夹：直接进垃圾桶（平板上不问）", _fs._is_in_trash(copy))
	_fs.empty_trash(_tablet)  # 收拾


## _run() 调用它（用户 2026-11-25、12-09 定）：此电脑里的东西排成一块块的（图标在上、名字在下），不是一行行的。
func _check_grid_view() -> void:
	var entry_list: ItemList = load("res://computer_system/apps/this_pc/this_pc_window.tscn").instantiate().get_node("Layout/EntryList")  # 新造一个此电脑窗口，拿它的列表
	_check("此电脑：图标在名字上面、自动排成好几列、每块一样宽、名字最多两行", entry_list.icon_mode == ItemList.ICON_MODE_TOP and entry_list.max_columns == 0 and entry_list.same_column_width and entry_list.fixed_column_width > 0 and entry_list.max_text_lines == 2)
	entry_list.get_owner().free()  # 收拾：删掉这个没放进树里的窗口


## _run() 调用它：桌面上起一个很长的名字，看它只显示两行（多的是省略号）、整个图标不比一格高、名字本身还是全的（属性里看全名）；"此电脑"和垃圾桶在第一、第二格。
func _check_long_desktop_name() -> void:
	var long_name := "这是一个非常非常非常长的备忘录名字用来测试省略号"  # 一个两行放不下的名字
	var memo: int = _fs.create_document(_tablet, _desktop, &"MOME_DOCUMENT_NEW", long_name, "")  # 在桌面上建这份备忘录
	await process_frame  # 等桌面刷新
	await process_frame  # 再等一帧，让名字那一行量好自己的大小
	var icon: DesktopIcon = _desktop_icon_named(long_name + ".mome")  # 它的图标
	var label: Label = icon.get_node("NameLabel")  # 它下面的名字
	_check("长名字：最多显示两行，多出来的用省略号", label.get_line_count() > 2 and label.get_visible_line_count() == 2 and label.text_overrun_behavior == TextServer.OVERRUN_TRIM_ELLIPSIS)
	_check("长名字：整个图标不比一格高，不会压到下一个图标", icon.size.y <= _os.desktop_cell_size.y)
	_check("长名字：名字本身还是全的", label.text == long_name + ".mome")
	_check("\"此电脑\"在第一格、垃圾桶在第二格（跟着格子大小走）", _os.get_node("Desktop/ThisPCIcon").position == _os.desktop_icon_origin and _os.get_node("Desktop/TrashIcon").position == _os.desktop_icon_origin + Vector2(0, _os.desktop_cell_size.y))
	_fs.delete_to_trash(_tablet, memo)  # 收拾：删掉它
	await process_frame  # 等桌面刷新


## 各部分调用它：双击桌面上的"此电脑"，交回开出来的窗口。
func _open_this_pc() -> ThisPCWindow:
	_os._on_this_pc_icon_activated()  # 双击"此电脑"
	return _windows().back()  # 新窗口在最后


## 各部分调用它：在此电脑窗口里按名字一行一行双击下去。
func _go(pc: ThisPCWindow, rows: Array[String]) -> void:
	for row in rows:  # 每一个名字
		pc.get_node("Layout/EntryList").item_activated.emit(_rows(pc).find(row))  # 找到它是第几行，双击


## 各部分调用它：在此电脑窗口里右键某一行（按名字找）。
func _right_click_row(pc: ThisPCWindow, row: String) -> void:
	pc._on_entry_clicked(_rows(pc).find(row), Vector2(10, 10), MOUSE_BUTTON_RIGHT)  # 像玩家右键这一行一样


## 各部分调用它：此电脑窗口里现在列着的每一行。
func _rows(pc: ThisPCWindow) -> Array[String]:
	var entry_list: ItemList = pc.get_node("Layout/EntryList")  # 窗口里的列表
	var result: Array[String] = []  # 空列表
	for i in entry_list.item_count:  # 每一行
		result.append(entry_list.get_item_text(i))  # 抄下文字
	return result  # 交回去


## 各部分调用它：平板系统里开着的窗口（正在被删的不算）。
func _windows() -> Array:
	return _os.get_node("WindowLayer").get_children().filter(func(window: Node) -> bool: return not window.is_queued_for_deletion())  # 窗口层里的子节点


## 各部分调用它：关掉所有开着的窗口（直接删掉，不问保存）。
func _close_all_windows() -> void:
	for window in _windows():  # 每个窗口
		_os._on_window_close_requested(window, _os._taskbar_button_of[window])  # 像窗口确定要关一样
	await process_frame  # 等它们被删掉


## 各部分调用它：桌面上那些文件、文件夹的图标（正在被删的不算）。
func _desktop_icons() -> Array:
	return _os.get_node("Desktop/DesktopFiles").get_children().filter(func(icon: Node) -> bool: return not icon.is_queued_for_deletion())  # 桌面文件层里的图标


## 各部分调用它：测试平板"软件"文件夹里思路本的编号（那里还有自带的背包，所以按 def_id 找）。
func _mome_app_uid() -> int:
	return _fs.get_entries_in(_fs.get_software_uid(_tablet)).filter(func(item: Dictionary) -> bool: return item["def_id"] == &"MOME_APP")[0]["uid"]  # 找到思路本那一份


## 各部分调用它：桌面上那些图标下面写的名字。
func _desktop_names() -> Array:
	return _desktop_icons().map(func(icon: DesktopIcon) -> String: return icon.get_node("NameLabel").text)  # 只留名字


## 各部分调用它：桌面上叫这个名字的图标。
func _desktop_icon_named(display_name: String) -> DesktopIcon:
	for icon: DesktopIcon in _desktop_icons():  # 每个图标
		if icon.get_node("NameLabel").text == display_name:  # 名字对上了
			return icon  # 交回它
	return null  # 没找到


## 各部分调用它：菜单里每一项的文字（翻译键）。
func _items(menu: FileMenu) -> Array:
	var popup: PopupMenu = menu._menu  # 菜单壳
	return range(popup.item_count).map(func(i: int) -> String: return popup.get_item_text(i))  # 每一项的文字


## 各部分调用它：菜单里每一项是不是灰的。
func _disabled(menu: FileMenu) -> Array:
	var popup: PopupMenu = menu._menu  # 菜单壳
	return range(popup.item_count).map(func(i: int) -> bool: return popup.is_item_disabled(i))  # 每一项灰不灰


## 各部分调用它："新建 ▸"子菜单里每一项的文字。
func _sub_items(menu: FileMenu) -> Array:
	if menu._menu._submenus.is_empty():  # 没有子菜单
		return []  # 交回空的
	var submenu: PopupMenu = menu._menu._submenus[0]  # 第一个子菜单
	return range(submenu.item_count).map(func(i: int) -> String: return submenu.get_item_text(i))  # 每一项的文字


## 各部分调用它：桌面上"介绍"的编号。
func _intro() -> int:
	for item: Dictionary in _fs.get_entries_in(_desktop):  # 桌面上每一样
		if item["def_id"] == &"MOME_DOCUMENT_INTRO":  # 是"介绍"
			return item["uid"]  # 交回它
	return 0  # 没找到


## 各部分调用它：某个文件夹里叫这个名字（不带后缀）的文件的编号（同名的文件夹不算）。
func _uid_named(folder_uid: int, entry_name: String) -> int:
	for item: Dictionary in _fs.get_entries_in(folder_uid):  # 每一样
		if item["name"] == entry_name and item["kind"] == "file":  # 名字对上了，而且是文件
			return item["uid"]  # 交回它
	return 0  # 没找到


## 各部分调用它：桌面上某一样东西的抄本（和此电脑、桌面右键时交给菜单的一样）。
func _entry(uid: int) -> Dictionary:
	return _entry_in(_tablet, _desktop, uid)  # 在桌面里找


## 各部分调用它：某个文件夹里某一样东西的抄本；不给编号时交回这个文件夹自己的抄本。
func _entry_in(device: int, folder: int, uid: int = 0) -> Dictionary:
	if uid == 0:  # 没给编号：要文件夹自己
		var path: Array[Dictionary] = _fs.get_path_entries(device, folder)  # 从根目录到它的路
		return path.back() if not path.is_empty() else {}  # 最后一层就是它自己
	for item: Dictionary in _fs.get_folder_entries(device, folder):  # 文件夹里每一样
		if item["uid"] == uid:  # 是它
			return item  # 交回它
	return {}  # 没找到


## 每一条检查调用它：打印 PASS 或 FAIL，记进计数。
func _check(what: String, ok: bool) -> bool:
	print("  %s  %s" % ["PASS" if ok else "FAIL", what])  # 打印结果
	if ok:  # 通过了
		_passes += 1  # 通过数加 1
	else:  # 没通过
		_failures += 1  # 失败数加 1
	return ok  # 交回结果


## _run() 最后调用它：打印总结，有失败就用退出码 1 结束。
func _finish() -> void:
	print("test_file_menu: %d PASS, %d FAIL" % [_passes, _failures])  # 打印总结
	quit(1 if _failures > 0 else 0)  # 结束 Godot
