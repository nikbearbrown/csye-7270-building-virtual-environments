# ============================================================
# 类声明：类名、继承自谁、整个脚本是做什么的
# ============================================================
class_name MomeWindow  # 我们给这个脚本起名 MomeWindow，平板系统以后可以把它当类型，找到它并调用 open()
extends PanelContainer  # 备忘录窗口的外壳是一个 PanelContainer（和此电脑窗口一样），所以脚本也从它继承
## 思路本（备忘录软件，软件 ID MOME_APP）的窗口：一次显示一份 .mome 文档，上面是文字，文字上面还有一层红笔（InkLayer）。
## 它是一个能单独拎出来的软件（项目规则 7b）：它不自己去找后台，只用 open() 交进来的数据入口；
## 游戏里这个入口以后是后台 FileService，单独运行时（debug/thought_pad/ 里的调试场景）是调试用的替身入口 debug_mome_source.gd，窗口自己分不出来。
## 打开的方式有两种：open() 打开一份已有的文件；open_new() 开一份还没有文件的新备忘录，第一次保存时才在这台平板 home 里的 new_file 文件夹建出文件。
## 窗口里的文字只是抄本；要改文件，只能点"保存"向数据入口发请求（save_document() 或第一次的 create_document()，规则第 4、5 条）。只读文档的"保存"是灰的。
## 窗口记着"上一次存好的字"，和文字框里现在的字一比，就知道有没有还没保存的改动；有改动时点 ×，先问"要保存吗？（保存 / 不保存 / 取消）"。
## 点"新建"时窗口不自己开新窗口，只发出 new_requested，由平板系统（或演示场景）再开一个新窗口。
## 平板系统可以问窗口开着哪份文件（get_file_uid()，同一份文件不开第二个窗口）和它叫什么（get_document_name()，写任务栏按钮）；名字变了窗口发出 name_changed。
## 文字框里右键弹出"剪切 / 复制 / 粘贴"（只读文档只有"复制"），用的是数据入口里这台设备的游戏剪贴板，不碰电脑真实的剪贴板。
## 红笔、橡皮两个按钮换手里的工具（再点一次放下），"撤销"退回上一笔（只撤销画画，打字不能撤销）；只读文档这三个按钮都是灰的。红笔层跟着文件一起保存。
## 文件在此电脑里被改名时（数据入口发出 entries_changed），标题和任务栏按钮跟着换成新名字。

# ============================================================
# 常量：定义一次永远不变的值
# ============================================================
const CLIPBOARD_TEXT := "text"  # 剪贴板里放着文字时，数据入口交回的 kind 就是它；这是和后台约好的写法，窗口自己写一份（单独运行时没有后台可以问）
const MENU_CUT := 0  # 右键菜单里"剪切"的编号；玩家点了以后，菜单壳把这个编号交回给我们
const MENU_COPY := 1  # "复制"的编号
const MENU_PASTE := 2  # "粘贴"的编号
const NO_FILE := 0  # "还没有文件"用 0 表示：新备忘录第一次保存之前就是它；数据入口建不成文件时交回的也是 0（真正的编号从 1 开始）
const NEW_DOCUMENT_DEF_ID := &"MOME_DOCUMENT_NEW"  # 新备忘录指回的底稿（物品 ID 表里"新建备忘录"那一行）：open_new() 拿它问数据入口新备忘录叫什么；第一次保存时交给 create_document()，后缀、可写都从它来
const MOME_EXTENSION := ".mome"  # 备忘录的后缀；新备忘录还没有文件时，标题栏先用它拼出"新建备忘录.mome"

# ============================================================
# 信号：告诉外面"已经发生了什么"
# ============================================================
signal close_requested  # 玩家想关掉这个窗口，而且没有没保存的改动了（或者选了"不保存"）；怎么关由打开它的平板系统（或演示场景）决定
signal minimize_requested  # 玩家点了右上角的 —，想把这个窗口收起来；怎么收由平板系统决定
signal new_requested  # 玩家点了"新建"，想要一个新的空白备忘录窗口；平板系统（或演示场景）收到后再开一个窗口，调用它的 open_new()
signal name_changed(document_name: String)  # 窗口显示的文件名变了（新备忘录第一次保存后可能变成"新建备忘录 (2)"），参数是不带后缀的新名字；平板系统收到后改任务栏按钮上的字

# ============================================================
# 成员变量：脚本内部使用的状态（下划线开头 = 只在本脚本内部用）
# 这些只是"这个窗口现在显示哪份文档"，属于表现，不是游戏状态
# ============================================================
var _device_uid: int  # 这个窗口是在哪台设备（哪台平板）上开的；open() 时交进来，以后保存时还要带上它
var _file_source: Node  # 交进来的数据入口：它必须有 get_document()、save_document()、save_ink()、create_document()、get_new_file_folder_uid()、get_definition_name()、get_clipboard()、set_clipboard_text() 这些函数（参数见各自调用的地方），最好还有 entries_changed 信号
var _file_uid: int = NO_FILE  # 这个窗口显示的是哪一份文件；open() 时交进来，新备忘录在第一次保存后才有；保存时告诉数据入口存回哪一份
var _read_only: bool = false  # 这份文档是不是只读；_show_document() 填它，以后红笔、保存、右键菜单都先看它
var _new_document_name: String = ""  # 新备忘录的名字（翻译键或文字）：open_new() 向数据入口问来，标题栏和第一次保存都用它
var _document_name: String = ""  # 窗口现在显示的文件名，已经翻译好、不带后缀（例如"介绍"）；_show_title() 填它，get_document_name() 交出去
var _saved_text: String = ""  # 上一次存好的字：打开时是文件里原来的字，每次保存成功后换成新存的字；_has_unsaved_changes() 拿它和文字框里现在的字比
var _saved_ink: PackedByteArray = PackedByteArray()  # 上一次存好的红笔层（PNG 字节，空的 = 没画）：打开时是文件里原来的那一层，每次保存成功后换成新存的；_has_unsaved_changes() 拿它和现在的红笔层比

# ============================================================
# 节点引用（@onready）：场景里会用到的子节点
# ============================================================
@onready var _title_label: Label = $Layout/TitleBar/TitleLabel  # 文件名，例如"介绍.mome"，只读文档后面跟着"(只读)"；它占满标题栏剩下的宽度，名字太长时末尾变省略号
@onready var _minimize_button: Button = $Layout/TitleBar/MinimizeButton  # 标题栏右边的 — 按钮；玩家点它，我们就发出 minimize_requested
@onready var _close_button: Button = $Layout/TitleBar/CloseButton  # 标题栏右边的 × 按钮；玩家点它，我们就发出 close_requested
@onready var _new_button: Button = $Layout/Toolbar/NewButton  # 工具栏上的"新建"按钮；玩家点它，我们就发出 new_requested
@onready var _save_button: Button = $Layout/Toolbar/SaveButton  # 工具栏上的"保存"按钮；只读文档时变灰，玩家点它，我们就调用 _save()
@onready var _pen_button: Button = $Layout/Toolbar/PenButton  # 工具栏上的"红笔"按钮（按下 / 弹起两种状态）；按下就拿起红笔
@onready var _eraser_button: Button = $Layout/Toolbar/EraserButton  # 工具栏上的"橡皮"按钮（按下 / 弹起两种状态）；按下就拿起橡皮
@onready var _clear_button: Button = $Layout/Toolbar/ClearButton  # 工具栏上的"清屏"按钮：一下子擦掉整层红笔；只读文档上是灰的
@onready var _ink_layer: InkLayer = $Layout/TextEdit/InkLayer  # 盖在文字上面的红笔层
@onready var _text_edit: TextEdit = $Layout/TextEdit  # 放文字的地方；玩家看、打字、框选的都是它
@onready var _context_menu: ContextMenu = $ContextMenu  # 右键菜单的壳（computer_system/ui/ 工具箱里那一个）；我们每次右键时把这一次的菜单项交给它
@onready var _save_ask: Control = $SaveAsk  # "要保存吗？"那一层：半透明的黑色盖住整个窗口，中间一个小框；平时藏着，有改动时点 × 才露出来，盖住时窗口别的地方点不到
@onready var _ask_save_button: Button = $SaveAsk/Center/Box/Layout/Buttons/AskSaveButton  # 问话框里的"保存"
@onready var _ask_dont_save_button: Button = $SaveAsk/Center/Box/Layout/Buttons/AskDontSaveButton  # 问话框里的"不保存"
@onready var _ask_cancel_button: Button = $SaveAsk/Center/Box/Layout/Buttons/AskCancelButton  # 问话框里的"取消"

# ============================================================
# 引擎回调：Godot 在特定时机自动调用的函数（相当于程序入口，GDScript 没有 main）
# ============================================================
## Godot 在窗口和它的子节点都准备好以后调用一次：我们开始听标题栏、工具栏、问话框的按钮，文字框上的鼠标，和右键菜单里点了哪一项。
func _ready() -> void:
	_minimize_button.pressed.connect(_on_minimize_button_pressed)  # 首先告诉 — 按钮：一被点，就叫我们的 _on_minimize_button_pressed()
	_close_button.pressed.connect(_on_close_button_pressed)  # 然后告诉 × 按钮：一被点，就叫我们的 _on_close_button_pressed()
	_new_button.pressed.connect(_on_new_button_pressed)  # 再告诉"新建"按钮：一被点，就叫我们的 _on_new_button_pressed()
	_save_button.pressed.connect(_save)  # 再告诉"保存"按钮：一被点，就叫我们的 _save()
	_ask_save_button.pressed.connect(_on_ask_save_pressed)  # 问话框的三个按钮：各自叫我们对应的功能
	_ask_dont_save_button.pressed.connect(_on_ask_dont_save_pressed)  # "不保存"叫 _on_ask_dont_save_pressed()
	_ask_cancel_button.pressed.connect(_on_ask_cancel_pressed)  # "取消"叫 _on_ask_cancel_pressed()
	_pen_button.toggled.connect(_on_pen_toggled)  # "红笔"按下或弹起，叫 _on_pen_toggled()
	_eraser_button.toggled.connect(_on_eraser_toggled)  # "橡皮"按下或弹起，叫 _on_eraser_toggled()
	_clear_button.pressed.connect(_ink_layer.clear_all)  # "清屏"一被点，就请红笔层把整层擦掉（不先问；点"保存"才算数）
	_text_edit.add_theme_color_override(&"font_readonly_color", _text_edit.get_theme_color(&"font_color"))  # 只读文档的字和普通的字一样亮（用户 2026-12-07 定：文件已经说了是只读，不用再把字变暗）
	_text_edit.gui_input.connect(_on_text_edit_gui_input)  # 再告诉文字框：鼠标或键盘一作用在你身上，就叫我们的 _on_text_edit_gui_input()，我们从里面找右键
	_context_menu.id_pressed.connect(_on_context_menu_id_pressed)  # 最后告诉右键菜单壳：玩家点了哪一项，就把编号交给我们的 _on_context_menu_id_pressed()

# ============================================================
# 功能函数：给别人调用，或者由本脚本内部调用的函数
# ============================================================
## 玩家点了 — 按钮时调用这个功能：我们把"玩家想收起窗口"转告给外面。
func _on_minimize_button_pressed() -> void:
	minimize_requested.emit()  # 我们发出 minimize_requested；平板系统收到后把窗口藏起来，留在任务栏上


## 玩家点了 × 按钮时调用这个功能：没有没保存的改动，我们就直接转告外面"玩家想关窗口"；有改动，我们先露出"要保存吗？"，等玩家选。
func _on_close_button_pressed() -> void:
	if _has_unsaved_changes():  # 如果文字框里的字和上一次存好的不一样
		_save_ask.visible = true  # 我们露出问话框，盖住整个窗口；玩家点了其中一个按钮，才叫到下面三个 _on_ask_…() 之一
	else:  # 其他情况下（没有改动）
		close_requested.emit()  # 我们直接发出 close_requested；平板系统（或演示场景）收到后把窗口关掉


## 玩家在"要保存吗？"里点了"保存"时调用这个功能：我们先收起问话框再保存；存好了才转告外面关窗口，没存上就留着窗口，字不丢。
func _on_ask_save_pressed() -> void:
	_save_ask.visible = false  # 首先收起问话框
	if _save():  # 然后保存；如果数据入口说存好了
		close_requested.emit()  # 我们发出 close_requested，窗口被关掉


## 玩家在"要保存吗？"里点了"不保存"时调用这个功能：我们收起问话框，直接转告外面关窗口；改的字不存，跟着窗口一起没了。
func _on_ask_dont_save_pressed() -> void:
	_save_ask.visible = false  # 首先收起问话框
	close_requested.emit()  # 然后发出 close_requested；文件还是上一次存好的样子


## 玩家在"要保存吗？"里点了"取消"时调用这个功能：我们只收起问话框，窗口和没保存的字都留着，玩家可以继续写。
func _on_ask_cancel_pressed() -> void:
	_save_ask.visible = false  # 我们收起问话框，别的什么都不动


## 玩家点了"新建"按钮时调用这个功能：我们把"玩家想要一个新备忘录"转告给外面。窗口自己不开新窗口，这个窗口原样留着。
func _on_new_button_pressed() -> void:
	new_requested.emit()  # 我们发出 new_requested；平板系统（或演示场景）收到后再开一个窗口，调用它的 open_new()


## 平板系统（或者单独运行时的演示场景）打开一份已有的备忘录时调用这个功能：告诉窗口是哪台平板、去哪里拿数据、打开哪一份文件，窗口马上把它显示出来。
## 这就是这个软件的"接口"：进来的只有设备编号、数据入口和文件编号，出去的只有对数据入口的提问。
func open(device_uid: int, file_source: Node, file_uid: int) -> void:
	_device_uid = device_uid  # 首先记下是哪台平板
	_set_file_source(file_source)  # 然后记下数据入口，以后都去它那里拿东西、存东西
	_file_uid = file_uid  # 再记下是哪一份文件
	_show_document(_file_source.get_document(_device_uid, _file_uid))  # 最后向数据入口要这份文件的抄本，交给 _show_document() 显示出来


## 玩家点了某个思路本窗口的"新建"以后，平板系统（或演示场景）开出一个新窗口，调用它的这个功能：显示一份空白的新备忘录。
## 这时还没有文件：我们只在窗口里假装有一份"新建备忘录.mome"，玩家第一次点"保存"时，_save() 才在 new_file 文件夹里建出真正的文件。
func open_new(device_uid: int, file_source: Node) -> void:
	_device_uid = device_uid  # 首先记下是哪台平板
	_set_file_source(file_source)  # 然后记下数据入口，第一次保存时去它那里建文件
	_file_uid = NO_FILE  # 再记下"还没有文件"；_save() 看到它就知道要新建，而不是存回某一份
	_new_document_name = _file_source.get_definition_name(NEW_DOCUMENT_DEF_ID)  # 然后问数据入口：新备忘录叫什么（后台交回物品 ID 表里的翻译键，替身交回中文字）
	_show_document({  # 最后自己拼一份空白的抄本，键和数据入口交来的一样，交给 _show_document() 显示
		"name": _new_document_name,  # 名字：刚问来的，_show_title() 翻成"新建备忘录"或"New Memo"
		"extension": MOME_EXTENSION,  # 后缀：.mome
		"content": "",  # 文字：空的
		"read_only": false,  # 新备忘录可以写
		"ink": PackedByteArray(),  # 红笔层：空的
	})


## open() 和 open_new() 调用这个功能：记下数据入口，并开始听它的 entries_changed（文件被改名时我们换标题）。换了数据入口就不再听旧的。
func _set_file_source(file_source: Node) -> void:
	if _file_source != null and _file_source.has_signal("entries_changed") and _file_source.entries_changed.is_connected(_on_entries_changed):  # 如果之前在听另一个数据入口
		_file_source.entries_changed.disconnect(_on_entries_changed)  # 先不听它了
	_file_source = file_source  # 记下新的数据入口
	if _file_source.has_signal("entries_changed") and not _file_source.entries_changed.is_connected(_on_entries_changed):  # 如果它会通知"文件夹里的东西变了"，而且我们还没在听
		_file_source.entries_changed.connect(_on_entries_changed)  # 开始听：变了就叫 _on_entries_changed()


## 数据入口发出 entries_changed 时调用这个功能（此电脑、桌面里新建、粘贴、改名、删除以后）：如果我们开着一份文件，就重新问它叫什么，标题和任务栏按钮跟着变。
func _on_entries_changed(_folder_uid: int) -> void:
	if _file_uid == NO_FILE:  # 如果还没有文件（新备忘录还没保存）
		return  # 没有名字可以变
	var document: Dictionary = _file_source.get_document(_device_uid, _file_uid)  # 首先问数据入口这份文件现在的样子
	if document.is_empty():  # 如果问不到了（被真的删掉了、所在的盘拔掉了）
		return  # 窗口照旧显示，什么都不改（保存时会存不上）
	if tr(document["name"]) != _document_name:  # 如果名字真的变了
		_show_title(document)  # 我们换上新名字；_show_title() 会发出 name_changed，平板系统把任务栏按钮也改掉


## open() 和 open_new() 拿到文档的抄本以后调用这个功能：我们把文件名、只读标记和文字放到窗口上。
## 抄本是一个字典，键是和数据入口约好的："name"（名字）、"extension"（后缀）、"content"（文字）、"read_only"（是不是只读）、"ink"（红笔层）。
func _show_document(document: Dictionary) -> void:
	_read_only = document["read_only"]  # 首先记下它是不是只读，后面几行和以后的红笔都要用
	_show_title(document)  # 然后把文件名写进标题栏；只读文档后面跟着"(只读)"
	_text_edit.text = tr(document["content"]) if _read_only else document["content"]  # 再把文字放进去：只读的剧情文档存的是翻译键，按玩家的语言翻译出来；玩家自己写的字原样显示，不翻译
	_text_edit.editable = not _read_only  # 然后决定能不能打字：只读文档不能改，但仍然可以框选文字，以后从右键菜单复制出去
	_save_button.disabled = _read_only  # 只读文档的"保存"变灰，玩家点不了；可以改的文档"保存"能点
	_pen_button.set_pressed_no_signal(false)  # 换了一份文件：红笔放下
	_eraser_button.set_pressed_no_signal(false)  # 橡皮也放下
	_ink_layer.set_tool(InkLayer.Tool.NONE)  # 红笔层不收鼠标，鼠标交回文字框
	_pen_button.disabled = _read_only  # 只读文档的"红笔"变灰（用户 2026-11-25 定：只读文档不能画）
	_eraser_button.disabled = _read_only  # "橡皮"也变灰
	_clear_button.disabled = _read_only  # "清屏"也变灰
	_ink_layer.load_ink(document.get("ink", PackedByteArray()))  # 再把这份文件存的红笔层放上去（没有就是空的）
	_saved_text = _text_edit.text  # 最后记下"上一次存好的字"就是刚放进去的字：刚打开时还没有改动
	_saved_ink = _ink_layer.get_ink()  # 和"上一次存好的红笔层"：也就是刚放上去的那一层


## _show_document() 和新备忘录第一次保存以后调用这个功能：我们把"名字 + 后缀"写进标题栏，并告诉外面名字变了。
## 名字先翻译：系统起的名字是翻译键，会翻成玩家的语言；玩家的文件名是文字，原样显示。只读文档后面加"(只读)"，像 Word（用户 2026-12-07 定）。
func _show_title(document: Dictionary) -> void:
	_document_name = tr(document["name"])  # 首先记下翻译好的名字（不带后缀）；get_document_name() 交出去的就是它，任务栏按钮上不写"(只读)"
	var full_name: String = _document_name + document["extension"]  # 然后接上后缀，例如"介绍.mome"、"新建备忘录 (2).mome"
	_title_label.text = tr("UI_MOME_TITLE_READ_ONLY") % full_name if _read_only else full_name  # 写进标题栏：只读文档套进"%s (只读)"，变成"介绍.mome (只读)"；可以改的就是全名
	name_changed.emit(_document_name)  # 最后发出 name_changed；平板系统收到后把任务栏按钮改成这个名字（没人听时什么都不发生）


## 平板系统要打开一份文件之前调用这个功能：问这个窗口开着的是哪份文件。还没保存过的新备忘录交回 NO_FILE（0）。
## 平板系统拿它和要打开的文件比：一样就不开新窗口，切到这个窗口（用户 2026-11-27 定）。
func get_file_uid() -> int:
	return _file_uid  # 我们交回记下的文件编号；新备忘录第一次保存后它才变成真正的编号


## 平板系统开好这个窗口、要在任务栏放按钮时调用这个功能：问这个窗口叫什么。交回翻译好、不带后缀的名字，例如"介绍"（用户 2026-11-27 定：按钮不写后缀）。
func get_document_name() -> String:
	return _document_name  # 我们交回 _show_title() 记下的名字


## 玩家点了"保存"按钮（_ready() 里接好的），或者在"要保存吗？"里点了"保存"时调用这个功能：我们把文字框里现在的字交给数据入口存起来，交回存没存上。
## 已经有文件：请数据入口存回这一份。还没有文件（新备忘录第一次保存）：先问 new_file 文件夹在哪，请数据入口在那里新建一份，记住它的编号，以后就存回这一份。
## 红笔层跟着文字一起存（用户 2026-11-25 定）：文字存好以后，再请数据入口存红笔层（save_ink()）。
## 只有数据入口说"存好了"，我们才把"上一次存好的字"和"上一次存好的红笔层"换成这些；没存上就什么都不换，改动仍然算没保存。
func _save() -> bool:
	var text := _text_edit.text  # 首先取出文字框里现在的字
	var ink := _ink_layer.get_ink()  # 和红笔层（PNG 字节，没画就是空的）
	if _file_uid == NO_FILE:  # 如果这是一份还没有文件的新备忘录
		var folder_uid: int = _file_source.get_new_file_folder_uid(_device_uid)  # 我们先问数据入口：这台平板放新建文件的 new_file 文件夹是哪一个
		var new_uid: int = _file_source.create_document(_device_uid, folder_uid, NEW_DOCUMENT_DEF_ID, tr(_new_document_name), text)  # 再请它在那里新建一份指回底稿的备忘录：名字按玩家现在的语言翻成文字，重名时数据入口自己加 (2)
		if new_uid == NO_FILE:  # 如果数据入口说没建成
			return false  # 我们什么都不改，告诉调用的人"没存上"
		_file_uid = new_uid  # 其他情况下，我们记住新文件的编号；下一次保存就走下面的 save_document()
		_show_title(_file_source.get_document(_device_uid, _file_uid))  # 然后向数据入口要新文件的抄本，把它真正的名字（可能是"新建备忘录 (2)"）写进标题栏
	elif not _file_source.save_document(_device_uid, _file_uid, text):  # 其他情况下（已经有文件），我们请数据入口存回这一份；如果它说没存上
		return false  # 我们什么都不改，告诉调用的人"没存上"
	if not _file_source.save_ink(_device_uid, _file_uid, ink):  # 文字存好了，再请数据入口存红笔层；如果它说没存上
		return false  # 我们告诉调用的人"没存上"（改动仍然算没保存）
	_saved_text = text  # 存好了：我们把"上一次存好的字"换成这些字；之后 _has_unsaved_changes() 会说"没有改动"
	_saved_ink = ink  # 红笔层也一样
	return true  # 最后告诉调用的人：存好了（"要保存吗？"里的"保存"靠它决定关不关窗口）


## 玩家点 × 时 _on_close_button_pressed() 调用这个功能：我们看文字和红笔层和上一次存好的一不一样，有一样不一样就是有没保存的改动。
## 只比最后的结果：打了字又删回原样、画了一笔又擦干净，算没有改动；点了"清屏"、原来存过红笔，就算有改动。新备忘录一个字都没写、一笔都没画，也算没有改动，关的时候不问。
func _has_unsaved_changes() -> bool:
	return _text_edit.text != _saved_text or _ink_layer.get_ink() != _saved_ink  # 字不一样，或者红笔层不一样，都算有改动


## 玩家按下或弹起"红笔"按钮时调用这个功能：按下 = 拿起红笔（橡皮放下）；弹起 = 放下红笔，鼠标交回文字框。
func _on_pen_toggled(pressed: bool) -> void:
	if pressed:  # 如果按下了
		_eraser_button.set_pressed_no_signal(false)  # 橡皮按钮弹起（两样不能同时拿）
		_ink_layer.set_tool(InkLayer.Tool.PEN)  # 红笔层换成红笔，开始收鼠标
	else:  # 其他情况下（弹起）
		_ink_layer.set_tool(InkLayer.Tool.NONE)  # 什么都不拿，鼠标交回文字框（打字、选字）


## 玩家按下或弹起"橡皮"按钮时调用这个功能：按下 = 拿起橡皮（红笔放下）；弹起 = 放下橡皮。
func _on_eraser_toggled(pressed: bool) -> void:
	if pressed:  # 如果按下了
		_pen_button.set_pressed_no_signal(false)  # 红笔按钮弹起
		_ink_layer.set_tool(InkLayer.Tool.ERASER)  # 红笔层换成橡皮
	else:  # 其他情况下（弹起）
		_ink_layer.set_tool(InkLayer.Tool.NONE)  # 什么都不拿


## 文字框收到鼠标或键盘动作时调用这个功能（_ready() 里接好的）：我们只找鼠标右键按下，准备在那里打开右键菜单。
## 我们不马上打开：先让文字框自己处理完这次右键（点在选中的字外面时，它会把光标挪过去、取消选中），再去看"现在有没有选中文字"，所以用 call_deferred 留到这一帧稍后再打开。
func _on_text_edit_gui_input(event: InputEvent) -> void:
	var mouse := event as InputEventMouseButton  # 首先看它是不是鼠标按键；不是的话 mouse 是 null
	if mouse != null and mouse.pressed and mouse.button_index == MOUSE_BUTTON_RIGHT:  # 如果是鼠标右键刚按下
		_open_text_menu.call_deferred(mouse.global_position)  # 我们记下鼠标在画面上的位置，等文字框处理完再调用 _open_text_menu() 在那里打开菜单


## _on_text_edit_gui_input() 在玩家右键文字框以后调用这个功能：我们按现在的情况列出这一次的菜单项，交给菜单壳在鼠标处弹出。
## 只读文档只有"复制"（原件不能改）；没选中文字时"剪切""复制"变灰；剪贴板里没有文字时"粘贴"变灰。
func _open_text_menu(at_position: Vector2) -> void:
	var has_selection := _text_edit.has_selection()  # 首先看文字框里现在有没有选中的文字
	var items: Array[Dictionary] = []  # 然后准备一张空的菜单项清单
	if not _read_only:  # 如果这份文档可以改
		items.append({"id": MENU_CUT, "text": "UI_MOME_CUT", "disabled": not has_selection})  # 我们放进"剪切"；没选中文字就变灰
	items.append({"id": MENU_COPY, "text": "UI_MOME_COPY", "disabled": not has_selection})  # 不管只读不只读都放进"复制"；没选中文字就变灰
	if not _read_only:  # 如果这份文档可以改
		var clipboard_has_text: bool = _file_source.get_clipboard(_device_uid)["kind"] == CLIPBOARD_TEXT  # 我们问数据入口：这台设备的剪贴板里现在是不是一段文字
		items.append({"id": MENU_PASTE, "text": "UI_MOME_PASTE", "disabled": not clipboard_has_text})  # 再放进"粘贴"；剪贴板里没有文字就变灰
	_context_menu.open_at(items, at_position)  # 最后把清单和鼠标位置交给菜单壳，它在那里弹出；玩家点了哪一项，壳发出 id_pressed，叫到 _on_context_menu_id_pressed()


## 玩家在右键菜单里点了能点的一项时调用这个功能（菜单壳发出 id_pressed）：我们按编号做剪切、复制或粘贴。
func _on_context_menu_id_pressed(item_id: int) -> void:
	match item_id:  # 我们看玩家点的是哪一项
		MENU_COPY:  # 如果是"复制"
			_copy_selection()  # 我们把选中的文字放进剪贴板，文档本身不变
		MENU_CUT:  # 如果是"剪切"
			_copy_selection()  # 我们先把选中的文字放进剪贴板
			_text_edit.delete_selection()  # 然后把这段文字从文字框里删掉；文档要等"保存"才真的改（第 7 步）
		MENU_PASTE:  # 如果是"粘贴"
			_paste_clipboard()  # 我们把剪贴板里的文字放到光标处


## 玩家选了"复制"或"剪切"时，_on_context_menu_id_pressed() 调用这个功能：我们把文字框里选中的文字交给数据入口，放进这台设备的剪贴板。
## 之后这台设备上任何软件粘贴，拿到的都是这段文字；剪贴板里原来放着的东西被换掉。
func _copy_selection() -> void:
	_file_source.set_clipboard_text(_device_uid, _text_edit.get_selected_text())  # 我们取出选中的文字，连同设备编号一起交给数据入口


## 玩家选了"粘贴"时，_on_context_menu_id_pressed() 调用这个功能：我们向数据入口要这台设备剪贴板里的东西，是文字就放到光标处。
## 光标处有选中的文字时，新文字会把它替换掉（像 Windows）。
func _paste_clipboard() -> void:
	var clipboard: Dictionary = _file_source.get_clipboard(_device_uid)  # 首先问数据入口：这台设备的剪贴板里现在放着什么（交回的是抄本）
	if clipboard["kind"] == CLIPBOARD_TEXT:  # 如果放着的是一段文字（以后剪贴板里也可能是文件，那就不粘贴进文字框）
		_text_edit.insert_text_at_caret(clipboard["text"])  # 我们把这段文字插到光标处；选中的文字会先被删掉
