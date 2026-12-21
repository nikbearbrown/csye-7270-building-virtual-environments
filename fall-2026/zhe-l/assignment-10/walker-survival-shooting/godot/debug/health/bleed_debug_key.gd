# ============================================================
# 类声明：继承自谁、整个脚本是做什么的
# ============================================================
extends Node  # base.tscn 里的一个普通节点；它只监听一个调试按键
## 调试用：在运行中的游戏里按 K，让主角下一个还没流血的部位开始流血（按 头 → 胸膛 → …… → 右小腿 的顺序），好在背包的健康页上试绷带止血。
## 什么时候真的开始流血还没定（【待填】，见 game-map/health.md），定下来以后这个调试键就可以删掉。
## 它只调用生命值组件的固定函数 start_bleeding()，不直接改数据（规则 4）。K 在游戏里没有别的用处。


# ============================================================
# 常量
# ============================================================
const BLEED_KEY := KEY_K  # 按它让下一个部位流血


# ============================================================
# 导出变量（@export）
# ============================================================
@export var body: Humanoid  # 让谁流血：在 base.tscn 的检查器里连到 Player


# ============================================================
# 引擎回调
# ============================================================
## 一个输入事件到这里、而且别的东西都没处理它时，Godot 调用这个功能。我们只处理 K。
func _unhandled_input(event: InputEvent) -> void:
	if body == null or not event is InputEventKey or not event.pressed or event.echo or event.keycode != BLEED_KEY:  # 如果不是一次新的 K 按下（或者没连好主角），
		return  # 不管
	var health := body.get_health()  # 主角的生命值
	for part: HumanHealth.Part in HumanHealth.Part.values():  # 我们按顺序找
		if not health.is_bleeding(part):  # 第一个还没流血的部位，
			health.start_bleeding(part)  # 让它开始流血
			print("[debug] 流血：", HumanHealth.Part.keys()[part])  # 在输出面板说一声是哪个部位
			return
	print("[debug] 所有部位都已经在流血了")  # 都在流血了
