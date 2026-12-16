# ============================================================
# 类声明：类名、继承自谁、整个脚本是做什么的
# ============================================================
class_name FileMenu  # 我们给它起名 FileMenu：此电脑窗口和桌面右键文件时弹出的就是它
extends Control  # 它是一块铺满主人（此电脑窗口或桌面）的透明界面：平时什么都不画、不挡鼠标；改名时，改名面板就画在这块地方上，盖住主人
## 主人要把它放在自己最后一个孩子的位置（画在最上面），并让它铺满自己。
## 文件和文件夹的右键菜单（用户 2026-11-25 定的文件操作，12-05 加上文件夹）：剪切、复制、粘贴、重命名、删除、属性、新建 ▸ 文件夹 / 备忘录；垃圾桶里是还原、删除、清空垃圾桶。
## 桌面上"此电脑""垃圾桶"两个图标的右键菜单也是它：打开；垃圾桶还有清空垃圾桶（用户 2026-12-07 定，照 Windows）。真的删掉东西之前都先问一句（用户 2026-12-05 定）。
## 它放在 computer_system/ui/ 工具箱里，此电脑（软件）和桌面（平板系统）都用这一份，不各写一套（项目规则 7b）。
## 它不自己改文件：每一项都只是向数据入口（游戏里是后台 FileService，此电脑单独运行时是替身入口）发请求，后台检查能不能做、改好数据、发出 entries_changed，窗口和桌面听到后自己刷新。
## 菜单文字用它自己的翻译表 file_menu_text.csv；它进场景树时自己登记这张表，所以带着 ui/ 文件夹复制到别的项目里也能显示文字。

# ============================================================
# 常量：定义一次永远不变的值
# ============================================================
const MENU_CUT := 1  # 菜单项"剪切"的编号；玩家点了以后，菜单壳把编号交回给 _on_menu_id_pressed()
const MENU_COPY := 2  # "复制"
const MENU_PASTE := 3  # "粘贴"
const MENU_RENAME := 4  # "重命名"
const MENU_DELETE := 5  # "删除"
const MENU_PROPERTIES := 6  # "属性"
const MENU_NEW := 7  # "新建 ▸"这一项本身（它只是打开子菜单）
const MENU_NEW_FOLDER := 8  # "新建 ▸ 文件夹"
const MENU_RESTORE := 9  # 垃圾桶里的"还原"
const MENU_DELETE_FOREVER := 10  # 垃圾桶里的"删除"（真的删掉）
const MENU_EMPTY_TRASH := 11  # 垃圾桶空白处的"清空垃圾桶"
const MENU_OPEN := 12  # 桌面图标的"打开"
const MENU_NEW_DOCUMENT_FIRST := 100  # "新建 ▸ 某种文档"的编号从这里开始：100 + 它在软件说明名单里排第几
const KIND_FILE := "file"  # 和数据入口约好的种类文字：文件（文档或软件）
const KIND_FOLDER := "folder"  # 文件夹
const KIND_DRIVE := "drive"  # 盘
const KIND_TRASH := "trash"  # 垃圾桶（属性里的位置会走到它）
const CLIPBOARD_FILES := "files"  # 剪贴板里放着文件时 kind 的写法（和后台约好的）
const DELETE_TO_TRASH := "trash"  # get_delete_mode() 的回答：放进垃圾桶（和后台约好的）
const DELETE_FOREVER := "forever"  # get_delete_mode() 的回答：直接没了，先警告
const DELETE_NOT_ALLOWED := "none"  # get_delete_mode() 的回答：不能删，"删除"变灰
const OPEN_THIS_PC := "this_pc"  # open_requested 带的参数：要打开此电脑
const OPEN_TRASH := "trash"  # open_requested 带的参数：要打开垃圾桶
const PENDING_DELETE_ENTRY := "entry"  # 警告框点"确定"以后要做的事：真的删掉右键点的那一项（U 盘上的删除、垃圾桶里的删除）
const PENDING_EMPTY_TRASH := "empty_trash"  # 警告框点"确定"以后要做的事：清空垃圾桶
const RENAME_OK := "ok"  # rename_entry() 的回答：改好了
const RENAME_ERROR_KEYS := {  # rename_entry() 没改成时的回答 → 改名面板里显示哪句话（翻译键）
	"empty": "UI_RENAME_EMPTY",  # 名字是空的
	"invalid": "UI_RENAME_INVALID",  # 名字里有斜杠
	"duplicate": "UI_RENAME_DUPLICATE",  # 重名了
	"not_allowed": "UI_RENAME_NOT_ALLOWED",  # 这一项不能改名
}
const PATH_SEPARATOR := " / "  # 属性里"位置"每一层之间的分隔，和此电脑的路径栏一样
const TEXT_TRANSLATIONS: Array[Translation] = [  # 这个菜单自己的翻译表（file_menu_text.csv 导入后生成的两个文件）
	preload("res://computer_system/ui/file_menu/file_menu_text.en.translation"),  # 英文
	preload("res://computer_system/ui/file_menu/file_menu_text.zh_CN.translation"),  # 中文
]

# ============================================================
# 信号：通知主人发生了什么
# ============================================================
signal open_requested(target: String)  # 玩家在桌面图标的右键菜单里点了"打开"：参数是 OPEN_THIS_PC 或 OPEN_TRASH。桌面（平板系统）听到以后打开对应的窗口；菜单自己不开窗口

# ============================================================
# 成员变量：脚本内部使用的状态（下划线开头 = 只在本脚本内部用）
# ============================================================
static var _texts_registered := false  # 翻译表登记过没有；整个游戏只登记一次，不管有几个 FileMenu
var _device_uid: int  # 在哪台平板上操作；setup() 交进来，每个请求都带上它
var _file_source: Node  # 数据入口（后台或替身入口）；setup() 交进来，所有请求都发给它
var _app_infos: Array = []  # 平板系统交进来的软件说明名单（AppInfo）；"新建 ▸"按它列出能新建的文档
var _root_name_key := ""  # 根目录叫什么（翻译键，例如 UI_THIS_PC）；属性里"位置"的第一段
var _entry: Dictionary = {}  # 玩家这次右键点的那一项（抄本）；点在空白处时是空的
var _folder_uid: int  # 这次右键时所在的文件夹；"新建""粘贴"放进这里
var _pending_delete := ""  # 警告框弹出来时记下：玩家点"确定"以后要做哪件事（PENDING_DELETE_ENTRY 或 PENDING_EMPTY_TRASH）

# ============================================================
# 节点引用（@onready）：场景里会用到的子节点
# ============================================================
@onready var _menu: ContextMenu = $Menu  # 右键菜单的壳；每次右键我们把这一次的菜单项交给它
@onready var _rename_panel: ColorRect = $RenamePanel  # 改名面板：一层半透明底盖住主人（主人里别的地方点不到），中间是输入框和"确定""取消"。它直接画在平板画布上，不是单独的窗口
@onready var _name_edit: LineEdit = $RenamePanel/Center/Box/Layout/NameEdit  # 改名面板里输入名字的地方
@onready var _rename_error: Label = $RenamePanel/Center/Box/Layout/ErrorLabel  # 改名面板里的红字：没改成时说为什么
@onready var _rename_ok_button: Button = $RenamePanel/Center/Box/Layout/Buttons/OkButton  # 改名面板的"确定"
@onready var _rename_cancel_button: Button = $RenamePanel/Center/Box/Layout/Buttons/CancelButton  # 改名面板的"取消"
@onready var _properties_dialog: AcceptDialog = $PropertiesDialog  # 属性窗口
@onready var _prop_name: Label = $PropertiesDialog/Grid/NameValue  # 属性里"名称"后面的字
@onready var _prop_type: Label = $PropertiesDialog/Grid/TypeValue  # "类型"后面的字
@onready var _prop_location: Label = $PropertiesDialog/Grid/LocationValue  # "位置"后面的字
@onready var _prop_size: Label = $PropertiesDialog/Grid/SizeValue  # "大小"后面的字
@onready var _delete_warning: ConfirmationDialog = $DeleteWarningDialog  # 真的删掉东西之前的警告（U 盘上删除、垃圾桶里删除、清空垃圾桶）
@onready var _delete_message: Label = $DeleteWarningDialog/Row/Message  # 警告里的那句话；每次弹出前按要做的事换掉

# ============================================================
# 引擎回调：Godot 在特定时机自动调用的函数（相当于程序入口，GDScript 没有 main）
# ============================================================
## Godot 把这个菜单放进场景树时调用（比它的子节点显示文字还早）：我们登记自己的翻译表，菜单和对话框才能显示成文字而不是翻译键。
func _enter_tree() -> void:
	if _texts_registered:  # 如果已经登记过（别的 FileMenu 先进了树）
		return  # 我们不再登记一次
	for translation in TEXT_TRANSLATIONS:  # 其他情况下，我们把每一张翻译表拿出来
		TranslationServer.add_translation(translation)  # 登记给 Godot
	_texts_registered = true  # 记下登记过了


## Godot 在菜单和它的子节点都准备好以后调用一次：我们开始听菜单里点了哪一项、改名面板的按钮和按键、警告的"确定"。
func _ready() -> void:
	_menu.id_pressed.connect(_on_menu_id_pressed)  # 首先：菜单里点了哪一项，就叫 _on_menu_id_pressed()
	_rename_ok_button.pressed.connect(_on_rename_confirmed)  # 然后：改名面板点了"确定"，就叫 _on_rename_confirmed()
	_name_edit.text_submitted.connect(func(_text: String) -> void: _on_rename_confirmed())  # 在输入框里按回车，也和点"确定"一样
	_rename_cancel_button.pressed.connect(_close_rename_panel)  # 点了"取消"，就叫 _close_rename_panel() 收起面板，什么都不改
	_name_edit.gui_input.connect(_on_name_edit_gui_input)  # 输入框里每收到一个按键，都叫 _on_name_edit_gui_input() 看一眼是不是 Esc
	_delete_warning.confirmed.connect(_on_delete_warning_confirmed)  # 最后：警告里点了"确定"，就叫 _on_delete_warning_confirmed()

# ============================================================
# 功能函数：给别人调用，或者由本脚本内部调用的函数
# ============================================================
## 此电脑窗口、桌面打开时调用这个功能：告诉菜单在哪台平板上、向谁发请求、有哪些软件说明、根目录叫什么。
func setup(device_uid: int, file_source: Node, app_infos: Array, root_name_key: String) -> void:
	_device_uid = device_uid  # 记下是哪台平板
	_file_source = file_source  # 记下数据入口
	_app_infos = app_infos  # 记下软件说明名单
	_root_name_key = root_name_key  # 记下根目录的名字


## 玩家在此电脑或桌面上右键点了一项（文件、文件夹、盘）时调用这个功能：我们按它是什么列出这一次的菜单项，在鼠标处弹出。
## 文件：剪切、复制、重命名（只读的变灰）、删除（后台说不能删的变灰）、属性。文件夹：剪切、复制、粘贴（放进它里面）、重命名、删除、属性；系统文件夹的剪切、重命名、删除变灰。盘：粘贴。
func open_for_entry(entry: Dictionary, folder_uid: int, at_position: Vector2) -> void:
	_entry = entry  # 首先记下点的是哪一项
	_folder_uid = folder_uid  # 和它所在的文件夹
	var items: Array[Dictionary] = []  # 然后准备一张空的菜单项清单
	if entry["kind"] == KIND_FILE or entry["kind"] == KIND_FOLDER:  # 如果点的是文件或文件夹
		var is_protected: bool = entry.get("protected", false)  # 它是不是系统文件夹（home、桌面、软件、new_file）
		items.append({"id": MENU_CUT, "text": "UI_FILE_CUT", "disabled": is_protected})  # 剪切：系统文件夹变灰
		items.append({"id": MENU_COPY, "text": "UI_FILE_COPY"})  # 复制：都能复制
		if entry["kind"] == KIND_FOLDER:  # 如果是文件夹
			items.append({"id": MENU_PASTE, "text": "UI_FILE_PASTE", "disabled": not _clipboard_has_files()})  # 再加"粘贴"：放进它里面；剪贴板里没有文件就变灰
		items.append({"id": MENU_RENAME, "text": "UI_FILE_RENAME", "disabled": entry["read_only"] or is_protected})  # 重命名：只读文件、系统文件夹变灰
		items.append({"id": MENU_DELETE, "text": "UI_FILE_DELETE", "disabled": _file_source.get_delete_mode(_device_uid, entry["uid"]) == DELETE_NOT_ALLOWED})  # 删除：后台说不能删就变灰
		items.append({"id": MENU_PROPERTIES, "text": "UI_FILE_PROPERTIES"})  # 属性
	else:  # 其他情况下（盘）
		items.append({"id": MENU_PASTE, "text": "UI_FILE_PASTE", "disabled": not _clipboard_has_files()})  # 粘贴进它里面：剪贴板里没有文件就变灰
	_menu.open_at(items, at_position)  # 最后交给菜单壳在鼠标处弹出


## 玩家在桌面的"此电脑"图标上右键时，桌面调用这个功能：列出"打开"。
func open_for_this_pc_icon(at_position: Vector2) -> void:
	_entry = {}  # 首先记下：点的不是文件
	_menu.open_at([{"id": MENU_OPEN, "text": "UI_FILE_OPEN"}], at_position)  # 列出"打开"；点了以后发出 open_requested(OPEN_THIS_PC)


## 玩家在桌面的"垃圾桶"图标上右键时，桌面调用这个功能：列出"打开"和"清空垃圾桶"（垃圾桶是空的就变灰）。
func open_for_trash_icon(at_position: Vector2) -> void:
	_entry = {"open_target": OPEN_TRASH}  # 首先记下：点的是垃圾桶图标；"打开"按它发信号
	var is_empty: bool = _file_source.get_trash_entries(_device_uid).is_empty()  # 问数据入口：垃圾桶里有没有东西
	var items: Array[Dictionary] = [  # 然后列出菜单项
		{"id": MENU_OPEN, "text": "UI_FILE_OPEN"},  # 打开：打开垃圾桶窗口
		{"id": MENU_EMPTY_TRASH, "text": "UI_FILE_EMPTY_TRASH", "disabled": is_empty},  # 清空垃圾桶：先问一句；空的就变灰
	]
	_menu.open_at(items, at_position)  # 最后交给菜单壳弹出


## 玩家在此电脑或桌面的空白处右键时调用这个功能：列出"新建 ▸ 文件夹 / 能新建的文档"和"粘贴"。
## "新建 ▸ 备忘录"只有这台平板能用思路本时才出现（用户 2026-11-25 定）。
func open_for_blank(folder_uid: int, at_position: Vector2) -> void:
	_entry = {}  # 首先记下：点的是空白处
	_folder_uid = folder_uid  # 和现在所在的文件夹
	var new_items: Array[Dictionary] = [{"id": MENU_NEW_FOLDER, "text": "UI_FILE_NEW_FOLDER"}]  # 然后准备"新建 ▸"里的清单：第一项永远是文件夹
	for index in _app_infos.size():  # 再把软件说明一份一份拿出来
		var info: AppInfo = _app_infos[index]  # 这一份
		if info.new_document_def_id != &"" and _file_source.can_use_software(_device_uid, info.software_id):  # 如果这个软件能新建文档，而且这台平板现在能用它
			new_items.append({"id": MENU_NEW_DOCUMENT_FIRST + index, "text": info.new_document_menu_key})  # 我们加一项，例如"备忘录"
	var items: Array[Dictionary] = [  # 整张菜单
		{"id": MENU_NEW, "text": "UI_FILE_NEW", "submenu": new_items},  # 新建 ▸
		{"id": MENU_PASTE, "text": "UI_FILE_PASTE", "disabled": not _clipboard_has_files()},  # 粘贴：剪贴板里没有文件就变灰
	]
	_menu.open_at(items, at_position)  # 最后交给菜单壳在鼠标处弹出


## 玩家在垃圾桶窗口里右键点了一项时调用这个功能：列出"还原"和"删除"（真的删掉）。
func open_for_trash_entry(entry: Dictionary, at_position: Vector2) -> void:
	_entry = entry  # 首先记下点的是哪一项
	var items: Array[Dictionary] = [  # 然后列出菜单项
		{"id": MENU_RESTORE, "text": "UI_FILE_RESTORE"},  # 还原：放回原来的位置
		{"id": MENU_DELETE_FOREVER, "text": "UI_FILE_DELETE"},  # 删除：真正消失；点了以后先问一句（用户 2026-12-05 定）
	]
	_menu.open_at(items, at_position)  # 最后交给菜单壳弹出


## 玩家在垃圾桶窗口的空白处右键时调用这个功能：列出"清空垃圾桶"（垃圾桶是空的就变灰）。
func open_for_trash_blank(at_position: Vector2) -> void:
	_entry = {}  # 首先记下：点的是空白处
	var is_empty: bool = _file_source.get_trash_entries(_device_uid).is_empty()  # 问数据入口：垃圾桶里有没有东西
	_menu.open_at([{"id": MENU_EMPTY_TRASH, "text": "UI_FILE_EMPTY_TRASH", "disabled": is_empty}], at_position)  # 列出"清空垃圾桶"，空的就变灰


## 玩家在菜单里点了能点的一项时调用这个功能（菜单壳发出 id_pressed）：我们按编号向数据入口发对应的请求。
func _on_menu_id_pressed(item_id: int) -> void:
	match item_id:  # 我们看玩家点的是哪一项
		MENU_CUT:  # 剪切
			_file_source.set_clipboard_files(_device_uid, [_entry["uid"]], true)  # 把这个文件或文件夹放进剪贴板，记成"剪切"；粘贴时才真的挪，在那之前它显示成半透明
		MENU_COPY:  # 复制
			_file_source.set_clipboard_files(_device_uid, [_entry["uid"]], false)  # 把这个文件或文件夹放进剪贴板，记成"复制"
		MENU_PASTE:  # 粘贴
			var target: int = _folder_uid if _entry.is_empty() else _entry["uid"]  # 放到哪里：点在空白处就是现在的文件夹，点在文件夹或盘上就是它里面
			_file_source.paste_clipboard(_device_uid, target, _translations_for_clipboard())  # 请数据入口粘贴，附上这些文件名字和文字翻好的样子
		MENU_RENAME:  # 重命名
			_open_rename_panel()  # 露出改名面板
		MENU_DELETE:  # 删除
			_delete_entry()  # 按后台说的删除方式删
		MENU_PROPERTIES:  # 属性
			_open_properties()  # 打开属性窗口
		MENU_NEW_FOLDER:  # 新建 ▸ 文件夹
			_file_source.create_folder(_device_uid, _folder_uid, tr("UI_NEW_FOLDER_NAME"))  # 请数据入口在这里建一个文件夹，名字按玩家现在的语言写成"新建文件夹"
		MENU_RESTORE:  # 还原
			_file_source.restore_from_trash(_device_uid, _entry["uid"], _translations_for([_entry["uid"]]))  # 请数据入口把它放回原来的位置
		MENU_DELETE_FOREVER:  # 垃圾桶里的删除
			_ask_before_delete(PENDING_DELETE_ENTRY, "UI_DELETE_TRASH_ITEM_WARNING")  # 先问一句"要永久删除吗"；玩家点"确定"才真的删
		MENU_EMPTY_TRASH:  # 清空垃圾桶
			_ask_before_delete(PENDING_EMPTY_TRASH, "UI_EMPTY_TRASH_WARNING")  # 先问一句"要永久删除垃圾桶里的所有东西吗"；玩家点"确定"才清空
		MENU_OPEN:  # 桌面图标的"打开"
			open_requested.emit(_entry.get("open_target", OPEN_THIS_PC))  # 告诉桌面要打开哪个窗口（此电脑或垃圾桶）；窗口由桌面自己开
		_:  # 其他编号
			if item_id >= MENU_NEW_DOCUMENT_FIRST:  # 如果是"新建 ▸ 某种文档"
				_create_document(_app_infos[item_id - MENU_NEW_DOCUMENT_FIRST])  # 按那份软件说明新建一份


## 玩家点了"新建 ▸ 备忘录"这类项时，_on_menu_id_pressed() 调用这个功能：请数据入口在这里新建一份空白的文档，指回软件说明里写的底稿。
## 名字是底稿在物品 ID 表里的名字，按玩家现在的语言翻成文字（例如"新建备忘录"），重名时后台自己加 (2)。
func _create_document(info: AppInfo) -> void:
	var base_name := tr(_file_source.get_definition_name(info.new_document_def_id))  # 首先问底稿叫什么，翻成玩家的语言
	_file_source.create_document(_device_uid, _folder_uid, info.new_document_def_id, base_name, "")  # 然后请数据入口建一份：内容是空的；建好以后后台通知窗口刷新


## 打开右键菜单、点"粘贴"之前调用这个功能：问数据入口剪贴板里现在是不是文件。
func _clipboard_has_files() -> bool:
	return _file_source.get_clipboard(_device_uid)["kind"] == CLIPBOARD_FILES  # 是文件就交回 true，文字或空的就是 false


## 点"粘贴"时调用这个功能：把剪贴板里每个文件的名字（和只读文档的文字）按玩家现在的语言翻好，交给后台。
func _translations_for_clipboard() -> Dictionary:
	var clipboard: Dictionary = _file_source.get_clipboard(_device_uid)  # 首先拿到剪贴板的抄本
	if clipboard["kind"] != CLIPBOARD_FILES:  # 如果里面不是文件
		return {}  # 不用翻译
	return _translations_for(clipboard["uids"])  # 其他情况下，翻这些文件


## 粘贴、还原时调用这个功能：把这些文件、文件夹的名字翻好（翻译键 → 玩家看到的字）；只读文档连文字一起翻；文件夹连里面的东西一起翻。
## 后台不知道每个玩家用什么语言，所以由界面翻好交进去（用户 2026-11-25 定：副本存的是复制那一刻这个玩家看到的那种语言）。
func _translations_for(file_uids: Array) -> Dictionary:
	var result := {}  # 首先准备一张空的对照表
	for uid: int in file_uids:  # 我们把每一项拿出来
		_add_translations(uid, result)  # 把它（是文件夹的话连里面的东西）翻好，放进对照表
	return result  # 最后交回对照表


## _translations_for() 调用这个功能：把一项的名字翻好放进对照表；只读文档连文字一起翻；文件夹就一层层往里，把里面每一样也翻好。
func _add_translations(uid: int, result: Dictionary) -> void:
	var properties: Dictionary = _file_source.get_properties(_device_uid, uid)  # 首先问数据入口它的名字
	if properties.is_empty():  # 如果问不到（已经没了、看不见）
		return  # 跳过
	result[properties["name"]] = tr(properties["name"])  # 名字：翻译键 → 翻好的字（玩家起的名字翻出来还是它自己）
	if properties.get("is_folder", false):  # 如果它是文件夹
		for child: Dictionary in _file_source.get_folder_entries(_device_uid, uid):  # 我们把里面的东西一个一个拿出来
			_add_translations(child["uid"], result)  # 也翻好（里面还有文件夹的，会一层层往里）
		return  # 文件夹没有文字，到这里就完了
	var document: Dictionary = _file_source.get_document(_device_uid, uid)  # 再问它是不是文档
	if not document.is_empty() and document["read_only"]:  # 如果是只读的剧情文档
		result[document["content"]] = tr(document["content"])  # 文字也翻好


## 玩家点了"重命名"时调用这个功能：露出改名面板，里面先填好现在的名字（不带后缀），全部选中，玩家直接打新名字就行。
## 面板直接画在平板画布上（不是单独的窗口），所以输入框和思路本的文字框一样：双手拿平板时 Godot 自己打开中文输入法，单手时玩家大脑收回焦点、输入法跟着关。
func _open_rename_panel() -> void:
	_name_edit.text = tr(_entry["name"])  # 首先填好现在显示的名字
	_rename_error.visible = false  # 把上一次的红字藏起来
	_rename_panel.visible = true  # 然后露出改名面板：半透明底盖住主人，中间是输入框
	_name_edit.grab_focus()  # 让输入框拿到焦点（双手拿平板时就能直接打字）
	_name_edit.select_all()  # 全部选中，打字就把旧名字换掉


## 玩家在改名面板里点了"确定"（或按了回车）时调用这个功能：请数据入口改名；改好了就收起面板，没改成就在面板里用红字说为什么。
func _on_rename_confirmed() -> void:
	var result: String = _file_source.rename_entry(_device_uid, _entry["uid"], _name_edit.text)  # 首先请数据入口改名，拿回结果
	if result == RENAME_OK:  # 如果改好了
		_close_rename_panel()  # 我们收起面板；后台已经通知窗口刷新，列表里就是新名字
		return  # 结束
	_rename_error.text = RENAME_ERROR_KEYS.get(result, "UI_RENAME_NOT_ALLOWED")  # 其他情况下，我们把原因（翻译键）放进红字
	_rename_error.visible = true  # 露出红字；面板不收，玩家可以接着改


## 输入框每收到一个按键时调用这个功能（_ready() 里接上的）：如果是 Esc，就和点"取消"一样。
## 只有双手拿平板时键盘才进平板，所以 Esc 也只有双手时才会到这里。
func _on_name_edit_gui_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):  # 如果按下的是 Esc（ui_cancel 是 Godot 自带的"取消"动作）
		_name_edit.accept_event()  # 我们告诉 Godot 这个键用掉了，别的地方不会再收到它
		_close_rename_panel()  # 然后收起面板，什么都不改


## _on_rename_confirmed()（改好了）、"取消"按钮、Esc 调用这个功能：收起改名面板，主人里别的地方又能点了。
func _close_rename_panel() -> void:
	_name_edit.release_focus()  # 首先让输入框交出焦点：输入法跟着关掉，键盘也不会再往这个看不见的输入框里打字
	_rename_panel.visible = false  # 然后藏起面板


## 玩家点了"删除"时调用这个功能：问数据入口删除方式。平板、电脑上：直接放进垃圾桶；U 盘、光碟上：先弹出警告，玩家点"确定"才真的删。
func _delete_entry() -> void:
	var mode: String = _file_source.get_delete_mode(_device_uid, _entry["uid"])  # 首先问删除方式
	if mode == DELETE_TO_TRASH:  # 如果是放进垃圾桶
		_file_source.delete_to_trash(_device_uid, _entry["uid"])  # 请数据入口放进垃圾桶
	elif mode == DELETE_FOREVER:  # 如果是直接没了
		_ask_before_delete(PENDING_DELETE_ENTRY, "UI_DELETE_FOREVER_WARNING")  # 我们先弹出"这一项会直接删除，无法找回"；玩家点"确定"才真的删


## 要真的删掉东西之前调用这个功能（U 盘上删除、垃圾桶里删除、清空垃圾桶）：记下点"确定"以后要做哪件事，换上那句话，弹出警告。
## 警告框不是独占的（exclusive = false）：平板画布是 SubViewport，独占的对话框会挡住整个游戏的输入（项目规则 7c）。
func _ask_before_delete(pending: String, message_key: String) -> void:
	_pending_delete = pending  # 首先记下：点"确定"以后要做的事
	_delete_message.text = message_key  # 然后换上这一次的那句话（翻译键，Label 自己翻成玩家的语言）
	_delete_warning.popup_centered()  # 最后弹出警告；玩家点"确定"才叫到 _on_delete_warning_confirmed()，点"取消"什么都不发生


## 玩家在删除警告里点了"确定"时调用这个功能：按弹出时记下的事，请数据入口真的删掉那一项，或者清空垃圾桶。
func _on_delete_warning_confirmed() -> void:
	if _pending_delete == PENDING_EMPTY_TRASH:  # 如果要做的是清空垃圾桶
		_file_source.empty_trash(_device_uid)  # 请数据入口把垃圾桶里的东西全部删掉；后台通知窗口刷新
	elif _pending_delete == PENDING_DELETE_ENTRY:  # 如果要做的是删掉右键点的那一项
		_file_source.delete_forever(_device_uid, _entry["uid"])  # 真的删掉；后台通知窗口刷新
	_pending_delete = ""  # 最后把这件事清掉，免得下一次弄混


## 玩家点了"属性"时调用这个功能：问数据入口这个文件或文件夹的属性，填进属性窗口，弹出来。显示名称、类型、位置、大小，不显示只读（用户 2026-11-25 定）。
## 文件夹的类型写"文件夹"，大小是里面所有东西加起来，不显示里面有几个（用户 2026-12-07 定）。
func _open_properties() -> void:
	var properties: Dictionary = _file_source.get_properties(_device_uid, _entry["uid"])  # 首先问属性
	if properties.is_empty():  # 如果问不到（已经没了）
		return  # 什么都不弹
	_prop_name.text = tr(properties["name"]) + properties["extension"]  # 名称：翻好的名字 + 后缀，例如"介绍.mome"
	if properties.get("is_folder", false):  # 如果它是文件夹
		_prop_type.text = tr("UI_TYPE_FOLDER")  # 类型写"文件夹"
	elif properties["is_software"]:  # 如果它是软件
		_prop_type.text = tr("UI_TYPE_SOFTWARE")  # 类型写"软件"
	else:  # 其他情况下（文档）
		_prop_type.text = tr(properties["type_name"])  # 类型写文档类型的名字（例如"备忘录"）
	var names: Array[String] = [tr(_root_name_key)]  # 位置：第一段是根目录（"此电脑"）
	for folder: Dictionary in properties["path"]:  # 再把它所在的每一层拿出来
		names.append(tr("UI_TRASH") if folder["kind"] == KIND_TRASH else tr(folder["name"]))  # 垃圾桶写"垃圾桶"，别的写翻好的名字
	_prop_location.text = PATH_SEPARATOR.join(names)  # 用斜杠连起来，例如"此电脑 / home / 桌面"
	_prop_size.text = tr("UI_SIZE_FORMAT") % String.num(properties["size"]).trim_suffix(".0")  # 大小：例如"0 KB"、"1024 KB"（整数不写 .0；单位是 KB，用户 2026-12-05 定）
	_properties_dialog.popup_centered()  # 最后弹出属性窗口；点"确定"它自己收起来
