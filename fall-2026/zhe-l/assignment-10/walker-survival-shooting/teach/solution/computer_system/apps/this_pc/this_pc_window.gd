# ============================================================
# 类声明：类名、继承自谁、整个脚本是做什么的
# ============================================================
class_name ThisPCWindow  # 我们给这个脚本起名 ThisPCWindow，这样平板系统可以把它当类型，找到它并调用 open()
extends PanelContainer  # 此电脑窗口的外壳是一个 PanelContainer，所以我们的脚本也从它继承，才能挂到 ThisPCWindow 上
## 此电脑窗口，也就是文件夹窗口：它一次显示一个文件夹里直接放着的东西，一块一块排进 EntryList（图标在上、名字在下，像 Windows 的大图标，用户 2026-12-09 定）。
## 文件系统参考 Linux（用户 2026-11-24 决定）：此电脑就是这个窗口打开在根目录时的样子；根目录的编号就是设备编号，里面是平板自己的东西和连着的盘。
## 它是一个能单独拎出来的软件（项目规则 7b）：它不自己去找后台，只用 open() 交进来的数据入口；
## 游戏里这个入口是后台 FileService，单独运行时（debug/this_pc/ 里的调试场景）是调试用的替身入口 debug_file_source.gd，窗口自己分不出来。
## 它只负责显示，不保存、也不修改任何盘的数据（规则第 5 条）；这里显示的只是抄本。
## 双击文件夹或盘就进去；双击文件时窗口自己不打开它，只发出 file_open_requested，由平板系统决定用哪个软件打开。
## 右键交给工具箱里的文件右键菜单 FileMenu（剪切、复制、粘贴、重命名、删除、属性、新建），它向数据入口发请求；数据入口改好以后发出 entries_changed，我们重新列一次。
## 剪切了还没粘贴的东西画成半透明（用户 2026-12-05 定）；剪贴板一换（clipboard_changed），我们也重新列一次。
## 现在显示的文件夹不能再打开了（被删进垃圾桶、盘断开了），我们就退回根目录。
## 它还能打开成"垃圾桶"：列出这台平板能看到的垃圾桶里的东西（open_trash()），右键是还原、删除、清空垃圾桶。

# ============================================================
# 常量：定义一次永远不变的值
# ============================================================
const KIND_DRIVE := "drive"  # 和数据入口约好的种类文字：这一项是一个盘。窗口不能直接用后台的常量（单独运行时没有后台），所以自己写一份
const KIND_FOLDER := "folder"  # 这一项是一个文件夹
const KIND_FILE := "file"  # 这一项是一个文件；双击它时我们用这个常量认出它，发出 file_open_requested
const DRIVE_COMPUTER := "computer"  # 和数据入口约好的盘的种类：基地电脑的盘（用电脑硬盘的图标）
const DRIVE_REMOVABLE := "removable"  # 盘的种类：U 盘、光碟（用 U 盘的图标）
const CLIPBOARD_FILES := "files"  # 和数据入口约好的：剪贴板里放着文件（或文件夹）时 kind 的写法
const ROOT_NAME_KEY := "UI_THIS_PC"  # 路径栏最前面那一段（根目录）的名字：翻译键，显示成"此电脑"或"This PC"，和窗口标题用同一个键
const TRASH_NAME_KEY := "UI_TRASH"  # 垃圾桶的名字：翻译键，在工具箱的文件右键菜单的翻译表里（"垃圾桶"或"Trash"）；垃圾桶窗口的标题和路径栏用它
const PATH_SEPARATOR := " / "  # 路径栏里每一段名字之间的分隔，像 Linux 的路径那样用斜杠

# ============================================================
# 信号：告诉外面"已经发生了什么"
# ============================================================
signal close_requested  # 玩家点了右上角的 ×，想关掉这个窗口；窗口自己不决定怎么关，由打开它的平板系统（或演示场景）收到后去关
signal minimize_requested  # 玩家点了右上角的 —，想把这个窗口收起来；窗口自己不决定怎么收，由平板系统收到后把它藏起来、留在任务栏上
signal file_open_requested(file_uid: int)  # 玩家双击了一个文件，想打开它；参数是这个文件的编号。窗口自己不打开，由平板系统收到后问后台用哪个软件打开

# ============================================================
# 导出变量（@export）：显示在检查器里、可以直接换的东西
# ============================================================
@export var drive_icon: Texture2D  # 平板自己的存储（和不认识的盘）前面显示的图标
@export var computer_drive_icon: Texture2D  # 基地电脑的盘前面显示的图标
@export var removable_drive_icon: Texture2D  # U 盘、光碟前面显示的图标
@export var folder_icon: Texture2D  # 文件夹前面显示的图标
@export var file_icon: Texture2D  # 文件前面显示的图标：软件说明里没有图标的文件（不认识的文档、软件）都用它
@export_range(0.0, 1.0) var cut_item_alpha := 0.5  # 剪切了还没粘贴的东西画得多透明：1 是不透明，0 是看不见；refresh_entries() 拿它给那一块的图标和名字

# ============================================================
# 成员变量：脚本内部使用的状态（下划线开头 = 只在本脚本内部用）
# 这些只是"这个窗口现在显示哪里"，属于表现，不是游戏状态，存档和联机都不需要它们（规则第 5 条）
# ============================================================
var _device_uid: int  # 这个窗口显示的是哪台设备（哪台平板）；open() 时交进来，refresh_entries() 拿它去问数据入口
var _file_source: Node  # 交进来的数据入口：游戏里是后台 FileService，单独运行时是替身入口。它要有 get_folder_entries()、get_trash_entries()、get_path_entries()，drives_changed、entries_changed 两个信号，还有文件右键菜单要用的那些请求
var _app_infos: Array = []  # 平板系统交进来的软件说明名单（AppInfo）：按它给软件和文档挑图标，右键"新建 ▸"也按它列；单独运行时是空的
var _current_folder_uid: int  # 窗口现在显示的是哪个文件夹；open() 时设成根目录（也就是设备编号），双击进去、返回上一层时都会改它，refresh_entries() 拿它去问数据入口
var _path: Array[Dictionary] = []  # 走过的路：从根目录往里，每进一层就把那一层的抄本接在最后（根目录自己不在里面，所以空的 = 在根目录）。返回上一层时去掉最后一个；路径栏照着它显示
var _showing_trash := false  # 这个窗口是不是垃圾桶：open_trash() 打开时是 true，列表列的是垃圾桶里的东西，右键是还原、删除

# ============================================================
# 节点引用（@onready）：场景里会用到的子节点
# ============================================================
@onready var _title_label: Label = $Layout/TitleBar/this_pc  # 标题栏左边的名字："此电脑"，垃圾桶窗口里换成"垃圾桶"
@onready var _entry_list: ItemList = $Layout/EntryList  # 列出当前文件夹里东西的那个列表；refresh_entries() 每次都重新填它，玩家看到的就是它
@onready var _minimize_button: Button = $Layout/TitleBar/MinimizeButton  # 标题栏右边的 — 按钮；玩家点它，我们就发出 minimize_requested
@onready var _close_button: Button = $Layout/TitleBar/CloseButton  # 标题栏右边的 × 按钮；玩家点它，我们就发出 close_requested
@onready var _up_button: Button = $Layout/Toolbar/UpButton  # 工具栏左边的"返回上一层"按钮；玩家点它，我们退回上一层。在根目录时它是灰的
@onready var _path_label: Label = $Layout/Toolbar/PathLabel  # 工具栏右边的路径栏；_update_toolbar() 把走过的路写成"此电脑 / 测试文件夹 / 第二层"放进来
@onready var _file_menu: FileMenu = $FileMenu  # 工具箱里的文件右键菜单；右键时我们把点到的东西交给它，剪切、复制、粘贴这些都由它向数据入口发请求

# ============================================================
# 引擎回调：Godot 在特定时机自动调用的函数（相当于程序入口，GDScript 没有 main）
# ============================================================
## Godot 在窗口和它的子节点都准备好以后调用一次：我们开始听 —、×、返回上一层三个按钮有没有被点，以及列表里有没有哪一行被双击、右键。
func _ready() -> void:
	_minimize_button.pressed.connect(_on_minimize_button_pressed)  # 首先告诉 — 按钮：一被点，就叫我们的 _on_minimize_button_pressed()
	_close_button.pressed.connect(_on_close_button_pressed)  # 然后告诉 × 按钮：一被点，就叫我们的 _on_close_button_pressed()
	_up_button.pressed.connect(_on_up_button_pressed)  # 再告诉"返回上一层"按钮：一被点，就叫我们的 _on_up_button_pressed()
	_entry_list.item_activated.connect(_on_entry_activated)  # 再告诉列表：哪一行被双击（或者选中后按回车），就叫我们的 _on_entry_activated()，并带上是第几行
	_entry_list.item_clicked.connect(_on_entry_clicked)  # 再告诉列表：哪一行被鼠标点了（任何一个键），就叫 _on_entry_clicked()；我们从里面找右键
	_entry_list.empty_clicked.connect(_on_empty_clicked)  # 最后告诉列表：点在没有东西的空白处，就叫 _on_empty_clicked()；我们也从里面找右键

# ============================================================
# 功能函数：给别人调用，或者由本脚本内部调用的函数
# ============================================================
## 玩家点了 — 按钮（按钮发出 pressed）时调用这个功能：我们把"玩家想收起窗口"转告给外面。
func _on_minimize_button_pressed() -> void:
	minimize_requested.emit()  # 我们发出 minimize_requested；平板系统收到后把窗口藏起来，以后点任务栏上的按钮再拿出来


## 玩家点了 × 按钮（按钮发出 pressed）时调用这个功能：我们把"玩家想关窗口"转告给外面。
func _on_close_button_pressed() -> void:
	close_requested.emit()  # 我们发出 close_requested；打开我们的平板系统或演示场景收到后，决定把窗口藏起来还是删掉


## 平板系统（或者单独运行时的演示场景）打开此电脑时调用这个功能：告诉窗口显示哪台平板、去哪里拿数据，窗口马上列出根目录。
## 这就是这个软件的"接口"：进来的只有设备编号、数据入口和软件说明名单（可以不给），出去的只有对数据入口的提问。
func open(device_uid: int, file_source: Node, app_infos: Array = []) -> void:
	_start(device_uid, file_source, app_infos)  # 首先记下平板、数据入口、软件说明，开始听数据入口的变化
	_current_folder_uid = device_uid  # 再把"现在显示的文件夹"设成根目录：根目录的编号就是设备编号，所以此电脑一打开就是根目录
	_path.clear()  # 走过的路也清空：在根目录，一层都还没进
	refresh_entries()  # 最后马上去要一次根目录里的东西，填进列表，玩家一打开就看得到


## 平板系统在桌面上双击一个文件夹时调用这个功能：和 open() 一样，只是一打开就在这个文件夹里（"返回上一层"能一层层退回根目录）。
func open_folder(device_uid: int, file_source: Node, folder_uid: int, app_infos: Array = []) -> void:
	_start(device_uid, file_source, app_infos)  # 首先记下平板、数据入口、软件说明，开始听数据入口的变化
	_path = file_source.get_path_entries(device_uid, folder_uid)  # 然后问数据入口：从根目录走到这个文件夹要经过哪几层；走过的路就是它
	_current_folder_uid = folder_uid if not _path.is_empty() else device_uid  # 现在显示的就是这个文件夹；数据入口说看不见它（路是空的），就退回根目录
	refresh_entries()  # 最后列出它里面的东西


## 平板系统在桌面上双击垃圾桶图标时调用这个功能：把这个窗口打开成垃圾桶，列出这台平板能看到的垃圾桶里的东西（平板自己的和连着的电脑的合在一起）。
func open_trash(device_uid: int, file_source: Node, app_infos: Array = []) -> void:
	_start(device_uid, file_source, app_infos)  # 首先记下平板、数据入口、软件说明，开始听数据入口的变化
	_showing_trash = true  # 然后记下：这是垃圾桶窗口
	_title_label.text = TRASH_NAME_KEY  # 标题改成"垃圾桶"（Label 自己按玩家的语言翻译）
	_path.clear()  # 垃圾桶没有上一层
	refresh_entries()  # 最后列出垃圾桶里的东西


## open()、open_folder()、open_trash() 一开始都调用这个功能：记下平板、数据入口和软件说明，开始听数据入口的三个变化信号，再把这些交给右键菜单。
func _start(device_uid: int, file_source: Node, app_infos: Array) -> void:
	if _file_source != null and _file_source.drives_changed.is_connected(_on_drives_changed):  # 如果之前已经打开过、正在听旧的数据入口
		_file_source.drives_changed.disconnect(_on_drives_changed)  # 我们先不听它了，免得一次变化刷新两次
		_file_source.entries_changed.disconnect(_on_entries_changed)  # 文件夹变化也不听了
		_file_source.clipboard_changed.disconnect(_on_clipboard_changed)  # 剪贴板变化也不听了
	_device_uid = device_uid  # 首先记下要显示哪台平板
	_file_source = file_source  # 然后记下数据入口，以后都去它那里拿东西
	_app_infos = app_infos  # 再记下软件说明名单，挑图标、列"新建 ▸"时用
	_file_source.drives_changed.connect(_on_drives_changed)  # 告诉数据入口：哪台设备连着的盘一变，就叫我们的 _on_drives_changed()
	_file_source.entries_changed.connect(_on_entries_changed)  # 也告诉它：哪个文件夹里的东西一变，就叫我们的 _on_entries_changed()
	_file_source.clipboard_changed.connect(_on_clipboard_changed)  # 还告诉它：剪贴板一换，就叫我们的 _on_clipboard_changed()
	_file_menu.setup(device_uid, file_source, app_infos, ROOT_NAME_KEY)  # 最后把同样的东西交给右键菜单；属性里的位置从"此电脑"开始写


## 数据入口发出 drives_changed 时调用这个功能：如果变的是我们显示的这台平板，我们就重新列一次；别的玩家的平板变了，和我们无关。
func _on_drives_changed(device_uid: int) -> void:
	if device_uid == _device_uid:  # 如果变的正好是我们这个窗口显示的平板
		refresh_entries()  # 我们就重新去要一次现在这个文件夹里的东西


## 数据入口发出 entries_changed 时调用这个功能（新建、粘贴、改名、删除、还原以后）：如果变的是我们正在显示的文件夹、走过的路上的某一层，或者我们是垃圾桶窗口，就重新列一次。
## 走过的路上的某一层变了，可能是我们所在的文件夹（或它外面的某一层）被改名、挪走、删进了垃圾桶；重新列时路径栏跟上新名字，打不开了就退回根目录。
func _on_entries_changed(folder_uid: int) -> void:
	if _showing_trash or folder_uid == _current_folder_uid or _is_on_my_path(folder_uid):  # 如果我们是垃圾桶窗口（垃圾桶的东西可能从哪儿都来）、变的正是我们显示的这个文件夹，或者是路上的某一层
		refresh_entries()  # 我们就重新列一次


## 数据入口发出 clipboard_changed 时调用这个功能（复制、剪切、剪切来的东西粘贴完）：如果换的是我们这台平板的剪贴板，就重新列一次，把剪切了的东西画成半透明（或者变回来）。
func _on_clipboard_changed(device_uid: int) -> void:
	if device_uid == _device_uid:  # 如果换的正好是我们这台平板的剪贴板
		refresh_entries()  # 我们就重新列一次


## _on_entries_changed() 调用这个功能：这个文件夹是不是根目录，或者走过的路上的某一层。
func _is_on_my_path(folder_uid: int) -> bool:
	if folder_uid == _device_uid:  # 如果是根目录（编号就是设备编号）
		return true  # 是
	for folder: Dictionary in _path:  # 其他情况下，把走过的每一层一个一个拿出来
		if folder["uid"] == folder_uid:  # 如果就是这一层
			return true  # 是
	return false  # 都不是


## open() 时、双击进了一个文件夹时、返回上一层时、以及数据入口说东西变了时调用这个功能：我们向数据入口要现在这个文件夹（或垃圾桶）里的东西，重新填进 EntryList，再把工具栏对上。
func refresh_entries() -> void:
	if not _showing_trash and _current_folder_uid != _device_uid:  # 首先，如果我们不在垃圾桶窗口、也不在根目录（在某个文件夹里）
		if _file_source.can_show_folder(_device_uid, _current_folder_uid):  # 如果这个文件夹还能打开
			_path = _file_source.get_path_entries(_device_uid, _current_folder_uid)  # 我们重新问一遍走过的路：路上哪一层改了名、整个被挪到别处，路径栏都跟得上
		else:  # 其他情况下（被删进垃圾桶、彻底删掉、盘断开了）
			_current_folder_uid = _device_uid  # 我们退回根目录
			_path.clear()  # 走过的路也清空
	_entry_list.clear()  # 然后我们把列表里旧的块全部清掉，免得同一样东西出现两次
	var entries: Array[Dictionary] = _file_source.get_trash_entries(_device_uid) if _showing_trash else _file_source.get_folder_entries(_device_uid, _current_folder_uid)  # 然后向数据入口要东西：垃圾桶窗口要垃圾桶里的，否则要现在这个文件夹里的
	var cut_uids := _cut_uids()  # 再问一次剪贴板：哪些东西是剪切了还没粘贴的
	for entry: Dictionary in entries:  # 再把每一样东西的抄本一个一个看
		var row := _entry_list.add_item(tr(entry["name"]) + entry["extension"], _get_icon_for(entry))  # 每一样我们加一块：图标在上，名字在下；名字是翻译过的（"FOLDER_DESKTOP" 变成"桌面"，玩家起的名字原样显示）再接上后缀（文档才有，例如"介绍.mome"）。我们记下它是第几块
		_entry_list.set_item_metadata(row, entry)  # 然后把这一项的抄本悄悄挂在这一块上（玩家看不见）；双击、右键这一块时，我们从这里认出它是谁
		_entry_list.set_item_tooltip(row, tr(entry["name"]) + entry["extension"])  # 鼠标停在上面时显示完整的名字（名字太长时块里只显示两行）
		if cut_uids.has(entry["uid"]):  # 如果它是剪切了还没粘贴的
			_entry_list.set_item_icon_modulate(row, Color(1.0, 1.0, 1.0, cut_item_alpha))  # 图标画成半透明
			_entry_list.set_item_custom_fg_color(row, Color(1.0, 1.0, 1.0, cut_item_alpha))  # 名字也画成半透明
	_update_toolbar()  # 列完以后，我们让"返回上一层"按钮和路径栏也跟上现在的位置


## refresh_entries() 调用这个功能：交回剪切了还没粘贴的那些东西的编号；剪贴板里是复制来的、文字、空的，就交回空的。
func _cut_uids() -> Array:
	var clipboard: Dictionary = _file_source.get_clipboard(_device_uid)  # 首先拿到这台平板剪贴板的抄本
	if clipboard.get("kind", "") != CLIPBOARD_FILES or not clipboard.get("cut", false):  # 如果里面不是文件，或者不是剪切来的
		return []  # 没有半透明的东西
	return clipboard["uids"]  # 其他情况下交回这些编号


## 玩家在列表里双击一行（列表发出 item_activated，带上是第几行）时调用这个功能：如果这一行是文件，我们转告外面"玩家想打开它"；是文件夹或盘，我们就进去。
## 进去只是改"现在显示的文件夹"，再重新列一次，和打开此电脑时列根目录是同一套做法。垃圾桶窗口里双击什么都不做（垃圾桶里的东西不能打开）。
func _on_entry_activated(row: int) -> void:
	if _showing_trash:  # 如果这是垃圾桶窗口
		return  # 我们什么都不做
	var entry: Dictionary = _entry_list.get_item_metadata(row)  # 首先我们取出 refresh_entries() 挂在这一行上的抄本，知道玩家双击的是哪一项
	if entry["kind"] == KIND_FILE:  # 如果它是一个文件（文档或软件）
		file_open_requested.emit(entry["uid"])  # 我们发出 file_open_requested，带上它的编号；平板系统收到后问后台用哪个软件打开（单独运行时没人听，就什么都不发生）
		return  # 窗口自己不再做别的，还停在这个文件夹
	if entry["kind"] != KIND_FOLDER and entry["kind"] != KIND_DRIVE:  # 如果它也不是文件夹或盘（窗口还不认识的种类）
		return  # 我们什么都不做
	_current_folder_uid = entry["uid"]  # 其他情况下，我们把"现在显示的文件夹"改成它；refresh_entries() 马上就会拿它去问数据入口
	_path.append(entry)  # 再把它接在走过的路最后；返回上一层时会去掉它，路径栏会多显示它的名字
	refresh_entries()  # 最后重新列一次，玩家就看到了这个文件夹里面的东西


## 玩家用鼠标点了列表里的一行（列表发出 item_clicked）时调用这个功能：我们只管右键，在鼠标处打开这一行的右键菜单（列表自己会先把这一行选中）。
func _on_entry_clicked(row: int, at_position: Vector2, mouse_button_index: int) -> void:
	if mouse_button_index != MOUSE_BUTTON_RIGHT:  # 如果不是右键（左键选中、双击打开列表自己会管）
		return  # 我们什么都不做
	var entry: Dictionary = _entry_list.get_item_metadata(row)  # 首先取出这一行的抄本
	var where := _entry_list.global_position + at_position  # 然后把"列表里的位置"换成平板画面上的位置，菜单就弹在鼠标那里
	if _showing_trash:  # 如果这是垃圾桶窗口
		_file_menu.open_for_trash_entry(entry, where)  # 菜单是还原、删除
	else:  # 其他情况下
		_file_menu.open_for_entry(entry, _current_folder_uid, where)  # 菜单是剪切、复制、重命名、删除、属性（文件夹、盘上是粘贴）


## 玩家点在列表的空白处（列表发出 empty_clicked）时调用这个功能：我们只管右键，在鼠标处打开空白处的右键菜单。
func _on_empty_clicked(at_position: Vector2, mouse_button_index: int) -> void:
	if mouse_button_index != MOUSE_BUTTON_RIGHT:  # 如果不是右键
		return  # 我们什么都不做
	_entry_list.deselect_all()  # 首先取消选中，免得玩家以为菜单是对着某一行的
	var where := _entry_list.global_position + at_position  # 然后算出菜单弹在哪
	if _showing_trash:  # 如果这是垃圾桶窗口
		_file_menu.open_for_trash_blank(where)  # 菜单是清空垃圾桶
	else:  # 其他情况下
		_file_menu.open_for_blank(_current_folder_uid, where)  # 菜单是新建 ▸、粘贴


## 玩家点了"返回上一层"按钮（按钮发出 pressed）时调用这个功能：我们从走过的路上去掉最后一层，回到它外面那一层，再重新列一次。
func _on_up_button_pressed() -> void:
	if _path.is_empty():  # 如果已经在根目录（一层都没进），没有上一层可以回
		return  # 我们什么都不做；平时按钮在根目录是灰的，点不到这里
	_path.pop_back()  # 首先我们把走过的路最后那一层去掉，也就是现在所在的这一层
	_current_folder_uid = _device_uid if _path.is_empty() else _path.back()["uid"]  # 然后把"现在显示的文件夹"改成剩下的最后一层；一层都不剩了，就是根目录（设备编号）
	refresh_entries()  # 最后重新列一次，玩家就回到了外面那一层


## refresh_entries() 每次列完调用这个功能：我们让工具栏跟上现在的位置。在根目录时"返回上一层"变灰，路径栏写出从此电脑走到这里的每一层；垃圾桶窗口只写"垃圾桶"。
func _update_toolbar() -> void:
	if _showing_trash:  # 如果这是垃圾桶窗口
		_up_button.disabled = true  # 垃圾桶没有上一层，按钮变灰
		_path_label.text = tr(TRASH_NAME_KEY)  # 路径栏只写"垃圾桶"
		return  # 结束
	_up_button.disabled = _path.is_empty()  # 首先，如果走过的路是空的（在根目录），按钮就变灰点不了；进了任何一层，它就亮起来
	var names: Array[String] = [tr(ROOT_NAME_KEY)]  # 然后我们开始拼路径：第一段永远是根目录，翻译成"此电脑"
	for folder: Dictionary in _path:  # 再把走过的每一层按先后一个一个拿出来
		names.append(tr(folder["name"]))  # 把它翻译过的名字接在后面（"FOLDER_DESKTOP" 变成"桌面"，玩家起的名字原样显示）
	_path_label.text = PATH_SEPARATOR.join(names)  # 最后用斜杠把每一段连成一行，放进路径栏，比如"此电脑 / 测试文件夹 / 第二层"；玩家在工具栏上看到的就是它


## refresh_entries() 加每一行之前调用这个功能：我们按这一项是什么，交回它该用的图标。盘分平板、电脑、U 盘；文件看软件说明。
func _get_icon_for(entry: Dictionary) -> Texture2D:
	match entry["kind"]:  # 我们看这一项是哪一种
		KIND_DRIVE:  # 如果是盘
			match entry["drive_type"]:  # 再看是哪一种盘
				DRIVE_COMPUTER:  # 基地电脑的盘
					return computer_drive_icon  # 交回电脑硬盘的图标
				DRIVE_REMOVABLE:  # U 盘、光碟
					return removable_drive_icon  # 交回 U 盘的图标
				_:  # 其他的盘
					return drive_icon  # 交回普通盘的图标
		KIND_FOLDER:  # 如果是文件夹
			return folder_icon  # 交回文件夹的图标
		_:  # 其他情况（文件，或者以后新加、窗口还不认识的种类）
			return _get_file_icon(entry)  # 按软件说明找文件的图标


## _get_icon_for() 遇到文件时调用这个功能：先在软件说明里找它的图标（软件本身、它管的文档、只读带锁），找不到就用通用文件图标。
func _get_file_icon(entry: Dictionary) -> Texture2D:
	var icon := AppInfo.find_icon(entry, _app_infos)  # 首先请工具箱里的软件说明帮忙找；桌面用的也是同一个功能，两边的图标一样
	return icon if icon != null else file_icon  # 找到了就用它，没找到就用通用文件图标
