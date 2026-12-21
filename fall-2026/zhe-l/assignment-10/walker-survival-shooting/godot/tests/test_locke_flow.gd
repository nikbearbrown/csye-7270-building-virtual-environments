# ============================================================
# 类声明：继承自谁、整个脚本是做什么的
# ============================================================
extends SceneTree  # 我们从 SceneTree 继承：用 --script 直接运行，不需要场景
## 洛克外壳（LockeApp）的界面流程测试：搜索 → 找到锁 → 加载 → 解密 → 解锁成功 / 失败 → 回到搜索，以及帮助界面。
## 用调试用的替身入口 debug_locke_source.gd 代替世界里的锁（和 F6 调试场景一样）。
## 运行（在工作文件夹里）：./scripts/run-test.sh test_locke_flow.gd 60（必须固定 60 帧，等几秒是按帧数算的）
## 能证明的：每一步翻到了该翻的界面；离开范围（加载中、解密中）都显示解锁失败并写原因；打开的是别的锁时不算成功；
## 结果界面 3 秒后回到搜索并重新列出附近的锁；加载时进度条在走。
## 证明不了的：界面好不好看、字有没有被挡住（要看截图或自己打开）。

# ============================================================
# 常量：测试要用的数
# ============================================================
const FPS := 60  # 跑测试时固定的帧率（run-test.sh 的第二个参数）
const LOCKE_SCENE := "res://computer_system/apps/locke/locke.tscn"  # 要测的洛克外壳
const SOURCE_SCRIPT := "res://debug/locke/debug_locke_source.gd"  # 替身入口
const MARGIN_SECONDS := 0.2  # 等计时器时多等一点，免得刚好差一帧

# ============================================================
# 成员变量：测试运行中记录的东西
# ============================================================
var _passes := 0  # 通过了几项；最后打印总结
var _failures := 0  # 失败了几项；有失败就用退出码 1 结束
var _locke: LockeApp  # 被测的洛克外壳
var _source: Node  # 替身入口

# ============================================================
# 引擎回调：Godot 在固定时机自动调用的函数（入口）
# ============================================================
## Godot 启动这个脚本时调用一次：摆好洛克和替身入口，按顺序跑每一部分，最后打印总结退出。
func _initialize() -> void:
	TranslationServer.set_locale("zh_CN")  # 用中文跑，按钮上的字好对照
	_source = load(SOURCE_SCRIPT).new()  # 做一个替身入口
	_source.random_seed = 7270  # 固定种子：每次跑录音都一样
	root.add_child(_source)  # 放进场景树
	_locke = load(LOCKE_SCENE).instantiate()  # 做一个洛克
	root.add_child(_locke)  # 放进场景树
	await process_frame  # 等一帧：_initialize() 时场景树还没开始跑，洛克的 _ready() 要到这时才跑完（节点引用这时才有）
	_locke.open(_source)  # 像平板系统一样打开它
	await _run()  # 跑每一部分
	print("test_locke_flow: %d PASS, %d FAIL" % [_passes, _failures])  # 打印总结
	quit(1 if _failures > 0 else 0)  # 结束 Godot

# ============================================================
# 功能函数
# ============================================================
## _initialize() 调用它：按玩家会走的顺序一部分一部分测。
func _run() -> void:
	_check("打开后先显示搜索界面", _page() == _locke.get_node("%SearchPage"))
	_check("不在范围里时一个锁按钮都没有", _lock_buttons().is_empty())

	_locke.get_node("%HelpButton").pressed.emit()  # 点"帮助"
	_check("点帮助翻到帮助界面", _page() == _locke.get_node("%HelpPage"))
	_locke.get_node("%HelpBackButton").pressed.emit()  # 点"返回"
	_check("帮助界面点返回回到搜索界面", _page() == _locke.get_node("%SearchPage"))

	_source.set_in_range(true)  # 走到锁旁边
	var buttons := _lock_buttons()
	_check("走进范围后出现一个锁按钮", buttons.size() == 1)
	_check("按钮上写着找到 + 锁名", buttons.size() == 1 and buttons[0].text == "找到 门锁 01")

	buttons[0].pressed.emit()  # 点这把锁
	_check("点锁按钮翻到加载界面", _page() == _locke.get_node("%LoadingPage"))
	await _wait(_locke.load_seconds / 2.0)  # 等加载走一半
	var progress: float = _locke.get_node("%LoadingBar").value
	_check("加载一半时进度条在 0.3–0.7 之间（现在 %.2f）" % progress, progress > 0.3 and progress < 0.7)
	_source.set_in_range(false)  # 加载中走开
	_check("加载中离开范围显示结果界面", _page() == _locke.get_node("%ResultPage"))
	_check("写着解锁失败", _locke.get_node("%ResultLabel").text == "解锁失败")
	_check("失败原因是离开了范围", _locke.get_node("%ReasonLabel").text == "离开了锁的范围，信号断开了。")
	await _wait(_locke.load_seconds)  # 再等过原来加载结束的时间
	_check("失败后加载不会再把界面翻到解密", _page() == _locke.get_node("%ResultPage"))
	await _wait(_locke.result_seconds - _locke.load_seconds)  # 等到 3 秒倒数结束
	_check("结果显示 3 秒后回到搜索界面", _page() == _locke.get_node("%SearchPage"))
	_check("回到搜索时不在范围里，没有锁按钮", _lock_buttons().is_empty())

	_source.set_in_range(true)  # 再走回锁旁边
	_lock_buttons()[0].pressed.emit()  # 点这把锁
	await _wait(_locke.load_seconds)  # 等加载完
	var analyzer: LockeAnalyzer = _locke.get_node("%LockeAnalyzer")
	_check("加载完翻到解密界面", _page() == analyzer)
	_check("解密界面拿到了录音", analyzer._samples.size() > 0)
	await _test_cycle_pick(analyzer)  # 在 01 点第 2 圈，02、03 跟着换
	_source.lock_opened.emit("another_lock")  # 别的锁打开了
	_check("打开的是别的锁时还在解密界面", _page() == analyzer)
	_source.open_lock()  # 这把锁被打开了
	_check("这把锁打开后显示结果界面", _page() == _locke.get_node("%ResultPage"))
	_check("写着解锁成功", _locke.get_node("%ResultLabel").text == "解锁成功")
	_check("成功时不写原因", _locke.get_node("%ReasonLabel").text == "")
	await _wait(_locke.result_seconds)  # 等倒数结束
	_check("成功 3 秒后回到搜索界面", _page() == _locke.get_node("%SearchPage"))
	_check("回到搜索时重新列出附近的锁", _lock_buttons().size() == 1)

	_lock_buttons()[0].pressed.emit()  # 第三次：点这把锁
	await _wait(_locke.load_seconds)  # 等加载完
	_source.set_in_range(false)  # 解密中走开
	_check("解密中离开范围显示解锁失败", _page() == _locke.get_node("%ResultPage") and _locke.get_node("%ResultLabel").text == "解锁失败")


## _run() 在解密界面时调用：选对周期后先看 #1；在 01 整段波形上用鼠标左键点 #2 的框中间，
## 02 就画第 2 圈、计算区间用整段录音的秒数，01 的淡色挪到 #2，03 重新算（换了一段录音，柱子不一样）。
func _test_cycle_pick(analyzer: LockeAnalyzer) -> void:
	var period: int = _source._symbol_seconds * _source.digit_count  # 正确的周期 = 每位几秒 × 几位
	analyzer._on_period_chosen(period)  # 像玩家点了这个周期按钮
	await process_frame  # 等一帧，图的大小摆好
	var overview := analyzer._overview  # 01 整段波形
	var segment := analyzer._segment  # 02 一圈的波形
	_check("选完周期先看第 1 圈（02 从 0 秒开始）", analyzer._cycle == 0 and is_zero_approx(segment._from_seconds))
	_check("选完周期 01 只涂 #1", overview._boxes[0][LockeWaveformPlot.BOX_HIGHLIGHT] and not overview._boxes[1][LockeWaveformPlot.BOX_HIGHLIGHT])
	var first_bars: PackedFloat32Array = analyzer._spectrum._bars.duplicate()  # 记下第 1 圈第 1 位的频谱
	var click := InputEventMouseButton.new()  # 做一次鼠标左键按下
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = Vector2(overview._x_of(overview._plot_rect(), period * 1.5), overview._plot_rect().get_center().y)  # 点在 #2 那一圈的正中间
	overview._gui_input(click)  # 交给 01 的图，像玩家真的点了一下
	_check("点 #2 以后看第 2 圈", analyzer._cycle == 1)
	_check("02 画的是第 2 圈（%.1f – %.1f 秒）" % [segment._from_seconds, segment._to_seconds], is_equal_approx(segment._from_seconds, period) and is_equal_approx(segment._to_seconds, period * 2.0))
	_check("01 的淡色挪到 #2", overview._boxes[1][LockeWaveformPlot.BOX_HIGHLIGHT] and not overview._boxes[0][LockeWaveformPlot.BOX_HIGHLIGHT])
	_check("计算区间从第 %d 秒开始（%s）" % [period, analyzer._interval_label.text], analyzer._interval_label.text.contains("%.2f" % period))
	_check("03 换了一段重新算（柱子和第 1 圈不一样）", analyzer._spectrum._bars != first_bars)


## 各部分调用：现在显示的是哪个界面。
func _page() -> Control:
	return _locke.get_current_tab_control()  # TabContainer 现在显示的那个子界面


## 各部分调用：搜索界面上现在有哪些锁按钮。
func _lock_buttons() -> Array[Node]:
	return _locke.get_node("%LockList").get_children()  # 列表里的每个子节点就是一个按钮


## 各部分调用：等 seconds 秒（按固定帧率数帧，再多等一点）。
func _wait(seconds: float) -> void:
	for i in ceili((seconds + MARGIN_SECONDS) * FPS):  # 要等几帧
		await process_frame  # 等一帧；这一帧里两个计时器和 _process() 都跑过


## 各部分调用：记一项检查的结果，打印 PASS / FAIL。
func _check(name: String, ok: bool) -> void:
	if ok:  # 如果通过
		_passes += 1  # 通过数加一
		print("  PASS  " + name)
	else:  # 其他情况下
		_failures += 1  # 失败数加一
		print("  FAIL  " + name)
