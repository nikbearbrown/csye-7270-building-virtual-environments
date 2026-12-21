# ============================================================
# 类声明：类名、继承自谁、整个脚本是做什么的
# ============================================================
class_name InventoryGroundView  # 全局类名：背包软件右栏的"地面"
extends Control  # 自己画（_draw）
## 背包软件右栏的"地面"（用户 2026-12-17 定）：把主角脚边地上的东西一行一行罗列出来。
## 把东西拖进来就是扔在地上，从这里拖出去就是捡起来。整块地方都能放（不用对准哪一行）。只画和回答，不改任何东西（规则 7b）。


# ============================================================
# 常量
# ============================================================
const ROW_HEIGHT := 36  # 每一行多高（像素）
const ROW_GAP := 4  # 行和行之间空多少
const PREVIEW_COLOR_OK := Color(0.2, 0.8, 0.3, 0.18)  # 拖着东西经过、能扔下时整块涂的颜色
const PREVIEW_COLOR_BAD := Color(0.9, 0.2, 0.2, 0.18)  # 扔不下时整块涂的颜色
const EMPTY_TEXT_COLOR := Color(0.55, 0.6, 0.7)  # 地上什么都没有时那句话的颜色


# ============================================================
# 成员变量
# ============================================================
var _items: Array = []  # 地上的东西（普通字典），按数据入口给的顺序
var _preview_on := false  # 拖着东西经过时要不要涂色
var _preview_ok := false  # 涂绿色还是红色


# ============================================================
# 引擎回调
# ============================================================
## Godot 在需要重画时调用：一行画一件东西（色块 + 左上角名字 + 左下角大小 + 右下角个数），什么都没有就写一句"脚边没有东西"；拖着东西经过时整块涂色。
func _draw() -> void:
	if _preview_on:  # 如果正拖着东西经过，
		draw_rect(Rect2(Vector2.ZERO, size), PREVIEW_COLOR_OK if _preview_ok else PREVIEW_COLOR_BAD)  # 整块涂色
	if _items.is_empty():  # 如果地上什么都没有，
		draw_string(ThemeDB.fallback_font, Vector2(8, ROW_HEIGHT * 0.6), tr("INV_GROUND_EMPTY"), HORIZONTAL_ALIGNMENT_LEFT, size.x - 16, InventoryGridView.TEXT_SIZE, EMPTY_TEXT_COLOR)  # 写一句"脚边没有东西"
	for index in _items.size():  # 我们一行一行画
		var item: Dictionary = _items[index]
		var rect := _row_rect(index)  # 这一行在哪
		InventoryGridView.draw_item_on(self, rect, item)  # 画成和格子里一样的色块，左上角是名字
		var size_text := "%d × %d" % [item["w"], item["h"]]  # 左下角写它占几格（右下角留给个数）
		draw_string(ThemeDB.fallback_font, rect.position + Vector2(InventoryGridView.TEXT_PADDING + 1, rect.size.y - 4), size_text, HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 6, InventoryGridView.TEXT_SIZE)


# ============================================================
# 功能函数：背包窗口调用的
# ============================================================
## 背包窗口每次重新画右栏时调用：交来地上的东西，我们算出自己至少多高，然后重画。
func set_items(items: Array) -> void:
	_items = items  # 记下地上的东西
	custom_minimum_size.y = maxi(items.size(), 1) * (ROW_HEIGHT + ROW_GAP)  # 至少能放下这么多行；右栏比这高的话我们会被撑满，整块都能放
	queue_redraw()


## 背包窗口在鼠标按下时调用：鼠标在哪一行上就交回那件东西（抓在它的第 0 格），不在任何一行上就交回空字典。
func pick_at(global_point: Vector2) -> Dictionary:
	var local := get_global_transform_with_canvas().affine_inverse() * global_point  # 换成我自己的坐标
	for index in _items.size():  # 我们一行行看
		if _row_rect(index).has_point(local):  # 如果鼠标在这一行上，
			return {"uid": _items[index]["uid"], "item": _items[index], "grab": Vector2i.ZERO, "rotated": false}  # 交回这件
	return {}


## 背包窗口拖着东西移动、松手时调用：鼠标在我这块地方上，就交回"扔到地上"。
func target_at(global_point: Vector2, _drag: Dictionary) -> Dictionary:
	var local := get_global_transform_with_canvas().affine_inverse() * global_point  # 换成我自己的坐标
	if not Rect2(Vector2.ZERO, size).has_point(local):  # 如果不在我上面，
		return {}
	return {"kind": "ground"}  # 扔到地上


## 背包窗口问过数据入口以后调用：整块涂色。
func set_preview(_target: Dictionary, ok: bool) -> void:
	_preview_on = true
	_preview_ok = ok
	queue_redraw()


## 背包窗口在拖动离开我、或者松手以后调用：不再涂色。
func clear_preview() -> void:
	if not _preview_on:
		return
	_preview_on = false
	queue_redraw()


## _draw()、pick_at() 用它：第 index 行在我里面的位置。
func _row_rect(index: int) -> Rect2:
	return Rect2(0, index * (ROW_HEIGHT + ROW_GAP), size.x, ROW_HEIGHT)
