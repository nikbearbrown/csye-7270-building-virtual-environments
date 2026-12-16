# ============================================================
# 类声明：继承自谁、整个脚本是做什么的
# ============================================================
extends Control  # 演示场景的根是一个铺满屏幕的 Control
## 思路本的演示场景：不需要平板系统、也不需要后台，按 F6 就能单独看备忘录窗口（项目规则 7b）。
## 它自己登记思路本的翻译表，再用调试用的替身入口（debug_mome_source.gd，代替后台）打开一份测试文档。
## 它也代替平板系统管窗口：哪个窗口点了"新建"，就在它右下方再开一个空白的新备忘录窗口；窗口点 × 就关掉它，全关完才结束运行。把 computer_system/apps/thought_pad/、computer_system/ui/ 和 debug/thought_pad/ 一起复制到新项目里，打开这个场景就能玩。

# ============================================================
# 常量：定义一次永远不变的值
# ============================================================
const DEMO_DEVICE_UID := 1  # 演示时假装用的那台平板的编号；替身入口不看它，随便给一个就行
const WINDOW_SCENE := preload("res://computer_system/apps/thought_pad/mome_window.tscn")  # 思路本窗口的场景；点"新建"时我们用它再开一个窗口
const NEW_WINDOW_OFFSET := Vector2(32, 32)  # 新窗口比点"新建"的那个窗口往右下挪多少像素，免得完全叠在一起看不出来
const TEXT_TRANSLATIONS: Array[Translation] = [  # 思路本自己的翻译表（mome_text.csv 导入后生成的两个文件）；路径是相对这个脚本的，整个文件夹搬到哪儿都能找到
	preload("res://computer_system/apps/thought_pad/mome_text.en.translation"),  # 英文
	preload("res://computer_system/apps/thought_pad/mome_text.zh_CN.translation"),  # 中文
]

# ============================================================
# 导出变量（@export）：显示在检查器里、可以直接换的东西
# ============================================================
@export var demo_file_uid: int = 1  # 演示打开哪一份测试文档：1 = 只读的"介绍"，2 = 可以打字的"我的笔记"；在检查器里改它再按 F6

# ============================================================
# 成员变量：脚本内部使用的状态（下划线开头 = 只在本脚本内部用）
# ============================================================
var _window_count := 0  # 现在开着几个思路本窗口；_watch_window() 加它，_on_window_close_requested() 减它，减到 0 就结束运行

# ============================================================
# 节点引用（@onready）：场景里会用到的子节点
# ============================================================
@onready var _window: MomeWindow = $MomeWindow  # 要演示的思路本窗口
@onready var _debug_source: Node = $DebugMomeSource  # 调试用的替身入口，代替后台回答问题

# ============================================================
# 引擎回调：Godot 在特定时机自动调用的函数（相当于程序入口，GDScript 没有 main）
# ============================================================
## Godot 把演示场景放进场景树时调用一次，比它的子节点进树还早：我们在这里登记翻译表。
## 必须这么早：按钮一进树就会翻译自己的文字，那时还没有翻译表的话，按钮上就一直显示翻译键。
func _enter_tree() -> void:
	for translation in TEXT_TRANSLATIONS:  # 我们把思路本的每一张翻译表拿出来
		TranslationServer.add_translation(translation)  # 登记给 Godot；单独运行时项目设置里没登记它们，按钮才能显示成文字而不是键


## Godot 在演示场景和它的子节点都准备好以后调用一次：我们开始听场景里那个窗口，再打开一份测试文档。
func _ready() -> void:
	_watch_window(_window)  # 首先开始听场景里本来就有的那个窗口：它的"关闭"和"新建"
	_window.open(DEMO_DEVICE_UID, _debug_source, demo_file_uid)  # 然后用替身入口打开检查器里选的那份测试文档

# ============================================================
# 功能函数：给别人调用，或者由本脚本内部调用的函数
# ============================================================
## _ready() 和 _on_window_new_requested() 调用这个功能：我们开始听这个窗口的"关闭"和"新建"，并把开着的窗口数加 1。
## 每个窗口各接各的：之后哪个窗口要关、哪个窗口点了"新建"，我们都知道是它。
func _watch_window(window: MomeWindow) -> void:
	window.close_requested.connect(_on_window_close_requested.bind(window))  # 首先：这个窗口要关时，叫 _on_window_close_requested()，并告诉它是哪个窗口
	window.new_requested.connect(_on_window_new_requested.bind(window))  # 然后：这个窗口点了"新建"时，叫 _on_window_new_requested()，也告诉它是哪个窗口
	_window_count += 1  # 最后记下又多开了一个窗口


## 玩家在演示里点了某个窗口的"新建"时调用这个功能：我们在那个窗口的右下方再开一个窗口，让它显示一份空白的新备忘录。
## 在游戏里这件事由平板系统做（第 10 步以后），演示场景只是代替它。
func _on_window_new_requested(from_window: MomeWindow) -> void:
	var window: MomeWindow = WINDOW_SCENE.instantiate()  # 首先照着思路本窗口的场景做出一个新窗口
	add_child(window)  # 然后把它放进演示场景；放在最后，所以画在最上面
	window.position = from_window.position + NEW_WINDOW_OFFSET  # 再把它挪到点"新建"的那个窗口的右下方一点
	_watch_window(window)  # 开始听这个新窗口的"关闭"和"新建"
	window.open_new(DEMO_DEVICE_UID, _debug_source)  # 最后让它显示空白的新备忘录；第一次保存时，它会请替身入口在替身的文件夹里建出文件


## 某个窗口确定要关时调用这个功能（窗口已经问过"要保存吗？"）：我们把这个窗口拿掉；一个窗口都不剩时，结束这次运行。
func _on_window_close_requested(window: MomeWindow) -> void:
	window.queue_free()  # 首先把这个窗口拿掉；Godot 在这一帧结束时删掉它
	_window_count -= 1  # 然后记下少了一个窗口
	if _window_count == 0:  # 如果一个窗口都不剩了
		get_tree().quit()  # 我们让 Godot 结束这次运行；效果和你在编辑器里按停止一样
