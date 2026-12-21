# ============================================================
# 类声明：类名、继承自谁、整个脚本是做什么的
# ============================================================
class_name LockeApp  # 全局类名：洛克软件本身（外壳）
extends TabContainer  # 继承 TabContainer：几个界面叠在一起，同一时间只显示一个（标签栏关掉了，由这个脚本决定显示哪个）
## 洛克软件的外壳：管"现在显示哪个界面"，以及界面之间怎么走（用户 2026-12-16、2026-12-17 定）。
## 搜索（找到的锁列成"找到 + 锁名"的按钮，右上角"帮助"）→ 点一把锁 → 加载（平板采集信号）→ 解密（分析界面）
## → 锁打开了：解锁成功；离开范围、采集失败：解锁失败 → 几秒后回到搜索。
## 它看不到游戏世界（规矩 7b、7c）：附近有哪些锁、录音、锁开没开，都问打开它时交进来的数据入口。
## 游戏里这个入口以后由平板系统交进来，单独运行时（debug/locke/ 里的调试场景）是替身入口 debug_locke_source.gd，外壳自己分不出来。

# ============================================================
# 常量：结构上固定、永远不调的数
# ============================================================
const KEY_LOCK_ID := "id"  # 锁的字典里："锁的编号"这个键（数据入口用它认锁）
const KEY_LOCK_NAME := "name"  # 锁的字典里："锁的名字"这个键（按钮上显示；可以是翻译键）
const NO_LOCK := ""  # "现在没在解哪把锁"用空字符串表示
const LOCK_BUTTON_VARIATION := &"LockeLockButton"  # 锁按钮用主题里的这个样式（大一号的字，见 locke_theme.tres）
const TEXT_TRANSLATIONS: Array[Translation] = [  # 洛克自己的翻译表（locke_text.csv 导入后生成的两个文件）
	preload("res://computer_system/apps/locke/locke_text.en.translation"),  # 英文
	preload("res://computer_system/apps/locke/locke_text.zh_CN.translation"),  # 中文
]

# ============================================================
# 导出变量（@export）：在检查器里调的手感数字
# ============================================================
@export var load_seconds := 2.0  # 点了锁以后加载几秒（表示平板这几秒里采集原始信号；设计 2 秒）
@export var result_seconds := 3.0  # "解锁失败 / 解锁成功"显示几秒后回到搜索界面（用户 2026-12-17：3 秒）
@export var success_color := Color(0.5, 0.88, 0.72)  # "解锁成功"的字是什么颜色（仪器风格的绿）
@export var fail_color := Color(0.95, 0.38, 0.32)  # "解锁失败"的字是什么颜色（红）

# ============================================================
# 成员变量：脚本内部使用的状态（下划线开头 = 只在本脚本内部用）
# ============================================================
static var _texts_registered := false  # 翻译表登记过没有；整个游戏只登记一次
var _lock_source: Node  # 交进来的数据入口：它必须有 get_nearby_locks()、capture(lock_id) 两个函数和 nearby_locks_changed、lock_opened(lock_id) 两个信号
var _lock_id := NO_LOCK  # 现在正在解的锁的编号；点锁按钮时记下，回到搜索时清掉
var _lock_name := ""  # 那把锁的名字；加载界面上写"正在采集 XX 的信号"

# ============================================================
# 节点引用（@onready）：场景里会用到的子节点（% 开头 = 场景里标了"唯一名称"的节点）
# ============================================================
@onready var _search_page: Control = %SearchPage  # 第 1 个界面：搜索，找到的锁也列在这里
@onready var _lock_list: VBoxContainer = %LockList  # 搜索界面上放"找到 + 锁名"按钮的地方
@onready var _help_button: Button = %HelpButton  # 搜索界面右上角的"帮助"
@onready var _help_page: Control = %HelpPage  # 帮助界面：教玩家怎么用洛克
@onready var _help_back_button: Button = %HelpBackButton  # 帮助界面右上角的"返回"
@onready var _loading_page: Control = %LoadingPage  # 加载界面
@onready var _loading_label: Label = %LoadingLabel  # 加载界面上"正在采集 XX 的信号"
@onready var _loading_bar: ProgressBar = %LoadingBar  # 加载界面上的进度条
@onready var _load_timer: Timer = %LoadTimer  # 加载的计时器：到点就去采集
@onready var _analyzer: LockeAnalyzer = %LockeAnalyzer  # 解密界面：做好的分析界面
@onready var _result_page: Control = %ResultPage  # 结果界面："解锁成功"或"解锁失败"
@onready var _result_label: Label = %ResultLabel  # 结果界面的大字
@onready var _reason_label: Label = %ReasonLabel  # 结果界面上失败的原因（成功时空着）
@onready var _countdown_label: Label = %CountdownLabel  # 结果界面上"几秒后回到搜索界面"
@onready var _result_timer: Timer = %ResultTimer  # 结果界面的计时器：到点就回到搜索

# ============================================================
# 引擎回调：Godot 在特定时机自动调用的函数（相当于程序入口，GDScript 没有 main）
# ============================================================
## Godot 把洛克放进场景树时调用（比它的子界面显示文字还早）：我们登记自己的翻译表，所有界面才能显示成文字而不是翻译键。
func _enter_tree() -> void:
	if _texts_registered:  # 如果已经登记过
		return  # 不再登记一次
	for translation in TEXT_TRANSLATIONS:  # 其他情况下，我们把每一张翻译表拿出来
		TranslationServer.add_translation(translation)  # 登记给 Godot
	_texts_registered = true  # 记下登记过了


## Godot 在洛克和它的子界面都准备好以后调用一次：我们接好按钮和计时器，先显示搜索界面。
func _ready() -> void:
	_help_button.pressed.connect(_show_page.bind(_help_page))  # 首先，点"帮助"时翻到帮助界面
	_help_back_button.pressed.connect(_show_page.bind(_search_page))  # 帮助界面点"返回"时翻回搜索界面
	_load_timer.timeout.connect(_on_load_finished)  # 加载到点时叫 _on_load_finished() 去采集
	_result_timer.timeout.connect(_back_to_search)  # 结果显示够了时叫 _back_to_search() 回到搜索
	_show_page(_search_page)  # 最后先显示搜索界面；还没有数据入口时列表是空的，只写"正在寻找可以识别的锁"


## Godot 每一帧调用：加载时推进度条，结果界面上数秒。只改显示，不决定任何事（什么时候换界面由两个计时器决定）。
func _process(_delta: float) -> void:
	var page := get_current_tab_control()  # 首先看现在显示的是哪个界面
	if page == _loading_page and not _load_timer.is_stopped():  # 如果正在加载
		_loading_bar.value = 1.0 - _load_timer.time_left / _load_timer.wait_time  # 进度 = 已经过去的时间占加载总时间的几成
	elif page == _result_page and not _result_timer.is_stopped():  # 其他情况下，如果正在显示结果
		_countdown_label.text = tr("UI_LOCKE_BACK_IN") % ceili(_result_timer.time_left)  # 写"还有几秒回到搜索界面"，不足一秒按一秒算

# ============================================================
# 功能函数
# ============================================================
## 打开洛克的人（以后是平板系统，现在是调试场景）调用一次：交进数据入口，我们开始听它，然后从搜索界面开始。
func open(lock_source: Node) -> void:
	if _lock_source != null:  # 如果之前在听另一个数据入口
		_lock_source.nearby_locks_changed.disconnect(_on_nearby_locks_changed)  # 先不听它的"附近的锁变了"
		_lock_source.lock_opened.disconnect(_on_lock_opened)  # 也不听它的"锁打开了"
	_lock_source = lock_source  # 记下新的数据入口，以后都去它那里问
	_lock_source.nearby_locks_changed.connect(_on_nearby_locks_changed)  # 附近的锁有变化时叫 _on_nearby_locks_changed()
	_lock_source.lock_opened.connect(_on_lock_opened)  # 有锁打开时叫 _on_lock_opened()
	_back_to_search()  # 然后回到搜索界面，按现在附近的锁列出按钮


## 换界面都走这里：翻到 page 这个界面。按界面节点查它是第几个，所以在场景树里调换界面的顺序也不会翻错。
func _show_page(page: Control) -> void:
	current_tab = get_tab_idx_from_control(page)  # 把"现在显示第几个"改成这个界面的编号；TabContainer 会把其他界面藏起来


## open()、结果界面的计时器到点时调用：停掉计时器，忘掉正在解的锁，重新列出附近的锁，翻回搜索界面。
func _back_to_search() -> void:
	_load_timer.stop()  # 首先停掉加载（如果还在加载）
	_result_timer.stop()  # 也停掉结果的倒数
	_lock_id = NO_LOCK  # 现在没在解哪把锁了
	_lock_name = ""  # 名字也清掉
	_refresh_lock_list()  # 然后按现在附近的锁重新列出按钮
	_show_page(_search_page)  # 最后翻到搜索界面


## _back_to_search()、附近的锁变了时调用：把旧按钮全拿掉，按数据入口说的附近的锁，每把锁做一个"找到 + 锁名"的按钮。
func _refresh_lock_list() -> void:
	for child in _lock_list.get_children():  # 首先把旧的按钮一个个拿出来
		_lock_list.remove_child(child)  # 马上从列表里拿掉（这一帧就不算在列表里了）
		child.queue_free()  # 再让 Godot 在这一帧结束时删掉它
	if _lock_source == null:  # 如果还没有数据入口（洛克还没被打开）
		return  # 列表就空着
	for lock: Dictionary in _lock_source.get_nearby_locks():  # 然后数据入口说附近有几把锁，我们就一把一把做按钮
		var button := Button.new()  # 新做一个按钮
		button.text = tr("UI_LOCKE_FOUND") % tr(lock[KEY_LOCK_NAME])  # 按钮上写"找到 门锁 01"；锁名如果是翻译键也翻成文字
		button.theme_type_variation = LOCK_BUTTON_VARIATION  # 用大一号的字
		button.pressed.connect(_on_lock_chosen.bind(lock[KEY_LOCK_ID], lock[KEY_LOCK_NAME]))  # 点它时叫 _on_lock_chosen()，带上这把锁的编号和名字
		_lock_list.add_child(button)  # 放进列表，显示在"正在寻找可以识别的锁"下面


## 玩家点了一个"找到 + 锁名"按钮时调用：记下这把锁，翻到加载界面，开始加载计时。
func _on_lock_chosen(lock_id: String, lock_name: String) -> void:
	_lock_id = lock_id  # 首先记下现在解的是哪把锁；之后离开范围、锁打开都按它来认
	_lock_name = lock_name  # 记下名字
	_loading_label.text = tr("UI_LOCKE_LOADING") % tr(lock_name)  # 加载界面上写"正在采集 门锁 01 的信号"
	_loading_bar.value = 0.0  # 进度条从头开始；之后 _process() 一点点推满
	_load_timer.start(load_seconds)  # 开始计时；到点时 _on_load_finished() 去采集
	_show_page(_loading_page)  # 最后翻到加载界面


## 加载计时到点时调用：问数据入口要这把锁的录音，交给解密界面并翻过去；要不到就算解锁失败。
func _on_load_finished() -> void:
	var recording: Dictionary = _lock_source.capture(_lock_id)  # 首先请数据入口采集这把锁的信号（游戏里由锁那边算录音）
	if recording.is_empty():  # 如果什么都没采到
		_show_result(false, "UI_LOCKE_FAIL_NO_SIGNAL")  # 算解锁失败，原因是没采到信号
		return  # 不往下走
	_analyzer.show_recording(recording)  # 其他情况下，把录音交给解密界面，从头开始破译
	_show_page(_analyzer)  # 翻到解密界面


## 数据入口说"附近的锁变了"时调用（玩家走近、走远，锁被打开后不再列出……）：重新列按钮；如果正在解的那把锁不在附近了，就算解锁失败。
func _on_nearby_locks_changed() -> void:
	_refresh_lock_list()  # 首先按新的情况重新列按钮（就算现在不在搜索界面，回来时也是最新的）
	if _is_working_on_lock() and not _lock_is_nearby(_lock_id):  # 如果正在加载或解密，而那把锁已经不在附近了
		_show_result(false, "UI_LOCKE_FAIL_OUT_OF_RANGE")  # 算解锁失败，原因是离开了范围（像蓝牙断开）


## 数据入口说"有一把锁打开了"时调用：如果打开的就是我们正在解的那把，显示解锁成功。
func _on_lock_opened(lock_id: String) -> void:
	if _is_working_on_lock() and lock_id == _lock_id:  # 如果我们正在加载或解密，而且打开的就是这把锁
		_show_result(true, "")  # 显示解锁成功；成功不用写原因


## _on_nearby_locks_changed()、_on_lock_opened() 调用：问"现在是不是正在解一把锁"，也就是在加载界面或解密界面上。
func _is_working_on_lock() -> bool:
	var page := get_current_tab_control()  # 看现在显示的是哪个界面
	return page == _loading_page or page == _analyzer  # 在加载或解密界面上就是正在解


## _on_nearby_locks_changed() 调用：问数据入口说的附近的锁里，有没有编号是 lock_id 的那一把。
func _lock_is_nearby(lock_id: String) -> bool:
	for lock: Dictionary in _lock_source.get_nearby_locks():  # 把附近的锁一把一把看
		if lock[KEY_LOCK_ID] == lock_id:  # 如果找到了编号一样的
			return true  # 它还在附近
	return false  # 看完都没有，就是不在附近了


## 解锁成功或失败时调用：停掉加载，翻到结果界面写出结果和原因，开始倒数；倒数完 _back_to_search() 回到搜索。
## reason_key 是失败原因的翻译键，成功时传空的。
func _show_result(success: bool, reason_key: String) -> void:
	_load_timer.stop()  # 首先停掉加载（加载中离开范围时，它还在计时）
	_result_label.text = tr("UI_LOCKE_SUCCESS") if success else tr("UI_LOCKE_FAILED")  # 大字写"解锁成功"或"解锁失败"
	_result_label.add_theme_color_override("font_color", success_color if success else fail_color)  # 成功用绿字，失败用红字
	_reason_label.text = tr(reason_key) if reason_key != "" else ""  # 失败时在下面写原因，成功时空着
	_reason_label.visible = reason_key != ""  # 没有原因时把这一行藏起来，"几秒后回到搜索界面"就紧挨着大字，不空出一行
	_result_timer.start(result_seconds)  # 开始倒数；_process() 每帧把剩下几秒写在最下面
	_countdown_label.text = tr("UI_LOCKE_BACK_IN") % ceili(result_seconds)  # 先写一次，免得第一帧是空的
	_show_page(_result_page)  # 最后翻到结果界面
