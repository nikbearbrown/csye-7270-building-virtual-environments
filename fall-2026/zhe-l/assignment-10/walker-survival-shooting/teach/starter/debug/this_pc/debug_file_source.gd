# ============================================================
# 类声明：继承自谁、整个脚本是做什么的
# ============================================================
extends Node  # 替身入口只是一个普通节点，放在调试场景里
## 调试用的替身入口：此电脑窗口单独运行（F6 调试）时没有后台，由它代替后台 FileService 回答问题、接文件右键菜单的请求。
## 它和 FileService 有一样的函数和信号，交出去的每一项也是同样十个键，所以窗口和右键菜单分不出接的是后台还是替身。
## 里面是一棵测试文件夹树，有好几层，可以一层一层点进去，也可以新建文件夹、剪切、复制、粘贴、改名、删除、还原（文件和文件夹都行）；改的东西只在这次运行里，关掉就没了。
## 它比后台简单：只有一台平板、没有软件和文档定义（不能打开文件，大小都是 0）、只有一个垃圾桶；"测试 U 盘"里的东西删除时直接没了（和后台一样先警告）。
## 和后台一样的规矩："桌面"是系统文件夹，不能剪切、改名、删除；不能把文件夹放进它自己里面；还原时原来的文件夹没了，就照着名字重新建出来。
## 名字直接写文字，不写翻译键：单独运行时没有项目的翻译表，窗口用 tr() 翻译普通文字时会原样显示。

# ============================================================
# 常量：定义一次永远不变的值
# ============================================================
const ROOT := 0  # 测试树里"根目录"的钥匙：窗口问根目录时传进来的是设备编号，我们把它换成这把钥匙再去查
const TRASH := -1  # 测试树里"垃圾桶"的钥匙：删掉的东西挂在它下面
const KIND_DRIVE := "drive"  # 和后台一样的种类文字：这一项是一个盘
const KIND_FOLDER := "folder"  # 这一项是一个文件夹
const KIND_FILE := "file"  # 这一项是一个文件
const DRIVE_COMPUTER := "computer"  # 和后台一样的盘的种类：基地电脑
const DRIVE_REMOVABLE := "removable"  # 盘的种类：U 盘
const CLIPBOARD_EMPTY := "empty"  # 和后台一样：剪贴板是空的
const CLIPBOARD_FILES := "files"  # 和后台一样：剪贴板里是文件
const DUPLICATE_NAME_FORMAT := "%s (%d)"  # 重名时名字的样子，和后台一样
const FIRST_DUPLICATE_NUMBER := 2  # 重名时从 2 开始编号，和后台一样
const FIRST_NEW_UID := 1000  # 新建、复制出来的东西从 1000 号开始编号
const NOT_FOUND := -2  # "这一层没找到"用 -2 表示：它不会是任何一格的钥匙（ROOT 是 0、TRASH 是 -1、编号都是正的）
const SYSTEM_FOLDERS := [101]  # 系统文件夹的编号：桌面。和后台的 home、桌面、软件、new_file 一样，不能剪切、改名、删除
const TEST_TREE := [  # 一开始的测试树：每一项写成 [编号, 放在哪, 种类, 名字, 盘的种类]
	[101, ROOT, KIND_FOLDER, "桌面", ""],  # 平板根目录里的桌面文件夹
	[106, 101, KIND_FILE, "便签", ""],  # 桌面上的一个文件：用来试改名、剪切、复制、删除
	[102, ROOT, KIND_FOLDER, "测试文件夹", ""],  # 一个有好几层的文件夹，用来试"点进去"
	[103, 102, KIND_FOLDER, "第二层", ""],  # 再往里一层
	[104, 102, KIND_FILE, "测试文件", ""],  # 一个文件：双击它，窗口发出 file_open_requested，调试场景在输出面板里写一句
	[105, 103, KIND_FOLDER, "第三层", ""],  # 再往里一层（里面是空的）
	[201, ROOT, KIND_DRIVE, "基地电脑", DRIVE_COMPUTER],  # 当作已经连着的基地电脑
	[202, 201, KIND_FOLDER, "测试资料", ""],  # 电脑盘里的一个文件夹
	[301, ROOT, KIND_DRIVE, "测试 U 盘", DRIVE_REMOVABLE],  # 当作已经插着的一个 U 盘
	[302, 301, KIND_FILE, "U 盘里的文件", ""],  # U 盘里的一个文件：删除时直接没了
]

# ============================================================
# 信号：数据变了，通知窗口（和后台一样）
# ============================================================
signal drives_changed(device_uid: int)  # 和 FileService 的信号一样；演示里没有人发它，窗口照样会去听
signal entries_changed(folder_uid: int)  # 和 FileService 的信号一样：某个文件夹里的东西变了，窗口听到后重新列一次
signal clipboard_changed(device_uid: int)  # 和 FileService 的信号一样：剪贴板换了东西，窗口听到后重新列一次，剪切了的东西变成半透明

# ============================================================
# 成员变量：脚本内部使用的状态（下划线开头 = 只在本脚本内部用）
# ============================================================
var _entries: Dictionary = {}  # 这次运行里的测试树：编号 → {"uid", "parent", "kind", "name", "drive_type", "trash_from", "trash_path"}；_ready() 从 TEST_TREE 抄出来，之后的操作都改它
var _next_uid := FIRST_NEW_UID  # 下一个新建、复制出来的东西拿到的编号
var _clipboard: Dictionary = {"kind": CLIPBOARD_EMPTY}  # 替身的剪贴板：一开始是空的

# ============================================================
# 引擎回调：Godot 在特定时机自动调用的函数（相当于程序入口，GDScript 没有 main）
# ============================================================
## Godot 把替身入口放进调试场景时调用一次：我们把写死的测试树抄成这次运行能改的样子。
func _ready() -> void:
	for item: Array in TEST_TREE:  # 我们把测试树的每一项拿出来
		_entries[item[0]] = {"uid": item[0], "parent": item[1], "kind": item[2], "name": item[3], "drive_type": item[4], "trash_from": ROOT, "trash_path": []}  # 抄成一份能改的记录

# ============================================================
# 功能函数：给此电脑窗口和文件右键菜单调用（和后台的同名函数一样）
# ============================================================
## 此电脑窗口每次要显示一个文件夹时调用这个功能：交回它里面东西的抄本（十个键，和后台一样）。问根目录（文件夹编号 = 设备编号）时查根目录。垃圾桶里的文件夹交回空的。
func get_folder_entries(device_uid: int, folder_uid: int) -> Array[Dictionary]:
	var key := _key_of(device_uid, folder_uid)  # 我们把这个文件夹换成测试树里的钥匙
	if key != ROOT and _in_trash(key):  # 如果它在垃圾桶里
		return []  # 和后台一样：垃圾桶里的文件夹打不开
	return _list(key)  # 列出它里面的东西


## 此电脑窗口每次重新列之前调用这个功能：现在显示的这个文件夹还能不能打开（还在、不是文件、不在垃圾桶里）。
func can_show_folder(device_uid: int, folder_uid: int) -> bool:
	var key := _key_of(device_uid, folder_uid)  # 换成测试树里的钥匙
	if key == ROOT:  # 根目录
		return true  # 永远能打开
	return _entries.has(key) and _entries[key]["kind"] != KIND_FILE and not _in_trash(key)  # 还在、不是文件、不在垃圾桶里才能


## 垃圾桶窗口调用这个功能：交回垃圾桶里的东西。替身只有一个垃圾桶。
func get_trash_entries(_device_uid: int) -> Array[Dictionary]:
	return _list(TRASH)  # 我们列出挂在垃圾桶下面的东西


## 属性窗口、在某个文件夹里打开此电脑时调用这个功能：交回从根目录走到这个文件夹要经过的每一层（不包括根目录）。
func get_path_entries(device_uid: int, folder_uid: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []  # 首先准备一个空列表
	var current := _key_of(device_uid, folder_uid)  # 从这个文件夹开始
	while _entries.has(current):  # 只要它还是测试树里的一项（走到根目录或垃圾桶就停）
		result.push_front(_describe(_entries[current]))  # 把这一层放到最前面
		current = _entries[current]["parent"]  # 往上走一层
	return result  # 交回去


## 右键菜单打开时、点"粘贴"前调用这个功能：交回剪贴板的抄本。
func get_clipboard(_device_uid: int) -> Dictionary:
	return _clipboard.duplicate(true)  # 我们交出一份抄本


## 右键菜单点"剪切""复制"时调用这个功能：把这些文件、文件夹放进剪贴板（盘不行；系统文件夹只能复制，和后台一样）。
func set_clipboard_files(device_uid: int, file_uids: Array, cut: bool) -> bool:
	for uid: int in file_uids:  # 我们把每一项检查一遍
		if not _entries.has(uid) or _entries[uid]["kind"] == KIND_DRIVE or _in_trash(uid):  # 不存在、是盘、在垃圾桶里
			return false  # 什么都不改
		if cut and SYSTEM_FOLDERS.has(uid):  # 剪切系统文件夹
			return false  # 什么都不改
	_clipboard = {"kind": CLIPBOARD_FILES, "uids": file_uids.duplicate(), "cut": cut}  # 都没问题，换掉剪贴板
	clipboard_changed.emit(device_uid)  # 通知窗口：剪贴板换了
	return true  # 告诉菜单：放进去了


## 右键菜单点"粘贴"时调用这个功能：剪切来的挪过去，复制来的复制一份（文件夹连里面的一起）；重名加 (2)；不能放进它自己里面；剪切粘贴完清空剪贴板。交回放进去的编号。
func paste_clipboard(device_uid: int, folder_uid: int, _translated: Dictionary) -> Array[int]:
	var result: Array[int] = []  # 首先准备一张空的"放进去了哪些"
	var target := _key_of(device_uid, folder_uid)  # 放到测试树的哪一格
	if _clipboard["kind"] != CLIPBOARD_FILES or not _can_hold(target):  # 剪贴板里不是文件，或者这里不能放东西
		return result  # 什么都不做
	for uid: int in _clipboard["uids"]:  # 我们把剪贴板里的文件一个一个拿出来
		if not _entries.has(uid) or _in_trash(uid):  # 已经没了，或者被删进了垃圾桶
			continue  # 跳过
		if _is_inside(target, uid):  # 要放进去的地方就是它自己，或者在它里面
			continue  # 跳过
		if _clipboard["cut"]:  # 剪切来的
			var old_parent: int = _entries[uid]["parent"]  # 原来在哪
			if old_parent != target:  # 如果不是本来就在这里
				_entries[uid]["name"] = _unique_name(target, _entries[uid]["name"])  # 挑一个没人用的名字
				_entries[uid]["parent"] = target  # 挪过去
				entries_changed.emit(_uid_of(device_uid, old_parent))  # 通知窗口：原来的地方少了一个
			result.append(uid)  # 记下它
		else:  # 复制来的
			result.append(_copy(uid, target))  # 复制一份放过来（文件夹连里面的一起），记下副本
	if _clipboard["cut"]:  # 剪切来的
		_clipboard = {"kind": CLIPBOARD_EMPTY}  # 粘贴完清空
		clipboard_changed.emit(device_uid)  # 通知窗口：没有半透明的东西了
	entries_changed.emit(folder_uid)  # 通知窗口：这里多了东西
	return result  # 交回放进去的编号


## 右键菜单点"新建 ▸ 文件夹"时调用这个功能：建一个文件夹，重名加 (2)，交回它的编号。
func create_folder(device_uid: int, parent_uid: int, base_name: String) -> int:
	var parent := _key_of(device_uid, parent_uid)  # 放到测试树的哪一格
	if not _can_hold(parent):  # 这里不能放东西
		return 0  # 什么都不建
	var uid := _add(parent, KIND_FOLDER, _unique_name(parent, base_name))  # 建出文件夹
	entries_changed.emit(parent_uid)  # 通知窗口：这里多了一个
	return uid  # 交回编号


## 改名面板点"确定"时调用这个功能：结果和后台一样（"ok"、"empty"、"invalid"、"duplicate"、"not_allowed"）。文件和文件夹能改名，系统文件夹不能。
func rename_entry(device_uid: int, uid: int, new_name: String) -> String:
	if not _entries.has(uid) or _entries[uid]["kind"] == KIND_DRIVE or _in_trash(uid) or SYSTEM_FOLDERS.has(uid):  # 不存在、是盘、在垃圾桶里、是系统文件夹
		return "not_allowed"  # 不能改
	var clean_name := new_name.strip_edges()  # 去掉前后的空格
	if clean_name.is_empty():  # 空的
		return "empty"  # 不改
	if clean_name.contains("/"):  # 有斜杠
		return "invalid"  # 不改
	var parent: int = _entries[uid]["parent"]  # 它在哪
	for other: Dictionary in _entries.values():  # 看看同一个地方有没有同名的
		if other["uid"] != uid and other["parent"] == parent and other["name"] == clean_name:  # 有
			return "duplicate"  # 不改
	_entries[uid]["name"] = clean_name  # 改名
	entries_changed.emit(_uid_of(device_uid, parent))  # 通知窗口
	return "ok"  # 改好了


## 右键菜单打开时调用这个功能：删除方式和后台一样（"trash"、"forever"、"none"）。U 盘里的直接没了；系统文件夹、盘不能删（替身里没有只读文件）。
func get_delete_mode(_device_uid: int, uid: int) -> String:
	if not _entries.has(uid) or _entries[uid]["kind"] == KIND_DRIVE or _in_trash(uid) or SYSTEM_FOLDERS.has(uid):  # 不存在、是盘、已经在垃圾桶里、是系统文件夹
		return "none"  # 不能这样删
	return "forever" if _drive_of(uid) == 301 else "trash"  # 在测试 U 盘里就直接没了，其他放进垃圾桶


## 右键菜单点"删除"（放进垃圾桶）时调用这个功能：挂到垃圾桶下面（文件夹里的东西跟着它），记下原来在哪、那条路上每一层的名字。
func delete_to_trash(device_uid: int, uid: int) -> bool:
	if get_delete_mode(device_uid, uid) != "trash":  # 不是放进垃圾桶这一种
		return false  # 什么都不改
	var old_parent: int = _entries[uid]["parent"]  # 原来在哪
	_entries[uid]["trash_from"] = old_parent  # 记下来
	_entries[uid]["trash_path"] = _path_names(old_parent)  # 再记下那条路上每一层的名字；原来的文件夹没了时照着它重建
	_entries[uid]["parent"] = TRASH  # 挂到垃圾桶下面
	entries_changed.emit(_uid_of(device_uid, old_parent))  # 通知窗口：原来的地方少了一个
	return true  # 放进去了


## 垃圾桶里点"删除"、或者 U 盘上删除并确认时调用这个功能：真的删掉（文件夹连里面的一起）。
func delete_forever(device_uid: int, uid: int) -> bool:
	if not _entries.has(uid):  # 不存在
		return false  # 什么都不改
	var parent: int = _entries[uid]["parent"]  # 它在哪
	if parent != TRASH and get_delete_mode(device_uid, uid) != "forever":  # 既不在垃圾桶里，也不是能直接删的
		return false  # 什么都不改
	_erase(uid)  # 删掉（文件夹连里面的一起）
	entries_changed.emit(_uid_of(device_uid, parent))  # 通知窗口
	return true  # 删掉了


## 垃圾桶里点"还原"时调用这个功能：放回原来的地方，重名加 (2)；原来的文件夹没了（或者也在垃圾桶里），照着记下的名字从根目录一层层找回或重新建出来。
func restore_from_trash(device_uid: int, uid: int, _translated: Dictionary) -> bool:
	if not _entries.has(uid) or _entries[uid]["parent"] != TRASH:  # 不在垃圾桶里
		return false  # 什么都不改
	var target: int = _entries[uid]["trash_from"]  # 原来在哪
	if target != ROOT and (not _entries.has(target) or _in_trash(target)):  # 原来的文件夹没了，或者也在垃圾桶里
		target = _rebuild_path(device_uid, _entries[uid]["trash_path"])  # 照着名字重新建出那条路
	_entries[uid]["name"] = _unique_name(target, _entries[uid]["name"])  # 挑一个没人用的名字
	_entries[uid]["parent"] = target  # 放回去
	entries_changed.emit(_uid_of(device_uid, target))  # 通知窗口
	return true  # 放回去了


## 垃圾桶空白处点"清空垃圾桶"时调用这个功能：全部删掉，交回删了几个。
func empty_trash(device_uid: int) -> int:
	var count := 0  # 记着删了几个
	for item in get_trash_entries(device_uid):  # 垃圾桶里的一个一个拿出来
		if delete_forever(device_uid, item["uid"]):  # 删掉
			count += 1  # 数一个
	return count  # 交回删了几个


## 属性窗口、右键菜单翻译名字时调用这个功能：键和后台一样。替身没有定义，类型是空的、大小是 0；文件夹的 is_folder 是 true。
func get_properties(device_uid: int, uid: int) -> Dictionary:
	if not _entries.has(uid) or _entries[uid]["kind"] == KIND_DRIVE:  # 不存在、是盘
		return {}  # 交回空的
	var parent: int = _entries[uid]["parent"]  # 它在哪
	var path: Array[Dictionary] = [] if parent == ROOT or parent == TRASH else get_path_entries(device_uid, parent)  # 它所在的文件夹（在根目录、垃圾桶里就是空的）
	return {"name": _entries[uid]["name"], "extension": "", "is_software": false, "is_folder": _entries[uid]["kind"] == KIND_FOLDER, "type_name": "", "path": path, "size": 0.0}  # 和后台一样的七个键


## 复制、还原前右键菜单翻译名字时调用这个功能：替身里没有文档，交回空的（和后台对不是文档的文件一样）。
func get_document(_device_uid: int, _file_uid: int) -> Dictionary:
	return {}  # 没有文档


## 右键菜单列"新建 ▸"时调用这个功能：替身里没有软件，都不能用。
func can_use_software(_device_uid: int, _software_id: StringName) -> bool:
	return false  # 不能用（所以"新建 ▸"里只有文件夹）


## 和后台一样的"某种文件叫什么"；替身里没有定义，交回空的。
func get_definition_name(_def_id: StringName) -> String:
	return ""  # 没有定义


## 上面几个功能调用这个功能：把窗口给的文件夹编号换成测试树里的钥匙（根目录 = 设备编号 → ROOT）。
func _key_of(device_uid: int, folder_uid: int) -> int:
	return ROOT if folder_uid == device_uid else folder_uid  # 问根目录就换成 ROOT，其他照旧


## 发 entries_changed 之前调用这个功能：反过来，把测试树里的钥匙换回窗口认识的编号（ROOT → 设备编号）。
func _uid_of(device_uid: int, key: int) -> int:
	return device_uid if key == ROOT else key  # 根目录换回设备编号，其他照旧


## get_folder_entries()、get_trash_entries() 调用这个功能：列出挂在某一格下面的东西，抄成十个键的抄本。
func _list(key: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []  # 首先准备一个空列表
	for entry: Dictionary in _entries.values():  # 把测试树里的每一项看一遍
		if entry["parent"] == key:  # 挂在这一格下面的
			result.append(_describe(entry))  # 抄一份放进去
	return result  # 交回去


## _list()、get_path_entries() 调用这个功能：把一项抄成和后台一样的十个键。替身里没有文档和软件，后缀、打开方式都是空的。
func _describe(entry: Dictionary) -> Dictionary:
	var parent_uid: int = 0 if entry["parent"] == ROOT or entry["kind"] == KIND_DRIVE else entry["parent"]  # 和后台一样：盘和根目录里的东西父级写 0
	return {"uid": entry["uid"], "parent_uid": parent_uid, "kind": entry["kind"], "name": entry["name"], "def_id": &"", "extension": "", "read_only": false, "open_with": &"", "drive_type": entry["drive_type"], "protected": SYSTEM_FOLDERS.has(entry["uid"])}  # 十个键


## 新建、复制时调用这个功能：发一个新编号，建出一项，交回编号。
func _add(parent: int, kind: String, entry_name: String) -> int:
	var uid := _next_uid  # 拿下一个编号
	_next_uid += 1  # 往后挪一位
	_entries[uid] = {"uid": uid, "parent": parent, "kind": kind, "name": entry_name, "drive_type": "", "trash_from": ROOT, "trash_path": []}  # 建出这一项
	return uid  # 交回编号


## 新建、粘贴、改名、还原时调用这个功能：在某一格里挑一个没人用的名字（和后台一样从 (2) 往上试；替身没有后缀，只比名字）。
func _unique_name(parent: int, base_name: String) -> String:
	var taken := {}  # 首先准备一张"已经有人用的名字"表
	for entry: Dictionary in _entries.values():  # 把这一格里的东西看一遍
		if entry["parent"] == parent:  # 是这一格里的
			taken[entry["name"]] = true  # 记下名字
	var candidate := base_name  # 先试原来的名字
	var number := FIRST_DUPLICATE_NUMBER  # 重名时从 2 开始
	while taken.has(candidate):  # 只要有人用了
		candidate = DUPLICATE_NAME_FORMAT % [base_name, number]  # 换成"名字 (编号)"
		number += 1  # 编号加 1
	return candidate  # 交回第一个没人用的


## 新建、粘贴前调用这个功能：这一格能不能放东西（根目录、文件夹、盘可以；文件、垃圾桶不行）。
func _can_hold(key: int) -> bool:
	if key == ROOT:  # 根目录
		return true  # 可以
	return _entries.has(key) and _entries[key]["kind"] != KIND_FILE  # 文件夹和盘可以，文件不行


## get_delete_mode() 调用这个功能：一项放在哪个盘上（不在盘里就交回 ROOT）。
func _drive_of(uid: int) -> int:
	var current := uid  # 从这一项开始
	while _entries.has(current):  # 只要还在测试树里
		if _entries[current]["kind"] == KIND_DRIVE:  # 碰到盘了
			return current  # 交回这个盘
		current = _entries[current]["parent"]  # 往上走一层
	return ROOT  # 没在任何盘里（在平板自己的根目录下面）


## 好几个功能调用这个功能：这一项是不是在垃圾桶里（自己挂在垃圾桶下面，或者在垃圾桶里的文件夹里）。
func _in_trash(uid: int) -> bool:
	var current := uid  # 从这一项开始
	while _entries.has(current):  # 只要还在测试树里
		if _entries[current]["parent"] == TRASH:  # 挂在垃圾桶下面
			return true  # 在垃圾桶里
		current = _entries[current]["parent"]  # 往上走一层
	return false  # 走到根目录也没碰到垃圾桶


## paste_clipboard() 调用这个功能：key 这一格是不是就是 ancestor，或者在它里面（往上一层层找）。
func _is_inside(key: int, ancestor: int) -> bool:
	var current := key  # 从这一格开始
	while true:  # 一直往上找
		if current == ancestor:  # 就是它
			return true  # 在里面（或者就是它自己）
		if not _entries.has(current):  # 走到根目录或垃圾桶了
			return false  # 不在里面
		current = _entries[current]["parent"]  # 往上走一层
	return false  # 走不到这里；写上它，Godot 才知道每条路都有交回


## paste_clipboard() 复制时调用这个功能：把一项复制进 target（文件夹连里面的一起，一层层往里），交回副本的编号。
func _copy(uid: int, target: int) -> int:
	var copy_uid := _add(target, _entries[uid]["kind"], _unique_name(target, _entries[uid]["name"]))  # 首先建出副本，名字挑一个没人用的
	if _entries[uid]["kind"] == KIND_FOLDER:  # 如果复制的是文件夹
		for child: Dictionary in _list(uid):  # 把里面的东西一个一个拿出来
			_copy(child["uid"], copy_uid)  # 也复制进副本里
	return copy_uid  # 交回副本的编号


## delete_forever() 调用这个功能：把一项删掉，是文件夹的话里面的东西也一起删。
func _erase(uid: int) -> void:
	for child: Dictionary in _list(uid):  # 首先把里面的东西一个一个拿出来
		_erase(child["uid"])  # 先删掉
	_entries.erase(uid)  # 最后删掉它自己


## delete_to_trash() 调用这个功能：交回从根目录走到这一格，每一层文件夹（和盘）的名字。
func _path_names(key: int) -> Array:
	var names := []  # 首先准备一个空列表
	var current := key  # 从这一格开始
	while _entries.has(current):  # 只要还在测试树里（走到根目录就停）
		names.push_front(_entries[current]["name"])  # 把这一层的名字放到最前面
		current = _entries[current]["parent"]  # 往上走一层
	return names  # 交回去


## restore_from_trash() 发现原来的文件夹没了时调用这个功能：从根目录开始照着名字一层层找，没有就新建一个同名文件夹，交回走到的那一格。
func _rebuild_path(device_uid: int, names: Array) -> int:
	var current := ROOT  # 从根目录开始
	for folder_name: String in names:  # 把名字一层一层拿出来
		var found := NOT_FOUND  # 先当这一层没找到
		for child: Dictionary in _list(current):  # 在这一层里找
			if child["kind"] != KIND_FILE and child["name"] == folder_name:  # 有同名的文件夹（或盘）
				found = child["uid"]  # 就是它
				break  # 不用再找
		if found == NOT_FOUND:  # 没找到
			found = _add(current, KIND_FOLDER, _unique_name(current, folder_name))  # 新建一个同名文件夹
			entries_changed.emit(_uid_of(device_uid, current))  # 通知窗口：这里多了一个
		current = found  # 往里走一层
	return current  # 交回走到的那一格
