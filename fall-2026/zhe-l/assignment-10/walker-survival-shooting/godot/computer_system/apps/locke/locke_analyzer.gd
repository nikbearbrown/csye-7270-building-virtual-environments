# ============================================================
# 类声明：类名、继承自谁、整个脚本是做什么的
# ============================================================
class_name LockeAnalyzer  # 全局类名：洛克的信号分析界面
extends PanelContainer  # 继承 PanelContainer：一块带底色的面板，里面放分析界面的所有东西
## 洛克的信号分析界面（参考用户 2026-12-10 给的两张样图）：拿到一段采集来的录音以后，玩家在这里破译。
## 01 周期分析：看整段波形，选一个"假设循环周期"，图上框出每一圈。循环了几次、剩下几秒不写出来，由玩家自己看（用户 2026-12-10 定）。
## 点哪一圈的框，02 就看哪一圈，那一圈涂淡色；刚选完周期时看 #1。玩家可以换一圈再算一遍，读出来的密码对不上，就知道周期切错了（用户 2026-12-19 定）。
## 02 切分：按"周期 ÷ 位数"自动切好每一位，玩家选第几位，就看到计算区间，03 马上算好这一位的频谱（用户 2026-12-10：不要再多点一下"执行"）。
## 03 频谱：画出那一段 1–10 Hz 的振幅。哪根最高、是哪个数字，由玩家自己看，界面不告诉答案。
## 它只认得录音（一串采样、每秒几个、密码几位），不知道密码（规矩 7b、7c）。

# ============================================================
# 常量：结构上固定、永远不调的数
# ============================================================
const LOWEST_HZ := 1  # 洛克看的最低频率（数字 1）
const HIGHEST_HZ := 10  # 洛克看的最高频率（数字 0）
const KEY_SAMPLES := "samples"  # 录音字典里："采样"这个键
const KEY_SAMPLE_RATE := "sample_rate"  # 录音字典里："每秒几个采样"这个键
const KEY_DIGIT_COUNT := "digit_count"  # 录音字典里："密码几位"这个键（玩家在锁的显示屏上也看得到）
const MIN_CYCLES := 2  # 录音里至少有几圈：假设的周期最长到录音长度的一半
const NO_PERIOD := 0  # "还没选周期"用 0 表示
const TEXT_TRANSLATIONS: Array[Translation] = [  # 洛克自己的翻译表（locke_text.csv 导入后生成的两个文件）
	preload("res://computer_system/apps/locke/locke_text.en.translation"),  # 英文
	preload("res://computer_system/apps/locke/locke_text.zh_CN.translation"),  # 中文
]

# ============================================================
# 成员变量：脚本内部使用的状态（下划线开头 = 只在本脚本内部用）
# ============================================================
static var _texts_registered := false  # 翻译表登记过没有；整个游戏只登记一次
var _samples := PackedFloat32Array()  # 采集来的录音；show_recording() 放进来，两张波形图和傅里叶都用它
var _sample_rate := 1  # 每秒几个采样
var _digit_count := 0  # 密码几位
var _total_seconds := 0.0  # 录音一共几秒
var _period := NO_PERIOD  # 玩家选的假设循环周期（秒）；_on_period_chosen() 改它
var _cycle := 0  # 玩家在 01 点的第几圈（从 0 数）；_on_cycle_clicked() 改它，02 和 03 都从这一圈切
var _digit := 0  # 玩家选的第几位（从 0 数）；_on_digit_chosen() 改它
var _period_group := ButtonGroup.new()  # 周期按钮的一组：同一时间只有一个按下去
var _digit_group := ButtonGroup.new()  # 第几位按钮的一组

# ============================================================
# 节点引用（@onready）：场景里会用到的子节点（% 开头 = 场景里标了"唯一名称"的节点）
# ============================================================
@onready var _overview: LockeWaveformPlot = %Overview  # 01 整段波形
@onready var _period_buttons: HBoxContainer = %PeriodButtons  # 01 假设循环周期的按钮放在这里
@onready var _formula_label: Label = %FormulaLabel  # 02 "每位时长 = 周期 ÷ 位数"
@onready var _segment: LockeWaveformPlot = %Segment  # 02 一圈的波形，框出每一位
@onready var _digit_buttons: HBoxContainer = %DigitButtons  # 02 "第几位"的按钮放在这里
@onready var _interval_label: Label = %IntervalLabel  # 02 "计算区间"
@onready var _spectrum: LockeSpectrumPlot = %Spectrum  # 03 频谱柱状图

# ============================================================
# 引擎回调：Godot 在特定时机自动调用的函数（相当于程序入口，GDScript 没有 main）
# ============================================================
## Godot 把分析界面放进场景树时调用（比它的子节点显示文字还早）：我们登记自己的翻译表，标题和按钮才能显示成文字而不是翻译键。
func _enter_tree() -> void:
	if _texts_registered:  # 如果已经登记过
		return  # 不再登记一次
	for translation in TEXT_TRANSLATIONS:  # 其他情况下，我们把每一张翻译表拿出来
		TranslationServer.add_translation(translation)  # 登记给 Godot
	_texts_registered = true  # 记下登记过了


## Godot 在分析界面和它的子节点都准备好以后调用一次：我们接上"01 里点了第几圈"，再把界面摆成"还没有录音"的样子。
func _ready() -> void:
	_overview.box_clicked.connect(_on_cycle_clicked)  # 首先接上：玩家在 01 点到第几个框，就叫 _on_cycle_clicked()
	_update_segment_section()  # 02 摆成没选周期的样子
	_spectrum.show_bars(PackedFloat32Array(), LOWEST_HZ)  # 03 写"还没有计算"

# ============================================================
# 功能函数
# ============================================================
## 采集完成时调用（以后是洛克窗口，现在是调试场景）：拿到录音 {"samples": 采样, "sample_rate": 每秒几个, "digit_count": 密码几位}，
## 记下来，画出整段波形，按录音长度做好周期按钮，按位数做好"第几位"按钮；之前选的周期、算的频谱都清掉。
func show_recording(recording: Dictionary) -> void:
	_samples = recording[KEY_SAMPLES]  # 首先记下录音
	_sample_rate = recording[KEY_SAMPLE_RATE]  # 每秒几个采样
	_digit_count = recording[KEY_DIGIT_COUNT]  # 密码几位
	_total_seconds = float(_samples.size()) / _sample_rate  # 录音一共几秒 = 采样数 ÷ 每秒几个
	_period = NO_PERIOD  # 新录音，还没选周期
	_cycle = 0  # 回到第 1 圈
	_digit = 0  # 回到第 1 位
	_overview.show_signal(_samples, _sample_rate, 0.0, _total_seconds)  # 然后在 01 画出整段波形
	_overview.set_boxes([])  # 还没选周期，不画框
	_build_period_buttons()  # 做好周期按钮
	_build_digit_buttons()  # 做好"第几位"按钮
	_update_segment_section()  # 02 的图和文字
	_spectrum.show_bars(PackedFloat32Array(), LOWEST_HZ)  # 03 回到"还没有计算"


## show_recording() 调用：拆掉旧的周期按钮，按录音长度做新的：1 秒到"录音长度 ÷ 至少几圈"秒，每个整秒一个按钮。
## 按钮不透露哪个是对的：每一个都能选，选错了就照实切、照实算。
func _build_period_buttons() -> void:
	for old in _period_buttons.get_children():  # 首先把旧按钮一个一个拿出来
		old.queue_free()  # 拆掉
	for seconds in range(1, floori(_total_seconds / MIN_CYCLES) + 1):  # 然后从 1 秒做到最长的周期
		var button := Button.new()  # 新按钮
		button.text = "%d s" % seconds  # 写上秒数，例如 "8 s"
		button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED  # 秒数不用翻译
		button.toggle_mode = true  # 按下去会保持按下的样子
		button.button_group = _period_group  # 放进同一组：按下一个，别的自动弹起来
		button.pressed.connect(_on_period_chosen.bind(seconds))  # 玩家点它时，叫 _on_period_chosen()，带上这个秒数
		_period_buttons.add_child(button)  # 放进按钮那一排


## show_recording() 调用：拆掉旧的"第几位"按钮，按密码位数做新的；第 1 位一开始是按下的。
func _build_digit_buttons() -> void:
	for old in _digit_buttons.get_children():  # 首先拆掉旧按钮
		old.queue_free()
	for index in _digit_count:  # 然后密码几位就做几个
		var button := Button.new()  # 新按钮
		button.text = tr("UI_LOCKE_DIGIT") % (index + 1)  # 写上"第 1 位"……（我们自己翻好再填进数字）
		button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED  # 已经翻好了，不要再翻一次
		button.toggle_mode = true  # 按下去保持按下
		button.button_group = _digit_group  # 同一组：只有一个按下去
		button.button_pressed = index == _digit  # 现在选中的那一位按下去
		button.pressed.connect(_on_digit_chosen.bind(index))  # 玩家点它时，叫 _on_digit_chosen()，带上第几位
		_digit_buttons.add_child(button)  # 放进按钮那一排


## 玩家点了一个周期按钮时调用：记下周期，回到看第 1 圈，在整段波形上框出每一圈（#1、#2……），
## 02 按新周期重新切，03 按新的切法把现在选中的那一位重新算一遍（周期变了，旧结果对不上了）。
func _on_period_chosen(seconds: int) -> void:
	_period = seconds  # 首先记下新的假设周期
	_cycle = 0  # 圈的长短变了，旧的"第几圈"对不上了，回到第 1 圈
	_update_overview_boxes()  # 然后在整段波形上框出每一圈
	_update_segment_section()  # 02 按新周期切
	_show_spectrum()  # 03 马上算好选中那一位


## 整段波形上的框被点到时调用（波形图的 box_clicked 信号）：记下看第几圈，01 改涂这一圈，02 换成这一圈，03 马上重算。
func _on_cycle_clicked(index: int) -> void:
	_cycle = index  # 首先记下玩家要看第几圈
	_update_overview_boxes()  # 01 把淡色挪到这一圈
	_update_segment_section()  # 02 画这一圈，框出每一位
	_show_spectrum()  # 03 算这一圈里选中那一位


## 选了周期、点了某一圈时调用：每一圈完整的循环画一个框（#1、#2……），正在看的那一圈涂淡色，交给整段波形图。
func _update_overview_boxes() -> void:
	var boxes: Array[Dictionary] = []  # 准备整段波形上的框
	for cycle in _full_cycles():  # 每一圈完整的循环画一个框
		boxes.append({  # 这一圈的框
			LockeWaveformPlot.BOX_FROM: float(cycle * _period),  # 从这一圈开头
			LockeWaveformPlot.BOX_TO: float((cycle + 1) * _period),  # 到这一圈结尾
			LockeWaveformPlot.BOX_LABEL: "#%d" % (cycle + 1),  # 写上第几圈
			LockeWaveformPlot.BOX_HIGHLIGHT: cycle == _cycle,  # 02 正在看的那一圈涂淡色
		})
	_overview.set_boxes(boxes)  # 然后交给整段波形图画出来


## 玩家点了"第几位"按钮时调用：记下第几位，02 里把这一位涂亮，计算区间跟着变，03 马上算好这一位的频谱。
func _on_digit_chosen(index: int) -> void:
	_digit = index  # 记下选的是第几位
	_update_segment_section()  # 重画 02
	_show_spectrum()  # 然后直接做傅里叶，把结果画到 03


## 选了周期、点了某一圈、选了第几位时调用：对正在看的那一圈里选中那一位的时间段
## （开始 = 这一圈的开头 + 第几位 × 每位时长，长度 = 每位时长）做傅里叶（LockeMath.spectrum()），把 1–10 Hz 的振幅交给 03 画出来。
func _show_spectrum() -> void:
	if _period == NO_PERIOD:  # 如果还没选周期，没法切，什么都不算
		return
	var symbol := _symbol_seconds()  # 每位时长（秒），可能不是整数（选错周期时）
	var start := roundi((_cycle_start() + _digit * symbol) * _sample_rate)  # 这一段从第几个采样开始：先跳到这一圈的开头，再往后数几位
	var count := roundi(symbol * _sample_rate)  # 这一段有几个采样
	var bars := LockeMath.spectrum(_samples, start, count, _sample_rate, LOWEST_HZ, HIGHEST_HZ)  # 真的做傅里叶：算出每个频率的振幅
	_spectrum.show_bars(bars, LOWEST_HZ)  # 交给 03 画柱子


## 选了周期、点了某一圈、选了第几位、拿到新录音时调用：更新 02。
## 没选周期：写"先选一个假设的循环周期"，图上什么都不画，按钮都是灰的。
## 选了周期：写"每位时长 = 周期 ÷ 位数"，画正在看的那一圈的波形并框出每一位（选中的涂亮），写计算区间（用整段录音里的秒数，和 01 的刻度对得上）。
func _update_segment_section() -> void:
	var has_period := _period != NO_PERIOD and _digit_count > 0  # 能不能切：选了周期，而且知道几位
	for button: Button in _digit_buttons.get_children():  # 不能切时"第几位"按钮都是灰的
		button.disabled = not has_period
	if not has_period:  # 如果还不能切
		_formula_label.text = tr("UI_LOCKE_PICK_PERIOD")  # 提示先选周期
		_interval_label.text = ""  # 区间空着
		_segment.show_signal(PackedFloat32Array(), _sample_rate, 0.0, 0.0)  # 图上只留底色
		_segment.set_boxes([])
		return
	var symbol := _symbol_seconds()  # 每位时长
	_formula_label.text = tr("UI_LOCKE_SYMBOL_FORMULA") % [_period, _digit_count, symbol]  # 例如"每位时长 = 8 s ÷ 4 = 2.00 s"
	var start := _cycle_start()  # 正在看的那一圈从第几秒开始
	_segment.show_signal(_samples, _sample_rate, start, start + _period)  # 画这一圈（开头到开头 + 周期）
	var boxes: Array[Dictionary] = []  # 每一位一个框
	for index in _digit_count:
		boxes.append({
			LockeWaveformPlot.BOX_FROM: start + index * symbol,  # 这一位的开头（从这一圈的开头数）
			LockeWaveformPlot.BOX_TO: start + (index + 1) * symbol,  # 这一位的结尾
			LockeWaveformPlot.BOX_LABEL: tr("UI_LOCKE_DIGIT") % (index + 1),  # 写上"第几位"
			LockeWaveformPlot.BOX_HIGHLIGHT: index == _digit,  # 选中的那一位涂亮
		})
	_segment.set_boxes(boxes)  # 交给图画出来
	_interval_label.text = tr("UI_LOCKE_INTERVAL") % [start + _digit * symbol, start + (_digit + 1) * symbol]  # 例如看第 2 圈时"计算区间：14.00 – 16.00 s"


## 各处调用：每位时长 = 假设周期 ÷ 位数（秒）。周期选错时可能不是整数，照样用。
func _symbol_seconds() -> float:
	return float(_period) / _digit_count  # 用小数除，不丢掉小数部分


## 02 和 03 调用：正在看的那一圈从整段录音的第几秒开始 = 第几圈 × 周期。
func _cycle_start() -> float:
	return float(_cycle * _period)  # 例如周期 8 秒、看第 2 圈（_cycle = 1）时，从第 8 秒开始


## _update_overview_boxes() 调用：在假设的周期下，录音里有几圈完整的循环，一圈画一个框。
func _full_cycles() -> int:
	return floori(_total_seconds / _period)  # 总长 ÷ 周期，往下取整
