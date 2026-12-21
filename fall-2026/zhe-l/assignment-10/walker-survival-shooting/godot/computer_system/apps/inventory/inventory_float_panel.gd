# ============================================================
# 类声明：类名、继承自谁、整个脚本是做什么的
# ============================================================
class_name InventoryFloatPanel  # 全局类名：背包软件里浮在三栏上面的小面板
extends PanelContainer  # 一块不透明的底板，里面竖着排标题栏和内容
## 背包软件里浮在三栏上面的小面板（用户 2026-12-18 定，像塔科夫）：打开的容器（它的格子）和信息面板都是它，可以同时开好几个。
## 它直接画在平板画布上，不是 Window（规则 7c）；按住标题栏拖着走，点 × 关掉。
## 它只管标题栏；里面放什么由背包窗口 InventoryWindow 决定（容器的格子 InventoryGridView，或者信息面板的几行字）。
## 它设成 top_level：不被窗口的排版挤，位置就是平板画布上的位置。也因为这样，鼠标动作不会自己往上传到窗口，
## 所以背包窗口听它的 gui_input 信号，像处理自己身上的鼠标动作一样处理拖东西、双击、右键。


# ============================================================
# 常量
# ============================================================
const KIND_CONTAINER := "container"  # 这块面板显示一个容器的格子
const KIND_INFO := "info"  # 这块面板是信息面板
const BACKGROUND := Color(0.12, 0.16, 0.26)  # 底色（比窗口亮一点，看得出浮在上面）
const BORDER := Color(0.75, 0.8, 0.9)  # 边框颜色
const BORDER_WIDTH := 2  # 边框多粗（像素）
const PADDING := 6  # 里面的东西离边框多远（像素）


# ============================================================
# 信号
# ============================================================
signal close_requested(panel: InventoryFloatPanel)  # 玩家点了 ×；背包窗口收到后把这块面板删掉


# ============================================================
# 成员变量
# ============================================================
var kind := ""  # 这块面板是什么：KIND_CONTAINER 或 KIND_INFO；背包窗口新建时填
var uid := 0  # 显示的是哪件东西（唯一 ID）；背包窗口每次重画时按它去数据入口交来的样子里找
var views: Array[Control] = []  # 面板里能拖、能放的东西（容器面板里的那块格子）；背包窗口每次重画时填
var body: VBoxContainer  # 内容区：背包窗口把格子或者信息的几行字放进来
var _title: Label  # 标题栏上的名字
var _moving := false  # 玩家是不是正按着标题栏拖面板
var _move_offset := Vector2.ZERO  # 按下时面板左上角离鼠标多远；拖的时候保持这个距离


# ============================================================
# 引擎回调
# ============================================================
## 用 InventoryFloatPanel.new() 新建时 Godot 调用：搭好底板、标题栏（名字 + ×）和内容区。
func _init() -> void:
	top_level = true  # 不跟窗口排版，位置就是画布上的位置
	mouse_filter = Control.MOUSE_FILTER_STOP  # 鼠标动作停在我这里（再由窗口听我的 gui_input 处理），不漏到下面的三栏
	var style := StyleBoxFlat.new()  # 底板的样子
	style.bg_color = BACKGROUND  # 底色
	style.border_color = BORDER  # 边框
	style.set_border_width_all(BORDER_WIDTH)
	style.set_content_margin_all(PADDING)  # 里面留点边
	add_theme_stylebox_override("panel", style)
	var layout := VBoxContainer.new()  # 竖着排：标题栏、内容
	layout.mouse_filter = Control.MOUSE_FILTER_PASS  # 鼠标动作往上传给我
	add_child(layout)
	var title_bar := HBoxContainer.new()  # 标题栏
	title_bar.mouse_filter = Control.MOUSE_FILTER_PASS
	layout.add_child(title_bar)
	_title = Label.new()  # 名字
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL  # 占满左边，按住它就能拖面板
	_title.mouse_filter = Control.MOUSE_FILTER_STOP  # 标题自己接鼠标（拖面板），不当成拖东西
	_title.gui_input.connect(_on_title_gui_input)
	title_bar.add_child(_title)
	var close := Button.new()  # 右边的 ×
	close.text = "×"
	close.focus_mode = Control.FOCUS_NONE  # 点了不抢焦点
	close.pressed.connect(func() -> void: close_requested.emit(self))  # 点了就告诉窗口"想关我"
	title_bar.add_child(close)
	body = VBoxContainer.new()  # 内容区
	body.mouse_filter = Control.MOUSE_FILTER_PASS
	layout.add_child(body)


# ============================================================
# 功能函数
# ============================================================
## 背包窗口每次重画面板时调用：标题写这件东西的名字（翻译键，按玩家的语言）。
func set_title(name_key: String) -> void:
	_title.text = tr(name_key)  # 写上名字


## 背包窗口每次重画面板时调用：把内容区原来的东西都拆掉，等窗口放新的进来。
func clear_body() -> void:
	for old in body.get_children():  # 一个个拆
		body.remove_child(old)  # 马上从画面上拿走
		old.queue_free()  # 等这一帧结束删掉
	views.clear()  # 能拖能放的东西也重新收集


## 玩家在标题上按鼠标、拖动、松开时 Godot 调用（标题的 gui_input）：按住标题拖着面板走；按下时也请窗口把我挪到最上面。
func _on_title_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:  # 如果是左键，
		_moving = event.pressed  # 按下开始拖，松开停下
		_move_offset = global_position - event.global_position  # 记下面板左上角离鼠标多远
		if event.pressed:  # 按下的时候，
			gui_input.emit(event)  # 也像点在面板上一样告诉窗口，窗口把我挪到最上面（窗口看鼠标下面没东西，不会开始拖东西）
	elif event is InputEventMouseMotion and _moving:  # 如果正拖着标题移动，
		global_position = event.global_position + _move_offset  # 面板跟着鼠标走，保持按下时的距离
