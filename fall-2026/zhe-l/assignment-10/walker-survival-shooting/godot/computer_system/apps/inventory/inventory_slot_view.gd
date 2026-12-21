# ============================================================
# 类声明：类名、继承自谁、整个脚本是做什么的
# ============================================================
class_name InventorySlotView  # 全局类名：背包软件中栏每行左边那个装备格
extends Control  # 自己画（_draw）
## 背包软件中栏每一行左边那个单独的格子（用户 2026-12-17 定）：放着这个槽穿着的那件装备；没穿就是空的，写着槽名。
## 把装备拖到这里就是穿上，从这里拖走就是脱下。它只画和回答，不改任何东西（规则 7b）。


# ============================================================
# 常量
# ============================================================
const SIZE_CELLS := 2  # 装备格是 2 × 2 格（用户 2026-12-18 算中栏宽度时按 2 格算）
const EMPTY_COLOR := Color(0.07, 0.09, 0.13)  # 空着时的底色
const BORDER_COLOR := Color(0.75, 0.8, 0.9)  # 边框的颜色
const SLOT_TEXT_COLOR := Color(0.55, 0.6, 0.7)  # 空着时槽名的颜色


# ============================================================
# 成员变量
# ============================================================
var slot := ""  # 这是哪个槽（rig / belt / backpack / safe_box）；拖到这里时告诉数据入口
var _item = null  # 穿着的那件（普通字典）；没穿是 null
var _preview_on := false  # 拖着东西经过时要不要涂色
var _preview_ok := false  # 涂绿色还是红色


# ============================================================
# 引擎回调
# ============================================================
## Godot 在需要重画时调用：空着就画底色和槽名，穿着就画那件装备；拖着东西经过时涂色；最后画边框。
func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)  # 整个格子
	if _item == null:  # 如果没穿，
		draw_rect(rect, EMPTY_COLOR)  # 画底色
		draw_string(ThemeDB.fallback_font, Vector2(4, size.y / 2 + 4), tr(_slot_key()), HORIZONTAL_ALIGNMENT_CENTER, size.x - 8, InventoryGridView.TEXT_SIZE, SLOT_TEXT_COLOR)  # 中间写槽名，例如"背包"
	else:  # 其他情况下，
		InventoryGridView.draw_item_on(self, rect, _item)  # 画穿着的那件，和格子里的东西一个画法
	if _preview_on:  # 如果正拖着东西经过，
		draw_rect(rect, InventoryGridView.OK_COLOR if _preview_ok else InventoryGridView.BAD_COLOR)  # 涂绿色或红色
	draw_rect(rect, BORDER_COLOR, false, InventoryGridView.THICK_LINE)  # 画粗边框


# ============================================================
# 功能函数：背包窗口调用的
# ============================================================
## 背包窗口每次重新画中栏时调用：告诉我是哪个槽、穿着哪件（没穿是 null）。
func set_slot(slot_name: String, item) -> void:
	slot = slot_name  # 记下槽名
	_item = item  # 记下穿着的那件
	custom_minimum_size = Vector2.ONE * SIZE_CELLS * InventoryGridView.CELL  # 2 × 2 格那么大
	queue_redraw()  # 请 Godot 重画


## 背包窗口在鼠标按下时调用：鼠标在我上面、而且我穿着东西，就交回那件（抓在它的第 0 格）；否则交回空字典。
func pick_at(global_point: Vector2) -> Dictionary:
	if _item == null or not _contains(global_point):  # 如果没穿东西，或者鼠标不在我上面，
		return {}  # 没东西可拿
	return {"uid": _item["uid"], "item": _item, "grab": Vector2i.ZERO, "rotated": false}  # 交回穿着的那件


## 背包窗口拖着东西移动、松手时调用：鼠标在我上面就交回"穿到这个槽"。
func target_at(global_point: Vector2, _drag: Dictionary) -> Dictionary:
	if not _contains(global_point):  # 如果鼠标不在我上面，
		return {}  # 不是我
	return {"kind": "slot", "slot": slot}  # 是穿到我这个槽


## 背包窗口问过数据入口以后调用：整个格子涂绿色或红色。
func set_preview(_target: Dictionary, ok: bool) -> void:
	_preview_on = true  # 要涂
	_preview_ok = ok  # 颜色
	queue_redraw()


## 背包窗口在拖动离开我、或者松手以后调用：不再涂色。
func clear_preview() -> void:
	if not _preview_on:  # 本来就没涂，
		return  # 不用重画
	_preview_on = false
	queue_redraw()


## _draw() 用它：这个槽名字的翻译键（在 inventory_text.csv 里），例如 INV_SLOT_BACKPACK = 背包。
func _slot_key() -> String:
	return "INV_SLOT_" + slot.to_upper()


## pick_at()、target_at() 用它：屏幕上的一个点在不在我上面。
func _contains(global_point: Vector2) -> bool:
	return Rect2(Vector2.ZERO, size).has_point(get_global_transform_with_canvas().affine_inverse() * global_point)  # 换成我自己的坐标再看
