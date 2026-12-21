# ============================================================
# 类声明：类名、继承自谁、整个脚本是做什么的
# ============================================================
class_name LockeWindow  # 全局类名：洛克软件的窗口
extends PanelContainer  # 和此电脑、思路本、背包的窗口一样：一块不透明的底板，里面竖着排标题栏和内容
## 洛克（物品表软件 ID LOCKE_UNLOCK_APP）在平板上的窗口：标题栏（软件名、—、×）下面放洛克外壳（locke.tscn）。
## 平板系统双击洛克时造一个它，再调用 open(数据入口)；窗口把数据入口原样交给洛克外壳，自己不碰。
## 规则 7b：窗口自己不决定怎么关、怎么收起，只把"玩家想关 / 想收起"喊出去，由打开它的平板系统决定。
## 规则 7c：它只管自己这块窗口，不碰游戏窗口、鼠标、输入法。
## 标题写的是物品表里软件名的翻译键 LOCKE_UNLOCK_APP_NAME（在 computer_system/file_types/file_text.csv）；单独拷到空项目里时没有这张翻译表，标题会显示键本身。

# ============================================================
# 信号
# ============================================================
signal close_requested  # 玩家点了右上角的 ×，想关掉这个窗口；平板系统收到后把窗口和任务栏按钮一起删掉
signal minimize_requested  # 玩家点了右上角的 —，想把这个窗口收起来；平板系统收到后把它藏起来、留在任务栏上

# ============================================================
# 节点引用（@onready）：场景里会用到的子节点
# ============================================================
@onready var _minimize_button: Button = $Layout/TitleBar/MinimizeButton  # 标题栏右边的 — 按钮；玩家点它，我们就发出 minimize_requested
@onready var _close_button: Button = $Layout/TitleBar/CloseButton  # 标题栏右边的 × 按钮；玩家点它，我们就发出 close_requested
@onready var _locke: LockeApp = $Layout/Locke  # 窗口里的洛克外壳；open() 把数据入口交给它

# ============================================================
# 引擎回调：Godot 在固定时机自动调用的函数（入口）
# ============================================================
## Godot 在窗口和它的子节点都准备好以后调用一次：我们开始听 — 和 × 两个按钮有没有被点。
func _ready() -> void:
	_minimize_button.pressed.connect(_on_minimize_button_pressed)  # 首先告诉 — 按钮：一被点，就叫我们的 _on_minimize_button_pressed()
	_close_button.pressed.connect(_on_close_button_pressed)  # 然后告诉 × 按钮：一被点，就叫我们的 _on_close_button_pressed()

# ============================================================
# 功能函数
# ============================================================
## 平板系统造好这个窗口、放进窗口层以后调用一次：交进洛克的数据入口（游戏里是玩家那边的 LockeLockSource）。
## 我们原样交给洛克外壳，它从搜索界面开始，按数据入口说的附近的锁列出按钮。
func open(lock_source: Node) -> void:
	_locke.open(lock_source)  # 交给洛克外壳；以后附近有哪些锁、录音、锁开没开，它都直接问这个入口


## 玩家点了 — 按钮（按钮发出 pressed）时调用这个功能：我们把"玩家想收起窗口"转告给外面。
func _on_minimize_button_pressed() -> void:
	minimize_requested.emit()  # 我们发出 minimize_requested；平板系统收到后把窗口藏起来，洛克在后面接着跑（加载、计时都不停）


## 玩家点了 × 按钮（按钮发出 pressed）时调用这个功能：我们把"玩家想关窗口"转告给外面。
func _on_close_button_pressed() -> void:
	close_requested.emit()  # 我们发出 close_requested；平板系统收到后把窗口删掉，正在解的锁也就不解了，想再解只能重新双击洛克
