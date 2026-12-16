# ============================================================
# 类声明：类名、继承自谁、整个脚本是做什么的
# ============================================================
class_name LockeSpectrumPlot  # 全局类名：洛克的频谱柱状图
extends Control  # 继承 Control：它是界面里的一块，自己用 _draw() 画
## 洛克的频谱柱状图（"03 频谱"）：横轴是频率（1–10 Hz），纵轴是振幅；每根柱子上写两位小数的振幅。
## 它只负责画：分析界面把傅里叶算出来的数交给它，它画出来；哪根是对的由玩家自己看，它不标。

# ============================================================
# 导出变量（@export）：在检查器里调的样子
# ============================================================
@export var bar_color := Color(0.5, 0.88, 0.72)  # 柱子的颜色（和波形同一种绿）
@export var background_color := Color(0.04, 0.07, 0.08)  # 图的底色
@export var grid_color := Color(0.25, 0.35, 0.33)  # 横的刻度线
@export var text_color := Color(0.6, 0.72, 0.7)  # 刻度数字、柱子下面频率的颜色
@export var value_color := Color(0.85, 0.95, 0.9)  # 柱子上振幅数字的颜色
@export var axis_width := 40.0  # 左边留多宽写振幅刻度（像素）
@export var axis_height := 28.0  # 底下留多高写频率（像素）
@export var value_height := 26.0  # 柱子上面留多高写振幅数字（像素）
@export var bar_fill := 0.6  # 柱子占一格宽度的几成（剩下的是柱子之间的空）

# ============================================================
# 成员变量：脚本内部使用的状态（下划线开头 = 只在本脚本内部用）
# ============================================================
var _bars := PackedFloat32Array()  # 每根柱子的振幅（第 0 根是最低的频率）；show_bars() 放进来，_draw() 读它
var _lowest_hz := 1  # 第 0 根柱子是几 Hz

# ============================================================
# 引擎回调：Godot 在特定时机自动调用的函数（相当于程序入口，GDScript 没有 main）
# ============================================================
## Godot 需要重画这块图时调用：画底色；还没有结果时写一句"还没有计算"；有结果时画刻度、柱子、数字。
func _draw() -> void:
	var plot := Rect2(axis_width, value_height, maxf(size.x - axis_width, 0.0), maxf(size.y - axis_height - value_height, 0.0))  # 首先算出画柱子的那块地方（左边留刻度，上面留数字，底下留频率）
	draw_rect(Rect2(Vector2.ZERO, size), background_color)  # 涂底色
	var font := get_theme_default_font()  # 写字用的字体
	var font_size := get_theme_default_font_size()  # 字的大小
	if _bars.is_empty():  # 如果还没有结果
		draw_string(font, Vector2(axis_width, size.y / 2.0), tr("UI_LOCKE_NO_SPECTRUM"), HORIZONTAL_ALIGNMENT_CENTER, plot.size.x, font_size, text_color)  # 在中间写"还没有计算"
		return
	var top := maxf(1.0, ceilf(_largest()))  # 纵轴最高画到几：最高的柱子往上取整，至少 1
	for level in int(top) + 1:  # 每个整数画一条横线（0、1、2……）
		var y := plot.end.y - level / top * plot.size.y  # 这个数在图上的高度
		draw_line(Vector2(plot.position.x, y), Vector2(plot.end.x, y), grid_color)  # 画横线
		draw_string(font, Vector2(4.0, y + font_size / 2.0), str(level), HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, text_color)  # 左边写这个数
	var slot := plot.size.x / _bars.size()  # 每根柱子占多宽的一格
	for i in _bars.size():  # 然后一根一根画柱子
		var height := _bars[i] / top * plot.size.y  # 柱子多高：振幅按比例换算
		var left := plot.position.x + i * slot + slot * (1.0 - bar_fill) / 2.0  # 柱子左边：这一格的左边再往里缩一点
		draw_rect(Rect2(left, plot.end.y - height, slot * bar_fill, height), bar_color)  # 画柱子
		draw_string(font, Vector2(plot.position.x + i * slot, plot.end.y - height - 6.0), "%.2f" % _bars[i], HORIZONTAL_ALIGNMENT_CENTER, slot, font_size, value_color)  # 柱子上面写振幅（两位小数）
		draw_string(font, Vector2(plot.position.x + i * slot, size.y - 6.0), str(_lowest_hz + i), HORIZONTAL_ALIGNMENT_CENTER, slot, font_size, text_color)  # 柱子下面写几 Hz

# ============================================================
# 功能函数
# ============================================================
## 分析界面算完傅里叶以后调用：拿到每根柱子的振幅（第 0 根是 lowest_hz），然后重画。交一个空的数组进来就回到"还没有计算"。
func show_bars(bars: PackedFloat32Array, lowest_hz: int) -> void:
	_bars = bars  # 记下振幅
	_lowest_hz = lowest_hz  # 记下第 0 根是几 Hz
	queue_redraw()  # 请 Godot 重画


## _draw() 调用：最高的那根柱子有多高。
func _largest() -> float:
	var largest := 0.0  # 先当是 0
	for value in _bars:  # 每根看一遍
		largest = maxf(largest, value)  # 记下最大的
	return largest
