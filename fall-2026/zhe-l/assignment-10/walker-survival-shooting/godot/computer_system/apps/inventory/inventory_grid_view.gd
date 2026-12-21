# ============================================================
# 类声明：类名、继承自谁、整个脚本是做什么的
# ============================================================
class_name InventoryGridView  # 全局类名：背包软件里画一件容器的格子
extends Control  # 自己画（_draw），不用一格一个节点
## 背包软件里一件容器的格子：中栏每件装备右边那一片、右栏打开的箱子，都是它。
## 它只画和回答"鼠标下面是哪一格、哪件东西"，不改任何东西：拖动、松手由背包窗口 InventoryWindow 管，改东西由数据入口管（规则 7b）。
## 画法（用户 2026-12-18 定）：每格 CELL 像素；块和块之间不留空隙，块的边框画粗线表示隔开；块的位置按「容器格子」表的布局 X / Y。
## 能叠的东西不止 1 个时，右下角写个数（用户 2026-12-19 定，1 个不写）。拖着一叠经过同一种、能叠的另一叠时，目标是"合进那一叠"。


# ============================================================
# 常量
# ============================================================
const CELL := 32  # 每格多少像素（用户 2026-12-18 定，平板画布 1280 × 768 上）
const THIN_LINE := 1.0  # 格子之间的细线有多粗
const THICK_LINE := 3.0  # 块的边框有多粗（表示这里隔开了）
const CELL_COLOR := Color(0.07, 0.09, 0.13)  # 空格子的底色
const LINE_COLOR := Color(0.25, 0.3, 0.38)  # 细线的颜色
const BLOCK_COLOR := Color(0.75, 0.8, 0.9)  # 块边框的颜色
const ITEM_COLOR := Color(0.32, 0.34, 0.3)  # 普通物品的颜色
const MEDICAL_COLOR := Color(0.5, 0.22, 0.22)  # 医疗品的颜色
const CONTAINER_COLOR := Color(0.2, 0.3, 0.45)  # 能装东西的物品（包）的颜色
const OK_COLOR := Color(0.2, 0.8, 0.3, 0.45)  # 拖着东西经过、放得下时涂的颜色
const BAD_COLOR := Color(0.9, 0.2, 0.2, 0.45)  # 放不下时涂的颜色
const TEXT_SIZE := 12  # 物品名字的字号
const TEXT_PADDING := 3  # 名字离物品边多少像素
const COUNT_COLOR := Color(1.0, 0.95, 0.7)  # 右下角个数的颜色（淡黄，和名字分开）


# ============================================================
# 成员变量
# ============================================================
var _container: Dictionary = {}  # 要画的容器（数据入口交来的普通字典，见 PlayerInventorySource.get_snapshot()）
var _preview := Rect2i()  # 拖着东西经过时要涂色的那几格（整块布局里的格子坐标）；大小是 0 就不涂
var _preview_ok := false  # 涂绿色（放得下）还是红色


# ============================================================
# 引擎回调
# ============================================================
## Godot 在需要重画时调用（set_container()、set_preview() 会请它重画）：画每块格子、里面的东西，再涂上拖动时的颜色。
func _draw() -> void:
	for block: Dictionary in _container.get("blocks", []):  # 我们一块一块画
		var origin := Vector2(block["x"], block["y"]) * CELL  # 这块左上角在哪（像素）
		var block_size := Vector2(block["w"], block["h"]) * CELL  # 这块多大（像素）
		draw_rect(Rect2(origin, block_size), CELL_COLOR)  # 先铺底色
		for col in range(1, block["w"]):  # 再画竖着的细线
			draw_line(origin + Vector2(col * CELL, 0), origin + Vector2(col * CELL, block_size.y), LINE_COLOR, THIN_LINE)
		for row in range(1, block["h"]):  # 和横着的细线
			draw_line(origin + Vector2(0, row * CELL), origin + Vector2(block_size.x, row * CELL), LINE_COLOR, THIN_LINE)
		for entry: Dictionary in block["items"]:  # 然后画这块里的每件东西
			var cells := _entry_cells(block, entry)  # 它占哪几格
			_draw_item(Rect2(Vector2(cells.position) * CELL, Vector2(cells.size) * CELL), entry["item"])  # 画成一块带名字的色块
		draw_rect(Rect2(origin, block_size), BLOCK_COLOR, false, THICK_LINE)  # 最后画这块的粗边框
	if _preview.size != Vector2i.ZERO:  # 如果正拖着东西经过，
		draw_rect(Rect2(Vector2(_preview.position) * CELL, Vector2(_preview.size) * CELL), OK_COLOR if _preview_ok else BAD_COLOR)  # 把要放的那几格涂成绿色或红色


# ============================================================
# 功能函数：背包窗口调用的
# ============================================================
## 背包窗口每次重新画中栏、右栏时调用：交来要画的容器，我们按它的格子算出自己多大，然后重画。
func set_container(container: Dictionary) -> void:
	_container = container  # 记下要画的容器
	var extent := Vector2i.ZERO  # 整块布局最右下角到哪
	for block: Dictionary in container.get("blocks", []):  # 我们看每一块
		extent = extent.max(Vector2i(block["x"] + block["w"], block["y"] + block["h"]))  # 取最远的那个角
	custom_minimum_size = Vector2(extent * CELL)  # 自己的大小就是整块布局那么大，滚动条按它算
	queue_redraw()  # 请 Godot 重画


## 背包窗口在鼠标按下、双击、右键、Ctrl + 点时调用：问鼠标下面有没有一件东西。有就交回 {"uid", "item", "grab": 抓在它的第几格, "rotated"}，没有就交回空字典。
func pick_at(global_point: Vector2) -> Dictionary:
	var cell := _cell_at(global_point)  # 鼠标在整块布局的哪一格
	var under := _entry_at(cell)  # 问这一格上有没有东西
	if under.is_empty():  # 没有，
		return {}  # 鼠标下面没东西
	var entry: Dictionary = under["entry"]  # 有的话，是这条"放在哪"的记录
	var cells: Rect2i = under["cells"]  # 它占的格子
	return {"uid": entry["item"]["uid"], "item": entry["item"], "grab": cell - cells.position, "rotated": entry["rotated"]}  # 记下抓在它的第几格，拖动时鼠标一直抓着这一格


## pick_at()、target_at() 用它：整块布局的 cell 这一格上是哪件东西。交回 {"entry": 那条记录, "cells": 它占的格子}，没有就交回空字典。
func _entry_at(cell: Vector2i) -> Dictionary:
	for block: Dictionary in _container.get("blocks", []):  # 我们看每一块
		for entry: Dictionary in block["items"]:  # 里面每件东西
			var cells := _entry_cells(block, entry)  # 它占哪几格
			if cells.has_point(cell):  # 如果盖住了这一格，
				return {"entry": entry, "cells": cells}  # 就是它
	return {}  # 这一格是空的


## 背包窗口拖着东西移动、松手时调用：按鼠标的位置和抓着的格子，算出"放到我哪一块的哪一格"。
## 交回 {"kind": "grid", "owner", "block", "x", "y", "rotated", "cells": 要涂色的格子}；鼠标不在任何一块上就交回空字典。
## 如果鼠标下面是另一叠同一种、能叠的东西，交回 {"kind": "stack", "uid": 那一叠, "cells": 那一叠占的格子}（合并，用户 2026-12-19 定）；
## 不同种的、不能叠的照旧按格子放，数据入口会说"重叠了"。
func target_at(global_point: Vector2, drag: Dictionary) -> Dictionary:
	var cell := _cell_at(global_point)  # 鼠标在整块布局的哪一格
	var under := _entry_at(cell)  # 首先看鼠标下面有没有一件东西
	if not under.is_empty():  # 如果有，
		var other: Dictionary = under["entry"]["item"]  # 那件东西
		var dragged: Dictionary = drag["item"]  # 拖着的这件
		if other["uid"] != dragged["uid"] and other.get("id", "") == dragged.get("id", "") and int(other.get("max_stack", 1)) > 1:  # 如果不是它自己、是同一种、而且能叠，
			return {"kind": "stack", "uid": other["uid"], "cells": under["cells"]}  # 目标就是合进那一叠，涂色涂它占的格子
	var blocks: Array = _container.get("blocks", [])  # 我的格子
	for index in blocks.size():  # 我们看鼠标在哪一块上
		var block: Dictionary = blocks[index]
		if not Rect2i(block["x"], block["y"], block["w"], block["h"]).has_point(cell):  # 不在这块上，
			continue  # 看下一块
		var size := InventoryGridView.footprint(drag["item"], drag["rotated"])  # 拖着的东西这样放占几格
		var top_left: Vector2i = cell - drag["grab"]  # 它的左上角在整块布局的哪一格（鼠标抓着它的第 grab 格）
		return {"kind": "grid", "owner": _container["uid"], "block": index, "x": top_left.x - block["x"], "y": top_left.y - block["y"], "rotated": drag["rotated"], "cells": Rect2i(top_left, size)}  # x、y 换成这块里面的坐标
	return {}  # 鼠标不在格子上


## 背包窗口问过数据入口"放得下吗"以后调用：把 target 要放的那几格涂成绿色（ok）或红色。
func set_preview(target: Dictionary, ok: bool) -> void:
	_preview = target["cells"]  # 记下要涂的格子
	_preview_ok = ok  # 记下颜色
	queue_redraw()  # 请 Godot 重画


## 背包窗口在拖动离开我、或者松手以后调用：不再涂色。
func clear_preview() -> void:
	if _preview.size == Vector2i.ZERO:  # 如果本来就没涂，
		return  # 不用重画
	_preview = Rect2i()  # 清掉
	queue_redraw()


## 背包窗口、地面列表、我自己都用它：一件东西这样放（转没转）实际占几格。转了就宽高对调。
static func footprint(item: Dictionary, rotated: bool) -> Vector2i:
	return Vector2i(item["h"], item["w"]) if rotated else Vector2i(item["w"], item["h"])  # 转了 90° 宽高对调


## 背包窗口、地面列表画东西时也用它：画一件东西：一块按种类上色的色块，加一圈边，左上角写名字（太长就截掉）。
func _draw_item(rect: Rect2, item: Dictionary) -> void:
	InventoryGridView.draw_item_on(self, rect, item)  # 交给共用的画法


## 我、拖动时跟着鼠标的影子、地面列表、装备格都用它画一件东西，所以长得一样。不止 1 个的一叠在右下角写个数。
static func draw_item_on(canvas: CanvasItem, rect: Rect2, item: Dictionary) -> void:
	var color := ITEM_COLOR  # 先当它是普通物品
	if item.get("medical", "") != "":  # 如果是医疗品，
		color = MEDICAL_COLOR  # 用红一点的颜色
	elif not item.get("blocks", []).is_empty():  # 如果能装东西，
		color = CONTAINER_COLOR  # 用蓝一点的颜色
	var inner := rect.grow(-1.0)  # 往里缩一像素，旁边的东西之间留一条缝看得清
	canvas.draw_rect(inner, color)  # 铺上颜色
	canvas.draw_rect(inner, color.lightened(0.35), false, THIN_LINE)  # 画一圈亮一点的边
	var font := ThemeDB.fallback_font  # 用默认字体
	canvas.draw_string(font, inner.position + Vector2(TEXT_PADDING, TEXT_PADDING + TEXT_SIZE), canvas.tr(item["name"]), HORIZONTAL_ALIGNMENT_LEFT, inner.size.x - TEXT_PADDING * 2, TEXT_SIZE)  # 左上角写名字，宽度不够就截掉
	var count := int(item.get("count", 1))  # 这一叠有几个
	if count > 1:  # 如果不止 1 个（用户定的：1 个不写），
		canvas.draw_string(font, inner.position + Vector2(TEXT_PADDING, inner.size.y - TEXT_PADDING), str(count), HORIZONTAL_ALIGNMENT_RIGHT, inner.size.x - TEXT_PADDING * 2, TEXT_SIZE, COUNT_COLOR)  # 右下角写个数


## pick_at()、target_at() 用它：屏幕上的一个点在我整块布局的哪一格（可以在格子外面，是负数或者超出）。
func _cell_at(global_point: Vector2) -> Vector2i:
	var local := get_global_transform_with_canvas().affine_inverse() * global_point  # 换成我自己的坐标
	return Vector2i(floori(local.x / CELL), floori(local.y / CELL))  # 除以每格的大小，往下取整


## _draw()、pick_at() 用它：一条"放在哪"的记录在整块布局里占哪几格（块的位置 + 它在块里的位置，转过就宽高对调）。
func _entry_cells(block: Dictionary, entry: Dictionary) -> Rect2i:
	return Rect2i(Vector2i(block["x"] + entry["x"], block["y"] + entry["y"]), InventoryGridView.footprint(entry["item"], entry["rotated"]))
