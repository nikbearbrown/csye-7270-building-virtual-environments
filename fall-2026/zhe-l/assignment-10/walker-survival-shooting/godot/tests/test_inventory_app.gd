# ============================================================
# 类声明：继承自谁、整个脚本是做什么的
# ============================================================
extends SceneTree  # 我们从 SceneTree 继承：用 --script 直接运行，不需要场景；后台 FileService 是 Autoload，会自己先进树
## 背包软件接进平板的无界面测试（见 game-map/inventory.md）：用真正的后台 FileService、平板系统 TabletOS 和背包窗口。
## 运行（在工作文件夹里）：./scripts/run-test.sh test_inventory_app.gd 60
## 能证明的：每台平板的"软件"文件夹和桌面上各有一份背包、受保护（不能剪切、改名、删除，能复制，副本不受保护）；
## 双击背包开出背包窗口、任务栏写"背包"、只开一个、最小化和关闭都接好了。
## 三栏界面（用替身入口 debug_inventory_source.gd）：画出四个槽、书包的格子、地面；拖东西进格子、按 R 转、放不下时写原因、绷带拖到流血的部位、装备拖到地上。
## 叠放和快捷操作（替身入口，右栏是箱子）：拖到同一种的叠上合并、满了不行、Shift 拖开弹出"分出几个？"、Ctrl + 点在身上和箱子之间挪、
## 双击开信息面板和容器面板、从容器面板里拖出去、右键菜单的项和"丢弃"。
## 证明不了的：画面看起来怎么样（无界面模式不画画面）；真的用鼠标在 3D 平板上拖（宿主转交鼠标另有测试）；真的双击、按 Shift / Ctrl（测试直接调用窗口的函数）。

# ============================================================
# 常量：测试要对照的东西
# ============================================================
const TABLET_OS_SCENE := "res://computer_system/tablet_os/tablet_os.tscn"  # 平板系统的场景
const BAGPACK_ID := &"BAGPACK_APP"  # 背包软件的 id（物品表）
const BAGPACK_BUTTON := "BAGPACK_APP_NAME"  # 背包的任务栏按钮上写的翻译键（按钮显示时自己翻译）
const BAGPACK_ICON := "res://assets/ui/backpack_app.png"  # 背包软件的图标（用户 2026-12-20 定用 v01）：背包的软件说明指向它，桌面和此电脑都用它
const START_FRAMES := 2  # 开始前等几帧：让 Autoload 的 _ready() 先把预置内容建好
const WINDOW_SCENE := "res://computer_system/apps/inventory/inventory_window.tscn"  # 背包窗口
const DebugInventorySource := preload("res://debug/inventory/debug_inventory_source.gd")  # 背包的替身入口
const CELL := InventoryGridView.CELL  # 每格多少像素

# ============================================================
# 成员变量：测试运行中记录的东西
# ============================================================
var _passes := 0  # 通过了几项；最后打印总结
var _failures := 0  # 失败了几项；有失败就用退出码 1 结束
var _fs: Node  # 游戏里真正的后台 FileService
var _tablet: int  # 开局那台测试平板的设备编号

# ============================================================
# 引擎回调：Godot 在固定时机自动调用的函数（入口）
# ============================================================
## 这个脚本作为 SceneTree 启动时，Godot 调用一次。我们从这里开始整个测试。
func _initialize() -> void:
	_run()  # 我们把整个测试交给 _run()；它里面要等几帧，所以单独放一个函数

# ============================================================
# 功能函数：测试的各个部分
# ============================================================
## _initialize() 调用它来跑完整个测试：先等后台建好，再按顺序检查，最后打印总结退出。
func _run() -> void:
	for i in START_FRAMES:  # 首先我们等几帧
		await process_frame  # 让 FileService 的 _ready() 跑完
	_fs = root.get_node_or_null("FileService")  # 然后找到真正的后台
	if not _check("FileService 是 Autoload，已经在树里", _fs != null):  # 如果找不到它，后面全都没法测
		_finish()  # 我们直接打印总结退出
		return
	_tablet = _fs.get_test_tablet_uid()  # 记下测试平板的编号
	TranslationServer.set_locale("zh_CN")  # 用中文对照名字
	_check("软件名翻译得出来：BAGPACK_APP_NAME = 背包", tr(BAGPACK_BUTTON) == "背包")
	_check_preset()  # 第一部分：测试平板和新平板上都有两份背包
	_check_protected()  # 第二部分：两份背包受保护，复制出来的不受保护
	await _check_open()  # 第三部分：双击背包开窗口，只开一个
	await _check_source_handoff()  # 第四部分：平板系统把数据入口交给背包
	await _check_ui()  # 第五部分：三栏界面和拖动
	await _check_stack_ui()  # 第六部分：叠放（合并、拆开）和快捷操作（Ctrl + 点、双击、右键、浮动面板）
	_finish()  # 最后打印总结、退出


## _run() 调用它：测试平板的"软件"文件夹和桌面上各有一份背包，平板能用它；新建的平板也一样。
func _check_preset() -> void:
	_check("测试平板的软件文件夹里有背包", _bagpack_in(_tablet, _fs.get_software_uid(_tablet)) != 0)
	_check("测试平板的桌面上有背包", _bagpack_in(_tablet, _fs.get_desktop_uid(_tablet)) != 0)
	_check("测试平板能用背包（\"软件在哪\"表记着它）", _fs.can_use_software(_tablet, BAGPACK_ID))
	var other: int = _fs.create_tablet()  # 再建一台新平板（像以后来了一个新玩家）
	_check("新平板的软件文件夹里也有背包", _bagpack_in(other, _fs.get_software_uid(other)) != 0)
	_check("新平板的桌面上也有背包", _bagpack_in(other, _fs.get_desktop_uid(other)) != 0)
	_check("新平板只有背包一个软件（别的软件不预装）", _fs.get_entries_in(_fs.get_software_uid(other)).size() == 1)


## _run() 调用它：两份背包不能剪切、改名、删除，交给界面的 protected 是 true；能复制，复制出来的副本可以删。
func _check_protected() -> void:
	var desktop: int = _fs.get_desktop_uid(_tablet)  # 测试平板的桌面
	var on_desktop := _bagpack_in(_tablet, desktop)  # 桌面上那份背包
	var in_software := _bagpack_in(_tablet, _fs.get_software_uid(_tablet))  # 软件文件夹里那份
	for uid in [on_desktop, in_software]:  # 两份一样检查
		_check("背包 %d：交给界面的 protected 是 true" % uid, _entry(_tablet, uid).get("protected", false))
		_check("背包 %d：不能剪切" % uid, not _fs.set_clipboard_files(_tablet, [uid], true))
		_check("背包 %d：不能改名" % uid, _fs.rename_entry(_tablet, uid, "随便") == _fs.RENAME_NOT_ALLOWED)
		_check("背包 %d：不能删除" % uid, _fs.get_delete_mode(_tablet, uid) == _fs.DELETE_NOT_ALLOWED)
		_check("背包 %d：删除请求也被挡住" % uid, not _fs.delete_to_trash(_tablet, uid))
	_check("桌面上那份能复制", _fs.set_clipboard_files(_tablet, [on_desktop], false))
	var pasted: Array[int] = _fs.paste_clipboard(_tablet, _fs.get_new_file_folder_uid(_tablet), {})  # 粘贴到 new_file
	_check("复制出来一份副本", pasted.size() == 1)
	if pasted.size() == 1:  # 如果真的复制出来了
		var copy := pasted[0]  # 副本的编号
		_check("副本不受保护", not _entry(_tablet, copy).get("protected", true))
		_check("副本可以删（放进垃圾桶）", _fs.get_delete_mode(_tablet, copy) == _fs.DELETE_TO_TRASH and _fs.delete_to_trash(_tablet, copy))
	_check("删掉副本以后两份原件还在", _bagpack_in(_tablet, desktop) == on_desktop and _bagpack_in(_tablet, _fs.get_software_uid(_tablet)) == in_software)


## _run() 调用它：在平板系统里双击桌面上的背包，开出背包窗口；再双击（最小化了也一样）不开第二个；— 和 × 接好了。
func _check_open() -> void:
	var os: Control = load(TABLET_OS_SCENE).instantiate()  # 照着场景造出平板系统
	root.add_child(os)  # 放进树里
	await process_frame  # 等它的 _ready()
	await process_frame  # 再等一帧：桌面图标是稍后才摆的
	var bagpack := _bagpack_in(_tablet, _fs.get_desktop_uid(_tablet))  # 桌面上那份背包
	_check("桌面上的背包用背包图标，不是通用文件图", os._desktop_icon_texture(_entry(_tablet, bagpack)).resource_path == BAGPACK_ICON)  # 我们问平板系统：桌面上这份背包配哪张图
	os._on_desktop_entry_activated(_entry(_tablet, bagpack))  # 像玩家双击桌面上的背包图标一样
	var windows := _windows(os)  # 现在开着的窗口
	_check("双击桌面上的背包：开出一个背包窗口", windows.size() == 1 and windows[0] is InventoryWindow)
	_check("任务栏上写着背包（翻译键）", _buttons(os) == [BAGPACK_BUTTON])
	if windows.size() != 1:  # 如果没开出来，后面没法测
		os.queue_free()  # 拿掉平板系统
		return
	var window: InventoryWindow = windows[0]  # 那个背包窗口
	_check("窗口标题写着背包", tr(window.get_node("Layout/TitleBar/Title").text) == "背包")
	window.get_node("Layout/TitleBar/MinimizeButton").pressed.emit()  # 点 —
	_check("点 —：窗口藏起来，任务栏按钮还在", not window.visible and _buttons(os) == [BAGPACK_BUTTON])
	os._on_file_open_requested(_bagpack_in(_tablet, _fs.get_software_uid(_tablet)))  # 再从软件文件夹那份打开一次
	_check("再打开一次：不开第二个，原来那个拿回来", _windows(os).size() == 1 and window.visible)
	window.get_node("Layout/TitleBar/CloseButton").pressed.emit()  # 点 ×
	_check("点 ×：窗口和任务栏按钮都没了", _windows(os).is_empty() and _buttons(os).is_empty())
	os.queue_free()  # 用完拿掉
	await process_frame  # 等它被删掉


## _run() 调用它：宿主交给平板系统的数据入口，开背包时原样交给背包窗口；open_inventory() 和双击走同一条路。
func _check_source_handoff() -> void:
	var os: Control = load(TABLET_OS_SCENE).instantiate()  # 平板系统
	root.add_child(os)
	await process_frame
	var source := DebugInventorySource.new()  # 替身入口
	os.set_inventory_source(source)  # 像宿主一样交进去
	os.open_inventory()  # 像按 F 打开箱子以后一样打开背包
	var windows := _windows(os)
	_check("open_inventory() 开出背包窗口", windows.size() == 1 and windows[0] is InventoryWindow)
	_check("背包窗口拿到了宿主交的数据入口", windows.size() == 1 and windows[0]._source == source)
	os.open_inventory()  # 再开一次
	_check("再 open_inventory() 不开第二个", _windows(os).size() == 1)
	os.queue_free()
	await process_frame


## _run() 调用它：背包窗口接上替身入口，检查三栏画出来了，再像玩家一样拖东西（直接调用窗口的拖动函数，位置按格子算）。
func _check_ui() -> void:
	var window: InventoryWindow = load(WINDOW_SCENE).instantiate()  # 一个背包窗口
	root.add_child(window)
	window.position = Vector2.ZERO
	window.size = Vector2(1280, 704)  # 和平板里任务栏以上一样大
	var source := DebugInventorySource.new()  # 替身：身上一个书包（第 4 块左上角一颗螺丝），地上绷带、木板、铁皮、屏幕模块，左小臂和右小腿在流血
	window.open(source)
	await _settle()
	_check("中栏有 4 行（弹挂、腰挂、背包、保险箱）", window.get_node("Layout/Content/MiddleColumn/BodyScroll/Rows").get_child_count() == 4)
	_check("有 4 个装备格", _views(window, InventorySlotView).size() == 4)
	_check("书包的格子画出来了（中栏一块格子）", _views(window, InventoryGridView).size() == 1)
	var ground: InventoryGroundView = _views(window, InventoryGroundView)[0]
	_check("右栏是地面，标题写\"地面\"", window.get_node("Layout/Content/RightColumn/SideHeader").text == "地面")
	_check("地面列出 4 件", ground._items.size() == 4)
	_check("从地面第一行（绷带）开始拖", window.begin_drag_at(_global(ground, Vector2(10, 10))))
	var grid: InventoryGridView = _views(window, InventoryGridView)[0]
	window._last_mouse = _cell_center(grid, Vector2i(2, 0))  # 拖到书包第 4 块（布局 (1, 0) 起）的第 2 格上
	window._update_drag()
	_check("经过的空格子涂成绿色", grid._preview_ok and grid._preview == Rect2i(2, 0, 1, 1))
	_check("松手放进书包 → 行", window.finish_drag_at(_cell_center(grid, Vector2i(2, 0))) == "")
	await _settle()
	var pack: Dictionary = source.get_snapshot()["slots"][2]["item"]
	_check("绷带在书包第 4 块的 (1, 0)", _entry_named(pack, "ITEM_BANDAGE_MEDI_ITEM_NAME").get("x", -1) == 1)
	ground = _views(window, InventoryGroundView)[0]
	grid = _views(window, InventoryGridView)[0]
	window.begin_drag_at(_global(ground, Vector2(10, 10)))  # 地面第一行现在是木板（3 × 1）
	window.rotate_drag()  # 按 R
	_check("按 R 以后影子变成 1 × 3", window._ghost.size == Vector2(CELL, CELL * 3))
	_check("木板转 90° 放进书包第 1 块（1 × 3，布局 (0, 2)）→ 行", window.finish_drag_at(_cell_center(grid, Vector2i(0, 2))) == "")
	await _settle()
	pack = source.get_snapshot()["slots"][2]["item"]
	_check("木板在第 1 块、记着转过", _entry_named(pack, "ITEM_WOOD_BOARD_ITEM_NAME").get("rotated", false))
	ground = _views(window, InventoryGroundView)[0]
	grid = _views(window, InventoryGridView)[0]
	window.begin_drag_at(_global(ground, Vector2(10, 10)))  # 地面第一行现在是铁皮（2 × 2）
	_check("铁皮放到螺丝上 → overlap", window.finish_drag_at(_cell_center(grid, Vector2i(1, 0))) == "overlap")
	_check("右下角写了原因", window._message.text == "和别的东西重叠了。")
	await _settle()
	_check("铁皮还在地上", _views(window, InventoryGroundView)[0]._items.size() == 2)
	window.get_node("Layout/Content/LeftColumn/Tabs").current_tab = InventoryWindow.TAB_HEALTH  # 切到健康页
	await _settle()
	grid = _views(window, InventoryGridView)[0]
	var health: InventoryHealthView = _views(window, InventoryHealthView)[0]
	window.begin_drag_at(_cell_center(grid, Vector2i(2, 0)))  # 拿起书包里的绷带
	_check("绷带放到没流血的胸膛 → not_bleeding", window.finish_drag_at(_global(health, InventoryHealthView.PART_RECTS["chest"].get_center())) == "not_bleeding")
	window.begin_drag_at(_cell_center(grid, Vector2i(2, 0)))
	_check("绷带放到流血的左小臂 → 行", window.finish_drag_at(_global(health, InventoryHealthView.PART_RECTS["forearm_l"].get_center())) == "")
	await _settle()
	var parts: Array = source.get_snapshot()["health"]["parts"]
	_check("左小臂不流血了，右小腿还在流", not _part(parts, "forearm_l")["bleeding"] and _part(parts, "calf_r")["bleeding"])
	_check("绷带用掉了", _entry_named(source.get_snapshot()["slots"][2]["item"], "ITEM_BANDAGE_MEDI_ITEM_NAME").is_empty())
	var backpack_slot: InventorySlotView = _views(window, InventorySlotView)[2]
	window.begin_drag_at(_global(backpack_slot, Vector2(10, 10)))  # 拿起穿着的书包
	_check("书包拖到地面 → 行", window.finish_drag_at(_global(_views(window, InventoryGroundView)[0], Vector2(10, 200))) == "")
	await _settle()
	_check("背包槽空了，中栏没有格子了", source.get_snapshot()["slots"][2]["item"] == null and _views(window, InventoryGridView).is_empty())
	window.begin_drag_at(_global(_views(window, InventoryGroundView)[0], Vector2(10, 10 + 2 * (InventoryGroundView.ROW_HEIGHT + InventoryGroundView.ROW_GAP))))  # 地面第三行：书包（屏幕模块、铁皮之后）
	_check("书包拖到弹挂槽 → wrong_slot", window.finish_drag_at(_global(_views(window, InventorySlotView)[0], Vector2(10, 10))) == "wrong_slot")
	window.begin_drag_at(_global(_views(window, InventoryGroundView)[0], Vector2(10, 10 + 2 * (InventoryGroundView.ROW_HEIGHT + InventoryGroundView.ROW_GAP))))
	_check("书包拖回背包槽 → 行", window.finish_drag_at(_global(_views(window, InventorySlotView)[2], Vector2(10, 10))) == "")
	window.begin_drag_at(_global(_views(window, InventoryGroundView)[0], Vector2(10, 10)))
	window.cancel_drag()  # 右键取消
	_check("取消以后不在拖了，影子藏起来", window._drag.is_empty() and not window._ghost.visible)
	window.queue_free()
	await process_frame


## _run() 调用它：右栏是箱子（替身里书包第 4 块左上角一叠 7 个螺丝，箱子里 (0,0) 一颗螺帽、(1,0) 一叠 8 个螺丝，最多 10 个）。
func _check_stack_ui() -> void:
	var window: InventoryWindow = load(WINDOW_SCENE).instantiate()  # 一个新的背包窗口
	root.add_child(window)
	window.position = Vector2.ZERO
	window.size = Vector2(1280, 704)
	var source := DebugInventorySource.new()  # 新的替身
	source.show_box = true  # 右栏是箱子
	window.open(source)
	await _settle()
	var pack_grid: InventoryGridView = _views(window, InventoryGridView)[0]  # 中栏书包的格子
	var box_grid: InventoryGridView = _views(window, InventoryGridView)[1]  # 右栏箱子的格子
	_check("书包里那叠螺丝是 7 个（右下角显示的数）", _entry_named(_pack(source), "ITEM_SCREW_ITEM_NAME")["item"]["count"] == 7)
	_check("按着 Shift 从书包那叠开始拖：是拆开的拖动", window.begin_drag_at(_cell_center(pack_grid, Vector2i(1, 0)), true) and window._drag["split"])
	window._last_mouse = _cell_center(pack_grid, Vector2i(3, 0))
	window._update_drag()
	_check("经过空格子涂绿", pack_grid._preview_ok)
	_check("松在空格子：先不拆，弹出\"分出几个？\"，默认填一半（3）", window.finish_drag_at(_cell_center(pack_grid, Vector2i(3, 0))) == "" and window._split_panel.visible and window._split_panel._edit.text == "3")
	window._split_panel.set_amount_text("2")  # 像玩家打了 2
	window._split_panel.confirm()  # 按确定
	await _settle()
	_check("拆好了：原来那叠 5 个，(3,0) 一叠 2 个", _count_at(_pack(source), 3, 0, 0) == 5 and _count_at(_pack(source), 3, 2, 0) == 2)
	pack_grid = _views(window, InventoryGridView)[0]
	box_grid = _views(window, InventoryGridView)[1]
	window.begin_drag_at(_cell_center(pack_grid, Vector2i(3, 0)))  # 拿起 2 个那叠
	window._last_mouse = _cell_center(pack_grid, Vector2i(1, 0))  # 经过 5 个那叠
	window._update_drag()
	_check("经过同一种的叠：涂绿、涂的是那一叠的格子", pack_grid._preview_ok and pack_grid._preview == Rect2i(1, 0, 1, 1))
	_check("松手合并 → 行", window.finish_drag_at(_cell_center(pack_grid, Vector2i(1, 0))) == "")
	await _settle()
	_check("合成 7 个，(3,0) 空了", _count_at(_pack(source), 3, 0, 0) == 7 and _count_at(_pack(source), 3, 2, 0) == 0)
	pack_grid = _views(window, InventoryGridView)[0]
	box_grid = _views(window, InventoryGridView)[1]
	window.begin_drag_at(_cell_center(pack_grid, Vector2i(1, 0)))  # 拿起书包那叠 7 个
	_check("拖到箱子那叠 8 个上 → 合进去 2 个", window.finish_drag_at(_cell_center(box_grid, Vector2i(1, 0))) == "")
	await _settle()
	_check("箱子那叠 10 个，书包剩 5 个", _count_at(source.get_snapshot()["side"]["item"], 0, 1, 0) == 10 and _count_at(_pack(source), 3, 0, 0) == 5)
	pack_grid = _views(window, InventoryGridView)[0]
	box_grid = _views(window, InventoryGridView)[1]
	window.begin_drag_at(_cell_center(pack_grid, Vector2i(1, 0)))
	_check("再拖到满了的那叠上 → stack_full", window.finish_drag_at(_cell_center(box_grid, Vector2i(1, 0))) == "stack_full")
	_check("右下角写了原因", window._message.text == "那一叠已经满了。")
	window.begin_drag_at(_cell_center(_views(window, InventoryGridView)[0], Vector2i(1, 0)))
	_check("拖到螺帽上（不同种）→ overlap", window.finish_drag_at(_cell_center(_views(window, InventoryGridView)[1], Vector2i(0, 0))) == "overlap")
	await _settle()
	_check("Ctrl + 点书包里那叠 → 挪进箱子", window.quick_move_at(_cell_center(_views(window, InventoryGridView)[0], Vector2i(1, 0))) == "")
	await _settle()
	_check("书包里没螺丝了，箱子里多了一叠 5 个", _entry_named(_pack(source), "ITEM_SCREW_ITEM_NAME").is_empty() and _count_at(source.get_snapshot()["side"]["item"], 0, 2, 0) == 5)
	_check("Ctrl + 点箱子里那叠 5 个 → 收回身上", window.quick_move_at(_cell_center(_views(window, InventoryGridView)[1], Vector2i(2, 0))) == "")
	await _settle()
	_check("书包里又有那叠 5 个（放在书包第一个空位：第 1 块左上角，布局 (0, 2)）", _entry_named(_pack(source), "ITEM_SCREW_ITEM_NAME").get("item", {}).get("count", 0) == 5 and _layout_cell(_pack(source), "ITEM_SCREW_ITEM_NAME") == Vector2i(0, 2))
	box_grid = _views(window, InventoryGridView)[1]
	_check("双击箱子里的螺丝（10 个）→ 开信息面板", window.open_at(_cell_center(box_grid, Vector2i(1, 0))) and window._panels.size() == 1 and window._panels[0].kind == InventoryFloatPanel.KIND_INFO)
	await _settle()
	_check("信息面板写着重量：0.1 kg（一个 0.01 × 10 个）", _panel_lines(window._panels[0]).has("重量：0.1 kg"))
	_check("螺丝没有容量这一项、没有简介", _panel_lines(window._panels[0]).size() == 1)
	window.close_panel(window._panels[0])
	var backpack_slot: InventorySlotView = _views(window, InventorySlotView)[2]
	_check("双击穿着的书包 → 开容器面板", window.open_at(_global(backpack_slot, Vector2(10, 10))) and window._panels[0].kind == InventoryFloatPanel.KIND_CONTAINER)
	await _settle()
	var panel := window._panels[0]
	_check("容器面板里有书包的格子", panel.views.size() == 1 and panel.views[0] is InventoryGridView)
	panel.global_position = Vector2(300, 120)  # 挪到中间，不盖住右栏的箱子
	await _settle()
	var panel_grid: InventoryGridView = window._panels[0].views[0]
	var pack_uid: int = _pack(source)["uid"]
	_check("信息面板：书包有容量 26 格（1×3 + 4×2 + 1×3 + 4×3）", _panel_lines(window.open_panel(InventoryFloatPanel.KIND_INFO, pack_uid, Vector2(10, 10))).has("容量：26 格"))
	window.close_panel(window._panels[1])
	await _settle()
	panel_grid = window._panels[0].views[0]
	_check("从容器面板里拿起螺丝", window.begin_drag_at(_cell_center(panel_grid, _layout_cell(_pack(source), "ITEM_SCREW_ITEM_NAME"))))
	_check("拖到箱子的空格 → 行", window.finish_drag_at(_cell_center(_views(window, InventoryGridView)[1], Vector2i(5, 5))) == "")
	await _settle()
	_check("螺丝到了箱子里，面板跟着重画（书包里没螺丝了）", _count_at(source.get_snapshot()["side"]["item"], 0, 5, 5) == 5 and _entry_named(_pack(source), "ITEM_SCREW_ITEM_NAME").is_empty())
	_check("书包的右键菜单：查看、打开、丢弃（穿着的不再有穿上）", _menu_ids(window, pack_uid) == [InventoryWindow.MENU_VIEW, InventoryWindow.MENU_OPEN, InventoryWindow.MENU_DROP])
	var screw_uid: int = _entry_named(source.get_snapshot()["side"]["item"], "ITEM_SCREW_ITEM_NAME")["item"]["uid"]
	_check("箱子里螺丝的右键菜单：查看、丢弃", _menu_ids(window, screw_uid) == [InventoryWindow.MENU_VIEW, InventoryWindow.MENU_DROP])
	window._menu_uid = pack_uid
	window._on_menu_id_pressed(InventoryWindow.MENU_DROP)  # 点"丢弃"
	await _settle()
	_check("书包扔到地上了，它的容器面板也跟着关了", source.get_snapshot()["slots"][2]["item"] == null and window._panels.is_empty())
	window.queue_free()
	await process_frame


## _check_stack_ui() 用：容器里按名字找到的第一件东西，左上角在整块布局的哪一格；没有就是 (-1, -1)。
func _layout_cell(container: Dictionary, name_key: String) -> Vector2i:
	for block: Dictionary in container["blocks"]:
		for entry: Dictionary in block["items"]:
			if entry["item"]["name"] == name_key:
				return Vector2i(block["x"] + entry["x"], block["y"] + entry["y"])
	return Vector2i(-1, -1)


## _check_stack_ui() 用：替身里穿着的书包（字典）。
func _pack(source: Object) -> Dictionary:
	return source.get_snapshot()["slots"][2]["item"]


## _check_stack_ui() 用：容器第 block 块 (x, y) 上那件东西有几个；那里没东西就是 0。
func _count_at(container: Dictionary, block: int, x: int, y: int) -> int:
	for entry: Dictionary in container["blocks"][block]["items"]:
		if entry["x"] == x and entry["y"] == y:
			return entry["item"]["count"]
	return 0


## _check_stack_ui() 用：信息面板里每一行的字。
func _panel_lines(panel: InventoryFloatPanel) -> Array:
	return panel.body.get_children().filter(func(node: Node) -> bool: return node is Label and not node.is_queued_for_deletion()).map(func(label: Label) -> String: return label.text)


## _check_stack_ui() 用：一件东西的右键菜单里有哪几项（编号）。
func _menu_ids(window: InventoryWindow, uid: int) -> Array:
	return window.menu_items_for(uid).map(func(item: Dictionary) -> int: return item[ContextMenu.KEY_ID])


## _check_ui() 用：等两帧，让窗口重画、排好位置。
func _settle() -> void:
	await process_frame
	await process_frame


## _check_ui() 用：窗口里现在某一种能拖能放的东西（装备格、格子、地面、健康页）。
func _views(window: InventoryWindow, kind: Variant) -> Array:
	return window._views.filter(func(view: Control) -> bool: return is_instance_of(view, kind))


## _check_ui() 用：一个东西里面的一个点，换成画布上的位置。
func _global(view: Control, local: Vector2) -> Vector2:
	return view.get_global_transform_with_canvas() * local


## _check_ui() 用：格子整块布局里某一格的中间，在画布上的位置。
func _cell_center(grid: InventoryGridView, cell: Vector2i) -> Vector2:
	return _global(grid, (Vector2(cell) + Vector2(0.5, 0.5)) * CELL)


## _check_ui() 用：在一个容器字典里按名字的翻译键找一件东西的"放在哪"记录（第一件），没有就是空字典。
func _entry_named(container: Dictionary, name_key: String) -> Dictionary:
	for block: Dictionary in container["blocks"]:
		for entry: Dictionary in block["items"]:
			if entry["item"]["name"] == name_key:
				return entry
	return {}


## _check_ui() 用：在部位列表里按名字找一个部位。
func _part(parts: Array, id: String) -> Dictionary:
	for part: Dictionary in parts:
		if part["id"] == id:
			return part
	return {}


## 各部分调用它：某个文件夹里背包那一份的编号；没有就交回 0。
func _bagpack_in(device: int, folder: int) -> int:
	for item: Dictionary in _fs.get_folder_entries(device, folder):  # 文件夹里每一样
		if item["def_id"] == BAGPACK_ID:  # 如果是背包
			return item["uid"]  # 交回它的编号
	return 0  # 没有


## 各部分调用它：后台交给界面的某一项（找不到交回空的）。
func _entry(device: int, uid: int) -> Dictionary:
	var parent: int = _fs._entries[uid].parent_uid  # 它在哪个文件夹
	for item: Dictionary in _fs.get_folder_entries(device, parent):  # 那个文件夹里每一样
		if item["uid"] == uid:  # 如果就是它
			return item  # 交回去
	return {}  # 找不到


## 各部分调用它：平板系统里现在开着的窗口（正在被删的不算），从下往上。
func _windows(os: Control) -> Array:
	return os.get_node("WindowLayer").get_children().filter(func(window: Node) -> bool: return not window.is_queued_for_deletion())  # 窗口层里的子节点


## 各部分调用它：任务栏上每个按钮写的字（正在被删的不算），从左往右。
func _buttons(os: Control) -> Array:
	var buttons: Array = os.get_node("Taskbar/Row/TaskbarButtons").get_children().filter(func(button: Node) -> bool: return not button.is_queued_for_deletion())  # 按钮排里的按钮
	return buttons.map(func(button: Button) -> String: return button.text)  # 只留下字


## 每条检查都调用它：条件成立记一条通过，不成立记一条失败，并打印出来。
func _check(what: String, ok: bool) -> bool:
	if ok:  # 如果条件成立
		_passes += 1  # 通过的数加一
		print("  PASS  ", what)  # 打印通过
	else:  # 其他情况下
		_failures += 1  # 失败的数加一
		print("  FAIL  ", what)  # 打印失败
	return ok  # 把结果交回去


## _run() 最后调用它：打印总结，用退出码告诉 run-test.sh 有没有失败。
func _finish() -> void:
	print("== %s: %d passed, %d failed ==" % ["ALL PASS" if _failures == 0 else "FAILED", _passes, _failures])  # 打印总结
	quit(1 if _failures > 0 else 0)  # 有失败就用退出码 1
