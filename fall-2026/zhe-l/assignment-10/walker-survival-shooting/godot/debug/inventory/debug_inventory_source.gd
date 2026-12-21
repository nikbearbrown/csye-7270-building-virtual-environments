# ============================================================
# 类声明：继承自谁、整个脚本是做什么的
# ============================================================
extends RefCounted  # 只是一份调试用的数据，不进场景树
## 背包软件的替身入口（规则 7b）：背包单独按 F6 跑、或者拷到空项目里跑的时候，代替游戏里的 PlayerInventorySource。
## 长得和它一样：get_snapshot()、query_move()、request_move()、query_use()、request_use()、query_split()、request_split()、request_quick_move() 八个函数，changed 一个信号；背包分不出来。
## 里面的东西全是普通字典：身上穿着一个书包（格子和物品表里的 school_pack 一样，里面一叠 7 个螺丝），地上有几件东西，两个部位在流血；
## 箱子里一颗螺帽和一叠 8 个螺丝。
## 规则只做背包要看得出来的那几条：伸出格子、重叠、自己装自己、穿错槽、槽被占、止血只能用在流血的部位；
## 叠放：同一种才能合、满了不行、合不下的留在原处；拆开至少分 1 个、原来那叠至少留 1 个；Ctrl + 点在身上和右栏之间挪。
## 数是随便填的调试摆设（螺丝一格最多 10 个、各样东西的重量），不是设计数值。show_box 为 true 时右栏是一个 10 × 20 的箱子，否则是地面。


# ============================================================
# 常量
# ============================================================
const BODY_ORDER := ["rig", "belt", "backpack"]  # Ctrl + 点右栏的东西时，按这个顺序找身上的叠和空位（和游戏里一样，保险箱不自动放）


# ============================================================
# 信号
# ============================================================
signal changed  # 东西变了；背包听它重画


# ============================================================
# 成员变量
# ============================================================
var show_box := false  # 右栏显示箱子（true）还是地面（false）；调试场景按需要改
var _next_uid := 1  # 下一件东西的唯一 ID
var _slots := {"rig": null, "belt": null, "backpack": null, "safe_box": null}  # 四个槽各穿着什么
var _ground: Array = []  # 地上的东西
var _box: Dictionary = {}  # 右栏的箱子
var _parts: Array = []  # 11 个部位的血和流血


# ============================================================
# 引擎回调
# ============================================================
## 新建替身时调用一次：摆好身上、地上、箱子里的东西和身体状态。
func _init() -> void:
	var pack := _make("ITEM_SCHOOL_PACK_NAME", 5, 5, "backpack", "", [[1, 3, 0, 2], [4, 2, 1, 3], [1, 3, 5, 2], [4, 3, 1, 0]], 1, 1, 1.0)  # 书包，格子和物品表里一样
	pack["blocks"][3]["items"].append({"item": _make("ITEM_SCREW_ITEM_NAME", 1, 1, "", "", [], 7, 10, 0.01), "x": 0, "y": 0, "rotated": false})  # 书包里先放一叠 7 个螺丝
	_slots["backpack"] = pack  # 穿着书包
	_ground = [  # 地上的东西
		_make("ITEM_BANDAGE_MEDI_ITEM_NAME", 1, 1, "", "stop_bleeding", [], 1, 1, 0.1),
		_make("ITEM_WOOD_BOARD_ITEM_NAME", 3, 1, "", "", [], 1, 1, 1.0),
		_make("ITEM_IRON_BOARD_ITEM_NAME", 2, 2, "", "", [], 1, 1, 1.0),
		_make("ITEM_BROKEN_LCD_ITEM_NAME", 1, 2, "", "", [], 1, 1, 0.2),
	]
	_box = _make("ITEM_SMALL_BOX_NAME", 0, 0, "", "", [[10, 20, 0, 0]])  # 箱子
	_box["blocks"][0]["items"].append({"item": _make("ITEM_NUT_ITEM_NAME", 1, 1, "", "", [], 1, 10, 0.01), "x": 0, "y": 0, "rotated": false})  # 箱子里一颗螺帽
	_box["blocks"][0]["items"].append({"item": _make("ITEM_SCREW_ITEM_NAME", 1, 1, "", "", [], 8, 10, 0.01), "x": 1, "y": 0, "rotated": false})  # 和一叠 8 个螺丝
	var maxes := {"head": 35, "chest": 85, "abdomen": 70, "upper_arm_l": 60, "upper_arm_r": 60, "forearm_l": 50, "forearm_r": 50, "thigh_l": 70, "thigh_r": 70, "calf_l": 60, "calf_r": 60}  # 调试用的血量
	for id: String in maxes:  # 一个个部位
		_parts.append({"id": id, "hp": float(maxes[id]), "max": float(maxes[id]), "bleeding": id in ["forearm_l", "calf_r"]})  # 左小臂、右小腿在流血


# ============================================================
# 功能函数：背包调用的八个
# ============================================================
## 背包要画三栏时调用：交回现在的样子（一份副本，背包改它不会改我们）。每件东西的重量按个数和里面装的算好。
func get_snapshot() -> Dictionary:
	var slots: Array = []
	for slot: String in _slots:  # 四个槽按顺序
		slots.append({"slot": slot, "item": _slots[slot]})
	var side := {"kind": "box", "item": _box} if show_box else {"kind": "ground", "items": _ground}  # 右栏
	var snapshot: Dictionary = {"slots": slots, "side": side, "health": {"dead": false, "parts": _parts}}.duplicate(true)
	for entry: Dictionary in snapshot["slots"]:  # 副本里每件东西算好一共多重
		if entry["item"] != null:
			_fill_weight(entry["item"])
	if show_box:
		_fill_weight(snapshot["side"]["item"])
	else:
		for item: Dictionary in snapshot["side"]["items"]:
			_fill_weight(item)
	return snapshot


## 背包拖着东西经过时调用：只问，不改。
func query_move(uid: int, target: Dictionary) -> String:
	return _move(uid, target, false)


## 背包松手时调用：行就挪过去（放到同类的一叠上就是合并）。
func request_move(uid: int, target: Dictionary) -> String:
	return _move(uid, target, true)


## 背包拖着医疗品经过某个部位时调用：只问。
func query_use(uid: int, part_id: String) -> String:
	return _use(uid, part_id, false)


## 背包把医疗品放在某个部位上时调用：用掉它，止住那个部位的血。
func request_use(uid: int, part_id: String) -> String:
	return _use(uid, part_id, true)


## 背包按住 Shift 拖着一叠经过时调用：只问分出 amount 个放到 target 行不行。
func query_split(uid: int, amount: int, target: Dictionary) -> String:
	return _split(uid, amount, target, false)


## 背包在拆开的面板里按确定时调用：分出 amount 个放到 target。
func request_split(uid: int, amount: int, target: Dictionary) -> String:
	return _split(uid, amount, target, true)


## 背包里 Ctrl + 点一件东西时调用：身上的挪到右栏（箱子第一个空位，或者地上），右栏的收进身上（先补满同类的叠，再找空位）。
func request_quick_move(uid: int) -> String:
	var from := _locate(uid)
	if from.is_empty():
		return "not_found"
	var item: Dictionary = from["item"]
	if _on_body(uid):  # 在身上：
		if not show_box:  # 没开箱子就扔到地上
			return request_move(uid, {"kind": "ground"})
		var spot := _free_spot(_box, item)  # 开着箱子就找箱子第一个空位
		if spot.is_empty():
			return "no_space"
		spot["kind"] = "grid"
		spot["owner"] = _box["uid"]
		return request_move(uid, spot)
	var stored_any := false  # 在右栏：先补满身上同类的叠
	for slot: String in BODY_ORDER:
		if _slots[slot] == null:
			continue
		for block: Dictionary in _slots[slot]["blocks"]:
			for entry: Dictionary in block["items"]:
				if item["count"] > 0 and _merge_reason(item, entry["item"]) == "":
					_merge_into(item, entry["item"])
					stored_any = true
	if item["count"] == 0:  # 全合进去了
		_remove(from)
		changed.emit()
		return ""
	for slot: String in BODY_ORDER:  # 剩下的找空位
		if _slots[slot] == null:
			continue
		var spot := _free_spot(_slots[slot], item)
		if not spot.is_empty():
			spot["kind"] = "grid"
			spot["owner"] = _slots[slot]["uid"]
			return request_move(uid, spot)
	if stored_any:
		changed.emit()
		return "partly_stored"
	return "no_space"


# ============================================================
# 功能函数：内部用的
# ============================================================
## query_move()、request_move() 调用：找到这件东西，检查能不能放到 target，行而且 commit 为 true 就挪过去（或者合进去）。
func _move(uid: int, target: Dictionary, commit: bool) -> String:
	var from := _locate(uid)  # 东西在哪
	if from.is_empty():
		return "not_found"
	if target.get("kind") == "ground" and from["where"] == "ground":  # 地上放回地上，
		return ""  # 不用变
	var reason := _check(from["item"], target)  # 能不能放
	if reason != "" or not commit:  # 不行或者只是问问，
		return reason
	if target["kind"] == "stack":  # 合进同类的一叠
		_merge_into(from["item"], _locate(int(target["uid"]))["item"])
		if from["item"]["count"] == 0:  # 合光了就拿走
			_remove(from)
		changed.emit()
		return ""
	_remove(from)  # 从原来的地方拿走
	_add(from["item"], target)  # 放到新地方
	changed.emit()  # 告诉背包重画
	return ""


## _split() 调用：拆开的规则；行就分出去。
func _split(uid: int, amount: int, target: Dictionary, commit: bool) -> String:
	var from := _locate(uid)
	if from.is_empty():
		return "not_found"
	var item: Dictionary = from["item"]
	if item["max_stack"] <= 1:
		return "not_stackable"
	if amount < 1 or amount >= item["count"]:
		return "bad_split_count"
	if not target.get("kind") in ["grid", "stack", "ground"]:  # 槽、健康页不行
		return "no_target"
	if target["kind"] == "stack" and int(target["uid"]) == uid:  # 拆出来再合回自己
		return "same_stack"
	var piece := item.duplicate(true)  # 分出来的那一叠（先当临时的问）
	piece["uid"] = -1
	piece["count"] = amount
	var reason := _check(piece, target)
	if reason != "" or not commit:
		return reason
	item["count"] -= amount  # 真的分
	piece["uid"] = _next_uid
	_next_uid += 1
	if target["kind"] == "stack":
		_merge_into(piece, _locate(int(target["uid"]))["item"])
		item["count"] += piece["count"]  # 合不下的回到原来那一叠
	else:
		_add(piece, target)
	changed.emit()
	return ""


## _move()、_split() 调用：检查 item 能不能放到 target（不改东西）。
func _check(item: Dictionary, target: Dictionary) -> String:
	match target.get("kind"):
		"ground":
			return ""  # 地上什么都收
		"stack":
			var to := _locate(int(target["uid"]))
			if to.is_empty():
				return "no_target"
			return _merge_reason(item, to["item"])
		"slot":
			if item["equip_slot"] != target["slot"]:  # 不是穿这个槽的，
				return "wrong_slot"
			if _slots[target["slot"]] != null and _slots[target["slot"]]["uid"] != item["uid"]:  # 槽里穿着别的，
				return "slot_taken"
			return ""
		"grid":
			var owner := _find_container(int(target["owner"]))  # 要放进哪个容器
			if owner.is_empty():
				return "no_target"
			if owner["uid"] == item["uid"] or _contains(item, owner["uid"]):  # 放进自己、或者放进自己里面的包，
				return "into_itself"
			var block_index := int(target["block"])
			if block_index < 0 or block_index >= owner["blocks"].size():
				return "no_such_block"
			var block: Dictionary = owner["blocks"][block_index]
			var size := Vector2i(item["h"], item["w"]) if target["rotated"] else Vector2i(item["w"], item["h"])  # 转了就宽高对调
			var rect := Rect2i(int(target["x"]), int(target["y"]), size.x, size.y)  # 要占的格子
			if rect.position.x < 0 or rect.position.y < 0 or rect.end.x > block["w"] or rect.end.y > block["h"]:  # 伸出格子，
				return "out_of_block"
			for entry: Dictionary in block["items"]:  # 和已有的东西比
				if entry["item"]["uid"] == item["uid"]:  # 它自己原来的位置不算
					continue
				var other_size := Vector2i(entry["item"]["h"], entry["item"]["w"]) if entry["rotated"] else Vector2i(entry["item"]["w"], entry["item"]["h"])
				if rect.intersects(Rect2i(entry["x"], entry["y"], other_size.x, other_size.y)):  # 重叠，
					return "overlap"
			return ""
	return "no_target"


## 合并的规则：同一叠、不同种、不能叠、满了都不行。
func _merge_reason(item: Dictionary, stack: Dictionary) -> String:
	if stack["uid"] == item["uid"]:
		return "same_stack"
	if stack["id"] != item["id"]:
		return "different_kind"
	if stack["max_stack"] <= 1:
		return "not_stackable"
	if stack["count"] >= stack["max_stack"]:
		return "stack_full"
	return ""


## 把 item 尽量合进 stack：能合多少合多少，剩下的留在 item 里。
func _merge_into(item: Dictionary, stack: Dictionary) -> void:
	var moved := mini(item["count"], stack["max_stack"] - stack["count"])
	stack["count"] += moved
	item["count"] -= moved


## query_use()、request_use() 调用：止血只能用在流血的部位上；commit 为 true 就用掉这件、止住血。
func _use(uid: int, part_id: String, commit: bool) -> String:
	var from := _locate(uid)
	if from.is_empty():
		return "not_found"
	if from["item"]["medical"] != "stop_bleeding":  # 不是止血的东西，
		return "not_medical"
	for part: Dictionary in _parts:
		if part["id"] != part_id:
			continue
		if not part["bleeding"]:  # 没流血，
			return "not_bleeding"
		if commit:  # 真的用，
			_remove(from)  # 用掉
			part["bleeding"] = false  # 止住血
			changed.emit()
		return ""
	return "no_target"


## 按唯一 ID 找东西在哪：身上（包括包里）→ 箱子里 → 地上。
func _locate(uid: int) -> Dictionary:
	for slot: String in _slots:
		var worn = _slots[slot]
		if worn == null:
			continue
		if worn["uid"] == uid:
			return {"item": worn, "where": "slot", "slot": slot}
		var inside := _locate_in(worn, uid)
		if not inside.is_empty():
			return inside
	if show_box:
		var in_box := _locate_in(_box, uid)
		if not in_box.is_empty():
			return in_box
	for item: Dictionary in _ground:
		if item["uid"] == uid:
			return {"item": item, "where": "ground"}
		var in_item := _locate_in(item, uid)
		if not in_item.is_empty():
			return in_item
	return {}


## _locate() 调用：在一个容器里面（一层层）找。
func _locate_in(container: Dictionary, uid: int) -> Dictionary:
	for block: Dictionary in container["blocks"]:
		for entry: Dictionary in block["items"]:
			if entry["item"]["uid"] == uid:
				return {"item": entry["item"], "where": "grid", "block": block, "entry": entry}
			var inside := _locate_in(entry["item"], uid)
			if not inside.is_empty():
				return inside
	return {}


## request_quick_move() 调用：这件东西是不是在身上（穿着的，或者装在穿着的东西里）。
func _on_body(uid: int) -> bool:
	for slot: String in _slots:
		var worn = _slots[slot]
		if worn != null and (worn["uid"] == uid or not _locate_in(worn, uid).is_empty()):
			return true
	return false


## request_quick_move() 调用：在 container 里找 item 的第一个空位（每块从上到下、从左到右，先不转再转 90°）。找不到交回空字典。
func _free_spot(container: Dictionary, item: Dictionary) -> Dictionary:
	for index in container["blocks"].size():
		var block: Dictionary = container["blocks"][index]
		for y in block["h"]:
			for x in block["w"]:
				for rotated: bool in [false, true]:
					var spot := {"kind": "grid", "owner": container["uid"], "block": index, "x": x, "y": y, "rotated": rotated}
					if _check(item, spot) == "":
						return {"block": index, "x": x, "y": y, "rotated": rotated}
	return {}


## 按唯一 ID 找一个容器：穿着的、箱子、或者装在里面的包。
func _find_container(uid: int) -> Dictionary:
	for slot: String in _slots:
		if _slots[slot] != null and _slots[slot]["uid"] == uid:
			return _slots[slot]
	if show_box and _box["uid"] == uid:
		return _box
	var found := _locate(uid)
	return found["item"] if not found.is_empty() and not found["item"]["blocks"].is_empty() else {}


## _check() 调用：container 里面（一层层）有没有唯一 ID 是 uid 的东西。
func _contains(container: Dictionary, uid: int) -> bool:
	return not _locate_in(container, uid).is_empty()


## 把东西从 from 说的地方拿走。
func _remove(from: Dictionary) -> void:
	match from["where"]:
		"slot":
			_slots[from["slot"]] = null
		"grid":
			from["block"]["items"].erase(from["entry"])
		"ground":
			_ground.erase(from["item"])


## 把东西放到 target 说的地方（已经检查过了）。
func _add(item: Dictionary, target: Dictionary) -> void:
	match target["kind"]:
		"slot":
			_slots[target["slot"]] = item
		"grid":
			_find_container(int(target["owner"]))["blocks"][int(target["block"])]["items"].append({"item": item, "x": int(target["x"]), "y": int(target["y"]), "rotated": bool(target["rotated"])})
		"ground":
			_ground.append(item)


## get_snapshot() 调用：在副本里算好一件东西一共多重：一个的重量 × 个数，再加里面装的（一层层往里算）。
func _fill_weight(item: Dictionary) -> float:
	var total: float = item["unit_weight"] * item["count"]
	for block: Dictionary in item["blocks"]:
		for entry: Dictionary in block["items"]:
			total += _fill_weight(entry["item"])
	item["weight"] = total
	return total


## 新建一件调试用的东西（普通字典，和 PlayerInventorySource 交给背包的一样）；blocks 每块写成 [宽, 高, 布局X, 布局Y]。
## 种类（id）就用名字的翻译键：名字一样就是同一种。unit_weight 是一个的重量，get_snapshot() 用它算出 weight。
func _make(name_key: String, w: int, h: int, equip_slot := "", medical := "", blocks: Array = [], count := 1, max_stack := 1, unit_weight := 0.0) -> Dictionary:
	var item := {"uid": _next_uid, "id": name_key, "name": name_key, "description": "", "w": w, "h": h, "equip_slot": equip_slot, "medical": medical,
		"count": count, "max_stack": max_stack, "unit_weight": unit_weight, "weight": 0.0, "blocks": []}
	_next_uid += 1
	for b: Array in blocks:
		item["blocks"].append({"w": b[0], "h": b[1], "x": b[2], "y": b[3], "items": []})
	return item
