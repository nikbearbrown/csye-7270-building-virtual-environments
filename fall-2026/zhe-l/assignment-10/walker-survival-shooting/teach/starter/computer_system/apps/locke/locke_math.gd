# ============================================================
# 类声明：类名、继承自谁、整个脚本是做什么的
# ============================================================
class_name LockeMath  # 全局类名：洛克软件里做数学计算的部分
extends RefCounted  # 继承 RefCounted：它只做计算，不放进场景里
## 洛克软件的计算工具：对录音里玩家选中的一段做真实的离散傅里叶变换（DFT），算出每个频率有多强。
## 它只认得一串采样值，不知道密码，也不知道正确的切法；玩家切错了，它照样老老实实算那一段，频谱该混就混、该泄漏就泄漏。
## 它在洛克的文件夹里（规矩 7b），不用锁那边的任何代码；"1–10 Hz"是洛克自己认得的范围，就像现实里的仪器知道这种锁用哪些频率。

# ============================================================
# 功能函数
# ============================================================
## 分析界面点"执行该区间的傅里叶分析"时调用：对录音里从 start 开始、一共 count 个采样的那一段，
## 算出 lowest_hz 到 highest_hz 每一个整数频率的振幅，按频率从低到高交回（第 0 个是 lowest_hz）。柱状图拿它画柱子。
## start、count 超出录音的部分会被截掉；一个采样都不剩时，交回全是 0 的结果。
static func spectrum(samples: PackedFloat32Array, start: int, count: int, sample_rate: int, lowest_hz: int, highest_hz: int) -> PackedFloat32Array:
	var first := clampi(start, 0, samples.size())  # 首先把开始的位置限制在录音里面
	var last := clampi(start + count, first, samples.size())  # 再把结束的位置也限制在录音里面（不会比开始还早）
	var result := PackedFloat32Array()  # 准备装结果的数组
	for hz in range(lowest_hz, highest_hz + 1):  # 然后把每一个要看的频率一个一个拿出来
		result.append(amplitude_at(samples, first, last - first, sample_rate, hz))  # 算出这一段在这个频率上的振幅，放进结果
	return result  # 最后交回去；柱状图按顺序画成一根根柱子


## spectrum() 每个频率调用一次：算出从 start 开始的 count 个采样里，hz 这个频率有多强（振幅）。
## 做法就是 DFT 在这一个频率上的那一项：把每个采样乘上同频率的 cos 和 sin 加起来，得到实部和虚部，
## 长度 = √(实部² + 虚部²)，再乘 2 ÷ 采样数，换算成和 A·sin(2πft+φ) 里的 A 一样的单位。
## 窗口切对时（整数秒、对齐一位的开头和结尾），一个 A 振幅的正弦波在这里算出来正好是 A。
static func amplitude_at(samples: PackedFloat32Array, start: int, count: int, sample_rate: int, hz: int) -> float:
	if count <= 0:  # 如果这一段一个采样都没有
		return 0.0  # 就没有任何频率
	var real := 0.0  # 实部：采样和 cos 相乘的总和
	var imaginary := 0.0  # 虚部：采样和 sin 相乘的总和（取负号）
	for n in count:  # 我们把这一段里的采样一个一个拿出来（n 从 0 数起）
		var angle := TAU * hz * n / float(sample_rate)  # 这个采样对应的角度：2π × 频率 × 时间（时间 = 第几个 ÷ 每秒几个）
		var value := samples[start + n]  # 这个采样的值
		real += value * cos(angle)  # 乘上 cos 加进实部
		imaginary -= value * sin(angle)  # 乘上 sin 减进虚部（DFT 的公式是 e 的 -i 次方）
	return 2.0 * sqrt(real * real + imaginary * imaginary) / count  # 最后算长度，换算成振幅交回去
