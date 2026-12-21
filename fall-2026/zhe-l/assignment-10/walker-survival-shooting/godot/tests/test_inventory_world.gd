# ============================================================
# 类声明：继承自谁、整个脚本是做什么的
# ============================================================
extends SceneTree  # 我们从 SceneTree 继承：用 --script 直接运行，不需要场景
## 背包第 3 步和数据入口的无界面测试（见 game-map/inventory.md）：用物品表转出来的真数据、真的人形身体、地上的物品、箱子和 PlayerInventorySource。
## 运行（在工作文件夹里）：./scripts/run-test.sh test_inventory_world.gd 60
## 能证明的：转换脚本生成的 .tres 读得出来、数对得上；按 F 捡东西的顺序（能穿就穿，再按 弹挂 → 腰挂 → 背包 找空位）；放不下时提示；
## 箱子开局的东西；数据入口交出的样子；挪东西（格子 → 格子、转 90°、穿上、扔到地上、从地上捡回来）、放不下时什么都不变；绷带止血；
## 叠放：按 F 先补满已有的叠、只收下一部分时剩下的留在地上、合并、拆开、Ctrl + 点；背的重量。
## 物品表里现在所有东西的最大叠放数都是 1，所以叠放用的螺丝是测试里复制一份螺丝的定义、改个 ID 和叠放数造的（数是例子，不是设计数值）。
## 证明不了的：画面（无界面）；玩家大脑按 F 拿起平板（要真的跑游戏）；腰挂、弹挂（物品表里还没有）。

# ============================================================
# 常量
# ============================================================
const HUMANOID_SCENE := "res://characters/human/humanoid/humanoid.tscn"  # 人形身体

# ============================================================
# 成员变量
# ============================================================
var _passes := 0  # 通过了几项
var _failures := 0  # 失败了几项
var _world: Node3D  # 测试用的小世界
var _body: Humanoid  # 测试用的身体
var _source: PlayerInventorySource  # 数据入口

# ============================================================
# 引擎回调
# ============================================================
## 这个脚本作为 SceneTree 启动时，Godot 调用一次。
func _initialize() -> void:
	_run()

# ============================================================
# 功能函数
# ============================================================
## _initialize() 调用：搭好小世界，按顺序检查，最后打印总结退出。
func _run() -> void:
	TranslationServer.set_locale("zh_CN")  # 用中文对照名字
	_check_catalog()  # 第一部分：物品表转出来的数据
	_world = Node3D.new()  # 一个空的小世界
	root.add_child(_world)
	_body = (load(HUMANOID_SCENE) as PackedScene).instantiate()  # 一个人形身体
	_world.add_child(_body)
	_source = PlayerInventorySource.new()  # 数据入口
	_source.actor = _body
	_world.add_child(_source)
	await process_frame  # 等大家的 _ready() 跑完
	_check_auto_store()  # 第二部分：按 F 捡东西放到哪
	await _check_world_item()  # 第三部分：地上的物品
	await _check_source()  # 第四部分：数据入口挪东西、用绷带
	await _check_stacks()  # 第五部分：叠放（捡起补满、合并、拆开、Ctrl + 点）和背的重量
	_finish()


## 第一部分：转换脚本生成的 .tres 读得出来，书包、绷带、箱子的数和物品表一样。
func _check_catalog() -> void:
	print("== 1. 物品表转出来的数据 ==")
	var pack := ItemCatalog.get_data(&"school_pack")  # 书包
	_check("书包读得出来", pack != null)
	_check("书包穿在背包槽", pack.equip_slot == HumanEquipment.SLOT_BACKPACK)
	_check("书包 5 × 5、1 kg", pack.width == 5 and pack.height == 5 and is_equal_approx(pack.weight, 1.0))
	_check("书包有 4 块格子", pack.grid.size() == 4)
	_check("第 1 块 1×3 在 (0, 2)", _block_is(pack.grid[0], 1, 3, 0, 2))
	_check("第 4 块 4×3 在 (1, 0)", _block_is(pack.grid[3], 4, 3, 1, 0))
	_check("书包带 backpack_label", pack.tags.has("backpack_label"))
	var bandage := ItemCatalog.get_data(&"bandage_medi_item")  # 绷带
	_check("绷带的医疗效果是止血", bandage.medical_effect == ItemData.MEDICAL_STOP_BLEEDING)
	_check("绷带的名字翻译得出来：绷带", tr(bandage.display_name) == "绷带")
	var box := ItemCatalog.get_data(&"small_box")  # 小箱子
	_check("小箱子拿不起来（表里没填宽高）", not box.is_portable())
	_check("小箱子有一块 10 × 20 的格子", box.grid.size() == 1 and _block_is(box.grid[0], 10, 20, 0, 0))
	_check("大写的 ID 也找得到（broken_LCD_item）", ItemCatalog.get_data(&"broken_LCD_item") != null)
	var a := ItemCatalog.make_instance(&"screw_item")  # 新建两颗螺丝
	var b := ItemCatalog.make_instance(&"screw_item")
	_check("新建的两颗螺丝唯一 ID 不一样", a.uid != b.uid)


## 第二部分：auto_store() 的顺序：身上什么都没有时放不下；书包能穿就穿；之后的东西放进书包第一个空位，放不下就转 90° 再试。
func _check_auto_store() -> void:
	print("== 2. 按 F 捡东西放到哪 ==")
	var equipment := _body.get_equipment()
	var screw := ItemCatalog.make_instance(&"screw_item")
	_check("身上什么都没穿：螺丝 → no_space", equipment.auto_store(screw) == HumanEquipment.NO_SPACE)
	var pack := ItemCatalog.make_instance(&"school_pack")
	_check("书包 → 背包槽空着，直接穿上", equipment.auto_store(pack) == HumanEquipment.EQUIP_OK and equipment.get_equipped(HumanEquipment.SLOT_BACKPACK) == pack)
	_check("螺丝 → 放进书包", equipment.auto_store(screw) == HumanEquipment.EQUIP_OK)
	var spot := pack.find_placement(screw)
	_check("螺丝在书包第 1 块的 (0, 0)", spot != null and spot.block == 0 and spot.x == 0 and spot.y == 0)
	var board := ItemCatalog.make_instance(&"wood_board_item")  # 3 × 1 的木板
	_check("木板 → 放进书包", equipment.auto_store(board) == HumanEquipment.EQUIP_OK)
	var board_spot := pack.find_placement(board)
	_check("木板放好了", board_spot != null)
	_check("第 1 块（1 × 3）螺丝下面只剩 2 格，竖着也放不下，所以木板在第 2 块（4 × 2）的 (0, 0)，没转", board_spot.block == 1 and board_spot.x == 0 and board_spot.y == 0 and not board_spot.rotated)
	var second_pack := ItemCatalog.make_instance(&"school_pack")
	_check("第二个书包：槽被占，放不下（5 × 5 太大）→ no_space", equipment.auto_store(second_pack) == HumanEquipment.NO_SPACE)
	pack.take_out(screw)  # 收拾干净，后面的部分从空书包开始
	pack.take_out(board)


## 第三部分：地上的物品：离得近才能捡；提示写"捡起 螺丝"，身上放不下写"螺丝（放不下）"；捡起来以后地上那个就没了。
func _check_world_item() -> void:
	print("== 3. 地上的物品 ==")
	var near := WorldItem.spawn(ItemCatalog.make_instance(&"screw_item"), _world, _body.global_position + Vector3(0.5, 0, 0))  # 脚边一颗螺丝
	var far := WorldItem.spawn(ItemCatalog.make_instance(&"nut_item"), _world, _body.global_position + Vector3(5, 0, 0))  # 远处一颗螺帽
	_check("脚边的螺丝能捡", near.can_interact(_body))
	_check("5 米外的螺帽捡不到", not far.can_interact(_body))
	_check("提示写\"捡起 螺丝\"", near.get_interact_prompt(_body) == "捡起 螺丝")
	var bare: Humanoid = (load(HUMANOID_SCENE) as PackedScene).instantiate()  # 另一个什么都没穿的身体
	_world.add_child(bare)
	await process_frame
	_check("没穿书包的人看：提示写\"螺丝（放不下）\"", near.get_interact_prompt(bare) == "螺丝（放不下）")
	var item := near.get_item()
	near.interact(_body)  # 按 F
	_check("捡起来以后螺丝在书包里", _body.get_equipment().get_equipped(HumanEquipment.SLOT_BACKPACK).find_placement(item) != null)
	_check("地上那个不算地上的物品了", not near.is_in_group(WorldItem.GROUP))
	_body.get_equipment().get_equipped(HumanEquipment.SLOT_BACKPACK).take_out(item)  # 收拾干净
	bare.queue_free()
	far.queue_free()
	await process_frame


## 第四部分：数据入口：交出的样子、挪东西、放不下时什么都不变、穿上脱下、扔到地上再捡回来、绷带止血、走出箱子范围。
func _check_source() -> void:
	print("== 4. 数据入口 ==")
	var changes := [0]  # 数 changed 发了几次（用数组，下面的小函数才改得到它）
	_source.changed.connect(func() -> void: changes[0] += 1)
	var box := StorageBox.new()  # 一个小箱子，开局放一颗螺丝、一卷绷带
	box.item_id = &"small_box"
	box.start_items = [&"screw_item", &"bandage_medi_item"]
	_world.add_child(box)
	box.global_position = _body.global_position + Vector3(0.8, 0, 0)
	var board_node := WorldItem.spawn(ItemCatalog.make_instance(&"wood_board_item"), _world, _body.global_position + Vector3(0, 0, 0.5))  # 脚边一块木板
	await process_frame
	_check("箱子开局放了 2 件", box.get_container().get_placements().size() == 2)
	_check("离箱子 0.8 米能打开", box.can_interact(_body))
	var snapshot := _source.get_snapshot()
	_check("样子里有 4 个槽", snapshot["slots"].size() == 4)
	_check("背包槽穿着书包，有 4 块格子", snapshot["slots"][2]["item"] != null and snapshot["slots"][2]["item"]["blocks"].size() == 4)
	_check("右栏是地面，有那块木板", snapshot["side"]["kind"] == "ground" and _uids(snapshot["side"]["items"]).has(board_node.get_item().uid))
	_check("健康：11 个部位", snapshot["health"]["parts"].size() == 11)
	_source.open_box(box)
	snapshot = _source.get_snapshot()
	_check("打开箱子以后右栏是箱子", snapshot["side"]["kind"] == "box" and snapshot["side"]["item"]["uid"] == box.get_container().uid)
	var pack := _body.get_equipment().get_equipped(HumanEquipment.SLOT_BACKPACK)
	var screw: ItemInstance = box.get_container().get_placements()[0].item  # 箱子里的螺丝
	var bandage: ItemInstance = box.get_container().get_placements()[1].item  # 箱子里的绷带
	var to_pack := {"kind": "grid", "owner": pack.uid, "block": 3, "x": 0, "y": 0, "rotated": false}  # 书包第 4 块左上角
	_check("问：箱子里的螺丝放进书包第 4 块 (0, 0) → 行", _source.query_move(screw.uid, to_pack) == "")
	_check("只是问问，螺丝还在箱子里", box.get_container().find_placement(screw) != null)
	_check("请求：放进去 → 行", _source.request_move(screw.uid, to_pack) == "")
	_check("螺丝在书包里、不在箱子里", pack.find_placement(screw) != null and box.get_container().find_placement(screw) == null)
	_check("挪好以后发了 changed", changes[0] > 0)
	_check("绷带放到螺丝那一格 → overlap", _source.request_move(bandage.uid, to_pack) == "overlap")
	_check("放不下时绷带还在箱子原来那一格", box.get_container().find_placement(bandage) != null)
	var board := board_node.get_item()
	var to_side_block := {"kind": "grid", "owner": pack.uid, "block": 0, "x": 0, "y": 0, "rotated": false}  # 书包第 1 块（1 × 3）
	_check("地上的木板不转放进 1 × 3 的块 → out_of_block", _source.request_move(board.uid, to_side_block) == "out_of_block")
	to_side_block["rotated"] = true
	_check("转 90° 再放 → 行", _source.request_move(board.uid, to_side_block) == "")
	_check("木板在书包里、记着转过", pack.find_placement(board) != null and pack.find_placement(board).rotated)
	await process_frame
	_check("地上的木板节点没了", not is_instance_valid(board_node) or not board_node.is_in_group(WorldItem.GROUP))
	_check("书包放进它自己的格子 → 不行，还穿着", _source.request_move(pack.uid, {"kind": "grid", "owner": pack.uid, "block": 1, "x": 0, "y": 0, "rotated": false}) != "" and _body.get_equipment().get_equipped(HumanEquipment.SLOT_BACKPACK) == pack)
	_check("螺丝穿到背包槽 → wrong_slot", _source.request_move(screw.uid, {"kind": "slot", "slot": "backpack"}) == "wrong_slot")
	_check("书包扔到地上 → 行", _source.request_move(pack.uid, {"kind": "ground"}) == "")
	_check("背包槽空了", _body.get_equipment().get_equipped(HumanEquipment.SLOT_BACKPACK) == null)
	var dropped := _find_world_item(pack)
	_check("地上多了一个拿着书包的节点，里面的螺丝和木板还在", dropped != null and pack.find_placement(screw) != null and pack.find_placement(board) != null)
	_check("从地上穿回背包槽 → 行", _source.request_move(pack.uid, {"kind": "slot", "slot": "backpack"}) == "")
	await process_frame
	_check("又穿上了，地上那个节点没了", _body.get_equipment().get_equipped(HumanEquipment.SLOT_BACKPACK) == pack and _find_world_item(pack) == null)
	var health := _body.get_health()
	health.start_bleeding(HumanHealth.Part.FOREARM_L)  # 左小臂流血
	_check("绷带用在没流血的胸膛 → not_bleeding", _source.query_use(bandage.uid, "chest") == "not_bleeding")
	_check("螺丝用在左小臂 → not_medical", _source.query_use(screw.uid, "forearm_l") == "not_medical")
	_check("只是问问，左小臂还在流血", health.is_bleeding(HumanHealth.Part.FOREARM_L))
	_check("绷带用在左小臂 → 行", _source.request_use(bandage.uid, "forearm_l") == "")
	_check("左小臂不流血了", not health.is_bleeding(HumanHealth.Part.FOREARM_L))
	_check("绷带用掉了（箱子里没了，再用一次找不到）", box.get_container().find_placement(bandage) == null and _source.request_use(bandage.uid, "forearm_l") == "not_found")
	_body.global_position += Vector3(10, 0, 0)  # 走远
	await physics_frame
	await physics_frame
	_check("走出箱子的范围，右栏变回地面", _source.get_snapshot()["side"]["kind"] == "ground")


## 第五部分：叠放和背的重量。身上穿着第四部分的书包（里面有螺丝和木板），右栏是地面（人已经走远了）。
func _check_stacks() -> void:
	print("== 5. 叠放和背的重量 ==")
	var equipment := _body.get_equipment()
	var pack := equipment.get_equipped(HumanEquipment.SLOT_BACKPACK)
	var stack_data := ItemCatalog.get_data(&"screw_item").duplicate() as ItemData  # 复制一份螺丝的定义
	stack_data.id = &"test_stack_screw"  # 换个 ID，不和物品表里不能叠的螺丝混
	stack_data.max_stack = 10  # 一格最多 10 个（例子里的数）
	var a := ItemInstance.new(ItemCatalog.issue_uid(), stack_data, 8)  # 一叠 8 个
	_check("一叠 8 个按 F 收下 → 放进书包", equipment.auto_store(a) == HumanEquipment.EQUIP_OK and pack.find_placement(a) != null)
	var b := ItemInstance.new(ItemCatalog.issue_uid(), stack_data, 5)  # 地上一叠 5 个
	var b_node := WorldItem.spawn(b, _world, _body.global_position + Vector3(0.3, 0, 0))
	_check("地上飘着的名字带个数：螺丝 ×5", b_node._label.text == "螺丝 ×5")
	_check("提示也带个数：捡起 螺丝 ×5", b_node.get_interact_prompt(_body) == "捡起 螺丝 ×5")
	b_node.interact(_body)  # 按 F
	_check("先补满书包里那叠：8 → 10", a.get_count() == 10)
	_check("剩下的 3 个放进书包的空位", b.get_count() == 3 and pack.find_placement(b) != null)
	_check("全部收下，地上那个不算地上的物品了", not b_node.is_in_group(WorldItem.GROUP))
	var tiny_data := ItemData.new()  # 一个只有 1 格的小腰包（测试造的）
	tiny_data.id = &"test_tiny_belt"
	tiny_data.equip_slot = HumanEquipment.SLOT_BELT
	var tiny_block := GridBlockData.new()
	tiny_block.width = 1
	tiny_block.height = 1
	tiny_data.grid.append(tiny_block)
	var bare: Humanoid = (load(HUMANOID_SCENE) as PackedScene).instantiate()  # 另一个身体，只穿着小腰包
	_world.add_child(bare)
	await process_frame
	bare.get_equipment().equip(HumanEquipment.SLOT_BELT, ItemInstance.new(ItemCatalog.issue_uid(), tiny_data))
	var c := ItemInstance.new(ItemCatalog.issue_uid(), stack_data, 9)  # 小腰包里一叠 9 个
	bare.get_equipment().auto_store(c)
	var d := ItemInstance.new(ItemCatalog.issue_uid(), stack_data, 4)  # 地上一叠 4 个
	var d_node := WorldItem.spawn(d, _world, bare.global_position + Vector3(0.3, 0, 0))
	d_node.interact(bare)  # 按 F
	_check("只合得进 1 个：腰包那叠 10 个，地上剩 3 个", c.get_count() == 10 and d.get_count() == 3)
	_check("地上那叠还在，名字改成 螺丝 ×3", d_node.is_in_group(WorldItem.GROUP) and d_node._label.text == "螺丝 ×3")
	_check("再按一次：身上满了 → 提示写放不下", d_node.get_interact_prompt(bare) == "螺丝 ×3（放不下）")
	d_node.take_away()
	bare.queue_free()
	var to_a := {"kind": "stack", "uid": a.uid}  # 放到 a 那一叠上
	_check("问：b（3 个）合进满了的 a → stack_full", _source.query_move(b.uid, to_a) == "stack_full")
	var to_b := {"kind": "stack", "uid": b.uid}
	_check("从 a 分出 4 个合进 b：问 → 行", _source.query_split(a.uid, 4, to_b) == "")
	_check("只是问问，个数没变", a.get_count() == 10 and b.get_count() == 3)
	_check("真的拆：a 10 → 6，b 3 → 7", _source.request_split(a.uid, 4, to_b) == "" and a.get_count() == 6 and b.get_count() == 7)
	_check("从 a 分出 5 个合进 b：b 只收 3 个，剩下 2 个回到 a（6 → 1 → 3）", _source.request_split(a.uid, 5, to_b) == "" and b.get_count() == 10 and a.get_count() == 3)
	_check("分走全部 → bad_split_count", _source.query_split(a.uid, 3, to_b) == "bad_split_count")
	_check("分出来放到槽上 → no_target", _source.query_split(a.uid, 1, {"kind": "slot", "slot": "belt"}) == "no_target")
	var spot := pack.find_free_spot(ItemInstance.new(0, stack_data, 1))  # 书包里下一个空位
	var to_spot := {"kind": "grid", "owner": pack.uid, "block": spot["block"], "x": spot["x"], "y": spot["y"], "rotated": false}
	_check("从 b 分出 2 个放进空格 → 行", _source.request_split(b.uid, 2, to_spot) == "")
	var e: ItemInstance = pack.get_item_at(spot["block"], spot["x"], spot["y"])  # 空格里新的一叠
	_check("新的一叠 2 个，唯一 ID 是新发的；b 剩 8 个", e != null and e.get_count() == 2 and e.uid != b.uid and b.get_count() == 8)
	_check("拖着 e（2 个）放到 a（3 个）上：合并 → a 5 个、e 没了", _source.request_move(e.uid, to_a) == "" and a.get_count() == 5 and pack.find_placement(e) == null)
	_check("从 a 分出 2 个扔到地上 → 行", _source.request_split(a.uid, 2, {"kind": "ground"}) == "")
	var dropped := _ground_stack(stack_data)
	_check("地上多了单独的一堆 螺丝 ×2，a 剩 3 个", dropped != null and dropped.get_item().get_count() == 2 and dropped._label.text == "螺丝 ×2" and a.get_count() == 3)
	_check("快照里有个数和种类", _snapshot_entry(a.uid).get("count", 0) == 3 and _snapshot_entry(a.uid).get("id", "") == "test_stack_screw")
	_check("Ctrl + 点地上那堆 → 收进身上（合进 a：5 个）", _source.request_quick_move(dropped.get_item().uid) == "" and a.get_count() == 5)
	await process_frame
	_check("地上那堆没了", _ground_stack(stack_data) == null)
	_check("Ctrl + 点身上的 a（没开箱子）→ 扔到脚边", _source.request_quick_move(a.uid) == "" and pack.find_placement(a) == null and _find_world_item(a) != null)
	_check("Ctrl + 点地上的 a → 收回身上", _source.request_quick_move(a.uid) == "" and pack.find_placement(a) != null)
	var expected := pack.data.weight  # 背的重量：书包自己
	for placement in pack.get_placements():  # 加上里面每件（一叠 = 一个的重量 × 个数）
		expected += placement.item.data.weight * placement.item.get_count()
	_check("背的重量 = 书包连里面的东西（%.2f kg）" % expected, is_equal_approx(equipment.get_carried_weight(), expected))
	_check("快照里书包的重量就是它", is_equal_approx(_source.get_snapshot()["slots"][2]["item"]["weight"], expected))


## _check_stacks() 用：脚边拿着某种能叠的东西（按定义比）的地上物品，没有就是 null。
func _ground_stack(data: ItemData) -> WorldItem:
	for node in get_nodes_in_group(WorldItem.GROUP):
		var world_item := node as WorldItem
		if world_item.get_item() != null and world_item.get_item().data == data:
			return world_item
	return null


## _check_stacks() 用：在数据入口交出的样子里，按唯一 ID 找一件东西的字典（身上的格子里一层层找），没有就是空字典。
func _snapshot_entry(uid: int) -> Dictionary:
	for slot: Dictionary in _source.get_snapshot()["slots"]:
		if slot["item"] != null:
			var found := _find_in(slot["item"], uid)
			if not found.is_empty():
				return found
	return {}


## _snapshot_entry() 用：在一件东西的字典里（连里面装的）找唯一 ID 是 uid 的那件。
func _find_in(item: Dictionary, uid: int) -> Dictionary:
	if item["uid"] == uid:
		return item
	for block: Dictionary in item["blocks"]:
		for entry: Dictionary in block["items"]:
			var found := _find_in(entry["item"], uid)
			if not found.is_empty():
				return found
	return {}


## _check_catalog() 用：一块格子的宽、高、布局 X / Y 是不是这些数。
func _block_is(block: GridBlockData, w: int, h: int, x: int, y: int) -> bool:
	return block.width == w and block.height == h and block.layout_x == x and block.layout_y == y


## _check_source() 用：一串物品字典的唯一 ID。
func _uids(items: Array) -> Array:
	var result := []
	for item: Dictionary in items:
		result.append(item["uid"])
	return result


## _check_source() 用：找拿着 item 的地上的物品节点，没有就是 null。
func _find_world_item(item: ItemInstance) -> WorldItem:
	for node in get_nodes_in_group(WorldItem.GROUP):
		if (node as WorldItem).get_item() == item:
			return node
	return null


## 每条检查都调用它：记一条通过或失败，并打印出来。
func _check(what: String, ok: bool) -> bool:
	if ok:
		_passes += 1
		print("  PASS  ", what)
	else:
		_failures += 1
		print("  FAIL  ", what)
	return ok


## _run() 最后调用：打印总结，用退出码告诉 run-test.sh 有没有失败。
func _finish() -> void:
	print("== %s: %d passed, %d failed ==" % ["ALL PASS" if _failures == 0 else "FAILED", _passes, _failures])
	quit(1 if _failures > 0 else 0)
