# ============================================================
# 类声明：类名、继承自谁、整个脚本是做什么的
# ============================================================
class_name InventoryWindow  # 全局类名：背包软件的窗口
extends PanelContainer  # 和此电脑、思路本的窗口一样：一块不透明的底板，里面竖着排标题栏和内容
## 背包软件（物品表软件 ID BAGPACK_APP，平板系统自带，GDD 3.4 / 5.5.1 / 10.3）的窗口：塔科夫式的三栏界面（用户 2026-12-17 定）。
##   左栏：页签"装备 / 健康"。装备页放什么还没定（【待填】）；健康页是小人和各部位的血，把医疗品拖到部位上就是用在那里。
##   中栏：身上的四个槽，从上到下 弹挂、腰挂、背包、保险箱；每行左边是装备格，右边是这件装备自己的格子。
##   右栏：平时是"地面"（脚边地上的东西），按 F 打开箱子以后是那个箱子。
## 拖动：按住鼠标左键拖一件东西，拖着的时候按 R 转 90°（用户 2026-12-18 定，像塔科夫），松手放下；右键或 Esc 取消。
## 经过的地方涂绿色（放得下）或红色（放不下），这是先问数据入口的查询点 query_move() / query_use()；松手再发请求 request_move() / request_use()。
## 叠放（用户 2026-12-19 定）：拖着一叠松在同一种的另一叠上就合并；按住 Shift 拖，松手后弹出小面板问分出几个（默认一半）。
## 快捷操作（用户 2026-12-18 定）：Ctrl + 左键在身上和右栏之间挪；双击"打开"（普通物品开信息面板，容器开它的格子）；
##   没在拖的时候右键弹出菜单：查看 / 打开 / 穿上 / 丢弃，做不了的项不显示。打开的容器和信息面板是浮在三栏上面的小面板，能开好几个。
## 规则 7b：窗口看不到游戏世界，所有东西都从打开时交进来的数据入口 open(source) 问；数据入口是普通数据（字典），挪东西只发请求。
##   游戏里的数据入口是 PlayerInventorySource（玩家那边），调试时是 debug/inventory/debug_inventory_source.gd。
## 规则 7c：它只管自己这块窗口，不碰游戏窗口、鼠标、输入法。R 键是宿主（玩家大脑）在拿着平板时转交进来的。
## 文字都是翻译键：软件自己的在 inventory_text.csv，物品名在物品表转出来的 items/inventory/item_text.csv。


# ============================================================
# 常量
# ============================================================
const ROTATE_ACTION := &"inventory_rotate"  # 拖动时转 90° 的输入动作（项目设置里绑的是 R）
const TAB_EQUIPMENT := 0  # 左栏第一个页签：装备
const TAB_HEALTH := 1  # 左栏第二个页签：健康
const CONTEXT_MENU_SCENE := preload("res://computer_system/ui/context_menu/context_menu.tscn")  # 平板系统工具箱里的右键菜单壳
const MENU_VIEW := 0  # 右键菜单"查看"：开信息面板
const MENU_OPEN := 1  # 右键菜单"打开"：开容器的格子面板（只有容器有）
const MENU_EQUIP := 2  # 右键菜单"穿上"（能穿、而且它的槽空着才有）
const MENU_DROP := 3  # 右键菜单"丢弃"：扔到脚边（已经在地上的没有）
## 信息面板的属性小标签名单（用户 2026-12-18 定）：从上到下挨个问"用不用我"，用得上的排出来。以后加新属性只写一个小标签、加进这里
const INFO_TAG_SCRIPTS := [
	preload("res://computer_system/apps/inventory/info_tags/description_tag.gd"),  # 简介
	preload("res://computer_system/apps/inventory/info_tags/weight_tag.gd"),  # 重量
	preload("res://computer_system/apps/inventory/info_tags/capacity_tag.gd"),  # 容量
]
const PANEL_OFFSET := Vector2(16, 16)  # 新开的浮动面板离鼠标多远（像素），免得盖住刚点的东西
const PANEL_MAX_GRID := Vector2(560, 440)  # 容器面板里的格子最多显示多大（像素），再大就在面板里滚动
const INFO_WIDTH := 260  # 信息面板每行字多宽（像素），太长就换行


# ============================================================
# 信号
# ============================================================
signal close_requested  # 玩家点了右上角的 ×，想关掉这个窗口；平板系统收到后把窗口和任务栏按钮一起删掉
signal minimize_requested  # 玩家点了右上角的 —，想把这个窗口收起来；平板系统收到后把它藏起来、留在任务栏上


# ============================================================
# 成员变量
# ============================================================
var _source: Object = null  # 数据入口：open() 交进来；没交进来时窗口只显示空的三栏
var _views: Array[Control] = []  # 现在画面上能拖、能放的东西（装备格、格子、地面、健康页）；每次重画三栏时重新收集
var _drag: Dictionary = {}  # 正在拖的那件：{"uid", "item", "grab", "rotated"}；空字典 = 没在拖
var _hover_view: Control = null  # 拖着经过的是哪个东西（要涂色的那个）
var _last_mouse := Vector2.ZERO  # 鼠标最后在画布上的位置；按 R 时用它重新算经过哪里
var _snapshot: Dictionary = {}  # 上一次从数据入口拿到的样子；右键菜单、浮动面板按唯一 ID 在里面找东西
var _panels: Array[InventoryFloatPanel] = []  # 开着的浮动面板，从下往上（最后一个在最上面）
var _info_tags: Array = []  # 信息面板的属性小标签（INFO_TAG_SCRIPTS 一个一份）
var _pending_split: Dictionary = {}  # Shift 拖动松手以后、等玩家输个数时记着：{"uid", "target"}；空字典 = 没在等
var _menu_uid := 0  # 右键菜单是对着哪件东西弹出来的
var _context_menu: ContextMenu  # 右键菜单壳（_ready() 里造）
var _split_panel: InventorySplitPanel  # "分出几个？"的小面板（_ready() 里造）


# ============================================================
# 节点引用（@onready）：场景里会用到的子节点
# ============================================================
@onready var _minimize_button: Button = $Layout/TitleBar/MinimizeButton  # 标题栏右边的 — 按钮
@onready var _close_button: Button = $Layout/TitleBar/CloseButton  # 标题栏右边的 × 按钮
@onready var _tabs: TabBar = $Layout/Content/LeftColumn/Tabs  # 左栏的"装备 / 健康"页签
@onready var _equipment_page: Label = $Layout/Content/LeftColumn/EquipmentPage  # 左栏的装备页（放什么还没定）
@onready var _health_scroll: ScrollContainer = $Layout/Content/LeftColumn/HealthScroll  # 左栏的健康页（能滚动）
@onready var _health_view: InventoryHealthView = $Layout/Content/LeftColumn/HealthScroll/HealthView  # 健康页里的小人
@onready var _rows: VBoxContainer = $Layout/Content/MiddleColumn/BodyScroll/Rows  # 中栏：四个槽一行一个
@onready var _side_header: Label = $Layout/Content/RightColumn/SideHeader  # 右栏标题："地面"或者箱子的名字
@onready var _side_content: VBoxContainer = $Layout/Content/RightColumn/SideScroll/SideContent  # 右栏的内容
@onready var _message: Label = $Layout/StatusBar/Message  # 右下角一行字：放不下时写原因
@onready var _ghost: InventoryDragGhost = $DragGhost  # 拖动时跟着鼠标的影子


# ============================================================
# 引擎回调：Godot 在固定时机自动调用的函数（入口）
# ============================================================
## Godot 在窗口和它的子节点都准备好以后调用一次：接好 — 和 × 按钮、两个页签；先画一次空的三栏。
func _ready() -> void:
	_minimize_button.pressed.connect(_on_minimize_button_pressed)  # — 按钮一被点，就叫 _on_minimize_button_pressed()
	_close_button.pressed.connect(_on_close_button_pressed)  # × 按钮一被点，就叫 _on_close_button_pressed()
	_tabs.add_tab("INV_TAB_EQUIPMENT")  # 左栏第一个页签：装备（翻译键，页签显示时自己翻）
	_tabs.add_tab("INV_TAB_HEALTH")  # 第二个：健康
	_tabs.tab_changed.connect(_on_tab_changed)  # 点页签时换页
	visibility_changed.connect(_refresh)  # 从最小化拿出来时重新画一次，免得显示的是收起来之前的样子
	for script: GDScript in INFO_TAG_SCRIPTS:  # 信息面板的属性小标签，一个一份
		_info_tags.append(script.new())
	_context_menu = CONTEXT_MENU_SCENE.instantiate()  # 右键菜单壳
	add_child(_context_menu)
	_context_menu.id_pressed.connect(_on_menu_id_pressed)  # 玩家点了菜单里的哪一项
	_split_panel = InventorySplitPanel.new()  # "分出几个？"的小面板，先藏着
	_split_panel.z_index = 50  # 画在浮动面板上面
	add_child(_split_panel)
	_split_panel.confirmed.connect(confirm_split)  # 按确定就拆
	_split_panel.canceled.connect(func() -> void: _pending_split = {})  # 按取消就算了
	_refresh()  # 先画一次（没有数据入口时是空的三栏）


## Godot 在窗口这块地方收到鼠标动作时调用（被别的窗口盖住的地方收不到）。鼠标在里面的格子、列表上时，动作也会一路传到这里（它们都设成"传给上面"）。
## 浮动面板是 top_level，动作传不上来，所以面板的动作走 _on_panel_gui_input()；两边都交给 _handle_mouse()。
func _gui_input(event: InputEvent) -> void:
	_handle_mouse(event)  # 交给统一的处理


## 浮动面板收到鼠标动作时调用（面板的 gui_input 信号）：左键按下先把这块面板挪到最上面，再照常处理。
func _on_panel_gui_input(event: InputEvent, panel: InventoryFloatPanel) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:  # 如果是左键按下，
		_raise_panel(panel)  # 点到哪块，哪块到最上面
	_handle_mouse(event)  # 然后和窗口自己的鼠标动作一样处理


## _gui_input() 和 _on_panel_gui_input() 调用：
##   左键按下：双击就"打开"，按着 Ctrl 就快速挪，按着 Shift 就开始拆开的拖动，其他情况开始普通的拖动；
##   移动时影子跟着走；松开左键放下；右键：拖着就取消，没在拖就弹出菜单。
## "分出几个？"的面板开着的时候，我们什么都不做，等玩家先回答它。
func _handle_mouse(event: InputEvent) -> void:
	if _split_panel.visible:  # 如果正在问"分出几个？"，
		return  # 先不管别的
	if event is InputEventMouseMotion:  # 如果是鼠标移动，
		_last_mouse = event.global_position  # 记下鼠标在哪
		if not _drag.is_empty():  # 正在拖的话，
			_update_drag()  # 影子跟着走，看经过哪里
		return
	if not event is InputEventMouseButton:  # 其他不是鼠标按键的动作，
		return  # 不管
	_last_mouse = event.global_position  # 记下鼠标在哪
	if event.button_index == MOUSE_BUTTON_LEFT and event.pressed and _drag.is_empty():  # 如果按下左键、还没在拖，
		if event.double_click:  # 如果是双击，
			open_at(event.global_position)  # 打开鼠标下面的东西
		elif event.ctrl_pressed:  # 如果按着 Ctrl，
			quick_move_at(event.global_position)  # 在身上和右栏之间挪
		else:  # 其他情况下，
			begin_drag_at(event.global_position, event.shift_pressed)  # 看鼠标下面有没有东西，有就开始拖（按着 Shift 就是拆开）
	elif event.button_index == MOUSE_BUTTON_LEFT and not event.pressed and not _drag.is_empty():  # 如果松开左键、正在拖，
		finish_drag_at(event.global_position)  # 放下
	elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:  # 如果按的是右键，
		if not _drag.is_empty():  # 拖着的时候，
			cancel_drag()  # 取消，东西留在原处
		else:  # 没在拖的时候，
			open_menu_at(event.global_position)  # 弹出菜单


## Godot 每收到一个输入动作就调用（不管鼠标在哪）：我们只在拖东西的时候管 R（转 90°）和 Esc（取消）。
## 在平板里，键盘是宿主（玩家大脑）转交进画布的；没在拖的时候这里什么都不做，键盘照常给别的东西用。
func _input(event: InputEvent) -> void:
	if _drag.is_empty() or not event is InputEventKey or not event.pressed or event.echo:  # 如果没在拖，或者不是一次新的按键，
		return  # 不管
	if event.is_action(ROTATE_ACTION):  # 如果按的是转 90° 的键（R），
		rotate_drag()  # 转一下
		get_viewport().set_input_as_handled()  # 这个键我们用掉了，画布里别的东西不会再收到它
	elif event.is_action(&"ui_cancel"):  # 如果按的是 Esc，
		cancel_drag()  # 取消
		get_viewport().set_input_as_handled()


# ============================================================
# 功能函数：打开窗口的一方调用的
# ============================================================
## 平板系统（或调试场景）开出窗口以后调用一次：交进数据入口。我们开始听它的 changed，画出三栏。
func open(source: Object) -> void:
	_source = source  # 记下数据入口；之后画三栏、挪东西都问它
	_source.changed.connect(_refresh)  # 它说东西变了，我们就重画
	_refresh()  # 马上画一次


# ============================================================
# 功能函数：拖动（测试也直接调用这几个）
# ============================================================
## 鼠标左键按下时调用：问鼠标下面有没有东西；有就开始拖，影子出现。交回是不是开始拖了。
## split 为 true（按着 Shift）而且这一叠不止 1 个，就是拆开的拖动：松手以后先问分出几个。
func begin_drag_at(global_point: Vector2, split := false) -> bool:
	var picked := _pick_at(global_point)  # 问鼠标下面有没有东西
	if picked.is_empty():  # 没有，
		return false  # 不拖
	_drag = picked  # 就开始拖它（记下唯一 ID、样子、抓在第几格、现在转没转）
	_drag["split"] = split and int(picked["item"].get("count", 1)) > 1  # 按着 Shift、而且不止 1 个，才是拆开
	_ghost.show_item(_drag["item"], _drag["rotated"])  # 影子出现
	_message.text = ""  # 清掉上一次的提示
	_last_mouse = global_point
	_update_drag()  # 马上摆好影子、看经过哪里
	return true


## 拖着的时候按 R 调用：转 90°。抓着的那一格跟着转（横竖对调），影子换成转过的样子，重新看经过哪里。
func rotate_drag() -> void:
	if _drag.is_empty():  # 没在拖，
		return  # 什么都不做
	_drag["rotated"] = not _drag["rotated"]  # 转没转反过来
	var grab: Vector2i = _drag["grab"]  # 原来抓在第几格
	_drag["grab"] = Vector2i(grab.y, grab.x)  # 横竖对调：鼠标还抓着物品上同一格
	_ghost.show_item(_drag["item"], _drag["rotated"])  # 影子换成转过的样子
	_update_drag()  # 重新看经过哪里


## 松开鼠标左键时调用：看松手的地方是哪里，发请求给数据入口；不行就在右下角写原因，东西留在原处。交回数据入口给的结果。
## 拆开的拖动松在行的地方时，不马上拆：弹出"分出几个？"，玩家确定以后 confirm_split() 再拆（这时交回空字符串）。
func finish_drag_at(global_point: Vector2) -> String:
	var target := _target_at(global_point)  # 松手的地方
	var reason := "no_target"  # 先当它没地方放
	if not target.is_empty() and _source != null:  # 如果松在一个能放的地方，
		var view: Control = target["view"]  # 是哪个东西（只给我们自己用，不交给数据入口）
		target.erase("view")
		if _drag.get("split", false):  # 如果是拆开的拖动，
			target.erase("cells")
			reason = _source.query_split(_drag["uid"], 1, target) if target["kind"] != "use" else "no_target"  # 先问这里收不收拆出来的
			if reason == "":  # 收的话，
				_pending_split = {"uid": _drag["uid"], "target": target}  # 记下拆谁、放哪
				_split_panel.open(int(_drag["item"]["count"]), get_global_rect().get_center())  # 在窗口中间问分出几个
		elif target["kind"] == "use":  # 如果是健康页的某个部位，
			reason = _source.request_use(_drag["uid"], target["part"])  # 请数据入口用掉这件、治这个部位
		else:  # 其他情况下是挪过去，
			target.erase("cells")  # 涂色用的格子不用交出去
			reason = _source.request_move(_drag["uid"], target)  # 请数据入口挪过去
		view.clear_preview()  # 不再涂色
	_end_drag()  # 影子消失
	_show_reason(reason if not target.is_empty() else "")  # 不行就写原因（松在空白处就什么都不写，东西留在原处）
	return reason


## "分出几个？"的面板按确定时调用（测试也直接调用）：从记着的那一叠分出 amount 个，放到记着的地方。
## 填的是整叠的个数，就当成把整叠挪过去。交回数据入口给的结果，不行就在右下角写原因。
func confirm_split(amount: int) -> String:
	if _pending_split.is_empty() or _source == null:  # 如果没在等（比如面板被关了两次），
		return "no_target"  # 什么都不做
	var uid: int = _pending_split["uid"]  # 拆哪一叠
	var target: Dictionary = _pending_split["target"]  # 放到哪里
	_pending_split = {}  # 不再等了
	var whole := _find_item(uid).get("count", 0) as int  # 这一叠现在有几个
	var reason: String = _source.request_move(uid, target) if amount >= whole else _source.request_split(uid, amount, target)  # 整叠就挪，不然就拆
	_show_reason(reason)  # 不行就写原因
	return reason


## Ctrl + 左键按下时调用（测试也直接调用）：鼠标下面有东西，就请数据入口在身上和右栏之间挪它。交回结果，不行就写原因。
func quick_move_at(global_point: Vector2) -> String:
	var picked := _pick_at(global_point)  # 鼠标下面是什么
	if picked.is_empty() or _source == null:  # 什么都没有，
		return "no_target"  # 不做
	var reason: String = _source.request_quick_move(picked["uid"])  # 请数据入口挪（它知道东西在身上还是在右栏）
	_show_reason(reason)  # 不行就写原因
	return reason


## 双击时调用（测试也直接调用）："打开"鼠标下面的东西：容器开它的格子面板，普通物品开信息面板。交回开了没有。
func open_at(global_point: Vector2) -> bool:
	var picked := _pick_at(global_point)  # 鼠标下面是什么
	if picked.is_empty():  # 什么都没有，
		return false
	var item: Dictionary = picked["item"]  # 是这件
	var kind := InventoryFloatPanel.KIND_CONTAINER if not item.get("blocks", []).is_empty() else InventoryFloatPanel.KIND_INFO  # 有格子就是容器
	open_panel(kind, item["uid"], global_point)  # 开面板
	return true


## 没在拖时按右键调用：鼠标下面有东西，就弹出这件东西能做的几项。
func open_menu_at(global_point: Vector2) -> void:
	var picked := _pick_at(global_point)  # 鼠标下面是什么
	if picked.is_empty():  # 什么都没有，
		return  # 不弹
	_menu_uid = picked["uid"]  # 记下是对着哪件弹的
	_context_menu.open_at(menu_items_for(_menu_uid), global_point)  # 在鼠标那里弹出来


## open_menu_at() 调用（测试也直接调用）：一件东西的右键菜单里有哪几项（用户 2026-12-18 定：做不了的不显示）。
## 查看一直有；打开只有容器有；穿上要能穿、还没穿着、而且问数据入口穿得上；丢弃要不在地上、而且问数据入口扔得下。
func menu_items_for(uid: int) -> Array[Dictionary]:
	var item := _find_item(uid)  # 在样子里找到这件
	var items: Array[Dictionary] = [{ContextMenu.KEY_ID: MENU_VIEW, ContextMenu.KEY_TEXT: "INV_MENU_VIEW"}]  # 查看
	if item.is_empty() or _source == null:  # 找不到（刚被拿走），
		return items  # 只有查看
	if not item.get("blocks", []).is_empty():  # 如果是容器，
		items.append({ContextMenu.KEY_ID: MENU_OPEN, ContextMenu.KEY_TEXT: "INV_MENU_OPEN"})  # 打开
	if item.get("equip_slot", "") != "" and not _is_worn(uid) and _source.query_move(uid, {"kind": "slot", "slot": item["equip_slot"]}) == "":  # 如果能穿、还没穿着、而且穿得上，
		items.append({ContextMenu.KEY_ID: MENU_EQUIP, ContextMenu.KEY_TEXT: "INV_MENU_EQUIP"})  # 穿上
	if not _is_on_ground(uid) and _source.query_move(uid, {"kind": "ground"}) == "":  # 如果不在地上、而且扔得下，
		items.append({ContextMenu.KEY_ID: MENU_DROP, ContextMenu.KEY_TEXT: "INV_MENU_DROP"})  # 丢弃
	return items


## 玩家点了右键菜单里的一项时调用（菜单壳的 id_pressed；测试也直接调用）：照着做。
func _on_menu_id_pressed(id: int) -> void:
	var item := _find_item(_menu_uid)  # 菜单是对着这件弹的
	if item.is_empty() or _source == null:  # 已经不在了，
		return
	match id:
		MENU_VIEW:  # 查看：开信息面板
			open_panel(InventoryFloatPanel.KIND_INFO, _menu_uid, _last_mouse)
		MENU_OPEN:  # 打开：开容器的格子面板
			open_panel(InventoryFloatPanel.KIND_CONTAINER, _menu_uid, _last_mouse)
		MENU_EQUIP:  # 穿上：请数据入口穿到它的槽上
			_show_reason(_source.request_move(_menu_uid, {"kind": "slot", "slot": item["equip_slot"]}))
		MENU_DROP:  # 丢弃：请数据入口扔到脚边
			_show_reason(_source.request_move(_menu_uid, {"kind": "ground"}))


## 双击、右键菜单调用（测试也直接调用）：开一块浮动面板，显示唯一 ID 是 uid 的东西（kind 是容器面板或信息面板）。
## 同一件东西的同一种面板已经开着，就只把它挪到最上面。新面板摆在 at 旁边，不伸出窗口。
func open_panel(kind: String, uid: int, at: Vector2) -> InventoryFloatPanel:
	for panel in _panels:  # 我们先看是不是已经开着
		if panel.kind == kind and panel.uid == uid:  # 如果开着，
			_raise_panel(panel)  # 挪到最上面
			return panel
	var panel := InventoryFloatPanel.new()  # 其他情况下新开一块
	panel.kind = kind
	panel.uid = uid
	add_child(panel)  # 放进窗口（它是 top_level，不跟窗口排版）
	panel.gui_input.connect(_on_panel_gui_input.bind(panel))  # 面板上的鼠标动作交给我们
	panel.close_requested.connect(close_panel)  # 点 × 就关
	_panels.append(panel)  # 放在最上面
	_refresh()  # 重画：面板里的内容也在这时放进去
	var area := get_global_rect()  # 窗口在画布上占的地方
	var wanted := at + PANEL_OFFSET  # 想放在鼠标右下一点
	panel.global_position = Vector2(clampf(wanted.x, area.position.x, maxf(area.end.x - panel.size.x, area.position.x)), clampf(wanted.y, area.position.y, maxf(area.end.y - panel.size.y, area.position.y)))  # 不伸出窗口
	return panel


## 面板点 × 时调用（测试也直接调用）：关掉这块面板。
func close_panel(panel: InventoryFloatPanel) -> void:
	_panels.erase(panel)  # 不再算开着的面板
	panel.queue_free()  # 删掉


## 拖着的时候按右键或 Esc 调用：不拖了，东西留在原处。
func cancel_drag() -> void:
	if _hover_view != null:  # 如果正在给某个东西涂色，
		_hover_view.clear_preview()  # 清掉
	_end_drag()


# ============================================================
# 功能函数：内部用的
# ============================================================
## 鼠标移动、开始拖、按 R 以后调用：影子摆到鼠标抓着的位置，问经过的地方放不放得下，涂上颜色。
func _update_drag() -> void:
	var grab: Vector2i = _drag["grab"]  # 抓在第几格
	_ghost.position = _last_mouse - (Vector2(grab) + Vector2(0.5, 0.5)) * InventoryGridView.CELL  # 影子摆好：鼠标在抓着的那一格中间
	var target := _target_at(_last_mouse)  # 经过的地方
	var view: Control = target.get("view")  # 是哪个东西
	if _hover_view != null and _hover_view != view:  # 如果离开了刚才涂色的那个，
		_hover_view.clear_preview()  # 把它的颜色清掉
	_hover_view = view  # 记下现在经过的
	if view == null or _source == null:  # 如果没经过能放的地方，
		return  # 不用涂
	var question := target.duplicate()  # 交给数据入口的问题（去掉只给我们用的东西）
	question.erase("view")
	question.erase("cells")
	var reason: String  # 查询点的回答
	if _drag.get("split", false):  # 如果是拆开的拖动，问"分出 1 个放这里行不行"（健康页不收拆出来的）
		reason = "no_target" if target["kind"] == "use" else _source.query_split(_drag["uid"], 1, question)
	elif target["kind"] == "use":  # 如果经过健康页的某个部位，
		reason = _source.query_use(_drag["uid"], target["part"])  # 问能不能用在这里
	else:  # 其他情况下，
		reason = _source.query_move(_drag["uid"], question)  # 问挪过去行不行
	view.set_preview(target, reason == "")  # 行就涂绿色，不行就涂红色


## begin_drag_at()、quick_move_at()、open_at()、open_menu_at() 用它：问鼠标下面的东西有没有一件物品。有就交回 {"uid", "item", "grab", "rotated"}。
func _pick_at(global_point: Vector2) -> Dictionary:
	for view in _views_at(global_point):  # 我们一个个问（鼠标在浮动面板上就只问那块面板）
		if not view.is_visible_in_tree():  # 看不见的（比如没切到的页）跳过
			continue
		var picked: Dictionary = view.pick_at(global_point)  # 问它鼠标下面有没有东西
		if not picked.is_empty():  # 如果有，
			return picked
	return {}  # 鼠标下面没东西


## _pick_at()、_target_at() 用它：鼠标在哪些东西上面。鼠标在某块浮动面板上（从最上面那块往下找），就只算那块面板里的；其他情况是三栏里的。
func _views_at(global_point: Vector2) -> Array[Control]:
	for index in range(_panels.size() - 1, -1, -1):  # 从最上面那块面板往下看
		var panel := _panels[index]
		if Rect2(panel.global_position, panel.size).has_point(global_point):  # 如果鼠标在这块面板上，
			return panel.views  # 只算它里面的（下面的三栏被它盖住了）
	return _views  # 不在任何面板上：三栏里的


## finish_drag_at()、_update_drag() 用它：问每个能放的东西"鼠标在你上面吗，放到你哪里"。第一个说是的就是它（附上是哪个东西）。
func _target_at(global_point: Vector2) -> Dictionary:
	for view in _views_at(global_point):  # 我们一个个问（鼠标在浮动面板上就只问那块面板）
		if not view.is_visible_in_tree():  # 看不见的跳过
			continue
		var target: Dictionary = view.target_at(global_point, _drag)  # 问它
		if not target.is_empty():  # 如果说是，
			target["view"] = view  # 记下是哪个东西（涂色用）
			return target
	return {}  # 鼠标不在任何能放的地方上


## 松手、取消以后调用：不拖了，影子消失。
func _end_drag() -> void:
	_drag = {}  # 没在拖了
	_hover_view = null  # 也没在给谁涂色
	_ghost.hide_item()  # 影子消失


## finish_drag_at() 调用：放不下的时候，在右下角写原因（翻译键 INV_REASON_<原因>）；成功就清掉。
func _show_reason(reason: String) -> void:
	_message.text = "" if reason == "" else tr("INV_REASON_" + reason.to_upper())  # 成功就不写


## 打开时、数据入口说东西变了、从最小化拿出来时调用：问数据入口现在的样子，重新画三栏。
func _refresh() -> void:
	if not is_node_ready():  # 如果节点还没准备好（visibility_changed 可能在 _ready() 之前就来），
		return  # 等 _ready() 里那一次
	for old in _rows.get_children() + _side_content.get_children():  # 首先把中栏、右栏原来画的东西都拆掉
		old.get_parent().remove_child(old)  # 马上从画面上拿走，新画的东西不会和它挤在一起
		old.queue_free()  # 等这一帧结束再删掉
	_views.clear()  # 能拖、能放的东西重新收集
	_views.append(_health_view)  # 健康页一直在（切到它才算看得见）
	if _source == null:  # 如果没有数据入口，
		return  # 只显示空的三栏
	var snapshot: Dictionary = _source.get_snapshot()  # 问数据入口现在的样子
	_snapshot = snapshot  # 记下，右键菜单、浮动面板按唯一 ID 在里面找
	_health_view.set_health(snapshot["health"])  # 左栏健康页
	for entry: Dictionary in snapshot["slots"]:  # 中栏：一个槽一行
		_add_slot_row(entry)
	var side: Dictionary = snapshot["side"]  # 右栏
	if side["kind"] == "box":  # 如果是箱子，
		_side_header.text = tr(side["item"]["name"])  # 标题写箱子的名字
		_add_grid(_side_content, side["item"])  # 画箱子的格子
	else:  # 其他情况下是地面，
		_side_header.text = tr("INV_GROUND")  # 标题写"地面"
		var ground := InventoryGroundView.new()  # 一块地面列表
		ground.mouse_filter = Control.MOUSE_FILTER_PASS  # 鼠标动作传给窗口，拖动由窗口管
		ground.size_flags_horizontal = Control.SIZE_EXPAND_FILL  # 撑满右栏的宽
		ground.size_flags_vertical = Control.SIZE_EXPAND_FILL  # 也撑满右栏的高，整块都能放
		_side_content.add_child(ground)
		ground.set_items(side["items"])  # 列出地上的东西
		_views.append(ground)
	for panel in _panels.duplicate():  # 然后重画每块浮动面板
		var item := _find_item(panel.uid)  # 它显示的那件东西现在还在不在
		if item.is_empty():  # 如果不在了（被扔远了、用掉了、合光了），
			close_panel(panel)  # 面板也关掉
		else:  # 其他情况下，
			_fill_panel(panel, item)  # 按新的样子重画
	if not _drag.is_empty():  # 如果重画的时候正拖着东西，
		_update_drag()  # 按新的样子重新涂色


## _refresh() 调用：中栏加一行：左边装备格，右边这件装备自己的格子（没穿就只有装备格）。
func _add_slot_row(entry: Dictionary) -> void:
	var row := HBoxContainer.new()  # 一行
	row.mouse_filter = Control.MOUSE_FILTER_PASS  # 鼠标动作传给窗口
	row.add_theme_constant_override("separation", 8)  # 装备格和格子之间空一点
	_rows.add_child(row)
	var slot_view := InventorySlotView.new()  # 左边的装备格
	slot_view.mouse_filter = Control.MOUSE_FILTER_PASS
	slot_view.size_flags_vertical = Control.SIZE_SHRINK_BEGIN  # 贴着这一行的顶上
	row.add_child(slot_view)
	slot_view.set_slot(entry["slot"], entry["item"])  # 告诉它是哪个槽、穿着哪件
	_views.append(slot_view)
	if entry["item"] != null and not entry["item"]["blocks"].is_empty():  # 如果穿着东西、而且它有格子，
		_add_grid(row, entry["item"])  # 右边画它的格子


## _refresh()、_add_slot_row() 调用：在 parent 里加一块格子，画 container 的格子和里面的东西。
func _add_grid(parent: Control, container: Dictionary) -> void:
	var grid := InventoryGridView.new()  # 一块格子
	grid.mouse_filter = Control.MOUSE_FILTER_PASS  # 鼠标动作传给窗口
	grid.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN  # 按自己的大小，不被拉宽
	grid.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	parent.add_child(grid)
	grid.set_container(container)  # 交给它要画的容器
	_views.append(grid)


## _refresh() 调用：按 item 的样子重画一块浮动面板：容器面板放它的格子（太大就在面板里滚动），信息面板放属性小标签用得上的那几行。
func _fill_panel(panel: InventoryFloatPanel, item: Dictionary) -> void:
	panel.set_title(item["name"])  # 标题写名字
	panel.clear_body()  # 拆掉原来的内容
	if panel.kind == InventoryFloatPanel.KIND_CONTAINER:  # 如果是容器面板，
		var scroll := ScrollContainer.new()  # 格子太大时在面板里滚动
		scroll.mouse_filter = Control.MOUSE_FILTER_PASS  # 鼠标动作传给面板
		panel.body.add_child(scroll)
		var grid := InventoryGridView.new()  # 这件容器的格子
		grid.mouse_filter = Control.MOUSE_FILTER_PASS
		scroll.add_child(grid)
		grid.set_container(item)  # 画它的格子和里面的东西
		scroll.custom_minimum_size = grid.custom_minimum_size.min(PANEL_MAX_GRID)  # 面板里格子显示多大：不超过上限
		panel.views.append(grid)  # 面板里能拖能放的就是这块格子
	else:  # 其他情况下是信息面板：
		for tag in _info_tags:  # 挨个问属性小标签
			if tag.applies(item):  # 如果这件东西用得上它，
				var line := Label.new()  # 一行字
				line.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED  # 小标签已经翻好了，不再翻
				line.text = tag.get_text(item)  # 写上它给的字
				line.custom_minimum_size.x = INFO_WIDTH  # 固定宽度
				line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # 太长就换行
				panel.body.add_child(line)
	panel.reset_size()  # 面板缩到刚好放下内容


## _on_panel_gui_input()、open_panel() 调用：把这块面板挪到最上面（画在最上面，鼠标也先算它）。
func _raise_panel(panel: InventoryFloatPanel) -> void:
	_panels.erase(panel)  # 从原来的位置拿出来
	_panels.append(panel)  # 放到名单最后（最上面）
	move_child(panel, -1)  # 在窗口里也挪到最后，画在别的面板上面


## 右键菜单、浮动面板、confirm_split() 用它：在上一次的样子里按唯一 ID 找一件东西（身上、右栏、地上，装在包里的也一层层找）。找不到交回空字典。
func _find_item(uid: int) -> Dictionary:
	if _snapshot.is_empty():  # 还没拿到过样子，
		return {}
	var roots: Array = []  # 从哪些东西开始找
	for entry: Dictionary in _snapshot["slots"]:  # 身上穿着的
		if entry["item"] != null:
			roots.append(entry["item"])
	var side: Dictionary = _snapshot["side"]  # 右栏
	roots += [side["item"]] if side["kind"] == "box" else side["items"]  # 箱子，或者地上每件
	for root: Dictionary in roots:  # 一件件往里找
		var found := _find_in(root, uid)
		if not found.is_empty():
			return found
	return {}


## _find_item() 用它：在一件东西里（连它自己）一层层找唯一 ID 是 uid 的那件。
func _find_in(item: Dictionary, uid: int) -> Dictionary:
	if item["uid"] == uid:  # 就是它，
		return item
	for block: Dictionary in item.get("blocks", []):  # 其他情况下看它的每块格子
		for entry: Dictionary in block["items"]:  # 里面每件
			var found := _find_in(entry["item"], uid)  # 再往里找
			if not found.is_empty():
				return found
	return {}


## menu_items_for() 用它：这件东西是不是正穿在某个槽上（穿着的东西再"穿上"没有意义）。
func _is_worn(uid: int) -> bool:
	for entry: Dictionary in _snapshot.get("slots", []):  # 一个个槽看
		if entry["item"] != null and entry["item"]["uid"] == uid:  # 如果这个槽穿的就是它，
			return true
	return false


## menu_items_for() 用它：这件东西是不是直接放在地上（右栏是地面、而且它是地上的一件，不算装在地上的包里的）。
func _is_on_ground(uid: int) -> bool:
	var side: Dictionary = _snapshot.get("side", {})  # 右栏
	if side.get("kind", "") != "ground":  # 右栏是箱子，
		return false  # 地上的东西看不到，当它不在地上
	for item: Dictionary in side["items"]:  # 地上每件
		if item["uid"] == uid:
			return true
	return false


## 玩家点了页签（TabBar 发出 tab_changed）时调用：显示对应的页。
func _on_tab_changed(tab: int) -> void:
	_equipment_page.visible = tab == TAB_EQUIPMENT  # 装备页
	_health_scroll.visible = tab == TAB_HEALTH  # 健康页


## 玩家点了 — 按钮时调用：我们把"玩家想收起窗口"转告给外面。
func _on_minimize_button_pressed() -> void:
	minimize_requested.emit()  # 平板系统收到后把窗口藏起来，以后点任务栏上的按钮再拿出来


## 玩家点了 × 按钮时调用：我们把"玩家想关窗口"转告给外面。
func _on_close_button_pressed() -> void:
	close_requested.emit()  # 平板系统收到后把窗口删掉，想再看只能重新双击背包
