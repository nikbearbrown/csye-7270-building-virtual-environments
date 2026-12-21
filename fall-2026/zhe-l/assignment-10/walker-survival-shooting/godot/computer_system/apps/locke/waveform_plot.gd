# ============================================================
# 类声明：类名、继承自谁、整个脚本是做什么的
# ============================================================
class_name LockeWaveformPlot  # 全局类名：洛克的时域波形图
extends Control  # 继承 Control：它是界面里的一块，自己用 _draw() 画
## 洛克的时域波形图：横轴是时间（秒），纵轴是这一刻的信号值。分析界面用它画两张图：
## 整段录音（"01 周期分析"，假设了周期以后框出每一圈）和一圈（"02 切分"，框出每一位，选中的那一位涂亮）。
## 它只负责画：拿到采样、要看的时间段和要画的框，画出来；不做任何判断。
## 玩家点到某个框时，它只说一声"第几个框被点了"（box_clicked），点了以后看哪一段由分析界面决定。

# ============================================================
# 常量：结构上固定、永远不调的数
# ============================================================
const BOX_FROM := "from"  # 框的字典里："从第几秒开始"这个键
const BOX_TO := "to"  # 框的字典里："到第几秒结束"这个键
const BOX_LABEL := "label"  # 框的字典里："框上写的字"这个键
const BOX_HIGHLIGHT := "highlight"  # 框的字典里："这个框要不要涂亮"这个键

# ============================================================
# 信号：告诉别人"已经发生了什么"
# ============================================================
## 玩家用鼠标左键点到了一个框：index 是这个框在 set_boxes() 那一串里排第几（从 0 数）。
## 分析界面听它：在 01 整段波形上点了第几圈，02 就去看第几圈。
signal box_clicked(index: int)

# ============================================================
# 导出变量（@export）：在检查器里调的样子
# ============================================================
@export var line_color := Color(0.5, 0.88, 0.72)  # 波形线的颜色（仪器风格的绿）
@export var line_width := 1.5  # 波形线有多粗（像素）
@export var background_color := Color(0.04, 0.07, 0.08)  # 图的底色
@export var grid_color := Color(0.25, 0.35, 0.33)  # 竖的刻度线和中间横线的颜色
@export var box_color := Color(0.78, 0.65, 0.35)  # 框的虚线和框上字的颜色（琥珀色）
@export var highlight_color := Color(0.78, 0.65, 0.35, 0.15)  # 选中的框涂上的颜色（很淡的琥珀色）
@export var text_color := Color(0.6, 0.72, 0.7)  # 刻度数字的颜色
@export var axis_height := 26.0  # 底下留多高写刻度数字（像素）
@export var max_ticks := 10  # 横轴最多写几个刻度
@export var dash_length := 6.0  # 框的虚线一段多长（像素）
@export var label_font_size := 18  # 框上写字的大小

# ============================================================
# 成员变量：脚本内部使用的状态（下划线开头 = 只在本脚本内部用）
# ============================================================
var _samples := PackedFloat32Array()  # 要画的录音；show_signal() 放进来，_draw() 读它
var _sample_rate := 1  # 每秒几个采样；把第几个采样换算成第几秒
var _from_seconds := 0.0  # 图的左边是第几秒
var _to_seconds := 0.0  # 图的右边是第几秒
var _boxes: Array[Dictionary] = []  # 要画的框；set_boxes() 放进来，_draw() 读它

# ============================================================
# 引擎回调：Godot 在特定时机自动调用的函数（相当于程序入口，GDScript 没有 main）
# ============================================================
## Godot 需要重画这块图时调用（第一次显示、大小变了、我们调用 queue_redraw() 以后）：按顺序画底色、刻度、框、波形。
func _draw() -> void:
	var plot := _plot_rect()  # 首先算出画波形的那块地方（底下留出写刻度的高度）
	draw_rect(plot, background_color)  # 涂底色
	if _samples.is_empty() or _to_seconds <= _from_seconds:  # 如果还没有录音，或者时间段不对
		return  # 只留底色
	_draw_ticks(plot)  # 画竖的刻度线和底下的秒数
	draw_line(Vector2(plot.position.x, plot.get_center().y), Vector2(plot.end.x, plot.get_center().y), grid_color)  # 画中间那条横线（信号值 0）
	for box in _boxes:  # 再把每个框画上去（先画框，波形盖在上面）
		_draw_box(plot, box)
	_draw_wave(plot)  # 最后画波形


## 鼠标在这块图上按下、松开、移动时 Godot 调用：如果是左键按下、而且点在某个框里，我们说一声是第几个框。
func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton  # 先看这是不是一次鼠标按键
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT:  # 如果不是左键按下（移动、松开、右键都不算）
		return  # 我们什么都不做
	if _to_seconds <= _from_seconds:  # 如果图上还没有时间段（没录音），点到哪都换算不出第几秒
		return
	var seconds := _seconds_at(_plot_rect(), click.position.x)  # 把点的横坐标换算成第几秒
	for index in _boxes.size():  # 然后一个框一个框地看
		if seconds >= _boxes[index][BOX_FROM] and seconds < _boxes[index][BOX_TO]:  # 如果这一秒落在这个框里
			box_clicked.emit(index)  # 告诉分析界面：第 index 个框被点了
			accept_event()  # 这次点击我们用掉了，不再往外传
			return

# ============================================================
# 功能函数
# ============================================================
## 分析界面拿到录音、或者要换一段来看时调用：记下录音、每秒几个采样、要看从第几秒到第几秒，然后重画。
func show_signal(samples: PackedFloat32Array, sample_rate: int, from_seconds: float, to_seconds: float) -> void:
	_samples = samples  # 记下录音（不复制，只是拿着同一份；我们只读不改）
	_sample_rate = sample_rate  # 记下每秒几个采样
	_from_seconds = from_seconds  # 记下左边是第几秒
	_to_seconds = to_seconds  # 记下右边是第几秒
	queue_redraw()  # 请 Godot 下一帧调用 _draw() 重画


## 分析界面要换框时调用（选了周期、选了第几位）：每个框是一个字典 {"from": 秒, "to": 秒, "label": 字, "highlight": 要不要涂亮}，然后重画。
func set_boxes(boxes: Array[Dictionary]) -> void:
	_boxes = boxes  # 记下新的框
	queue_redraw()  # 请 Godot 重画


## _draw() 和别的画图功能调用：画波形的那块地方 = 整块图减去底下写刻度的高度。
func _plot_rect() -> Rect2:
	return Rect2(Vector2.ZERO, Vector2(size.x, maxf(size.y - axis_height, 0.0)))  # 从左上角开始，宽度不变，高度减去刻度那一条


## 画图功能调用：第几秒在图上是横着第几个像素。
func _x_of(plot: Rect2, seconds: float) -> float:
	return plot.position.x + (seconds - _from_seconds) / (_to_seconds - _from_seconds) * plot.size.x  # 按时间在这一段里的比例，换算成从左边数过去的像素


## _gui_input() 调用：反过来，图上横着第几个像素是第几秒（和 _x_of() 正好相反）。
func _seconds_at(plot: Rect2, x: float) -> float:
	return _from_seconds + (x - plot.position.x) / plot.size.x * (_to_seconds - _from_seconds)  # 按像素在图宽里的比例，换算成从左边那一秒数过去几秒


## _draw() 调用：把要看的那一段采样连成一条线。纵向按这一段里最大的值撑满（留一点边），正的在上面。
func _draw_wave(plot: Rect2) -> void:
	var first := clampi(floori(_from_seconds * _sample_rate), 0, _samples.size())  # 要看的第一个采样
	var last := clampi(ceili(_to_seconds * _sample_rate) + 1, first, _samples.size())  # 要看的最后一个采样（多拿一个，线才连到右边）
	var biggest := 0.0  # 这一段里离 0 最远的值
	for index in range(first, last):  # 先把这一段看一遍
		biggest = maxf(biggest, absf(_samples[index]))  # 记下最大的
	if biggest <= 0.0 or last - first < 2:  # 如果全是 0，或者不到两个点
		return  # 画不出线
	var half_height := plot.size.y * 0.45  # 波形最高画到离中线多高（留一成空）
	var points := PackedVector2Array()  # 准备连线的点
	for index in range(first, last):  # 然后每个采样变成一个点
		var x := _x_of(plot, float(index) / _sample_rate)  # 横着：第几秒
		var y := plot.get_center().y - _samples[index] / biggest * half_height  # 竖着：值越大越往上（屏幕的 y 是往下数的，所以用减）
		points.append(Vector2(x, y))
	draw_polyline(points, line_color, line_width, true)  # 最后把点连起来画成线（true = 线边缘平滑）


## _draw() 调用：按整秒画竖的刻度线，底下写秒数。刻度之间隔几秒按时间段长短定，最多 max_ticks 个。
func _draw_ticks(plot: Rect2) -> void:
	var font := get_theme_default_font()  # 写字用的字体（主题里默认的那个）
	var font_size := get_theme_default_font_size()  # 字的大小
	var span := _to_seconds - _from_seconds  # 这一段一共几秒
	var step := maxi(1, ceili(span / max_ticks))  # 刻度之间隔几秒：至少 1 秒，刻度不超过 max_ticks 个
	var second := ceili(_from_seconds)  # 第一个刻度在第几秒（从左边往右第一个整秒）
	while second <= _to_seconds:  # 一直画到右边
		var x := _x_of(plot, second)  # 这个刻度在哪
		draw_line(Vector2(x, plot.position.y), Vector2(x, plot.end.y), grid_color)  # 画竖线
		var text := str(second)  # 刻度上写的数，例如 "4"
		var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x  # 这几个字多宽
		draw_string(font, Vector2(clampf(x - width / 2.0, 0.0, size.x - width), size.y - 4.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, text_color)  # 写在刻度线正下方（贴着图的边就往里挪）
		second += step  # 下一个刻度


## _draw() 每个框调用一次：选中的框先涂一层淡色，再用虚线画框，左上角写字（例如 "#1"、"第 2 位"）。
func _draw_box(plot: Rect2, box: Dictionary) -> void:
	var left := _x_of(plot, box[BOX_FROM])  # 框的左边
	var right := _x_of(plot, box[BOX_TO])  # 框的右边
	var rect := Rect2(left, plot.position.y + 1.0, right - left, plot.size.y - 2.0)  # 框：上下贴着图，留一个像素
	if box.get(BOX_HIGHLIGHT, false):  # 如果这个框要涂亮
		draw_rect(rect, highlight_color)  # 涂一层淡色
	var corners := [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]  # 框的四个角：左上、右上、右下、左下
	for i in corners.size():  # 四条边一条一条画
		draw_dashed_line(corners[i], corners[(i + 1) % corners.size()], box_color, 1.5, dash_length)  # 从这个角到下一个角画虚线（最后一个角连回第一个）
	var label: String = box.get(BOX_LABEL, "")  # 框上写的字
	if not label.is_empty():  # 如果有字
		draw_string(get_theme_default_font(), rect.position + Vector2(8.0, label_font_size + 6.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, label_font_size, box_color)  # 写在框里的左上角
