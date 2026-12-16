# ============================================================
# 类声明：继承自谁、整个脚本是做什么的
# ============================================================
extends Control  # 调试场景的根是一个铺满屏幕的 Control
## 此电脑的调试场景：不需要平板系统、也不需要后台，按 F6 就能单独看此电脑窗口（项目规则 7b）。
## 它自己登记此电脑的翻译表，再用替身入口（debug_file_source.gd）打开窗口。把 computer_system/apps/this_pc/、computer_system/ui/ 和 debug/this_pc/ 一起复制到新项目里，打开这个场景就能玩。

# ============================================================
# 常量：定义一次永远不变的值
# ============================================================
const DEMO_DEVICE_UID := 1  # 调试时显示的那台平板的编号；替身入口不看它，随便给一个就行
const TEXT_TRANSLATIONS: Array[Translation] = [  # 此电脑自己的翻译表（this_pc_text.csv 导入后生成的两个文件）；它们在此电脑自己的文件夹里
	preload("res://computer_system/apps/this_pc/this_pc_text.en.translation"),  # 英文
	preload("res://computer_system/apps/this_pc/this_pc_text.zh_CN.translation"),  # 中文
]

# ============================================================
# 节点引用（@onready）：场景里会用到的子节点
# ============================================================
@onready var _window: ThisPCWindow = $ThisPCWindow  # 要演示的此电脑窗口
@onready var _debug_source: Node = $DebugFileSource  # 调试用的替身入口，代替后台回答问题

# ============================================================
# 引擎回调：Godot 在特定时机自动调用的函数（相当于程序入口，GDScript 没有 main）
# ============================================================
## Godot 在调试场景和它的子节点都准备好以后调用一次：我们登记翻译表，再开始听窗口的 × 和"想打开文件"，最后打开窗口。
func _ready() -> void:
	for translation in TEXT_TRANSLATIONS:  # 首先把此电脑的每一张翻译表拿出来
		TranslationServer.add_translation(translation)  # 登记给 Godot；单独运行时项目设置里没登记它们，标题才能显示成文字而不是键（游戏里已经登记过，再登记一次也不会重复）
	_window.close_requested.connect(_on_window_close_requested)  # 然后把我们的 _on_window_close_requested 写进窗口的"我要关闭"名单；调试场景里只有这一个窗口，不用附上是哪一个
	_window.file_open_requested.connect(_on_window_file_open_requested)  # 再把我们的 _on_window_file_open_requested 写进窗口的"想打开文件"名单
	_window.open(DEMO_DEVICE_UID, _debug_source)  # 最后用替身入口打开窗口，窗口马上列出测试树的根目录（桌面、测试文件夹、基地电脑、测试 U 盘）

# ============================================================
# 功能函数：给别人调用，或者由本脚本内部调用的函数
# ============================================================
## 玩家在调试场景里点了窗口的 ×（窗口发出 close_requested）时调用这个功能：我们直接结束这次运行。
## 调试场景里没有桌面、也没有任务栏，窗口关了就什么都不剩，所以像关掉一个单独的程序一样，整个运行窗口一起关掉。
func _on_window_close_requested() -> void:
	get_tree().quit()  # 我们让 Godot 结束这次运行；效果和你在编辑器里按停止一样


## 玩家在调试场景里双击了一个文件（窗口发出 file_open_requested）时调用这个功能：调试场景里没有平板系统、也没有别的软件，我们只在输出面板里写一句，证明窗口确实喊了。
func _on_window_file_open_requested(file_uid: int) -> void:
	print("此电脑调试场景：窗口想打开文件，编号 %d（游戏里由平板系统接着打开）" % file_uid)  # 我们把文件编号写进输出面板
