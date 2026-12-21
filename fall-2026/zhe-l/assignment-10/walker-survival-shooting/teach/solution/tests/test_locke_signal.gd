# ============================================================
# 类声明：继承自谁、整个脚本是做什么的
# ============================================================
extends SceneTree  # 我们从 SceneTree 继承：用 --script 直接运行，不需要场景
## 洛克锁的信号生成（LockeSignal）测试，读录音时用洛克的傅里叶计算（LockeMath）当作"玩家的工具"。
## 运行（在工作文件夹里）：./scripts/run-test.sh test_locke_signal.gd 60
## 能证明的：录音长度对；没有干扰时每一圈一模一样；相邻两位数字一样时波形也不一样；
## 很难的设置（干扰最多 98%、噪音 0.3）下，很多把锁、很多次采集，按正确切法每一段都读得对，而且正确的柱子至少高出 0.01；
## 同一个种子算出同一段录音；有效振幅小到柱子上看不出差别时交回空的录音。
## 证明不了的：玩家看波形能不能看出切分（那要看图，第 4 步以后）。

# ============================================================
# 常量：测试要用的数
# ============================================================
const RATE := 64  # 采样率：每秒 64 个
const LOW_HZ := 1  # 洛克看的最低频率
const HIGH_HZ := 10  # 洛克看的最高频率
const SEED := 2026  # 随机种子：每次跑都一样
const HARD_INTERFERENCE := 0.98  # "极难"锁的干扰上限
const NOISE := 0.3  # 噪音：有效振幅的三成
const LOCK_COUNT := 20  # 很难的设置下试多少把锁
const CODES := ["3025", "1111", "0000", "9876", "4404"]  # 试的密码：有重复数字、有 0

# ============================================================
# 成员变量：测试运行中记录的东西
# ============================================================
var _passes := 0  # 通过了几项；最后打印总结
var _failures := 0  # 失败了几项；有失败就用退出码 1 结束

# ============================================================
# 引擎回调：Godot 在固定时机自动调用的函数（入口）
# ============================================================
## Godot 启动这个脚本时调用一次：按顺序跑每一部分，最后打印总结退出。
func _initialize() -> void:
	_check_length_and_cycles()  # 第一部分：长度、每圈一样
	_check_same_digits_differ()  # 第二部分：相邻两位一样，波形也不一样
	_check_hard_locks_readable()  # 第三部分：很难的锁也一定读得出来
	_check_same_seed()  # 第四部分：同一个种子同一段录音
	_check_unsolvable()  # 第五部分：解不开时交回空的
	print("test_locke_signal: %d PASS, %d FAIL" % [_passes, _failures])  # 打印总结
	quit(1 if _failures > 0 else 0)  # 结束 Godot

# ============================================================
# 功能函数
# ============================================================
## _initialize() 调用它：20 秒录音有 20 × 64 个采样；没有干扰和噪音时，每隔一圈（8 秒）采样完全一样；加了干扰就不一样。
func _check_length_and_cycles() -> void:
	var rng := _rng()
	var carriers := LockeSignal.make_carriers(4, 0.8, 1.5, rng)  # 四位的有效信号
	var clean := LockeSignal.record("3025", carriers, 2, 20, RATE, 0.0, 0.0, rng)  # 没有干扰和噪音
	_check("录音 20 秒 = 1280 个采样", clean.size() == 20 * RATE)
	var period := 8 * RATE  # 一圈 8 秒
	_check("没有干扰：第一圈和第二圈一模一样", _max_difference(clean, 0, period, period) < 0.0001)
	var noisy := LockeSignal.record("3025", carriers, 2, 20, RATE, 0.5, 0.1, rng)  # 有干扰和噪音
	_check("有干扰：第一圈和第二圈不一样（干扰每圈重新挑）", _max_difference(noisy, 0, period, period) > 0.01)


## _initialize() 调用它：密码 1111 没有干扰时四位波形一样；加了干扰以后相邻两位不一样（玩家才看得出分界）。
func _check_same_digits_differ() -> void:
	var rng := _rng()
	var carriers := LockeSignal.make_carriers(4, 1.0, 1.0, rng)  # 振幅都是 1
	for carrier in carriers:  # 相位也都设成 0，四位的有效信号完全一样
		carrier[LockeSignal.KEY_PHASE] = 0.0
	var samples := LockeSignal.record("1111", carriers, 1, 8, RATE, 0.5, 0.1, rng)  # 每位 1 秒
	_check("1111：第一位和第二位的波形不一样（干扰各自生成）", _max_difference(samples, 0, RATE, RATE) > 0.01)


## _initialize() 调用它：干扰最多 98%、噪音 0.3，20 把锁 × 5 种密码，每位 1–3 秒，录两圈多；按正确切法用洛克的傅里叶算，每一段最高的都是正确数字，而且高出至少 0.01。
func _check_hard_locks_readable() -> void:
	var rng := _rng()
	var all_read := true  # 先当都读对了
	var narrowest := INF  # 记下正确的柱子比第二高的最少高多少
	var empty := 0  # 交回空录音（解不开）的次数
	for lock in LOCK_COUNT:  # 每一把锁
		for code: String in CODES:  # 每一种密码
			var symbol := 1 + lock % 3  # 每位 1、2、3 秒轮着来
			var total := symbol * code.length() * 2 + symbol * 2  # 两圈 + 两位的尾巴
			var carriers := LockeSignal.make_carriers(code.length(), 0.8, 1.5, rng)
			var samples := LockeSignal.record(code, carriers, symbol, total, RATE, HARD_INTERFERENCE, NOISE, rng)
			if samples.is_empty():  # 解不开
				empty += 1
				continue
			for slot in total / symbol:  # 每一个完整的格子
				var bars := LockeMath.spectrum(samples, slot * symbol * RATE, symbol * RATE, RATE, LOW_HZ, HIGH_HZ)  # 按正确切法算
				var correct_index := LockeSignal.digit_to_hz(int(code[slot % code.length()])) - LOW_HZ  # 正确的是第几根
				var gap := _gap(bars, correct_index)  # 正确的比别的最高的高多少
				narrowest = minf(narrowest, gap)
				if gap < LockeSignal.READABLE_GAP:  # 没有明显最高
					all_read = false
	_check("极难的设置：一次都没有解不开", empty == 0)
	_check("极难的设置：每一段最高的都是正确数字，至少高出 0.01（最窄的一次高出 %.3f）" % narrowest, all_read)


## _initialize() 调用它：同一个种子、同样的设置，算出的有效信号和录音都一样（测试能复现，联机时主机算一次就定了）。
func _check_same_seed() -> void:
	var first := _rng()
	var second := _rng()
	var a := LockeSignal.record("3025", LockeSignal.make_carriers(4, 0.8, 1.5, first), 2, 20, RATE, 0.9, 0.3, first)
	var b := LockeSignal.record("3025", LockeSignal.make_carriers(4, 0.8, 1.5, second), 2, 20, RATE, 0.9, 0.3, second)
	_check("同一个种子：两段录音一模一样", a == b)


## _initialize() 调用它：有效信号振幅只有 0.005，就算没有干扰和噪音，柱子上的两位小数也看不出它比别的高（差不到 0.01），怎么挑都过不了检查，交回空的录音。
## （噪音大不会让检查过不了：重新挑 100 次，总有一次碰巧正确的最高；所以噪音多大要对着图定，第 4 步以后。）
func _check_unsolvable() -> void:
	var rng := _rng()
	var samples := LockeSignal.record("3025", LockeSignal.make_carriers(4, 0.005, 0.005, rng), 2, 20, RATE, 0.0, 0.0, rng)
	_check("有效振幅小到看不出差别：交回空的录音", samples.is_empty())


## 各部分调用它：一个用固定种子的随机数。
func _rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	return rng


## 各部分调用它：录音里从 a 开始的 count 个采样，和往后挪 offset 个的那一段，最大差多少。
func _max_difference(samples: PackedFloat32Array, a: int, count: int, offset: int) -> float:
	var biggest := 0.0
	for i in count:
		biggest = maxf(biggest, absf(samples[a + i] - samples[a + i + offset]))
	return biggest


## 各部分调用它：第 correct 根柱子比其他柱子里最高的高多少（负数 = 它不是最高）。
func _gap(bars: PackedFloat32Array, correct: int) -> float:
	var others := 0.0
	for i in bars.size():
		if i != correct:
			others = maxf(others, bars[i])
	return bars[correct] - others


## 各部分调用它：记一项检查的结果并打印出来。
func _check(what: String, ok: bool) -> void:
	print("  %s  %s" % ["PASS" if ok else "FAIL", what])  # 打印结果
	if ok:  # 通过了
		_passes += 1  # 通过数加 1
	else:  # 没通过
		_failures += 1  # 失败数加 1
