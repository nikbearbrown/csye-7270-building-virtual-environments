# ============================================================
# 类声明：类名、继承什么、整个脚本做什么
# ============================================================
extends SceneTree  # 继承 SceneTree：我们用 --script 直接运行它，不需要场景
## 背包第 1 步的 headless 测试：物品定义 ItemData、一块格子 GridBlockData、物品实例 ItemInstance 的放入 / 拿出规则（见 game-map/inventory.md）。
## 物品表里还没有 ID，所以测试用的物品和背包都是这里临时造的（名字带 test_），数也只是例子，不是设计数值。
## 测试用的背包就是用户 2026-12-18 举的例子：三块 8×2 从上往下，最下面那块两边各一块 1×3，底部平齐。
## 运行：./scripts/run-test.sh test_inventory_grid.gd 60
## 它不能证明的：界面画得对不对、拖动顺不顺手（还没做界面）；物品表转换（还没写转换脚本）。


# ============================================================
# 成员变量
# ============================================================
var _failures := 0  # 有多少条检查失败了；最后我们把它变成退出码
var _passes := 0  # 有多少条检查通过了；我们在总结里打印它
var _next_uid := 1  # 测试里新建物品时发的唯一 ID，一件一个，从 1 开始往上加


# ============================================================
# 引擎回调：Godot 在固定时机自动调用的函数（入口）
# ============================================================
## 当脚本作为 SceneTree 启动时，Godot 调用一次。我们从这里开始整个测试。
func _initialize() -> void:
	_run()


# ============================================================
# 功能函数
# ============================================================
## _initialize() 调用：按顺序跑每一组检查，最后打印总结并退出。
func _run() -> void:
	_test_not_a_container()  # 普通物品不能装东西
	_test_user_example_layout()  # 用户例子的背包：位置、伸出格子、重叠
	_test_tags()  # 只收某些标签的格子
	_test_take_out_and_move()  # 拿出来再放到别处；同一件不能同时在两处
	_test_into_itself()  # 容器不能装进自己
	_test_rotation()  # 转 90° 再放：宽高对调
	_test_stack_count()  # 叠放第 1 步：一叠有几个
	_test_stack_merge()  # 叠放第 2 步：同类合并
	_test_split_and_weight()  # 叠放第 5 步的数据：拆开；一件东西一共多重；捡东西时找同类的叠
	print("== %s: %d passed, %d failed ==" % ["ALL PASS" if _failures == 0 else "FAILED", _passes, _failures])  # 打印总结
	quit(1 if _failures > 0 else 0)  # 有失败就用退出码 1，让 run-test.sh 知道


## 每条检查都调用它：条件成立记一条通过，不成立记一条失败，并打印出来。
func _check(name: String, ok: bool) -> bool:
	if ok:  # 如果条件成立，
		_passes += 1  # 通过的数加一
		print("  PASS  ", name)  # 打印通过
	else:  # 其他情况下，
		_failures += 1  # 失败的数加一
		print("  FAIL  ", name)  # 打印失败
	return ok  # 把结果交回去，需要时调用的一方可以接着判断


## 造测试数据用：新建一种物品的定义（宽 w、高 h、标签 tags；blocks 是它的格子，每块写成 [宽, 高, 布局X, 布局Y, 可放入标签]）。
func _make_data(id: StringName, w: int, h: int, tags: Array = [], blocks: Array = []) -> ItemData:
	var data := ItemData.new()  # 新的一种物品
	data.id = id  # 物品ID
	data.display_name = String(id)  # 名字就用 ID，测试里看得懂就行
	data.width = w  # 占几格宽
	data.height = h  # 占几格高
	data.tags = PackedStringArray(tags)  # 带的标签
	for b in blocks:  # 它的每一块格子：
		var block := GridBlockData.new()  # 新的一块
		block.width = b[0]  # 宽
		block.height = b[1]  # 高
		block.layout_x = b[2]  # 布局X
		block.layout_y = b[3]  # 布局Y
		block.allowed_tags = PackedStringArray(b[4])  # 可放入标签
		data.grid.append(block)  # 加到这种物品的格子里
	return data  # 交出定义


## 造测试数据用：按定义新建一件物品，发一个新的唯一 ID。
func _make(data: ItemData) -> ItemInstance:
	var item := ItemInstance.new(_next_uid, data)  # 新的一件，用下一个 ID
	_next_uid += 1  # ID 往上加，下一件不会重复
	return item  # 交出这件物品


## 用户的例子背包：三块 8×2（块 0、1、2）从上往下，块 3、块 4 是最下面那块两边的 1×3，底部平齐。
func _make_test_bag() -> ItemInstance:
	var blocks := [[8, 2, 1, 0, []], [8, 2, 1, 2, []], [8, 2, 1, 4, []], [1, 3, 0, 3, []], [1, 3, 9, 3, []]]  # 和设计器里画出来的 5 行一样
	return _make(_make_data(&"test_bag", 5, 5, [], blocks))  # 背包自己占 5×5（随便填的）


## 第 1 组：普通物品（没有格子）不能往里放东西。
func _test_not_a_container() -> void:
	print("== 1. 普通物品不能装东西 ==")
	var screw := _make(_make_data(&"test_screw", 1, 1, ["make_item"]))  # 一颗 1×1 的螺丝
	var nut := _make(_make_data(&"test_nut", 1, 1, ["make_item"]))  # 一颗 1×1 的螺帽
	_check("螺丝没有格子，不是容器", not screw.data.is_container())
	_check("往螺丝里放螺帽 → not_a_container", screw.can_place(nut, 0, 0, 0) == ItemInstance.NOT_A_CONTAINER)


## 第 2 组：用户例子的背包。放在格子里、伸出格子、重叠、没有这块格子、拿某一格的物品。
func _test_user_example_layout() -> void:
	print("== 2. 用户例子的背包（三块 8×2 + 两边 1×3） ==")
	var bag := _make_test_bag()  # 测试背包
	_check("背包有 5 块格子", bag.data.grid.size() == 5)
	var screw := _make(_make_data(&"test_screw", 1, 1, ["make_item"]))  # 1×1 螺丝
	var screw2 := _make(_make_data(&"test_screw", 1, 1, ["make_item"]))  # 另一颗螺丝（同一种，另一件）
	var plank := _make(_make_data(&"test_plank", 3, 1, ["make_item"]))  # 3×1 木板
	var sheet := _make(_make_data(&"test_sheet", 2, 2, ["make_item"]))  # 2×2 铁皮
	var lcd := _make(_make_data(&"test_lcd", 1, 2, ["make_item"]))  # 1×2 屏幕模块
	var lcd2 := _make(_make_data(&"test_lcd", 1, 2, ["make_item"]))  # 另一块屏幕模块
	_check("螺丝放进块 0 的 (0,0) → 放好", bag.place(screw, 0, 0, 0) == ItemInstance.PLACE_OK)
	_check("另一颗螺丝放同一格 → overlap", bag.place(screw2, 0, 0, 0) == ItemInstance.OVERLAP)
	_check("另一颗螺丝放块 0 最右下角 (7,1) → 放好", bag.place(screw2, 0, 7, 1) == ItemInstance.PLACE_OK)
	_check("木板放 (6,0)：6+3 超过宽 8 → out_of_block", bag.can_place(plank, 0, 6, 0) == ItemInstance.OUT_OF_BLOCK)
	_check("木板放 (5,0)：占第 5–7 列第 0 行，不碰 (7,1) 的螺丝 → 放好", bag.place(plank, 0, 5, 0) == ItemInstance.PLACE_OK)
	_check("块 0 的 (6,0) 是木板", bag.get_item_at(0, 6, 0) == plank)
	_check("块 0 的 (6,1) 是空的", bag.get_item_at(0, 6, 1) == null)
	_check("块 1 的 (0,0) 是空的（块和块分开算）", bag.get_item_at(1, 0, 0) == null)
	_check("铁皮 2×2 放进 1×3 的块 3 → out_of_block", bag.can_place(sheet, 3, 0, 0) == ItemInstance.OUT_OF_BLOCK)
	_check("铁皮 2×2 正好填满块 1 的 (6,0) → 放好", bag.place(sheet, 1, 6, 0) == ItemInstance.PLACE_OK)
	_check("屏幕模块 1×2 放进块 3 的 (0,1) → 放好", bag.place(lcd, 3, 0, 1) == ItemInstance.PLACE_OK)
	_check("另一块屏幕模块放块 3 的 (0,0)：和 (0,1) 那块重叠 → overlap", bag.can_place(lcd2, 3, 0, 0) == ItemInstance.OVERLAP)
	_check("另一块屏幕模块放块 4 的 (0,1) → 放好（两边的 1×3 是两块）", bag.place(lcd2, 4, 0, 1) == ItemInstance.PLACE_OK)
	_check("负数位置 (-1,0) → out_of_block", bag.can_place(_make(_make_data(&"test_screw", 1, 1)), 2, -1, 0) == ItemInstance.OUT_OF_BLOCK)
	_check("第 5 块（没有）→ no_such_block", bag.can_place(_make(_make_data(&"test_screw", 1, 1)), 5, 0, 0) == ItemInstance.NO_SUCH_BLOCK)
	_check("第 -1 块 → no_such_block", bag.can_place(_make(_make_data(&"test_screw", 1, 1)), -1, 0, 0) == ItemInstance.NO_SUCH_BLOCK)
	var before := bag.get_placements().size()  # 放失败之前背包里有几件
	bag.place(_make(_make_data(&"test_plank", 3, 1)), 0, 6, 0)  # 故意放一次放不下的
	_check("放失败以后背包里的东西不变（还是 6 件）", before == 6 and bag.get_placements().size() == 6)


## 第 3 组：只收某些标签的格子。
func _test_tags() -> void:
	print("== 3. 只收某些标签的格子 ==")
	var rig := _make(_make_data(&"test_rig", 4, 4, [], [[1, 2, 0, 0, ["test_magazine"]], [2, 2, 1, 0, ["test_magazine", "test_medical"]], [2, 2, 3, 0, []]]))  # 测试弹挂：块 0 只收弹匣，块 1 收弹匣或医疗，块 2 什么都收
	var mag := _make(_make_data(&"test_mag", 1, 2, ["test_magazine"]))  # 弹匣
	var bandage := _make(_make_data(&"test_bandage", 1, 1, ["test_medical", "make_item"]))  # 绷带，带两个标签
	var screw := _make(_make_data(&"test_screw", 1, 1, ["make_item"]))  # 螺丝
	var bare := _make(_make_data(&"test_bare", 1, 1, []))  # 一个标签都没有的东西
	_check("螺丝放进只收弹匣的块 0 → tag_not_allowed", rig.can_place(screw, 0, 0, 0) == ItemInstance.TAG_NOT_ALLOWED)
	_check("弹匣放进块 0 → 放好", rig.place(mag, 0, 0, 0) == ItemInstance.PLACE_OK)
	_check("绷带（医疗 + 材料）放进收弹匣或医疗的块 1 → 放好（带其中一个就收）", rig.place(bandage, 1, 0, 0) == ItemInstance.PLACE_OK)
	_check("没有标签的东西放进块 1 → tag_not_allowed", rig.can_place(bare, 1, 1, 1) == ItemInstance.TAG_NOT_ALLOWED)
	_check("没有标签的东西放进什么都收的块 2 → 放好", rig.place(bare, 2, 0, 0) == ItemInstance.PLACE_OK)
	_check("螺丝放进什么都收的块 2 → 放好", rig.place(screw, 2, 1, 1) == ItemInstance.PLACE_OK)


## 第 4 组：拿出来、再放到别处；同一件东西不能同时在两个地方。
func _test_take_out_and_move() -> void:
	print("== 4. 拿出来和挪到别处 ==")
	var bag := _make_test_bag()  # 背包
	var pouch := _make(_make_data(&"test_pouch", 2, 2, [], [[2, 2, 0, 0, []]]))  # 小包：自己 2×2，里面一块 2×2
	var screw := _make(_make_data(&"test_screw", 1, 1, ["make_item"]))  # 螺丝
	bag.place(screw, 0, 0, 0)  # 螺丝先放进背包
	_check("螺丝已经在背包里，再放进小包 → already_placed", pouch.can_place(screw, 0, 0, 0) == ItemInstance.ALREADY_PLACED)
	_check("同一颗螺丝在同一个背包里换个位置也要先拿出来 → already_placed", bag.can_place(screw, 0, 3, 0) == ItemInstance.ALREADY_PLACED)
	_check("从小包里拿螺丝（它不在小包里）→ false", pouch.take_out(screw) == false)
	_check("从背包里拿出螺丝 → true", bag.take_out(screw) == true)
	_check("拿出来以后 (0,0) 空了", bag.get_item_at(0, 0, 0) == null)
	_check("拿出来以后可以放进小包", pouch.place(screw, 0, 1, 1) == ItemInstance.PLACE_OK)
	_check("小包里 (1,1) 是螺丝", pouch.get_item_at(0, 1, 1) == screw)
	_check("再拿一次（已经不在背包里）→ false", bag.take_out(screw) == false)


## 第 5 组：容器不能装进它自己，也不能装进它里面的小包。
func _test_into_itself() -> void:
	print("== 5. 不能自己装自己 ==")
	var bag := _make_test_bag()  # 背包
	var pouch := _make(_make_data(&"test_pouch", 2, 2, [], [[2, 2, 0, 0, []]]))  # 小包
	var inner := _make(_make_data(&"test_pouch", 2, 2, [], [[2, 2, 0, 0, []]]))  # 另一个小包，装在第一个小包里
	_check("小包放进它自己 → into_itself", pouch.can_place(pouch, 0, 0, 0) == ItemInstance.INTO_ITSELF)
	_check("小包放进背包 → 放好", bag.place(pouch, 2, 0, 0) == ItemInstance.PLACE_OK)
	_check("背包放进装在它里面的小包 → into_itself", pouch.can_place(bag, 0, 0, 0) == ItemInstance.INTO_ITSELF)
	_check("另一个小包 2×2 放进小包的 2×2 块 → 放好", pouch.place(inner, 0, 0, 0) == ItemInstance.PLACE_OK)
	_check("背包里装着小包，小包里装着另一个小包：背包 contains 另一个小包", bag.contains(inner))
	_check("背包放进最里面那个小包（隔了两层）→ into_itself", inner.can_place(bag, 0, 0, 0) == ItemInstance.INTO_ITSELF)


## 第 6 组：转 90° 再放（用户 2026-12-18 定：像塔科夫一样拖着按 R）。转了就宽高对调，放得下、重叠都按对调以后的大小算。
func _test_rotation() -> void:
	print("== 6. 转 90° 再放 ==")
	var bag := _make_test_bag()  # 测试背包：块 0 是 8×2，块 3 是竖着的 1×3
	var plank := _make(_make_data(&"test_plank", 3, 1, ["make_item"]))  # 3×1 木板（横着的）
	var lcd := _make(_make_data(&"test_lcd", 1, 2, ["make_item"]))  # 1×2 屏幕模块（竖着的）
	var screw := _make(_make_data(&"test_screw", 1, 1, ["make_item"]))  # 1×1 螺丝
	_check("木板 3×1 没转：转了是 1×3", plank.footprint_width(true) == 1 and plank.footprint_height(true) == 3)
	_check("木板没转放进竖着的 1×3 块 3 → out_of_block", bag.can_place(plank, 3, 0, 0) == ItemInstance.OUT_OF_BLOCK)
	_check("木板转 90° 放进块 3 → 放好", bag.place(plank, 3, 0, 0, true) == ItemInstance.PLACE_OK)
	_check("块 3 的 (0,2)（最下面一格）是木板", bag.get_item_at(3, 0, 2) == plank)
	_check("记录里记着木板转过", bag.get_placements()[0].rotated and bag.get_placements()[0].get_height() == 3)
	_check("木板转 90° 放进高 2 的块 0 → out_of_block（1×3 太高）", bag.can_place(_make(_make_data(&"test_plank", 3, 1)), 0, 0, 0, true) == ItemInstance.OUT_OF_BLOCK)
	_check("屏幕模块转 90°（变成 2×1）放进块 0 的 (0,0) → 放好", bag.place(lcd, 0, 0, 0, true) == ItemInstance.PLACE_OK)
	_check("块 0 的 (1,0) 是屏幕模块（转了以后横着占两格）", bag.get_item_at(0, 1, 0) == lcd)
	_check("块 0 的 (0,1) 是空的（转了以后不再竖着占）", bag.get_item_at(0, 0, 1) == null)
	_check("螺丝放 (1,0)：和横着的屏幕模块重叠 → overlap", bag.can_place(screw, 0, 1, 0) == ItemInstance.OVERLAP)
	_check("螺丝放 (0,1) → 放好", bag.place(screw, 0, 0, 1) == ItemInstance.PLACE_OK)
	_check("不写转没转就是没转：记录里螺丝 rotated 是 false", not bag.get_placements()[2].rotated)
	_check("拿出木板再不转放回块 3 → out_of_block（转没转每次放都重新说）", bag.take_out(plank) and bag.can_place(plank, 3, 0, 0) == ItemInstance.OUT_OF_BLOCK)


## 第 7 组：叠放第 1 步（用户 2026-12-18 定）：定义里写一格最多叠几个，一件实例就是一叠，记着有几个。合并、拆开还没做。
func _test_stack_count() -> void:
	print("== 7. 叠放：一叠有几个 ==")
	var plain := _make_data(&"test_plain", 1, 1)  # 没写最大叠放数的物品
	_check("没写最大叠放数 → 是 1，不能叠", plain.max_stack == 1 and not plain.is_stackable())
	var one := _make(plain)  # 新建一件
	_check("不能叠的物品新建出来是 1 个", one.get_count() == 1)
	var too_many := ItemInstance.new(900, plain, 5)  # 硬要它是 5 个
	_check("不能叠的物品写 5 个也只有 1 个", too_many.get_count() == 1)
	var screw := _make_data(&"test_screw", 1, 1)  # 能叠的螺丝
	screw.max_stack = 10  # 一格最多 10 个（例子里的数）
	_check("最大叠放数 10 → 能叠", screw.is_stackable())
	_check("能叠的物品不写个数就是 1 个", _make(screw).get_count() == 1)
	_check("新建一叠 7 个 → 7 个", ItemInstance.new(901, screw, 7).get_count() == 7)
	_check("新建一叠 15 个 → 最多叠满 10 个", ItemInstance.new(902, screw, 15).get_count() == 10)
	_check("新建一叠 0 个 → 至少 1 个", ItemInstance.new(903, screw, 0).get_count() == 1)
	var bag := _make_test_bag()  # 测试背包
	var pile := ItemInstance.new(904, screw, 7)  # 一叠 7 个螺丝
	_check("一叠 7 个螺丝放进格子只占 1 格", bag.place(pile, 0, 0, 0) == ItemInstance.PLACE_OK and bag.find_placement(pile).get_width() == 1)
	_check("放进去以后还是 7 个", pile.get_count() == 7)
	var catalog_nut := ItemCatalog.make_instance(&"nut_item", 3)  # 物品表里的螺帽（表里还没写最大叠放数）
	_check("物品表还没写最大叠放数：螺帽 max_stack 是 1，要 3 个也只有 1 个", catalog_nut != null and catalog_nut.data.max_stack == 1 and catalog_nut.get_count() == 1)


## 第 8 组：叠放第 2 步（用户 2026-12-19 定）：同类合并能合多少合多少，剩下的留在原来那一叠；满了、不同种、不能叠都不行。
func _test_stack_merge() -> void:
	print("== 8. 叠放：同类合并 ==")
	var screw := _make_data(&"test_screw", 1, 1)  # 能叠的螺丝
	screw.max_stack = 10  # 一格最多 10 个（例子里的数）
	var nut := _make_data(&"test_nut", 1, 1)  # 另一种能叠的东西
	nut.max_stack = 10  # 也是最多 10 个
	var plain := _make_data(&"test_plain", 1, 1)  # 不能叠的东西
	var bag := _make_test_bag()  # 测试背包
	var target := ItemInstance.new(910, screw, 8)  # 格子里一叠 8 个螺丝
	var source := ItemInstance.new(911, screw, 7)  # 拖过来的一叠 7 个螺丝
	bag.place(target, 0, 0, 0)  # 目标那一叠放在 (0,0)
	bag.place(source, 0, 1, 0)  # 拖来的那一叠放在 (1,0)
	_check("8 个合 7 个：查询点说行", target.can_merge(source) == ItemInstance.MERGE_OK)
	_check("只问不改：问完还是 8 个和 7 个", target.get_count() == 8 and source.get_count() == 7)
	_check("合并 → 合好了", target.merge_from(source) == ItemInstance.MERGE_OK)
	_check("目标叠满 10 个，拖来的剩 5 个", target.get_count() == 10 and source.get_count() == 5)
	_check("剩下的 5 个还在原来的格子 (1,0)", bag.get_item_at(0, 1, 0) == source)
	_check("再合进满了的那一叠 → stack_full，个数不变", target.merge_from(source) == ItemInstance.STACK_FULL and target.get_count() == 10 and source.get_count() == 5)
	var small := ItemInstance.new(912, screw, 3)  # 一叠 3 个螺丝
	_check("5 个合 3 个 → 全合进去：8 个，拖来的变成 0 个", source.merge_from(small) == ItemInstance.MERGE_OK and source.get_count() == 8 and small.get_count() == 0)
	_check("合进自己 → same_stack", source.can_merge(source) == ItemInstance.SAME_STACK)
	_check("螺丝合螺帽 → different_kind", source.can_merge(ItemInstance.new(913, nut, 2)) == ItemInstance.DIFFERENT_KIND)
	var one := _make(plain)  # 不能叠的一件
	_check("不能叠的同种东西 → not_stackable", one.can_merge(_make(plain)) == ItemInstance.NOT_STACKABLE)


## 第 9 组：拆开一叠（用户 2026-12-19 定：至少分 1 个、原来那叠至少留 1 个）；一共多重 = 一个的重量 × 个数 + 里面装的；找能合进去的同类那一叠。
func _test_split_and_weight() -> void:
	print("== 9. 叠放：拆开、重量、找同类的叠 ==")
	var screw := _make_data(&"test_screw", 1, 1)  # 能叠的螺丝
	screw.max_stack = 10  # 一格最多 10 个（例子里的数）
	screw.weight = 0.01  # 一个 0.01 千克（例子里的数）
	var pile := ItemInstance.new(920, screw, 7)  # 一叠 7 个
	_check("7 个分出 3 个：查询点说行", pile.can_split(3) == ItemInstance.MERGE_OK)
	_check("分 0 个 → bad_split_count", pile.can_split(0) == ItemInstance.BAD_SPLIT_COUNT)
	_check("分走全部 7 个 → bad_split_count（全部就是整叠挪）", pile.can_split(7) == ItemInstance.BAD_SPLIT_COUNT)
	var piece := pile.split_off(3, 921)  # 真的分出 3 个
	_check("分出来的一叠：3 个、新的唯一 ID、同一种", piece != null and piece.get_count() == 3 and piece.uid == 921 and piece.data == screw)
	_check("原来那叠剩 4 个", pile.get_count() == 4)
	_check("分出来的还没地方待着", not piece.is_placed())
	_check("分不了的时候交回 null、个数不变", pile.split_off(4, 922) == null and pile.get_count() == 4)
	var plain := _make(_make_data(&"test_plain", 1, 1))  # 不能叠的东西
	_check("不能叠的东西拆 → not_stackable", plain.can_split(1) == ItemInstance.NOT_STACKABLE)
	_check("一叠 4 个螺丝重 0.04 kg（一个的重量 × 个数）", is_equal_approx(pile.get_total_weight(), 0.04))
	var bag := _make_test_bag()  # 测试背包
	bag.data.weight = 1.0  # 背包自己 1 千克（例子里的数）
	bag.place(pile, 0, 0, 0)  # 放进 4 个螺丝
	bag.place(piece, 0, 1, 0)  # 再放进 3 个
	_check("背包连里面一共 1.07 kg", is_equal_approx(bag.get_total_weight(), 1.07))
	var more := ItemInstance.new(923, screw, 2)  # 地上捡来的 2 个螺丝
	_check("背包里找能合进去的同类那一叠 → 第一叠（4 个那叠）", bag.find_stack_for(more) == pile)
	var nut := _make_data(&"test_nut", 1, 1)  # 另一种能叠的东西
	nut.max_stack = 10
	_check("背包里没有螺帽的叠 → null", bag.find_stack_for(ItemInstance.new(924, nut, 1)) == null)
