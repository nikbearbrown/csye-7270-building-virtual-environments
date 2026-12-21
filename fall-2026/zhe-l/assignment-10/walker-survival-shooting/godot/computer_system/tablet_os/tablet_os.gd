# ============================================================
# 类声明：继承自谁、整个脚本是做什么的
# ============================================================
extends Control  # 平板系统的根节点 TabletOS 是一个铺满屏幕的 Control
## 平板系统：把桌面图标和打开的软件组合起来显示。
## 软件自己不去找后台（项目规则 7b），由平板系统打开它们时告诉它们"显示哪台平板、去哪里拿数据"。
## 桌面图标也不知道自己会打开什么，它只喊"我被双击了"，由平板系统决定打开哪个软件。
## 此电脑里双击文件也一样：此电脑只喊"想打开这个文件"，平板系统问后台用哪个软件打开，再开出那个软件的窗口（现在认得思路本和背包）。
## 桌面显示桌面文件夹里的东西（"此电脑"、垃圾桶两个图标固定在最前面），双击打开、右键弹出文件右键菜单；垃圾桶有东西时换成"有东西"的图。
## "此电脑"图标右键是"打开"，垃圾桶图标右键是"打开""清空垃圾桶"（用户 2026-12-07 定）。剪切了还没粘贴的桌面图标画成半透明（用户 2026-12-05 定）。
## 桌面背景是 Desktop/Wallpaper 这张图（铺满桌面），在检查器里换图就行；它下面的 Background 纯色只在没放图时露出来。用哪张图【待填】（用户 2026-12-09 说纯色不好看）。

# ============================================================
# 常量：定义一次永远不变的值
# ============================================================
const MAX_OPEN_WINDOWS := 15  # 平板上同时最多开几个窗口（GDD 5.2"多开"）；开满了再打开就不开了
const MOME_APP_ID := &"MOME_APP"  # 思路本的软件 id（物品 ID 表）；后台说"用它打开"时，我们开思路本窗口
const BAGPACK_APP_ID := &"BAGPACK_APP"  # 背包软件的 id（物品 ID 表，平板系统自带）；后台说"用它打开"时，我们开背包窗口
const BAGPACK_TITLE_KEY := "BAGPACK_APP_NAME"  # 背包任务栏按钮上写的字：物品表里软件名的翻译键（转换脚本写在 file_text.csv），按钮显示时自动翻成"背包"
const LOCKE_APP_ID := &"LOCKE_UNLOCK_APP"  # 洛克的软件 id（物品 ID 表）；后台说"用它打开"时，我们开洛克窗口
const LOCKE_TITLE_KEY := "LOCKE_UNLOCK_APP_NAME"  # 洛克任务栏按钮上写的字：物品表里软件名的翻译键（转换脚本写在 file_text.csv），按钮显示时自动翻成"洛克解密系统"
const NO_FILE := 0  # "没有文件"用 0 表示：交给 _open_mome_window() 时表示开一份还没保存的新备忘录；交给 _open_this_pc_window() 时表示从根目录打开
const KIND_FILE := "file"  # 和后台约好的种类文字：文件（桌面上双击它就打开）
const FIXED_DESKTOP_ICONS := 2  # 桌面上固定在最前面的图标有几个："此电脑"和垃圾桶；桌面文件夹里的东西从第 3 格开始排
const THIS_PC_SLOT := 0  # "此电脑"图标固定在第几格（从 0 数）
const TRASH_SLOT := 1  # 垃圾桶图标固定在第几格

# ============================================================
# 导出变量（@export）：显示在检查器里、可以直接换的东西
# ============================================================
@export var this_pc_window_scene: PackedScene  # 此电脑窗口的场景文件（this_pc_window.tscn）；每打开一次此电脑，我们就照着它新造一个窗口
@export var mome_window_scene: PackedScene  # 思路本窗口的场景文件（mome_window.tscn）；每打开一份备忘录（或者一份新备忘录），我们就照着它新造一个窗口
@export var inventory_window_scene: PackedScene  # 背包窗口的场景文件（inventory_window.tscn）；背包只开一个，已经开着就切过去
@export var locke_window_scene: PackedScene  # 洛克窗口的场景文件（locke_window.tscn）；洛克只开一个，已经开着就切过去
@export var desktop_icon_scene: PackedScene  # 桌面图标的场景文件（desktop_icon.tscn）；桌面文件夹里每有一样东西，我们就照着它造一个图标
@export var app_infos: Array = []  # 软件说明名单（每个软件文件夹里的 AppInfo，现在有思路本、背包和洛克的）；我们交给此电脑和桌面的右键菜单，用来挑图标、列"新建 ▸"
@export var desktop_folder_icon: Texture2D  # 桌面上文件夹用的图
@export var desktop_file_icon: Texture2D  # 桌面上文件用的图：软件说明里找不到图标时用它
@export var trash_empty_icon: Texture2D  # 垃圾桶空着时的图
@export var trash_full_icon: Texture2D  # 垃圾桶里有东西时的图
@export var desktop_icon_origin := Vector2(16, 16)  # 桌面第一格图标的左上角在哪
@export var desktop_cell_size := Vector2(104, 128)  # 桌面上每一格图标占多大；名字最多两行、再长就是省略号，两行时图标本身是 96 × 119，我们再留一点空，名字才不会压到下一个图标；图标从上往下排，一列排满再排下一列
@export_range(0.0, 1.0) var cut_icon_alpha := 0.5  # 剪切了还没粘贴的桌面图标画得多透明：1 是不透明，0 是看不见；和此电脑窗口里的一样
@export var active_button_color := Color(0.0, 0.05, 0.15)  # 正在用的窗口，它的任务栏按钮涂成这个颜色（比任务栏的蓝更深）；觉得看不清可以在检查器里换，比如换成红色

# ============================================================
# 成员变量：脚本自己记着的状态
# ============================================================
var _taskbar_button_of: Dictionary[Control, Button] = {}  # 每个开着的窗口对应任务栏上哪个按钮；打开窗口时记进来，关窗口时划掉，涂颜色时靠它从窗口找到按钮
var _inventory_source: Object  # 背包的数据入口：宿主（玩家那边）用 set_inventory_source() 交进来，我们开背包窗口时原样交给背包；没交进来时是 null，背包只显示空的三栏
var _lock_source: Node  # 洛克的数据入口：宿主（玩家那边）用 set_lock_source() 交进来，我们开洛克窗口时原样交给洛克；没交进来时是 null，洛克只显示空的搜索列表
var _active_button_style: StyleBoxFlat  # "正在用"的按钮背景；_ready() 里按 active_button_color 做一次，之后谁在最上面就借给谁的按钮

# ============================================================
# 节点引用（@onready）：场景里会用到的子节点
# ============================================================
@onready var _this_pc_icon: DesktopIcon = $Desktop/ThisPCIcon  # 桌面上的"此电脑"图标；玩家双击它就新开一个此电脑窗口
@onready var _trash_icon: DesktopIcon = $Desktop/TrashIcon  # 桌面上的垃圾桶图标；玩家双击它就开一个垃圾桶窗口，里面有东西时换成"有东西"的图
@onready var _desktop: Control = $Desktop  # 桌面本身；玩家右键它的空白处，我们打开"新建 ▸ / 粘贴"菜单
@onready var _desktop_files: Control = $Desktop/DesktopFiles  # 放桌面文件夹里那些东西的图标的地方；_refresh_desktop() 每次重新摆
@onready var _desktop_file_menu: FileMenu = $Desktop/DesktopFileMenu  # 桌面用的文件右键菜单（和此电脑窗口里的是同一种）；它是桌面的最后一个孩子、铺满桌面，改名面板就盖在桌面上
@onready var _window_layer: Control = $WindowLayer  # 窗口层：所有打开的窗口都放在这里；它夹在桌面和任务栏中间，所以窗口盖住桌面、但盖不住任务栏
@onready var _taskbar: ColorRect = $Taskbar  # 屏幕底部的任务栏；窗口层的底边要对齐它的顶边
@onready var _taskbar_buttons: HBoxContainer = $Taskbar/Row/TaskbarButtons  # 任务栏里的一排窗口按钮；每打开一个窗口，我们就往这里放一个按钮，它会自动从左往右排好，占满"显示桌面"左边的地方
@onready var _show_desktop_button: Button = $Taskbar/Row/ShowDesktopButton  # 任务栏最右边的"显示桌面"按钮；玩家点它，我们就把所有窗口都最小化
@onready var _window_limit_dialog: AcceptDialog = $WindowLimitDialog  # "窗口太多了"的提示框；平时藏着，开满 15 个还要再开时我们把它弹出来
@onready var _no_app_dialog: AcceptDialog = $NoAppDialog  # "没有可以打开它的软件"的提示框（第 11 步）；平时藏着，双击一个这台平板打不开的文件时我们把它弹出来

# ============================================================
# 引擎回调：Godot 在特定时机自动调用的函数（相当于程序入口，GDScript 没有 main）
# ============================================================
## Godot 在平板系统和它的子节点都准备好以后调用一次：我们把窗口层的底边对齐任务栏，做好"正在用"的按钮背景，再开始听"此电脑"图标有没有被双击、"显示桌面"按钮有没有被点。
func _ready() -> void:
	_window_layer.offset_bottom = _taskbar.offset_top  # 首先让窗口层的底边往上收，收到任务栏的顶边为止；任务栏高度只在任务栏上填一次，这里跟着它走
	_active_button_style = StyleBoxFlat.new()  # 然后新做一块按钮背景，专门给"正在用"的那个按钮
	_active_button_style.bg_color = active_button_color  # 把它涂成检查器里填的颜色；之后 _update_active_button() 把它借给最上面那个窗口的按钮
	_this_pc_icon.activated.connect(_on_this_pc_icon_activated)  # 然后告诉图标：一被双击，就叫我们的 _on_this_pc_icon_activated()
	_trash_icon.activated.connect(_on_trash_icon_activated)  # 垃圾桶图标一被双击，就叫我们的 _on_trash_icon_activated()
	_this_pc_icon.context_requested.connect(_desktop_file_menu.open_for_this_pc_icon)  # "此电脑"图标一被右键，就请桌面的右键菜单在鼠标处列出"打开"
	_trash_icon.context_requested.connect(_desktop_file_menu.open_for_trash_icon)  # 垃圾桶图标一被右键，就请右键菜单列出"打开""清空垃圾桶"
	_desktop_file_menu.open_requested.connect(_on_desktop_menu_open_requested)  # 右键菜单里点了"打开"，就叫我们的 _on_desktop_menu_open_requested()，由我们开窗口
	_show_desktop_button.pressed.connect(_on_show_desktop_button_pressed)  # 再告诉"显示桌面"按钮：一被点，就叫我们的 _on_show_desktop_button_pressed()
	_desktop.gui_input.connect(_on_desktop_gui_input)  # 桌面空白处有鼠标动作，就叫我们的 _on_desktop_gui_input()；我们从里面找右键
	_desktop_file_menu.setup(FileService.get_test_tablet_uid(), FileService, app_infos, _this_pc_icon.name_key)  # 把平板、后台、软件说明交给桌面的右键菜单（临时：先用测试平板）
	FileService.entries_changed.connect(_on_entries_changed)  # 后台说哪个文件夹变了，就叫我们的 _on_entries_changed()，桌面和垃圾桶图标跟着变
	FileService.drives_changed.connect(_on_drives_changed)  # 后台说连着的盘变了（电脑连上、断开），垃圾桶里能看到的东西也会变
	FileService.clipboard_changed.connect(_on_clipboard_changed)  # 后台说剪贴板换了东西，就叫我们的 _on_clipboard_changed()，剪切了的桌面图标变成半透明（或者变回来）
	_refresh_desktop.call_deferred()  # 最后摆一次桌面上的图标；留到这一帧稍后再摆，那时平板系统已经量好了自己有多大

# ============================================================
# 功能函数：给别人调用，或者由本脚本内部调用的函数
# ============================================================
## 玩家双击桌面上的"此电脑"图标时（图标发出 activated）调用这个功能：我们开一个此电脑窗口，从根目录开始。
## 此电脑是文件管理器，允许多开（GDD 5.2），所以每双击一次就新造一个。
func _on_this_pc_icon_activated() -> void:
	_open_this_pc_window(NO_FILE, false)  # 我们交给 _open_this_pc_window()：从根目录打开，不是垃圾桶


## 玩家双击桌面上的垃圾桶图标时（图标发出 activated）调用这个功能：我们开一个此电脑窗口，打开成垃圾桶。
func _on_trash_icon_activated() -> void:
	_open_this_pc_window(NO_FILE, true)  # 我们交给 _open_this_pc_window()：打开成垃圾桶


## 玩家在"此电脑"或垃圾桶图标的右键菜单里点了"打开"（菜单发出 open_requested）时调用这个功能：和双击那个图标一样。
func _on_desktop_menu_open_requested(target: String) -> void:
	_open_this_pc_window(NO_FILE, target == FileMenu.OPEN_TRASH)  # 是垃圾桶就打开成垃圾桶，否则从根目录打开此电脑


## 双击"此电脑"、垃圾桶、桌面上的文件夹时调用这个功能：新造一个此电脑窗口，放进窗口层、铺满它，再打开它。
## folder_uid 是 NO_FILE 时从根目录打开，否则一打开就在那个文件夹里；show_trash 是 true 时打开成垃圾桶。任务栏按钮写"此电脑"或"垃圾桶"。
func _open_this_pc_window(folder_uid: int, show_trash: bool) -> void:
	if not _can_open_window():  # 首先问一下还能不能再开窗口；如果已经开满了
		_window_limit_dialog.popup_centered()  # 我们在屏幕正中间弹出"窗口太多了，请先关闭一些"，玩家点"OK"它就自己收起来
		return  # 然后什么都不造，直接结束
	var window: ThisPCWindow = this_pc_window_scene.instantiate()  # 还能开的话，我们照着窗口的场景文件新造一个窗口；这时它还不在场景树里，玩家看不到
	_window_layer.add_child(window)  # 然后把它放进窗口层；放进去的这一刻 Godot 会调用它的 _ready()，它才找得到自己的列表和按钮
	window.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)  # 再让它铺满整个窗口层（也就是任务栏以上的整块区域）；所有窗口都固定这么大（GDD 5.2）
	window.minimize_requested.connect(_on_window_minimize_requested.bind(window))  # 把我们的 _on_window_minimize_requested 写进这个窗口的"我要最小化"名单，并附上这个窗口本身，这样被调用时我们知道该藏哪一个
	window.file_open_requested.connect(_on_file_open_requested)  # 再把 _on_file_open_requested 写进它的"想打开文件"名单；玩家在这个窗口里双击文件时，我们来决定用哪个软件打开
	var tablet_uid: int = FileService.get_test_tablet_uid()  # 临时：现在还没有"玩家拿到自己的平板"，我们先用后台开局内容里那台测试平板；以后改成由玩家把自己平板的编号交给平板系统
	if show_trash:  # 如果要打开成垃圾桶
		window.open_trash(tablet_uid, FileService, app_infos)  # 窗口列出这台平板能看到的垃圾桶里的东西
	elif folder_uid != NO_FILE:  # 如果要从某个文件夹打开
		window.open_folder(tablet_uid, FileService, folder_uid, app_infos)  # 窗口一打开就在那个文件夹里
	else:  # 其他情况下
		window.open(tablet_uid, FileService, app_infos)  # 窗口列出这台平板的根目录
	var button := _add_taskbar_button(_trash_icon.name_key if show_trash else _this_pc_icon.name_key, window)  # 然后在任务栏上给这个窗口放一个按钮，名字和桌面图标下面写的一样（此电脑或垃圾桶）；我们把造好的按钮拿回来，关窗口时要用
	window.close_requested.connect(_on_window_close_requested.bind(window, button))  # 再把 _on_window_close_requested 写进这个窗口的"我要关闭"名单，附上窗口和它的任务栏按钮，这样关的时候我们知道要删哪两个
	_update_active_button()  # 最后重新看一遍谁在最上面：新窗口刚放在最后，所以它的按钮变深，原来那个恢复


## 一开始、后台说东西变了、盘连上或断开时调用这个功能：我们把桌面文件夹里的东西重新摆成图标，再看垃圾桶该用哪张图。
## 图标从上往下排，一列排满再排下一列；前两格是"此电脑"和垃圾桶。排不下的藏起来，到此电脑的"桌面"文件夹里还能看到（用户 2026-12-07 定）。剪切了还没粘贴的画成半透明。
func _refresh_desktop() -> void:
	_this_pc_icon.position = _desktop_slot_position(THIS_PC_SLOT)  # 首先把"此电脑"放回第一格；每一格的大小在检查器里改了，它也跟着走
	_trash_icon.position = _desktop_slot_position(TRASH_SLOT)  # 垃圾桶放回第二格
	for old_icon in _desktop_files.get_children():  # 然后把上一次摆的图标一个一个拿出来
		old_icon.queue_free()  # 拿掉
	var tablet_uid: int = FileService.get_test_tablet_uid()  # 临时：先用测试平板
	var entries: Array[Dictionary] = FileService.get_folder_entries(tablet_uid, FileService.get_desktop_uid(tablet_uid))  # 然后问后台：桌面文件夹里有什么
	var cut_uids := _cut_uids(tablet_uid)  # 再问后台的剪贴板：哪些东西是剪切了还没粘贴的
	for index in entries.size():  # 再把每一样东西按先后拿出来
		var entry := entries[index]  # 这一样
		var icon: DesktopIcon = desktop_icon_scene.instantiate()  # 照着桌面图标的场景造一个图标
		_desktop_files.add_child(icon)  # 放进桌面（这一刻它的 _ready() 跑完，图和名字的位置都找好了）
		icon.position = _desktop_slot_position(FIXED_DESKTOP_ICONS + index)  # 放到第几格：前两格是"此电脑"和垃圾桶
		icon.visible = _desktop_slot_fits(FIXED_DESKTOP_ICONS + index)  # 这一格超出桌面就先藏起来
		icon.show_entry(_desktop_icon_texture(entry), tr(entry["name"]) + entry["extension"])  # 换上它的图和名字（名字翻好、接上后缀，例如"介绍.mome"）
		if cut_uids.has(entry["uid"]):  # 如果它是剪切了还没粘贴的
			icon.modulate.a = cut_icon_alpha  # 整个图标（图和名字）画成半透明
		icon.activated.connect(_on_desktop_entry_activated.bind(entry))  # 双击它：叫 _on_desktop_entry_activated()，附上它是哪一样
		icon.context_requested.connect(_on_desktop_entry_context.bind(entry))  # 右键它：叫 _on_desktop_entry_context()，附上它是哪一样
	var trash_is_empty: bool = FileService.get_trash_entries(tablet_uid).is_empty()  # 最后问后台：这台平板能看到的垃圾桶里有没有东西
	_trash_icon.set_icon_texture(trash_empty_icon if trash_is_empty else trash_full_icon)  # 空着用"空的"图，有东西用"有东西"的图


## _refresh_desktop() 调用这个功能：交回剪切了还没粘贴的那些东西的编号；剪贴板里是复制来的、文字、空的，就交回空的。
func _cut_uids(tablet_uid: int) -> Array:
	var clipboard: Dictionary = FileService.get_clipboard(tablet_uid)  # 首先拿到这台平板剪贴板的抄本
	if clipboard.get("kind", "") != FileService.CLIPBOARD_FILES or not clipboard.get("cut", false):  # 如果里面不是文件，或者不是剪切来的
		return []  # 没有半透明的东西
	return clipboard["uids"]  # 其他情况下交回这些编号


## _refresh_desktop() 摆每个图标时调用这个功能：交回第几格（从 0 数）的左上角。格子从上往下排，一列排满再排下一列（像 Windows）。
func _desktop_slot_position(slot: int) -> Vector2:
	var rows := _desktop_rows()  # 首先算一列能放几格
	return desktop_icon_origin + Vector2(slot / rows * desktop_cell_size.x, slot % rows * desktop_cell_size.y)  # 第几列 = 格子数 ÷ 每列几格，第几行 = 余数；再乘上每格的大小


## _refresh_desktop() 调用这个功能：第几格还在桌面里（没超出右边）。
func _desktop_slot_fits(slot: int) -> bool:
	var columns := maxi(1, int((size.x - desktop_icon_origin.x) / desktop_cell_size.x))  # 桌面一行能放几列
	return slot < _desktop_rows() * columns  # 格子数小于"每列几格 × 几列"就放得下


## _desktop_slot_position()、_desktop_slot_fits() 调用这个功能：桌面一列能放几格（任务栏上面那一块的高度 ÷ 每格的高）。
func _desktop_rows() -> int:
	return maxi(1, int((size.y + _taskbar.offset_top - desktop_icon_origin.y) / desktop_cell_size.y))  # 任务栏的 offset_top 是负的（-64），加上去就是任务栏以上的高度；至少放一格


## _refresh_desktop() 调用这个功能：桌面上这一样东西用什么图。文件先找软件说明（软件本身、它管的文档），找不到用通用文件图；文件夹用文件夹的图。
func _desktop_icon_texture(entry: Dictionary) -> Texture2D:
	if entry["kind"] != KIND_FILE:  # 如果它不是文件（是文件夹）
		return desktop_folder_icon  # 用文件夹的图
	var icon := AppInfo.find_icon(entry, app_infos)  # 其他情况下，请软件说明帮忙找（和此电脑用的是同一个功能）
	return icon if icon != null else desktop_file_icon  # 找到就用它，找不到用通用文件图


## 玩家双击桌面上的一样东西时调用这个功能：文件就打开它（和在此电脑里双击一样）；文件夹就开一个此电脑窗口，一打开就在这个文件夹里。
func _on_desktop_entry_activated(entry: Dictionary) -> void:
	if entry["kind"] == KIND_FILE:  # 如果是文件
		_on_file_open_requested(entry["uid"])  # 我们走打开文件的那一套：问后台能不能打开、用哪个软件
	else:  # 其他情况下（文件夹）
		_open_this_pc_window(entry["uid"], false)  # 开一个此电脑窗口，从这个文件夹开始


## 玩家右键桌面上的一样东西时调用这个功能（图标发出 context_requested）：我们在鼠标处打开文件右键菜单，和此电脑里右键是同一种菜单。
func _on_desktop_entry_context(at_position: Vector2, entry: Dictionary) -> void:
	var tablet_uid: int = FileService.get_test_tablet_uid()  # 临时：先用测试平板
	_desktop_file_menu.open_for_entry(entry, FileService.get_desktop_uid(tablet_uid), at_position)  # 菜单：剪切、复制、重命名、删除、属性（文件夹上还有粘贴）


## 桌面空白处有鼠标动作时调用这个功能（_ready() 里接好的）：我们只管右键按下，在鼠标处打开"新建 ▸ / 粘贴"菜单，新建、粘贴的东西放进桌面文件夹。
func _on_desktop_gui_input(event: InputEvent) -> void:
	var mouse := event as InputEventMouseButton  # 首先看它是不是鼠标按键
	if mouse == null or not mouse.pressed or mouse.button_index != MOUSE_BUTTON_RIGHT:  # 如果不是右键按下
		return  # 我们什么都不做
	var tablet_uid: int = FileService.get_test_tablet_uid()  # 临时：先用测试平板
	_desktop_file_menu.open_for_blank(FileService.get_desktop_uid(tablet_uid), mouse.global_position)  # 在鼠标处打开空白处的菜单


## 后台发出 entries_changed 时调用这个功能（新建、粘贴、改名、删除、还原以后）：我们重新摆一次桌面，垃圾桶的图也跟着变。
func _on_entries_changed(_folder_uid: int) -> void:
	_refresh_desktop()  # 桌面不多，每次都整个重新摆，简单不出错


## 后台发出 clipboard_changed 时调用这个功能（复制、剪切、剪切来的东西粘贴完）：我们重新摆一次桌面，剪切了的图标变成半透明，或者变回来。
func _on_clipboard_changed(_device_uid: int) -> void:
	_refresh_desktop()  # 桌面不多，整个重新摆


## 后台发出 drives_changed 时调用这个功能（电脑连上、断开）：垃圾桶里能看到的东西变了，我们重新摆一次桌面。
func _on_drives_changed(_device_uid: int) -> void:
	_refresh_desktop()  # 重新摆一次，垃圾桶的图也跟着变


## 玩家在某个此电脑窗口里双击了一个文件（那个窗口发出 file_open_requested）时调用这个功能：我们问后台用哪个软件打开，再交给那个软件。
## 先问后台这台平板现在能不能打开它（第 11 步：要用的软件装在平板上，或者装在连着的电脑上）；打不开就弹出"没有可以打开它的软件"。
## 现在认得两个软件：背包（双击背包，开背包窗口，已经开着就切过去）；思路本（双击备忘录，打开它，已经开着就切过去；双击思路本本身，开一份空白的新备忘录）。
func _on_file_open_requested(file_uid: int) -> void:
	var tablet_uid: int = FileService.get_test_tablet_uid()  # 临时：先用测试平板；以后换成玩家自己那台平板的编号
	if not FileService.can_open_file(tablet_uid, file_uid):  # 首先问后台：这台平板现在能不能打开它；如果不能（没有对应的软件、软件只在 U 盘里、电脑没连上……）
		_no_app_dialog.popup_centered()  # 我们在屏幕正中间弹出"没有可以打开它的软件"，玩家点"确定"它就自己收起来
		return  # 然后什么都不开
	var app_id: StringName = FileService.get_open_with(tablet_uid, file_uid)  # 能打开的话，我们再问后台：用哪个软件打开
	if app_id == BAGPACK_APP_ID:  # 如果是背包（双击的就是背包这个软件本身：桌面上那份、软件文件夹里那份、复制出来的都一样）
		_open_inventory_window()  # 我们开背包窗口（已经开着就切过去）
		return  # 然后结束
	if app_id == LOCKE_APP_ID:  # 如果是洛克（双击的就是洛克这个软件本身）
		_open_locke_window()  # 我们开洛克窗口（已经开着就切过去）
		return  # 然后结束
	if app_id != MOME_APP_ID:  # 如果用的也不是思路本（以后才有的软件，平板系统还不认得它的窗口）
		return  # 我们什么都不做
	if FileService.get_document(tablet_uid, file_uid).is_empty():  # 然后看它是不是一份文档；不是文档却由思路本打开，说明双击的就是思路本这个软件本身
		_open_mome_window(NO_FILE)  # 我们开一份空白的新备忘录，和点"新建"一样（用户 2026-11-27 定）
		return  # 然后结束
	var opened := _find_mome_window_showing(file_uid)  # 其他情况下是一份备忘录：我们先找找有没有思路本窗口已经开着它
	if opened != null:  # 如果有
		_bring_to_front(opened)  # 我们不开第二个，把那个窗口拿到最前面（用户 2026-11-27 定）
	else:  # 其他情况下（还没开着）
		_open_mome_window(file_uid)  # 我们新开一个思路本窗口显示它


## _on_file_open_requested() 打开一份备忘录之前调用这个功能：在开着的窗口里找正在显示这份文件的思路本窗口，找不到交回 null。
## 还没保存过的新备忘录（文件编号 0）不会被找到，因为要找的一定是一份已经存在的文件。
func _find_mome_window_showing(file_uid: int) -> MomeWindow:
	for window in _taskbar_button_of:  # 我们把每个开着的窗口一个一个拿出来（最小化的也在里面）
		var mome := window as MomeWindow  # 先看它是不是思路本窗口；不是的话 mome 是 null
		if mome != null and mome.get_file_uid() == file_uid:  # 如果它是思路本窗口，而且开着的正是这份文件
			return mome  # 交回它
	return null  # 都看完了也没有


## _on_file_open_requested() 要开思路本时、玩家在思路本里点"新建"时（_on_mome_new_requested()）调用这个功能：新造一个思路本窗口，放进窗口层铺满，打开文件（file_uid 是 NO_FILE 时开一份空白的新备忘录），再在任务栏放一个写着文件名的按钮。
func _open_mome_window(file_uid: int) -> void:
	if not _can_open_window():  # 首先问一下还能不能再开窗口；如果已经开满了
		_window_limit_dialog.popup_centered()  # 我们弹出"窗口太多了"
		return  # 然后什么都不造
	var window: MomeWindow = mome_window_scene.instantiate()  # 还能开的话，我们照着思路本窗口的场景新造一个窗口
	_window_layer.add_child(window)  # 然后把它放进窗口层；这一刻它的 _ready() 跑完，按钮和文字框都找好了
	window.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)  # 再让它铺满窗口层，和别的窗口一样大
	window.minimize_requested.connect(_on_window_minimize_requested.bind(window))  # 登记：它喊"我要最小化"时叫我们，并附上它自己
	var tablet_uid: int = FileService.get_test_tablet_uid()  # 临时：先用测试平板
	if file_uid == NO_FILE:  # 如果要开的是一份新备忘录
		window.open_new(tablet_uid, FileService)  # 我们让它显示空白的新备忘录；第一次保存时它会请后台在 home/new_file 里建出文件
	else:  # 其他情况下
		window.open(tablet_uid, FileService, file_uid)  # 我们让它从后台拿这份文件显示出来
	var button := _add_taskbar_button(window.get_document_name(), window)  # 然后在任务栏放一个按钮，写着窗口告诉我们的文件名（不带后缀，例如"介绍"）
	button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED  # 文件名已经翻译好了（玩家起的名字本来就不用翻译），按钮不要再拿它去查翻译表
	window.name_changed.connect(_on_window_name_changed.bind(button))  # 登记：它的名字变了（新备忘录第一次保存后）就叫我们，附上它的按钮，我们改按钮上的字
	window.new_requested.connect(_on_mome_new_requested)  # 登记：玩家在它里面点了"新建"就叫我们，我们再开一个新窗口
	window.close_requested.connect(_on_window_close_requested.bind(window, button))  # 登记：它确定要关时（已经问过要不要保存）叫我们，附上窗口和按钮
	_update_active_button()  # 最后重新涂颜色：新窗口在最上面，它的按钮变深


## 玩家在某个思路本窗口里点了"新建"（那个窗口发出 new_requested）时调用这个功能：我们再开一个思路本窗口，里面是一份空白的新备忘录。
## 原来的窗口不动；新窗口放在最上面，任务栏多一个"新建备忘录"按钮。开满 15 个时和别的窗口一样弹出提示。
func _on_mome_new_requested() -> void:
	_open_mome_window(NO_FILE)  # 我们交给 _open_mome_window()，文件编号给 NO_FILE，它就开一份新备忘录


## 思路本窗口的名字变了（它发出 name_changed）时调用这个功能：我们把它在任务栏上的按钮改成新名字。
func _on_window_name_changed(document_name: String, button: Button) -> void:
	button.text = document_name  # 我们把按钮上的字换成新名字，例如"新建备忘录 (2)"


## 每次要打开新窗口之前，我们先调用这个功能问一句：还能不能再开？
## 窗口层里有几个子节点，就是开着几个窗口（最小化的也算，它们只是藏起来了）。以后别的软件、打开的文件也都先问它。
func _can_open_window() -> bool:
	return _window_layer.get_child_count() < MAX_OPEN_WINDOWS  # 如果开着的窗口还不到 15 个，我们回答"能"；到了 15 个就回答"不能"


## _on_file_open_requested() 发现要用背包打开时调用这个功能：背包只开一个（用户定的窗口规矩：只有文件管理器和打开的文件能多开），已经开着就拿到最前面；
## 没开着就新造一个背包窗口，放进窗口层铺满，再在任务栏放一个写着"背包"的按钮。
func _open_inventory_window() -> void:
	for window in _taskbar_button_of:  # 首先我们把每个开着的窗口一个一个拿出来（最小化的也在里面）
		if window is InventoryWindow:  # 如果已经有一个背包窗口
			_bring_to_front(window)  # 我们不开第二个，把它拿到最前面
			return  # 然后结束
	if not _can_open_window():  # 然后问一下还能不能再开窗口；如果已经开满了
		_window_limit_dialog.popup_centered()  # 我们弹出"窗口太多了"
		return  # 然后什么都不造
	var window: InventoryWindow = inventory_window_scene.instantiate()  # 还能开的话，我们照着背包窗口的场景新造一个窗口
	_window_layer.add_child(window)  # 然后把它放进窗口层；这一刻它的 _ready() 跑完，— 和 × 按钮都接好了
	window.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)  # 再让它铺满窗口层，和别的窗口一样大
	if _inventory_source != null:  # 如果宿主交过数据入口，
		window.open(_inventory_source)  # 我们交给背包；它马上问身上、地上有什么，画出三栏
	window.minimize_requested.connect(_on_window_minimize_requested.bind(window))  # 登记：它喊"我要最小化"时叫我们，并附上它自己
	var button := _add_taskbar_button(BAGPACK_TITLE_KEY, window)  # 然后在任务栏放一个按钮，写着软件名的翻译键，按钮显示时翻成"背包"
	window.close_requested.connect(_on_window_close_requested.bind(window, button))  # 登记：它喊"我要关闭"时叫我们，附上窗口和按钮
	_update_active_button()  # 最后重新涂颜色：新窗口在最上面，它的按钮变深


## 宿主（玩家大脑 player_controller.gd 的 _ready()）调用一次：交进背包的数据入口（游戏里是玩家那边的 PlayerInventorySource）。
## 我们自己不看它，只记着；以后开背包窗口时原样交给背包。平板系统不知道身上、地上有什么（规则 7c：世界归宿主管）。
func set_inventory_source(inventory_source: Object) -> void:  # 游戏里是节点，调试替身是普通对象，所以写 Object
	_inventory_source = inventory_source  # 记下数据入口；_open_inventory_window() 用它


## 宿主（玩家大脑）在玩家按 F 打开箱子以后调用：打开背包（已经开着就拿到最前面），右栏显示什么由数据入口决定。
func open_inventory() -> void:
	_open_inventory_window()  # 和双击背包走同一条路


## 宿主（玩家大脑 player_controller.gd 的 _ready()）调用一次：交进洛克的数据入口（游戏里是玩家那边的 LockeLockSource）。
## 我们自己不看它，只记着；以后开洛克窗口时原样交给洛克。平板系统不知道世界里有哪些锁（规则 7c：世界归宿主管）。
func set_lock_source(lock_source: Node) -> void:
	_lock_source = lock_source  # 记下数据入口；_open_locke_window() 用它


## _on_file_open_requested() 发现要用洛克打开时调用这个功能：洛克只开一个（用户定的窗口规矩：只有文件管理器和打开的文件能多开），已经开着就拿到最前面；
## 没开着就新造一个洛克窗口，放进窗口层铺满，交给它数据入口，再在任务栏放一个写着"洛克解密系统"的按钮。
func _open_locke_window() -> void:
	for window in _taskbar_button_of:  # 首先我们把每个开着的窗口一个一个拿出来（最小化的也在里面）
		if window is LockeWindow:  # 如果已经有一个洛克窗口
			_bring_to_front(window)  # 我们不开第二个，把它拿到最前面；正在解的锁接着解
			return  # 然后结束
	if not _can_open_window():  # 然后问一下还能不能再开窗口；如果已经开满了
		_window_limit_dialog.popup_centered()  # 我们弹出"窗口太多了"
		return  # 然后什么都不造
	var window: LockeWindow = locke_window_scene.instantiate()  # 还能开的话，我们照着洛克窗口的场景新造一个窗口
	_window_layer.add_child(window)  # 然后把它放进窗口层；这一刻它和里面的洛克外壳的 _ready() 都跑完，洛克先显示搜索界面
	window.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)  # 再让它铺满窗口层，和别的窗口一样大
	if _lock_source != null:  # 如果宿主交过数据入口
		window.open(_lock_source)  # 我们交给洛克；它马上问附近有哪些锁，列出按钮
	window.minimize_requested.connect(_on_window_minimize_requested.bind(window))  # 登记：它喊"我要最小化"时叫我们，并附上它自己
	var button := _add_taskbar_button(LOCKE_TITLE_KEY, window)  # 然后在任务栏放一个按钮，写着软件名的翻译键，按钮显示时翻成"洛克解密系统"
	window.close_requested.connect(_on_window_close_requested.bind(window, button))  # 登记：它喊"我要关闭"时叫我们，附上窗口和按钮
	_update_active_button()  # 最后重新涂颜色：新窗口在最上面，它的按钮变深


## 我们每打开一个窗口，就调用这个功能：在任务栏的按钮排里新放一个按钮，上面写着这个窗口的名字（此电脑写软件名的翻译键，思路本写文件名）。
## 按钮记着它属于哪个窗口，玩家点它时我们就把那个窗口显示出来。造好的按钮交回给调用的人，关窗口时一起删。
func _add_taskbar_button(name_key: String, window: Control) -> Button:
	var button := Button.new()  # 首先新造一个按钮；这时它还不在场景树里，玩家看不到
	button.text = name_key  # 把软件名字的翻译键写到按钮上；按钮显示时会自动去 ui_text.csv 里查，换成"此电脑"
	button.pressed.connect(_on_taskbar_button_pressed.bind(window))  # 把我们的 _on_taskbar_button_pressed 写进这个按钮的"我被点了"名单，并附上它的窗口，这样被调用时我们知道该显示哪一个
	_taskbar_buttons.add_child(button)  # 然后把它放进任务栏的按钮排；按钮排会把它排在已有按钮的右边
	_taskbar_button_of[window] = button  # 再记下"这个窗口的按钮是它"，涂颜色时要从窗口找到按钮
	return button  # 最后把这个按钮交回去；打开窗口的人会把它和窗口一起绑到"我要关闭"上


## 窗口的前后顺序或者显示/藏起来一有变化，我们就调用这个功能：找出现在最上面的窗口，把它的任务栏按钮涂深，其他按钮恢复原样。
## 由打开窗口、点任务栏按钮、最小化、显示桌面、关闭窗口这五处调用。
func _update_active_button() -> void:
	var active_window: Control = null  # 先假设没有正在用的窗口（比如全都最小化了）
	for window in _window_layer.get_children():  # 我们从最下面的窗口往上一个一个看
		if window.visible and not window.is_queued_for_deletion():  # 如果这个窗口看得见、也不是马上要被删掉的
			active_window = window  # 就先把它当成最上面的；越往后的盖得越上面，所以看完以后留下的就是真正最上面的那个
	for window in _taskbar_button_of:  # 然后把每个开着的窗口和它的按钮一个一个拿出来
		var button := _taskbar_button_of[window]  # 找到这个窗口的任务栏按钮
		if window == active_window:  # 如果它就是正在用的窗口
			button.add_theme_stylebox_override("normal", _active_button_style)  # 我们把按钮平时的背景换成深色那块
		else:  # 其他情况下
			button.remove_theme_stylebox_override("normal")  # 我们把换上去的背景拿掉，按钮恢复成 Godot 默认的样子


## 玩家点了任务栏上某个按钮（按钮发出 pressed）时调用这个功能：我们把这个按钮对应的窗口拿到最前面。
func _on_taskbar_button_pressed(window: Control) -> void:
	_bring_to_front(window)  # 我们交给 _bring_to_front() 去做


## 点任务栏按钮时、双击一份已经开着的备忘录时调用这个功能：我们把这个窗口显示出来，并放到所有窗口的最前面。
func _bring_to_front(window: Control) -> void:
	window.show()  # 首先把窗口显示出来；如果它之前被最小化（藏起来）了，现在就又看得见了
	_window_layer.move_child(window, -1)  # 然后把它挪到窗口层里最后一个位置；后面的子节点画在上面，所以它就盖住了其他窗口
	_update_active_button()  # 最后重新涂颜色：它的按钮变深，原来最上面那个恢复


## 玩家点了某个窗口的 — 按钮（那个窗口发出 minimize_requested）时调用这个功能：我们把那个窗口藏起来。
## 窗口只是看不见了，并没有被删掉，里面的内容都还在；以后点任务栏上它的按钮，我们再把它显示出来。
func _on_window_minimize_requested(window: Control) -> void:
	window.hide()  # 我们把发出请求的那个窗口藏起来，它后面的桌面（或者别的窗口）就露出来了
	_update_active_button()  # 然后重新涂颜色：露出来的下一个窗口变成正在用的；如果后面只剩桌面，就没有按钮变深


## 玩家点了任务栏最右边的"显示桌面"按钮（按钮发出 pressed）时调用这个功能：我们把所有窗口都最小化，露出桌面（GDD 5.2）。
## 窗口都只是藏起来，任务栏上的按钮都还在；点哪个按钮，那个窗口就回来。
func _on_show_desktop_button_pressed() -> void:
	for window in _window_layer.get_children():  # 我们把窗口层里的窗口一个一个拿出来
		window.hide()  # 每个都藏起来，和玩家自己点它的 — 效果一样
	_update_active_button()  # 最后重新涂颜色：现在没有窗口在用，所有按钮都恢复原样


## 玩家点了某个窗口的 × 按钮（那个窗口发出 close_requested）时调用这个功能：我们把那个窗口和它在任务栏上的按钮一起删掉。
## 和最小化不一样，关掉以后窗口就没了；想再看，只能从桌面图标重新打开一个新的。
func _on_window_close_requested(window: Control, button: Button) -> void:
	_taskbar_button_of.erase(window)  # 首先把这个窗口从"窗口对应哪个按钮"的记录里划掉，涂颜色时就不会再管它
	button.queue_free()  # 然后删掉任务栏上的这个按钮；按钮排会自动把右边的按钮往左挪，补上空位
	window.queue_free()  # 再删掉窗口本身；它后面的窗口（或者桌面）就露出来了
	_update_active_button()  # 最后重新涂颜色：露出来的那个窗口变成正在用的
