# ============================================================
# 类声明：继承自谁、整个脚本是做什么的
# ============================================================
extends Node  # base.tscn 里的一个普通节点；它只监听一个调试按键
## A6 Use It：我们在运行中的游戏里按 V 来关掉或重新打开垂直同步，这样做 FPS 对比时帧数可以超过
## 显示器的刷新率。它只改窗口的垂直同步模式，从不改游戏状态，也不改任何项目设置。
## 游戏没有用到 V。一开始试的是 F10，但没反应：在 Windows 上 F10 是系统菜单键。F9 被 A5 截图工具占了，F7 / F8 在编辑器里是暂停和停止运行。

# ============================================================
# 常量：调试按键
# ============================================================
const TOGGLE_KEY := KEY_V  # 我们按来切换垂直同步的键


# ============================================================
# 引擎回调：Godot 在固定时机自动调用的函数
# ============================================================
## 当一个输入事件到达这个节点、而且别的东西都没处理它时，Godot 会调用这个功能。我们只处理 V。
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == TOGGLE_KEY:  # 如果这是一次新的 V 按下
		var off := DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_DISABLED  # 首先我们读出现在垂直同步是不是关着的
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if off else DisplayServer.VSYNC_DISABLED)  # 然后我们把它翻过来
		print("[vsync] %s" % ("on" if off else "off"))  # 然后我们说出它变成了哪一边，让 profiler 的读数能标注清楚
