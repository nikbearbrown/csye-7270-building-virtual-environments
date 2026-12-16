# ============================================================
# 类声明：继承自谁、整个脚本是做什么的
# ============================================================
extends Node  # 继承 Node：放在调试场景里的一个节点，没有位置也不显示
## 洛克的替身入口：调试时代替"世界里的洛克锁"，交出一段采集来的录音。
## 录音用锁那边真正的信号生成 LockeSignal 算（不是预先画好的图），所以在检查器里改干扰、噪音，看到的就是游戏里会出现的样子。
## 调试时每次采集都换一把新锁（密码、每位时长随机），噪声档 A–E 轮换，方便看不同周期和难度（用户 2026-12-11 要的）；游戏里同一把锁的密码和时长不会变。
## 注意：因为借用了 res://world/locks/locke_signal.gd，把洛克单独拎走时，除了 apps/locke/、ui/、debug/locke/，还要带上这个文件。

# ============================================================
# 常量：写死的结构性数字
# ============================================================
const MIN_CYCLES := 2  # 录音至少要装下几圈（设计：至少两圈）
const DIGIT_MAX := 9  # 密码每一位是 0–9，随机时最大的数字

# ============================================================
# 导出变量（@export）：在检查器里改，再按 F6 看效果
# ============================================================
@export var digit_count := 4  # 每把调试锁的密码有几位
@export var symbol_seconds_min := 1  # 每一位发几秒（整秒），随机时最少
@export var symbol_seconds_max := 3  # 每一位发几秒（整秒），随机时最多
@export var tail_seconds := 3  # 录音在两圈之后再多录几秒（"两圈 + 一点尾巴"）
@export var level_names: PackedStringArray = ["A", "B", "C", "D", "E"]  # 几档噪声的名字；每次采集按顺序轮到下一档，显示在调试界面上（用户 2026-12-10 要的）
@export var interference_levels: PackedFloat32Array = [0.95, 0.7, 0.5, 0.35, 0.2]  # 每一档的干扰上限：干扰最多是有效振幅的几成（小于 1），和上面的名字一一对应
@export var noise_levels: PackedFloat32Array = [0.3, 0.2, 0.15, 0.1, 0.05]  # 每一档的底噪：噪音是有效振幅的几成，和上面的名字一一对应
@export var amplitude_min := 0.8  # 每一位有效信号的振幅，最小
@export var amplitude_max := 1.5  # 每一位有效信号的振幅，最大
@export var sample_rate := 64  # 每秒几个采样（设计暂定 64）
@export var random_seed := 0  # 随机种子：0 = 每次运行都不一样；填别的数，每次运行都一样（方便对比）

# ============================================================
# 成员变量：脚本内部使用的状态（下划线开头 = 只在本脚本内部用）
# ============================================================
var _rng := RandomNumberGenerator.new()  # 调试锁用的随机数
var _seeded := false  # 随机数有没有定好种子；第一次采集时定一次
var _code := ""  # 这次这把锁的密码；capture() 每次重新随机
var _symbol_seconds := 0  # 这次这把锁每一位发几秒；capture() 每次重新随机
var _total_seconds := 0  # 这次录音一共几秒 = 两圈 + 尾巴；capture() 算出来
var _level := -1  # 现在轮到第几档噪声；capture() 每次先往后挪一档，所以第一次采集是第 0 档（A）

# ============================================================
# 功能函数
# ============================================================
## 调试场景开始时、点"重新采集"时调用：像玩家的平板一样采集一次，交回录音 {"samples", "sample_rate", "digit_count"}。
## 调试时每次都换一把新锁：密码和每位时长重新随机，录音长度按"两圈 + 尾巴"算出来，再轮到下一档噪声（A → B → … → E → A）。
## 采集失败（设置解不开）时交回空的字典。
func capture() -> Dictionary:
	if not _seeded:  # 如果还没定过种子（第一次采集）
		if random_seed != 0:  # 如果检查器里填了种子
			_rng.seed = random_seed  # 用这个种子，每次运行都一样
		else:  # 其他情况下
			_rng.randomize()  # 每次运行都不一样
		_seeded = true  # 记下已经定好，以后不再改
	_code = _random_code()  # 首先给这把新锁随机一个密码
	_symbol_seconds = _rng.randi_range(symbol_seconds_min, symbol_seconds_max)  # 然后随机每一位发几秒
	_total_seconds = _symbol_seconds * digit_count * MIN_CYCLES + tail_seconds  # 录音长度 = 一圈 × 两圈 + 尾巴，保证分析界面的周期按钮里有正确答案
	var carriers := LockeSignal.make_carriers(digit_count, amplitude_min, amplitude_max, _rng)  # 挑好这把锁每一位的有效信号
	_level = (_level + 1) % level_names.size()  # 轮到下一档；最后一档之后回到第一档
	var samples := LockeSignal.record(_code, carriers, _symbol_seconds, _total_seconds, sample_rate, interference_levels[_level], noise_levels[_level], _rng)  # 采集：用这一档的干扰和底噪算出一段录音
	if samples.is_empty():  # 如果这组设置解不开
		push_warning("调试：这组设置采集失败（有效振幅太小，柱子上看不出差别）")  # 在输出面板提醒
		return {}
	print("调试：" + answer_text().replace("\n", "，"))  # 在输出面板也写一份答案，方便对照
	return {"samples": samples, "sample_rate": sample_rate, "digit_count": digit_count}  # 交回录音（键和 LockeAnalyzer 的 KEY_… 一样）


## 调试场景每次采集后调用：说出这次的正确答案和噪声档，写在分析界面外面给用户检查难度（玩家看不到）。
## 例如"密码 3025\n每位 2 秒，一圈 8 秒\n录音 19 秒\n噪声档 B：干扰上限 0.70，底噪 0.20"。
func answer_text() -> String:
	if _level < 0:  # 如果还没采集过
		return ""  # 什么都不写
	var lines := PackedStringArray()  # 一行一样东西，最后连起来
	lines.append("密码 %s" % _code)  # 第一行：这把锁的密码
	lines.append("每位 %d 秒，一圈 %d 秒" % [_symbol_seconds, _symbol_seconds * digit_count])  # 第二行：正确的每位时长和循环周期
	lines.append("录音 %d 秒" % _total_seconds)  # 第三行：录音总长
	lines.append("噪声档 %s：干扰上限 %.2f，底噪 %.2f" % [level_names[_level], interference_levels[_level], noise_levels[_level]])  # 第四行：这一档的名字和两个数
	return "\n".join(lines)  # 用换行连起来，交给调试场景的答案标签


## capture() 调用：随机一个 digit_count 位的密码，每一位 0–9，交回字符串（例如 "3025"）。
func _random_code() -> String:
	var code := ""  # 从空的开始
	for i in digit_count:  # 有几位就挑几次
		code += str(_rng.randi_range(0, DIGIT_MAX))  # 每次在后面接上一个 0–9 的数字
	return code  # 交回去，capture() 拿它当这把锁的密码
