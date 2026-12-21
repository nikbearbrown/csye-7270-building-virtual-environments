# ============================================================
# 类声明：继承自谁、整个脚本是做什么的
# ============================================================
extends Node  # 替身入口只是一个普通节点，放在调试场景里
## 调试用的替身入口：思路本窗口单独运行（F6 调试）时没有后台，由它代替后台 FileService 回答问题。
## 它有和以后的后台一样的 get_document(device_uid, file_uid)，交出去的抄本也是同样的键，所以窗口分不出接的是后台还是替身。
## 里面的"介绍"是照着物品 ID 表手抄的一份，"我的笔记"是为了测试打字编的；游戏里用的是后台，不用它们。
## 名字和文字直接写中文，不写翻译键：单独运行时没有项目的翻译表，窗口用 tr() 翻译普通文字时会原样显示。
## 它也有和后台一样的剪贴板功能 set_clipboard_text() / get_clipboard()；替身不分平板，所以只有一个剪贴板。
## 它也有和后台一样的保存功能 save_document()、save_ink()、create_document()、get_new_file_folder_uid()、get_definition_name()（第 7 步、红笔）：存的东西只在这次运行里，关掉就没了。
## 它也有和后台一样的 entries_changed 信号（思路本听它，文件改名时换标题）；替身里没人改名，所以从来不发。
## 替身没有真的文件夹：所有测试文档都当作放在同一个文件夹里，新建的也放在这里，重名同样加 (2)。

# ============================================================
# 常量：定义一次永远不变的值
# ============================================================
const CLIPBOARD_EMPTY := "empty"  # 剪贴板是空的；和后台 FileService 约好的写法一样，窗口按它判断
const CLIPBOARD_TEXT := "text"  # 剪贴板里是一段文字；和后台 FileService 约好的写法一样
const TEST_FOLDER_UID := 100  # 替身的 new_file 文件夹编号：替身没有真的文件夹，随便给一个和测试文档不撞的数，窗口拿它来调用 create_document()
const DEFINITION_NAMES := {  # 替身认得的文件种类和它们的名字（def_id → 名字）；替身只认新备忘录的底稿
	&"MOME_DOCUMENT_NEW": "新建备忘录",  # 照物品 ID 表手抄的名字；直接写中文（单独运行时没有物品的翻译表），窗口 tr() 它时原样显示
}
const FIRST_NEW_UID := 3  # 新建的文档从 3 号开始编号（1、2 号是下面写死的测试文档）
const MOME_EXTENSION := ".mome"  # 替身只认备忘录：新建的文档后缀都是它
const FIRST_DUPLICATE_NUMBER := 2  # 重名时从 2 开始编号，和后台一样
const DUPLICATE_NAME_FORMAT := "%s (%d)"  # 重名时名字的样子，和后台一样："新建备忘录 (2)"
const TEST_DOCUMENTS := {  # 写死的几份测试文档：文件编号 → 这份文档的抄本
	1: {  # 1 号：只读的剧情文档，用来看"只读"的样子
		"name": "介绍",  # 名字
		"extension": ".mome",  # 后缀
		"content": "我将我的节操，弃置于此",  # 文字
		"read_only": true,  # 只读
	},
	2: {  # 2 号：玩家自己写的备忘录，可以打字
		"name": "我的笔记",  # 名字
		"extension": ".mome",  # 后缀
		"content": "这是一份可以修改的备忘录。\n试试在这里打字、框选。",  # 文字，\n 是换行
		"read_only": false,  # 不是只读
	},
}

# ============================================================
# 信号：数据变了，通知窗口（和后台一样）
# ============================================================
signal entries_changed(folder_uid: int)  # 和 FileService 的信号一样：某个文件夹里的东西变了；替身里没有改名、删除，所以从来不发

# ============================================================
# 成员变量：脚本内部使用的状态（下划线开头 = 只在本脚本内部用）
# ============================================================
var _documents: Dictionary = TEST_DOCUMENTS.duplicate(true)  # 这次运行里的文档：一开始是测试文档的一份完整复制品（写死的常量不能改），保存、新建改的都是它；get_document() 从这里交出抄本
var _next_uid := FIRST_NEW_UID  # 下一份新建的文档拿到的编号；只有 create_document() 用它、加它
var _clipboard: Dictionary = {"kind": CLIPBOARD_EMPTY}  # 替身的剪贴板：一开始是空的；set_clipboard_text() 换掉它，get_clipboard() 交出它的抄本

# ============================================================
# 功能函数：给别人调用，或者由本脚本内部调用的函数
# ============================================================
## 思路本窗口 open() 时调用这个功能：我们交回这份文档的抄本。替身不分平板，所以不看 device_uid。
func get_document(_device_uid: int, file_uid: int) -> Dictionary:
	if not _documents.has(file_uid):  # 如果没有这一份
		return {}  # 交回空的，和后台一样
	var document: Dictionary = _documents[file_uid].duplicate()  # 我们抄一份复制品，窗口怎么改它都碰不到我们这里的文档
	document["ink"] = document.get("ink", PackedByteArray())  # 和后台一样带上红笔层（没画过就是空的）
	return document  # 交出去


## 思路本里玩家点"保存"时调用这个功能（第 7 步接上）：我们把文字存进这一份文档。和后台一样：没有这一份、或者它是只读的，就什么都不改，交回 false。
func save_document(_device_uid: int, file_uid: int, text: String) -> bool:
	if not _documents.has(file_uid) or _documents[file_uid]["read_only"]:  # 如果没有这一份，或者它是只读的
		return false  # 我们什么都不改，告诉窗口"没存上"
	_documents[file_uid]["content"] = text  # 其他情况下，我们把玩家的字存进去；之后 get_document() 交出去的就是这些字
	return true  # 最后告诉窗口：存好了


## 思路本里玩家点"保存"、存完文字以后调用这个功能：把红笔层（PNG 字节）存进这一份。和后台一样：没有这一份、或者它是只读的，交回 false。
func save_ink(_device_uid: int, file_uid: int, ink: PackedByteArray) -> bool:
	if not _documents.has(file_uid) or _documents[file_uid]["read_only"]:  # 如果没有这一份，或者它是只读的
		return false  # 我们什么都不改
	_documents[file_uid]["ink"] = ink  # 其他情况下存进去；之后 get_document() 交出去的就是它
	return true  # 存好了


## 思路本里一份新备忘录第一次点"保存"时调用这个功能（第 7 步接上）：我们新建一份可写的备忘录，交回它的编号。
## 替身不看 device_uid、folder_uid、def_id（它只有一个文件夹、只认备忘录）；名字重了就加 (2)、(3)……，和后台一样。
func create_document(_device_uid: int, _folder_uid: int, _def_id: StringName, base_name: String, text: String) -> int:
	var uid := _next_uid  # 首先拿下一个空着的编号
	_next_uid += 1  # 再把"下一个编号"往后挪一位，留给下一份
	_documents[uid] = {  # 然后把这份新文档放进这次运行的文档里
		"name": _unique_name(base_name),  # 名字：挑一个没人用的
		"extension": MOME_EXTENSION,  # 后缀：备忘录
		"content": text,  # 文字：玩家写的字
		"read_only": false,  # 玩家自己的备忘录可以改
	}
	return uid  # 最后交回新编号；窗口记住它，下一次保存就用 save_document() 存回这一份


## 思路本里一份新备忘录第一次保存时调用这个功能：问 new_file 文件夹在哪。替身只有一个文件夹，所以总是交回同一个编号。
func get_new_file_folder_uid(_device_uid: int) -> int:
	return TEST_FOLDER_UID  # 交回替身的文件夹编号；窗口原样把它交给 create_document()


## 思路本开一份新备忘录时调用这个功能：问某种文件叫什么。和后台一样，不认得就交回空字符串。
func get_definition_name(def_id: StringName) -> String:
	return DEFINITION_NAMES.get(def_id, "")  # 我们从手抄的名单里找；后台交回的是翻译键，替身交回的是中文字，窗口都用 tr() 处理


## create_document() 起名字时调用这个功能：交回一个没人用的名字。替身里的文档都在同一个文件夹里、后缀都是 .mome，所以只比较名字。
func _unique_name(base_name: String) -> String:
	var taken: Dictionary = {}  # 首先准备一张"已经有人用的名字"表
	for document: Dictionary in _documents.values():  # 我们把每一份文档拿出来
		taken[document["name"]] = true  # 把它的名字记进表里
	var candidate := base_name  # 先试原来的名字
	var number := FIRST_DUPLICATE_NUMBER  # 如果重名，下一个要试的编号是 2
	while taken.has(candidate):  # 只要这个名字已经有人用了
		candidate = DUPLICATE_NAME_FORMAT % [base_name, number]  # 我们就换成"原来的名字 (编号)"再试
		number += 1  # 编号往上加 1，留给下一次
	return candidate  # 最后交回第一个没人用的名字


## 思路本里玩家选"复制"或"剪切"时调用这个功能（第 5 步接上）：我们把这段文字放进替身的剪贴板，原来的被换掉。替身不分平板，所以不看 device_uid。
## 和后台一样交回 true，表示放进去了。
func set_clipboard_text(_device_uid: int, text: String) -> bool:
	_clipboard = {"kind": CLIPBOARD_TEXT, "text": text}  # 我们把剪贴板整个换成这段文字；之后 get_clipboard() 就把它交出去
	return true  # 然后告诉窗口：放进去了


## 思路本里玩家要"粘贴"、或者右键菜单打开时调用这个功能（第 5 步接上）：我们交回替身剪贴板里东西的抄本，键和后台一样。
func get_clipboard(_device_uid: int) -> Dictionary:
	return _clipboard.duplicate()  # 我们交出一份复制品，窗口改它也碰不到剪贴板里的东西
