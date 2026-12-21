# ============================================================
# 类声明：类名、继承自谁、整个脚本是做什么的
# ============================================================
class_name LockeSignal  # 全局类名：洛克锁发出的信号
extends RefCounted  # 继承 RefCounted：它只做计算，不放进场景里，没人用了 Godot 会自己把它收走
## 洛克锁一直在循环发送自己的密码（频移键控 FSK）：每一位数字在固定的整数秒里发一个频率，1–9 用 1–9 Hz，0 用 10 Hz。
## 这个脚本只做一件事：照着一把锁的设置，算出平板"采集"到的那段录音（一串采样值）。它属于锁这一边（游戏这一层），
## 洛克软件永远拿不到这里的密码，只拿到算好的录音（规矩 7c）。
## 每一圈发的有效信号完全一样（频率、振幅、相位都不变）；干扰和噪音每一位、每一圈各自重新随机（用户 2026-12-10 定，见 game-map locke.md）。

# ============================================================
# 常量：结构上固定、永远不调的数
# ============================================================
const ZERO_DIGIT_HZ := 10  # 数字 0 用 10 Hz 发（数字 1–9 就用 1–9 Hz），这是密码和频率的对照表
const LOWEST_HZ := 1  # 锁用到的最低频率：数字 1
const HIGHEST_HZ := 10  # 锁用到的最高频率：数字 0
const KEY_AMPLITUDE := "amplitude"  # 每一位有效信号的字典里，"振幅"这个键
const KEY_PHASE := "phase"  # 每一位有效信号的字典里，"相位"这个键
const READABLE_GAP := 0.01  # 可解性检查：切对的一段里，正确频率至少要比最高的干扰高这么多（柱子上写两位小数，差不到 0.01 玩家看不出谁高）
const MAX_SLOT_ATTEMPTS := 100  # 可解性检查：一格最多重新挑几次干扰和噪音；挑满了还读不对，说明锁的设置本身就解不开（也防止一直重挑停不下来）

# ============================================================
# 功能函数
# ============================================================
## 锁建出来的时候调用一次：给密码的每一位挑好有效信号的振幅和相位。
## 交回一个列表，每一位一个字典 {"amplitude": 振幅, "phase": 相位}；锁把它存起来，以后每次被采集都用同一份，所以每一圈的有效信号完全一样。
static func make_carriers(digit_count: int, amplitude_min: float, amplitude_max: float, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var carriers: Array[Dictionary] = []  # 首先准备一个空列表，等一下每一位往里放一份
	for position in digit_count:  # 然后密码有几位，我们就挑几次
		carriers.append({  # 给这一位放一份有效信号的设置
			KEY_AMPLITUDE: rng.randf_range(amplitude_min, amplitude_max),  # 振幅：在锁给的范围里随机挑一个；以后干扰和噪音都按它的比例来算
			KEY_PHASE: rng.randf_range(0.0, TAU),  # 相位：在一整圈（0 到 2π）里随机挑一个，让每一位的波形起点不一样
		})
	return carriers  # 最后交回去，锁存起来，每次采集交给 record()


## 平板采集这把锁时调用：算出一整段录音，交回一串采样值（每秒 sample_rate 个）。
## code 是密码（例如 "3025"）；carriers 是 make_carriers() 挑好、锁存着的有效信号；symbol_seconds 是每一位发几秒（整秒）；
## total_seconds 是录音一共多长（录音从密码第一位开始，可以在一圈的中间结束）；
## interference_max 是干扰最大占有效振幅的几成（例如 0.95 = 0 到 95%，永远小于 1）；noise_ratio 是噪音占有效振幅的几成。
## 可解性（设计稿第 5 条）：每一个完整的格子算完都检查一遍，按正确的切法算傅里叶，正确的频率必须比别的都高出 READABLE_GAP；
## 不够就把这一格的干扰和噪音重新挑一次。最后半格切不出完整的窗口，不检查。
## 某一格挑了 MAX_SLOT_ATTEMPTS 次还不行（例如有效振幅小到柱子上的两位小数看不出差别，锁本身解不开），交回空的录音；调用的人看到空的就当作采集失败。
static func record(code: String, carriers: Array[Dictionary], symbol_seconds: int, total_seconds: int, sample_rate: int, interference_max: float, noise_ratio: float, rng: RandomNumberGenerator) -> PackedFloat32Array:
	var samples := PackedFloat32Array()  # 首先准备一个空的采样数组，这就是交给洛克的录音
	samples.resize(total_seconds * sample_rate)  # 录音有多少个采样：一共几秒 × 每秒几个；先把位置都留好
	var samples_per_symbol := symbol_seconds * sample_rate  # 每一位占多少个采样
	var slot_count := ceili(float(samples.size()) / samples_per_symbol)  # 整段录音一共切成几格（每格是一位）；最后一格可能只录到一半
	for slot in slot_count:  # 然后我们一格一格地算（第 0 格是第一圈的第一位，接着第二位……一圈完了接着下一圈）
		var position := slot % code.length()  # 这一格是密码的第几位：格子号除以位数的余数
		var carrier: Dictionary = carriers[position]  # 拿出这一位存好的有效信号（每一圈都是同一份）
		var digit_hz := digit_to_hz(int(code[position]))  # 这一位数字对应的频率，例如 "3" → 3 Hz，"0" → 10 Hz
		var first := slot * samples_per_symbol  # 这一格的第一个采样在录音里排第几
		var last := mini(first + samples_per_symbol, samples.size())  # 这一格结束在哪（最后一格可能被录音的结尾截断）
		if last - first < samples_per_symbol:  # 如果这是被录音结尾截断的半格
			_fill_slot(samples, first, last, sample_rate, digit_hz, carrier, interference_max, noise_ratio, rng)  # 算一次就行，玩家切不出完整窗口，不检查
			continue  # 接着下一格（其实这就是最后一格了）
		var readable := false  # 这一格现在还没算，当它读不出来
		for attempt in MAX_SLOT_ATTEMPTS:  # 我们最多试 MAX_SLOT_ATTEMPTS 次
			_fill_slot(samples, first, last, sample_rate, digit_hz, carrier, interference_max, noise_ratio, rng)  # 给这一格挑一套新的干扰和噪音，把采样算进录音（会盖掉上一次的）
			if _slot_is_readable(samples, first, samples_per_symbol, sample_rate, digit_hz):  # 如果按正确切法读得出这一位
				readable = true  # 记下读得出来
				break  # 这一格就定了，不用再试
		if not readable:  # 如果试满了还读不出来
			return PackedFloat32Array()  # 交回空的录音：这把锁的设置解不开，采集失败
	return samples  # 最后交回整段录音；洛克拿到的只有这一串数，不知道密码


## record() 调用这个功能，以后显示屏、测试也会用：把一位数字换成它发送的频率（1–9 → 1–9 Hz，0 → 10 Hz）。
static func digit_to_hz(digit: int) -> int:
	return ZERO_DIGIT_HZ if digit == 0 else digit  # 如果是 0 就用 10 Hz，其他情况下数字几就是几 Hz


## record() 每算一格时调用：给这一格挑一套干扰。交回一个字典，键是干扰的频率（除了这一位自己的频率，其他九个都有），
## 值是 {"amplitude": 振幅, "phase": 相位}。干扰振幅在 0 到 interference_max 成有效振幅之间随机，所以永远不会超过有效信号。
static func _make_interference(digit_hz: int, amplitude: float, interference_max: float, rng: RandomNumberGenerator) -> Dictionary:
	var interference := {}  # 首先准备一个空字典
	for hz in range(LOWEST_HZ, HIGHEST_HZ + 1):  # 然后把 1 到 10 Hz 一个一个拿出来
		if hz == digit_hz:  # 如果正好是这一位自己的频率
			continue  # 跳过：这个频率上只有有效信号
		interference[hz] = {  # 其他情况下给这个频率挑一份干扰
			KEY_AMPLITUDE: rng.randf_range(0.0, interference_max) * amplitude,  # 振幅：有效振幅的 0 到 interference_max 成
			KEY_PHASE: rng.randf_range(0.0, TAU),  # 相位：一整圈里随机
		}
	return interference  # 最后交回这一格的干扰


## record() 每一格调用（检查不过时会再调用）：给这一格挑一套新的干扰，再把 first 到 last 之间的采样算出来放进录音。
## 每个采样 = 这一位的有效信号 + 这一格的九个干扰频率 + 一点随机噪音。
static func _fill_slot(samples: PackedFloat32Array, first: int, last: int, sample_rate: int, digit_hz: int, carrier: Dictionary, interference_max: float, noise_ratio: float, rng: RandomNumberGenerator) -> void:
	var amplitude: float = carrier[KEY_AMPLITUDE]  # 这一位有效信号的振幅
	var interference := _make_interference(digit_hz, amplitude, interference_max, rng)  # 首先给这一格单独挑一套干扰（每一格都重新挑，相邻两位就算数字一样，波形也不一样）
	for index in range(first, last):  # 然后把这一格里的采样一个一个算出来
		var t := float(index - first) / sample_rate  # 这个采样离这一格开头过了几秒；有效信号从每一格的开头算起，所以每一圈都一样
		var value: float = amplitude * sin(TAU * digit_hz * t + carrier[KEY_PHASE])  # 先放有效信号：A·sin(2πft + φ)
		for hz: int in interference:  # 再把这一格的每一个干扰频率叠上去
			value += interference[hz][KEY_AMPLITUDE] * sin(TAU * hz * t + interference[hz][KEY_PHASE])  # 干扰也是 A·sin(2πft + φ)，只是振幅、相位是这一格自己的
		value += rng.randfn(0.0, noise_ratio * amplitude)  # 最后叠上噪音：每个采样随机抖一下，抖多大按有效振幅的几成；这样窗口切对了，频谱也不会完全干净
		samples[index] = value  # 把算好的值放进录音（PackedFloat32Array 传进来的是同一个数组，改的就是 record() 里那份）


## record() 算完一格后调用：按正确的切法（正好这一格）算 1–10 Hz 的振幅，看这一位的频率是不是比其他九个都高出 READABLE_GAP。
static func _slot_is_readable(samples: PackedFloat32Array, first: int, count: int, sample_rate: int, digit_hz: int) -> bool:
	var correct := _amplitude_at(samples, first, count, sample_rate, digit_hz)  # 首先算正确频率的振幅
	for hz in range(LOWEST_HZ, HIGHEST_HZ + 1):  # 然后把其他频率一个一个拿出来比
		if hz != digit_hz and _amplitude_at(samples, first, count, sample_rate, hz) > correct - READABLE_GAP:  # 如果有一个干扰离正确的不到 READABLE_GAP（或者比它还高）
			return false  # 读不出来
	return true  # 都比完了，正确的那根明显最高


## _slot_is_readable() 调用：DFT 在一个频率上的那一项，算出这一段里 hz 有多强（和洛克的 LockeMath.amplitude_at() 是同一个公式）。
## 锁这边自己留一份，不去用洛克软件里的代码：锁是游戏这一层的东西，不能靠玩家平板里的软件才能工作。
static func _amplitude_at(samples: PackedFloat32Array, start: int, count: int, sample_rate: int, hz: int) -> float:
	var real := 0.0  # 实部：采样和 cos 相乘的总和
	var imaginary := 0.0  # 虚部：采样和 sin 相乘的总和（取负号）
	for n in count:  # 把这一段里的采样一个一个拿出来
		var angle := TAU * hz * n / float(sample_rate)  # 这个采样对应的角度：2π × 频率 × 时间
		real += samples[start + n] * cos(angle)  # 乘上 cos 加进实部
		imaginary -= samples[start + n] * sin(angle)  # 乘上 sin 减进虚部
	return 2.0 * sqrt(real * real + imaginary * imaginary) / count  # 算长度，换算成振幅
