# ============================================================
# 类声明：类名、继承自谁、整个脚本是做什么的
# ============================================================
class_name InventorySplitPanel  # 全局类名：背包软件里"分出几个？"的小面板
extends PanelContainer  # 一块不透明的底板
## 按住 Shift 拖开一叠、松手以后弹出的小面板（用户 2026-12-19 定）：输入要分出几个，默认填一半（往下取整），回车或"确定"就拆，Esc 或"取消"就算了。
## 玩家要在这里打字，所以它直接画在平板画布上，不放进嵌入的 Window（规则 7c：Window 里收不到输入法）。
## 它只收集"分几个"，不拆东西：按确定以后发出 confirmed(个数)，由背包窗口去请数据入口拆。


# ============================================================
# 常量
# ============================================================
const BACKGROUND := Color(0.12, 0.16, 0.26)  # 底色
const BORDER := Color(0.95, 0.85, 0.45)  # 边框颜色（黄一点，和浮动面板分开）
const PADDING := 10  # 里面的东西离边框多远（像素）
const EDIT_WIDTH := 120  # 输入框多宽（像素）


# ============================================================
# 信号
# ============================================================
signal confirmed(amount: int)  # 玩家按了确定（或回车）；amount 已经拉回 1 到这一叠的个数之间
signal canceled  # 玩家按了取消（或 Esc）


# ============================================================
# 成员变量
# ============================================================
var _max_amount := 1  # 最多能填几个（这一叠的个数）；填满就是整叠挪过去
var _edit: LineEdit  # 输入个数的地方


# ============================================================
# 引擎回调
# ============================================================
## 用 InventorySplitPanel.new() 新建时 Godot 调用：搭好标题、输入框、确定和取消。
func _init() -> void:
	top_level = true  # 不跟窗口排版，位置就是画布上的位置
	visible = false  # 先藏着，open() 时才出来
	mouse_filter = Control.MOUSE_FILTER_STOP  # 鼠标动作停在我这里，不漏到下面
	var style := StyleBoxFlat.new()  # 底板的样子
	style.bg_color = BACKGROUND
	style.border_color = BORDER
	style.set_border_width_all(2)
	style.set_content_margin_all(PADDING)
	add_theme_stylebox_override("panel", style)
	var layout := VBoxContainer.new()  # 竖着排：标题、输入框、按钮
	add_child(layout)
	var title := Label.new()  # "分出几个？"
	title.text = "INV_SPLIT_TITLE"
	layout.add_child(title)
	_edit = LineEdit.new()  # 输入个数
	_edit.custom_minimum_size.x = EDIT_WIDTH
	_edit.text_submitted.connect(func(_text: String) -> void: confirm())  # 回车就是确定
	_edit.gui_input.connect(_on_edit_gui_input)  # Esc 是取消
	layout.add_child(_edit)
	var buttons := HBoxContainer.new()  # 确定、取消
	layout.add_child(buttons)
	var ok := Button.new()
	ok.text = "INV_SPLIT_OK"
	ok.pressed.connect(confirm)
	buttons.add_child(ok)
	var cancel_button := Button.new()
	cancel_button.text = "INV_SPLIT_CANCEL"
	cancel_button.pressed.connect(cancel)
	buttons.add_child(cancel_button)


# ============================================================
# 功能函数
# ============================================================
## 背包窗口在 Shift 拖动松手、放的地方行的时候调用：在 at_center 弹出来，默认填一半（往下取整，7 个填 3），光标放进输入框。
func open(count: int, at_center: Vector2) -> void:
	_max_amount = count  # 记下最多能填几个
	_edit.text = str(count / 2)  # 默认一半（整数除法往下取整；能拆的一叠至少 2 个，所以至少是 1）
	visible = true  # 出来
	reset_size()  # 按内容缩到刚好
	global_position = at_center - size / 2.0  # 摆在中间
	_edit.grab_focus()  # 光标放进输入框，可以直接打字
	_edit.select_all()  # 全选，打字就替换掉默认的数


## 玩家按确定、回车时调用（测试也直接调用）：读出个数，拉回 1 到这一叠的个数之间，藏起来，发出 confirmed。
func confirm() -> void:
	var amount := clampi(int(_edit.text), 1, _max_amount)  # 读成整数（不是数字就是 0），再拉回范围里
	visible = false  # 藏起来
	confirmed.emit(amount)  # 告诉窗口分几个


## 玩家按取消、Esc 时调用：藏起来，发出 canceled。
func cancel() -> void:
	visible = false  # 藏起来
	canceled.emit()  # 告诉窗口不拆了


## 测试用：把输入框里的字换成 text（像玩家打字一样）。
func set_amount_text(text: String) -> void:
	_edit.text = text


## 输入框收到按键时 Godot 调用：Esc 就取消。
func _on_edit_gui_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.is_action(&"ui_cancel"):  # 如果按的是 Esc，
		cancel()  # 取消
		accept_event()  # 这个键我们用掉了
