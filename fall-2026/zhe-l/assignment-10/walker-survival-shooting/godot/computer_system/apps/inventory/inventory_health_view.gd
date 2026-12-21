# ============================================================
# 类声明：类名、继承自谁、整个脚本是做什么的
# ============================================================
class_name InventoryHealthView  # 全局类名：背包软件左栏的健康页
extends Control  # 自己画（_draw）
## 背包软件左栏的健康页（GDD 3.4："背包界面会包含身体状态方便拖动药物治疗"）：一个用方块拼成的小人，11 个部位各一块，
## 每块写着部位名、剩多少血 / 最多多少，流血的部位写"流血"。把医疗品拖到某一块上就是用在那个部位（用户 2026-12-18：绷带拖到部位上止血）。
## 只画和回答，不改任何东西（规则 7b）。小人的样子是占位的方块，以后换图只改这里。


# ============================================================
# 常量
# ============================================================
## 每个部位的方块在小人里的位置和大小（像素）。左边的部位画在画面左边，方块上写着"左……"。
const PART_RECTS := {
	"head": Rect2(95, 0, 70, 52),
	"chest": Rect2(85, 56, 90, 72),
	"abdomen": Rect2(85, 132, 90, 60),
	"upper_arm_l": Rect2(16, 56, 65, 72),
	"forearm_l": Rect2(16, 132, 65, 60),
	"upper_arm_r": Rect2(179, 56, 65, 72),
	"forearm_r": Rect2(179, 132, 65, 60),
	"thigh_l": Rect2(85, 196, 43, 92),
	"thigh_r": Rect2(132, 196, 43, 92),
	"calf_l": Rect2(85, 292, 43, 92),
	"calf_r": Rect2(132, 292, 43, 92),
}
const FIGURE_SIZE := Vector2(260, 390)  # 整个小人多大
const FULL_COLOR := Color(0.18, 0.4, 0.22)  # 血满时方块的颜色
const EMPTY_COLOR := Color(0.45, 0.12, 0.12)  # 血空时方块的颜色
const BORDER_COLOR := Color(0.75, 0.8, 0.9)  # 方块边框
const BLEED_COLOR := Color(1.0, 0.35, 0.35)  # "流血"两个字的颜色
const DEAD_COLOR := Color(1.0, 0.35, 0.35)  # 人死了时那句话的颜色
const LINE_HEIGHT := 14  # 方块里每行字占多高


# ============================================================
# 成员变量
# ============================================================
var _health: Dictionary = {}  # 数据入口交来的身体状态：{"dead", "parts": [{"id", "hp", "max", "bleeding"}…]}
var _preview_part := ""  # 拖着医疗品经过哪个部位（要涂色）；空字符串是没有
var _preview_ok := false  # 涂绿色还是红色


# ============================================================
# 引擎回调
# ============================================================
## Godot 在需要重画时调用：每个部位画一块，颜色从绿（满）到红（空）；写部位名、血量、流血；拖着医疗品经过时涂色。
func _draw() -> void:
	var font := ThemeDB.fallback_font  # 默认字体
	for part: Dictionary in _health.get("parts", []):  # 我们一个个部位画
		var rect: Rect2 = PART_RECTS.get(part["id"], Rect2())  # 这个部位的方块在哪
		var ratio := 0.0 if part["max"] <= 0.0 else clampf(part["hp"] / part["max"], 0.0, 1.0)  # 还剩几成血
		draw_rect(rect, EMPTY_COLOR.lerp(FULL_COLOR, ratio))  # 血越少越红
		if _preview_part == part["id"]:  # 如果正拖着医疗品经过这个部位，
			draw_rect(rect, InventoryGridView.OK_COLOR if _preview_ok else InventoryGridView.BAD_COLOR)  # 涂绿色或红色
		draw_rect(rect, BORDER_COLOR, false, InventoryGridView.THIN_LINE)  # 边框
		var text_pos := rect.position + Vector2(2, LINE_HEIGHT)  # 第一行字的位置
		draw_string(font, text_pos, tr("INV_PART_" + String(part["id"]).to_upper()), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 4, InventoryGridView.TEXT_SIZE)  # 部位名
		draw_string(font, text_pos + Vector2(0, LINE_HEIGHT), "%d/%d" % [roundi(part["hp"]), roundi(part["max"])], HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 4, InventoryGridView.TEXT_SIZE)  # 血量
		if part["bleeding"]:  # 如果在流血，
			draw_string(font, text_pos + Vector2(0, LINE_HEIGHT * 2), tr("INV_BLEEDING"), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 4, InventoryGridView.TEXT_SIZE, BLEED_COLOR)  # 写"流血"
	if _health.get("dead", false):  # 如果人死了，
		draw_string(font, Vector2(0, FIGURE_SIZE.y + LINE_HEIGHT), tr("INV_DEAD"), HORIZONTAL_ALIGNMENT_CENTER, FIGURE_SIZE.x, InventoryGridView.TEXT_SIZE, DEAD_COLOR)  # 在小人下面写一句


# ============================================================
# 功能函数：背包窗口调用的
# ============================================================
## 背包窗口每次重画左栏时调用：交来身体状态，重画。
func set_health(health: Dictionary) -> void:
	_health = health  # 记下
	custom_minimum_size = FIGURE_SIZE + Vector2(0, LINE_HEIGHT * 2)  # 小人那么大，下面留一行写"人已经死了"
	queue_redraw()


## 背包窗口在鼠标按下时调用：健康页上没有能拖走的东西，永远交回空字典。
func pick_at(_global_point: Vector2) -> Dictionary:
	return {}


## 背包窗口拖着东西移动、松手时调用：鼠标在哪个部位上，就交回"用在这个部位"。
func target_at(global_point: Vector2, _drag: Dictionary) -> Dictionary:
	var local := get_global_transform_with_canvas().affine_inverse() * global_point  # 换成我自己的坐标
	for id: String in PART_RECTS:  # 我们一个个部位看
		if PART_RECTS[id].has_point(local):  # 如果鼠标在这个部位上，
			return {"kind": "use", "part": id}  # 是用在这个部位
	return {}  # 不在任何部位上


## 背包窗口问过数据入口"能用吗"以后调用：把那个部位涂成绿色或红色。
func set_preview(target: Dictionary, ok: bool) -> void:
	_preview_part = target["part"]
	_preview_ok = ok
	queue_redraw()


## 背包窗口在拖动离开我、或者松手以后调用：不再涂色。
func clear_preview() -> void:
	if _preview_part == "":
		return
	_preview_part = ""
	queue_redraw()
