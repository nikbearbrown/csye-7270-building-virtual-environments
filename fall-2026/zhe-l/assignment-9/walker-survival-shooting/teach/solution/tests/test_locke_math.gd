# ============================================================
# 类声明：继承自谁、整个脚本是做什么的
# ============================================================
extends SceneTree  # 我们从 SceneTree 继承：用 --script 直接运行，不需要场景
## 洛克的傅里叶计算（LockeMath）测试，也顺带用到锁那边的信号生成（LockeSignal）。
## 运行（在工作文件夹里）：./scripts/run-test.sh test_locke_math.gd 60
## 能证明的：窗口切对时，一个正弦波的振幅原样算出来、别的频率接近 0；两个频率叠在一起能分别算出来；
## 窗口长度不对时会泄漏（照实算，不替玩家纠正）；窗口跨在两位中间时两个数字都冒出来；超出录音的部分被截掉；
## 没有噪音时，锁的录音按正确切法每一段最高的柱子都是正确数字。
## 证明不了的：有噪音时一定读得对（那是第 3 步可解性检查的事）。

# ============================================================
# 常量：测试要用的数
# ============================================================
const RATE := 64  # 采样率：每秒 64 个（和设计暂定的一样）
const LOW_HZ := 1  # 洛克看的最低频率
const HIGH_HZ := 10  # 洛克看的最高频率
const CLOSE := 0.001  # "算得一样"的误差：小于它就算相等
const SMALL := 0.02  # "接近 0"的界线：小于它就算没有这个频率
const SEED := 2026  # 随机种子：每次跑都一样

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
	_check_pure_sine()  # 第一部分：单个正弦波
	_check_two_sines()  # 第二部分：两个频率叠在一起
	_check_leakage()  # 第三部分：窗口长度不对时会泄漏
	_check_window_across_digits()  # 第四部分：窗口跨在两位中间
	_check_clipping()  # 第五部分：超出录音的部分
	_check_lock_recording()  # 第六部分：锁的录音按正确切法解出密码
	print("test_locke_math: %d PASS, %d FAIL" % [_passes, _failures])  # 打印总结
	quit(1 if _failures > 0 else 0)  # 结束 Godot

# ============================================================
# 功能函数
# ============================================================
## _initialize() 调用它：3 Hz、振幅 1.5 的正弦波，2 秒窗口，3 Hz 算出 1.5，其他频率接近 0；交回的数组有 10 个。
func _check_pure_sine() -> void:
	var samples := _sine(3, 1.5, 0.7, 2.0)  # 2 秒的 3 Hz 正弦波，相位随便给一个
	var bars := LockeMath.spectrum(samples, 0, samples.size(), RATE, LOW_HZ, HIGH_HZ)  # 对整段做傅里叶
	_check("交回 1–10 Hz 一共 10 个振幅", bars.size() == 10)
	_check("3 Hz 算出来正好是振幅 1.5", absf(bars[2] - 1.5) < CLOSE)
	_check("其他九个频率都接近 0", _all_small_except(bars, 2))


## _initialize() 调用它：3 Hz 振幅 1 加上 7 Hz 振幅 0.4，1 秒窗口，两个都按原样算出来。
func _check_two_sines() -> void:
	var a := _sine(3, 1.0, 0.0, 1.0)  # 1 秒的 3 Hz
	var b := _sine(7, 0.4, 1.3, 1.0)  # 1 秒的 7 Hz
	for i in a.size():  # 把两段加在一起
		a[i] += b[i]
	var bars := LockeMath.spectrum(a, 0, a.size(), RATE, LOW_HZ, HIGH_HZ)
	_check("叠在一起：3 Hz 是 1、7 Hz 是 0.4", absf(bars[2] - 1.0) < CLOSE and absf(bars[6] - 0.4) < CLOSE)


## _initialize() 调用它：窗口长 1.5 秒（不是整秒），3 Hz 的振幅不再正好是 A，旁边的 2 Hz、4 Hz 也冒出来（泄漏），照实算。
func _check_leakage() -> void:
	var samples := _sine(3, 1.0, 0.0, 1.5)  # 1.5 秒的 3 Hz
	var bars := LockeMath.spectrum(samples, 0, samples.size(), RATE, LOW_HZ, HIGH_HZ)
	_check("窗口 1.5 秒：旁边的 2 Hz、4 Hz 明显冒出来（泄漏）", bars[1] > SMALL and bars[3] > SMALL)
	_check("窗口 1.5 秒：最高的还是 3 Hz", _highest_hz(bars) == 3)


## _initialize() 调用它：没有干扰和噪音的锁，密码 35、每位 2 秒；窗口放在 1–3 秒（跨在两位中间），3 和 5 都冒出来，各约一半。
func _check_window_across_digits() -> void:
	var rng := RandomNumberGenerator.new()  # 自己的随机数
	rng.seed = SEED
	var carriers: Array[Dictionary] = [{LockeSignal.KEY_AMPLITUDE: 1.0, LockeSignal.KEY_PHASE: 0.0}, {LockeSignal.KEY_AMPLITUDE: 1.0, LockeSignal.KEY_PHASE: 0.0}]  # 两位都用振幅 1、相位 0，方便看
	var samples := LockeSignal.record("35", carriers, 2, 8, RATE, 0.0, 0.0, rng)  # 8 秒录音，没有干扰和噪音
	var bars := LockeMath.spectrum(samples, 1 * RATE, 2 * RATE, RATE, LOW_HZ, HIGH_HZ)  # 窗口 1–3 秒
	_check("窗口跨两位：3 Hz 和 5 Hz 都在，各约 0.5", absf(bars[2] - 0.5) < SMALL and absf(bars[4] - 0.5) < SMALL)


## _initialize() 调用它：开始的位置超出录音、开始是负数、长度超出结尾，都不会出错。
func _check_clipping() -> void:
	var samples := _sine(4, 1.0, 0.0, 1.0)  # 1 秒的 4 Hz
	var beyond := LockeMath.spectrum(samples, samples.size() + 10, RATE, RATE, LOW_HZ, HIGH_HZ)  # 开始在录音后面
	_check("开始在录音后面：全是 0", _all_small_except(beyond, -1))
	var negative := LockeMath.spectrum(samples, -RATE, 2 * RATE, RATE, LOW_HZ, HIGH_HZ)  # 开始是负数、长度超出结尾
	_check("开始是负数、长度超出：截成整段，4 Hz 是 1", absf(negative[3] - 1.0) < CLOSE)


## _initialize() 调用它：锁的录音（密码 3025、每位 2 秒、录 20 秒、干扰最多 95%、没有噪音），按正确切法每一段最高的柱子都是正确数字。
func _check_lock_recording() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var code := "3025"  # 密码
	var carriers := LockeSignal.make_carriers(code.length(), 0.8, 1.5, rng)  # 每一位的有效信号
	var samples := LockeSignal.record(code, carriers, 2, 20, RATE, 0.95, 0.0, rng)  # 20 秒录音：两圈 8 秒 + 4 秒尾巴
	var read := ""  # 按正确切法读出来的数字
	for slot in 10:  # 20 秒 ÷ 每位 2 秒 = 10 段
		var bars := LockeMath.spectrum(samples, slot * 2 * RATE, 2 * RATE, RATE, LOW_HZ, HIGH_HZ)  # 这一段的频谱
		read += str(_highest_hz(bars) % 10)  # 最高的那根是几 Hz，换回数字（10 Hz → 0）
	_check("没有噪音：按每位 2 秒切，读出 3025 3025 30", read == "3025302530")


## 各部分调用它：做一段 seconds 秒、hz 频率、振幅 amplitude、相位 phase 的正弦波。
func _sine(hz: int, amplitude: float, phase: float, seconds: float) -> PackedFloat32Array:
	var samples := PackedFloat32Array()
	for n in int(seconds * RATE):  # 每个采样
		samples.append(amplitude * sin(TAU * hz * n / float(RATE) + phase))  # A·sin(2πft+φ)
	return samples


## 各部分调用它：最高的那根柱子是几 Hz。
func _highest_hz(bars: PackedFloat32Array) -> int:
	var best := 0  # 最高的是第几根
	for i in bars.size():
		if bars[i] > bars[best]:
			best = i
	return best + LOW_HZ  # 第 0 根是 1 Hz


## 各部分调用它：除了第 skip 根，其他柱子都接近 0（skip = -1 表示全都要接近 0）。
func _all_small_except(bars: PackedFloat32Array, skip: int) -> bool:
	for i in bars.size():
		if i != skip and bars[i] > SMALL:
			return false
	return true


## 各部分调用它：记一项检查的结果并打印出来。
func _check(what: String, ok: bool) -> void:
	print("  %s  %s" % ["PASS" if ok else "FAIL", what])  # 打印结果
	if ok:  # 通过了
		_passes += 1  # 通过数加 1
	else:  # 没通过
		_failures += 1  # 失败数加 1
