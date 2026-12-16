# ============================================================
# 类声明：继承自谁、整个脚本是做什么的
# ============================================================
extends SceneTree  # 我们从 SceneTree 继承：用 --script 直接运行，不需要场景；后台 FileService 是 Autoload，会自己先进树
## 文件操作（第 11 步"软件在哪"表 + 文件操作 1–8）在后台这一层的无界面测试：直接向真正的后台 FileService 发请求，看数据变成什么样。
## 运行（在工作文件夹里）：./scripts/run-test.sh test_file_operations.gd 60
## 能证明的：软件能不能用、文件能不能打开；新建文件夹；剪切、复制、粘贴（重名、只读副本、软件可以有好几份）；重命名的各种拒绝；删除、垃圾桶、还原、清空；属性和路径；界面会收到刷新通知。
## 2026-12-09 加：软件"只要有就能用"（两份删一份还能用、文件夹里的软件挪到 U 盘就不能用）；文件夹的剪切、复制、改名、删除、属性；系统文件夹挡住；
## 不能把文件夹放进它自己里面；只读文件和装着它的文件夹能删（还原以后还是只读）；还原时原来的文件夹没了就重建；剪贴板信号；文件夹没了窗口要退回根目录（can_show_folder）。
## 证明不了的：右键菜单长什么样、点起来顺不顺（那些在 test_file_menu.gd 和游戏里看）。

# ============================================================
# 常量：测试要对照的东西
# ============================================================
const APP_ID := &"MOME_APP"  # 思路本
const INTRO_ID := &"MOME_DOCUMENT_INTRO"  # 只读的"介绍"
const NEW_ID := &"MOME_DOCUMENT_NEW"  # 玩家备忘录的底稿
const MOME_EXTENSION := ".mome"  # 备忘录的后缀
const TRANSLATED := {"MOME_DOCUMENT_INTRO_NAME": "介绍", "MOME_DOCUMENT_INTRO_CONTENT": "我将我的节操，弃置于此", "MOME_APP_NAME": "思路本", "FOLDER_DESKTOP": "桌面"}  # 界面会交进来的"翻好的字"
const START_FRAMES := 2  # 开始前等几帧：让 Autoload 的 _ready() 先把预置内容建好

# ============================================================
# 成员变量：测试运行中记录的东西
# ============================================================
var _passes := 0  # 通过了几项
var _failures := 0  # 失败了几项
var _fs: Node  # 游戏里真正的后台 FileService
var _tablet: int  # 开局那台测试平板
var _changed: Array[int] = []  # 后台发出 entries_changed 时带的文件夹编号，按先后记下
var _clipboard_signals := 0  # 后台发出 clipboard_changed 的次数

# ============================================================
# 引擎回调：Godot 在固定时机自动调用的函数（入口）
# ============================================================
## 这个脚本作为 SceneTree 启动时，Godot 调用一次。我们从这里开始整个测试。
func _initialize() -> void:
	_run()  # 我们把整个测试交给 _run()

# ============================================================
# 功能函数：测试的各个部分
# ============================================================
## _initialize() 调用它：等后台建好，按顺序检查，最后打印总结退出。
func _run() -> void:
	for i in START_FRAMES:  # 首先我们等几帧
		await process_frame  # 让 FileService 的 _ready() 跑完
	_fs = root.get_node_or_null("FileService")  # 然后找到真正的后台
	if not _check("FileService 是 Autoload，已经在树里", _fs != null):  # 找不到就没法测
		_finish()  # 直接退出
		return
	_tablet = _fs.get_test_tablet_uid()  # 记下测试平板
	_fs.entries_changed.connect(func(folder_uid: int) -> void: _changed.append(folder_uid))  # 后台每发一次刷新通知，我们记一笔
	_fs.clipboard_changed.connect(func(_device_uid: int) -> void: _clipboard_signals += 1)  # 后台每发一次剪贴板通知，我们数一下
	_check_hidden_trash()  # 第一部分：垃圾桶不出现在列表里
	_check_software_table()  # 第二部分（第 11 步）：软件在哪表、能不能用、能不能打开
	_check_create_folder()  # 第三部分：新建文件夹
	_check_copy_paste()  # 第四部分：复制、粘贴、重名、只读副本
	_check_cut_paste()  # 第五部分：剪切、粘贴
	_check_software_copies()  # 第六部分：软件可以有好几份，只要有一份在能用的地方就能用
	_check_rename()  # 第七部分：重命名
	_check_delete_and_trash()  # 第八部分：删除、垃圾桶、还原、清空、U 盘直接删
	_check_properties_and_path()  # 第九部分：属性、路径
	_check_folder_operations()  # 第十部分：文件夹的剪切、复制、改名、删除、属性
	_check_folder_guards()  # 第十一部分：系统文件夹、放进自己里面、有只读文件的文件夹
	_check_restore_rebuilds_path()  # 第十二部分：还原时原来的文件夹没了就重建
	_check_clipboard_signal()  # 第十三部分：剪贴板一换就发通知
	_finish()  # 最后打印总结退出


## _run() 调用它：平板根目录、电脑盘里的垃圾桶不出现在列表里；每个盘都有自己的垃圾桶，U 盘没有。
func _check_hidden_trash() -> void:
	var root_names := _names(_fs.get_folder_entries(_tablet, _tablet))  # 平板根目录里列出来的名字
	_check("平板根目录里只有 home（垃圾桶不列出来）", root_names == ["home"])
	var usb: int = _fs.create_removable_drive("测试 U 盘")  # 建一个 U 盘
	_check("平板、电脑的盘有垃圾桶，U 盘没有", _fs._trash_uids.has(_tablet) and _fs._trash_uids.has(_fs.get_computer_drive_uid()) and not _fs._trash_uids.has(usb))
	_check("盘交出去时带着种类：平板 / 电脑 / 移动设备", _fs._drive_types[_tablet] == "tablet" and _fs._drive_types[_fs.get_computer_drive_uid()] == "computer" and _fs._drive_types[usb] == "removable")


## _run() 调用它（第 11 步）：思路本装在平板里能用、能打开"介绍"；挪到 U 盘就不能用；挪到电脑上，连着电脑才能用。
func _check_software_table() -> void:
	var intro := _intro_uid()  # "介绍"
	_check("思路本在平板里：能用，能打开\"介绍\"", _fs.can_use_software(_tablet, APP_ID) and _fs.can_open_file(_tablet, intro))
	_check("新平板没装思路本：不能用", not _fs.can_use_software(_fs.create_tablet(), APP_ID))
	_check("文件夹、不存在的编号打不开", not _fs.can_open_file(_tablet, _fs.get_desktop_uid(_tablet)) and not _fs.can_open_file(_tablet, 999999))
	var usb: int = _fs.create_removable_drive("U 盘 A")  # 建一个 U 盘
	_fs.connect_drive(_tablet, usb)  # 插到测试平板上
	_cut_paste(_app_uid(), usb)  # 把思路本剪切到 U 盘
	_check("思路本只在 U 盘里：不能用，\"介绍\"打不开", not _fs.can_use_software(_tablet, APP_ID) and not _fs.can_open_file(_tablet, intro))
	_check("在 U 盘里双击思路本本身：也打不开", not _fs.can_open_file(_tablet, _first_with(usb, APP_ID)))
	var computer: int = _fs.get_computer_drive_uid()  # 基地电脑的盘
	_fs.connect_drive(_tablet, computer)  # 连上电脑
	_cut_paste(_first_with(usb, APP_ID), computer)  # 把思路本从 U 盘挪到电脑上
	_check("思路本在电脑上、平板连着电脑：能用", _fs.can_use_software(_tablet, APP_ID) and _fs.can_open_file(_tablet, intro))
	_fs.disconnect_drive(_tablet, computer)  # 断开电脑
	_check("断开电脑：不能用", not _fs.can_use_software(_tablet, APP_ID))
	_fs.connect_drive(_tablet, computer)  # 再连上
	_cut_paste(_first_with(computer, APP_ID), _fs.get_software_uid(_tablet))  # 把思路本挪回平板的"软件"文件夹
	_fs.disconnect_drive(_tablet, computer)  # 断开电脑
	_fs.disconnect_drive(_tablet, usb)  # 拔掉 U 盘
	_check("思路本挪回平板：不连电脑也能用", _fs.can_use_software(_tablet, APP_ID) and _fs.can_open_file(_tablet, intro))


## _run() 调用它：新建文件夹，重名加 (2)；文件里、垃圾桶里建不了；界面收到刷新通知。
func _check_create_folder() -> void:
	var desktop: int = _fs.get_desktop_uid(_tablet)  # 桌面
	_changed.clear()  # 清空刷新记录
	var first: int = _fs.create_folder(_tablet, desktop, "新建文件夹")  # 建一个
	var second: int = _fs.create_folder(_tablet, desktop, "新建文件夹")  # 再建一个同名的
	_check("新建文件夹：第二个叫 新建文件夹 (2)", _name_of(first) == "新建文件夹" and _name_of(second) == "新建文件夹 (2)")
	_check("新建文件夹：桌面收到刷新通知", _changed.has(desktop))
	_check("文件里、垃圾桶里建不了文件夹", _fs.create_folder(_tablet, _intro_uid(), "x") == 0 and _fs.create_folder(_tablet, _fs._trash_uids[_tablet], "x") == 0)


## _run() 调用它：复制一份可写的备忘录（字和红笔层都抄过去、重名加 (2)）；复制只读的"介绍"（副本可以改、存的是翻好的字）；剪贴板里文字和文件互相挤掉。
func _check_copy_paste() -> void:
	var desktop: int = _fs.get_desktop_uid(_tablet)  # 桌面
	var memo: int = _fs.create_document(_tablet, desktop, NEW_ID, "笔记", "原文")  # 在桌面建一份备忘录
	_fs.save_ink(_tablet, memo, PackedByteArray([1, 2, 3]))  # 给它存一层假的红笔
	_check("复制：放进剪贴板", _fs.set_clipboard_files(_tablet, [memo], false) and _fs.get_clipboard(_tablet)["kind"] == "files")
	var pasted: Array[int] = _fs.paste_clipboard(_tablet, desktop, TRANSLATED)  # 粘贴到同一个桌面
	_check("复制到同一个文件夹：副本叫 笔记 (2)，字和红笔层都在", pasted.size() == 1 and _name_of(pasted[0]) == "笔记 (2)" and _fs.get_document(_tablet, pasted[0])["content"] == "原文" and _fs.get_document(_tablet, pasted[0])["ink"] == PackedByteArray([1, 2, 3]))
	_check("复制以后剪贴板还在，可以再粘贴", _fs.paste_clipboard(_tablet, desktop, TRANSLATED).size() == 1)
	_fs.set_clipboard_files(_tablet, [_intro_uid()], false)  # 复制只读的"介绍"
	var intro_copy: int = _fs.paste_clipboard(_tablet, _fs.get_new_file_folder_uid(_tablet), TRANSLATED)[0]  # 粘贴到 new_file
	var copy_doc: Dictionary = _fs.get_document(_tablet, intro_copy)  # 副本的抄本
	_check("复制只读的\"介绍\"：副本不是只读，指回可写底稿", copy_doc["read_only"] == false and _fs._entries[intro_copy].def_id == NEW_ID)
	_check("副本的名字和文字是翻好的字（换语言不跟着变）", copy_doc["name"] == "介绍" and copy_doc["content"] == "我将我的节操，弃置于此")
	_check("副本可以保存", _fs.save_document(_tablet, intro_copy, "改过了"))
	_fs.set_clipboard_text(_tablet, "一段字")  # 复制一段文字
	_check("复制文字会挤掉剪贴板里的文件", _fs.get_clipboard(_tablet)["kind"] == "text" and _fs.paste_clipboard(_tablet, desktop, TRANSLATED).is_empty())
	_check("文件夹能复制进剪贴板（系统文件夹也能复制）", _fs.set_clipboard_files(_tablet, [_fs.get_new_file_folder_uid(_tablet)], false))
	_check("盘不能放进剪贴板", not _fs.set_clipboard_files(_tablet, [_tablet], false))
	_fs.set_clipboard_text(_tablet, "")  # 把剪贴板换掉，免得后面误粘贴


## _run() 调用它：剪切再粘贴 = 挪过去，编号不变，剪贴板清空；剪切了不粘贴什么都不变；粘贴回原地不动。
func _check_cut_paste() -> void:
	var desktop: int = _fs.get_desktop_uid(_tablet)  # 桌面
	var new_file: int = _fs.get_new_file_folder_uid(_tablet)  # new_file
	var memo: int = _fs.create_document(_tablet, desktop, NEW_ID, "要挪的", "")  # 在桌面建一份
	_fs.set_clipboard_files(_tablet, [memo], true)  # 剪切它
	_check("剪切了还没粘贴：文件还在原地", _fs._entries[memo].parent_uid == desktop)
	var moved: Array[int] = _fs.paste_clipboard(_tablet, new_file, TRANSLATED)  # 粘贴到 new_file
	_check("剪切粘贴：挪到 new_file，编号不变", moved == [memo] and _fs._entries[memo].parent_uid == new_file)
	_check("剪切粘贴以后剪贴板清空", _fs.get_clipboard(_tablet)["kind"] == "empty")
	_fs.set_clipboard_files(_tablet, [memo], true)  # 再剪切
	_fs.paste_clipboard(_tablet, new_file, TRANSLATED)  # 粘贴回它本来就在的地方
	_check("粘贴回原地：不动，名字不变", _fs._entries[memo].parent_uid == new_file and _name_of(memo) == "要挪的")
	_check("只读文件也能剪切", _fs.set_clipboard_files(_tablet, [_intro_uid()], true))
	_fs.set_clipboard_text(_tablet, "")  # 把剪贴板换掉，"介绍"不挪


## _run() 调用它（用户 2026-12-05 定："只要有就能用"）：同一台平板里可以有好几份思路本；删掉其中一份，另一份还在就照样能用（用户自己给的例子）；
## 全删进垃圾桶就不能用；装着思路本的文件夹整个挪到 U 盘，平板就不能用；从 U 盘复制回来又能用。最后收拾成平板"软件"文件夹里只有一份。
func _check_software_copies() -> void:
	var software_folder: int = _fs.get_software_uid(_tablet)  # 平板的"软件"文件夹
	var desktop: int = _fs.get_desktop_uid(_tablet)  # 桌面
	var original := _first_with(software_folder, APP_ID)  # "软件"文件夹里原来那一份
	_fs.set_clipboard_files(_tablet, [original], false)  # 复制思路本
	var on_desktop: int = _fs.paste_clipboard(_tablet, desktop, TRANSLATED)[0]  # 粘贴到桌面
	_check("复制思路本到桌面：平板里有 2 份，原来那份还在", _count_on_drive(_tablet, APP_ID) == 2 and _fs._entries.has(original))
	_check("桌面上的副本名字不变（桌面上没有重名）", _name_of(on_desktop) == "MOME_APP_NAME")
	_fs.delete_to_trash(_tablet, original)  # 用户的例子：删掉"软件"里的第一份
	_check("两份删掉一份：另一份还在，照样能用，\"介绍\"能打开", _fs.can_use_software(_tablet, APP_ID) and _fs.can_open_file(_tablet, _intro_uid()))
	_fs.delete_to_trash(_tablet, on_desktop)  # 再删掉桌面上那份
	_check("两份都进了垃圾桶：不能用", not _fs.can_use_software(_tablet, APP_ID))
	_fs.restore_from_trash(_tablet, on_desktop, TRANSLATED)  # 还原桌面上那份
	_check("还原其中一份：又能用了", _fs.can_use_software(_tablet, APP_ID))
	_fs.delete_forever(_tablet, original)  # 垃圾桶里那份真的删掉
	var tools: int = _fs.create_folder(_tablet, desktop, "工具")  # 桌面上建一个"工具"文件夹
	_cut_paste(on_desktop, tools)  # 把思路本剪切进去
	_check("思路本在桌面的文件夹里：照样能用", _fs.can_use_software(_tablet, APP_ID))
	var usb: int = _fs.create_removable_drive("U 盘 B")  # 再建一个 U 盘
	_fs.connect_drive(_tablet, usb)  # 插上
	_cut_paste(tools, usb)  # 把整个"工具"文件夹剪切到 U 盘
	_check("装着思路本的文件夹挪到 U 盘：平板里没有了，不能用", _count_on_drive(_tablet, APP_ID) == 0 and _count_on_drive(usb, APP_ID) == 1 and not _fs.can_use_software(_tablet, APP_ID))
	_fs.set_clipboard_files(_tablet, [_first_with(tools, APP_ID)], false)  # 复制 U 盘文件夹里的那一份
	var back: int = _fs.paste_clipboard(_tablet, software_folder, TRANSLATED)[0]  # 粘贴回平板的"软件"文件夹
	_check("从 U 盘复制回平板：能用了，U 盘里那份还在", _fs.can_use_software(_tablet, APP_ID) and _fs._entries[back].parent_uid == software_folder and _count_on_drive(usb, APP_ID) == 1)
	_fs.paste_clipboard(_tablet, software_folder, TRANSLATED)  # 再粘贴一次到同一个文件夹
	_check("同一个文件夹里再粘贴一份：叫 思路本 (2)（重名加编号）", _names(_fs.get_folder_entries(_tablet, software_folder)).has("思路本 (2)"))
	var extra := _first_named(software_folder, "思路本 (2)")  # 收拾：多出来的那份 (2)
	_fs.delete_to_trash(_tablet, extra)  # 删进垃圾桶
	_fs.empty_trash(_tablet)  # 清空垃圾桶
	_check("U 盘上删除文件夹：直接没了，里面的思路本也没了", _fs.delete_forever(_tablet, tools) and not _fs._entries.has(tools) and _count_on_drive(usb, APP_ID) == 0)
	_fs.disconnect_drive(_tablet, usb)  # 拔掉 U 盘
	_check("收拾完：平板里只有\"软件\"文件夹里那一份，能用", _count_on_drive(_tablet, APP_ID) == 1 and _fs.can_use_software(_tablet, APP_ID))


## _run() 调用它：改名成功；空名字、带斜杠、重名、只读、文件夹、垃圾桶里的都不改。
func _check_rename() -> void:
	var desktop: int = _fs.get_desktop_uid(_tablet)  # 桌面
	var memo: int = _fs.create_document(_tablet, desktop, NEW_ID, "旧名字", "")  # 建一份
	_fs.create_document(_tablet, desktop, NEW_ID, "占位", "")  # 再建一份，用来试重名
	_changed.clear()  # 清空刷新记录
	_check("改名：成功", _fs.rename_entry(_tablet, memo, "  新名字  ") == "ok" and _name_of(memo) == "新名字")
	_check("改名：桌面收到刷新通知", _changed.has(desktop))
	_check("改名：空名字不改", _fs.rename_entry(_tablet, memo, "   ") == "empty" and _name_of(memo) == "新名字")
	_check("改名：带斜杠不改", _fs.rename_entry(_tablet, memo, "a/b") == "invalid")
	_check("改名：重名不改", _fs.rename_entry(_tablet, memo, "占位") == "duplicate" and _name_of(memo) == "新名字")
	_check("改名：改成自己现在的名字可以", _fs.rename_entry(_tablet, memo, "新名字") == "ok")
	_check("改名：只读的\"介绍\"不能改", _fs.rename_entry(_tablet, _intro_uid(), "x") == "not_allowed")
	_check("改名：系统文件夹（桌面）不能改", _fs.rename_entry(_tablet, desktop, "x") == "not_allowed")
	_check("改名：思路本可以改", _fs.rename_entry(_tablet, _app_uid(), "我的思路本") == "ok" and _fs.can_use_software(_tablet, APP_ID))
	_fs.rename_entry(_tablet, _app_uid(), "思路本")  # 改回来（存成文字）


## _run() 调用它：平板上的文件删除 = 进垃圾桶（列表里没了、垃圾桶里有）；还原放回原处；系统文件夹不能删；软件进垃圾桶就不能用、还原又能用；
## 垃圾桶里点删除 = 真的没了；清空垃圾桶；U 盘上删除 = 直接没了。
func _check_delete_and_trash() -> void:
	var desktop: int = _fs.get_desktop_uid(_tablet)  # 桌面
	var memo: int = _fs.create_document(_tablet, desktop, NEW_ID, "要删的", "字")  # 建一份
	_check("删除方式：平板上的备忘录进垃圾桶；系统文件夹（桌面）不能删", _fs.get_delete_mode(_tablet, memo) == "trash" and _fs.get_delete_mode(_tablet, desktop) == "none")
	_check("删除：放进垃圾桶", _fs.delete_to_trash(_tablet, memo))
	_check("删除以后：桌面上没了，垃圾桶里有", not _names(_fs.get_folder_entries(_tablet, desktop)).has("要删的") and _names(_fs.get_trash_entries(_tablet)).has("要删的"))
	_check("垃圾桶里的东西不能再改名、不能再进垃圾桶", _fs.rename_entry(_tablet, memo, "x") == "not_allowed" and _fs.get_delete_mode(_tablet, memo) == "none")
	_fs.create_document(_tablet, desktop, NEW_ID, "要删的", "")  # 桌面上又建了一份同名的
	_check("还原：放回桌面，重名加 (2)，字还在", _fs.restore_from_trash(_tablet, memo, TRANSLATED) and _fs._entries[memo].parent_uid == desktop and _name_of(memo) == "要删的 (2)" and _fs.get_document(_tablet, memo)["content"] == "字")
	_fs.delete_to_trash(_tablet, _app_uid())  # 把思路本删进垃圾桶
	_check("思路本进了垃圾桶：不能用，\"介绍\"打不开", not _fs.can_use_software(_tablet, APP_ID) and not _fs.can_open_file(_tablet, _intro_uid()))
	var trashed_app: int = _fs.get_trash_entries(_tablet).filter(func(item: Dictionary) -> bool: return item["def_id"] == APP_ID)[0]["uid"]  # 垃圾桶里的思路本
	_fs.restore_from_trash(_tablet, trashed_app, TRANSLATED)  # 还原它
	_check("还原思路本：又能用了", _fs.can_use_software(_tablet, APP_ID))
	_fs.delete_to_trash(_tablet, memo)  # 再删一次备忘录
	_check("垃圾桶里点删除：真的没了", _fs.delete_forever(_tablet, memo) and not _fs._entries.has(memo) and not _names(_fs.get_trash_entries(_tablet)).has("要删的 (2)"))
	var a: int = _fs.create_document(_tablet, desktop, NEW_ID, "甲", "")  # 再建两份
	var b: int = _fs.create_document(_tablet, desktop, NEW_ID, "乙", "")
	_fs.delete_to_trash(_tablet, a)  # 都删进垃圾桶
	_fs.delete_to_trash(_tablet, b)
	_check("清空垃圾桶：删了 2 个，垃圾桶空了", _fs.empty_trash(_tablet) == 2 and _fs.get_trash_entries(_tablet).is_empty())
	_check("还没进垃圾桶的平板文件不能直接 delete_forever", not _fs.delete_forever(_tablet, _first_named(desktop, "要删的")))
	var usb: int = _fs.create_removable_drive("U 盘 C")  # 再建一个 U 盘
	_fs.connect_drive(_tablet, usb)  # 插上
	var on_usb: int = _fs.create_document(_tablet, usb, NEW_ID, "U 盘上的", "")  # 在 U 盘里建一份
	_check("U 盘上的文件：删除方式是直接没了，不能进垃圾桶", _fs.get_delete_mode(_tablet, on_usb) == "forever" and not _fs.delete_to_trash(_tablet, on_usb))
	_check("U 盘上删除：直接没了", _fs.delete_forever(_tablet, on_usb) and not _fs._entries.has(on_usb))
	var computer: int = _fs.get_computer_drive_uid()  # 电脑的盘
	_fs.connect_drive(_tablet, computer)  # 连上电脑
	var on_computer: int = _fs.create_document(_tablet, computer, NEW_ID, "电脑上的", "")  # 在电脑上建一份
	_fs.delete_to_trash(_tablet, on_computer)  # 删进电脑自己的垃圾桶
	_check("电脑上删除：进电脑自己的垃圾桶，连着时平板的垃圾桶窗口里看得到", _fs._entries[on_computer].parent_uid == _fs._trash_uids[computer] and _names(_fs.get_trash_entries(_tablet)).has("电脑上的"))
	_fs.disconnect_drive(_tablet, computer)  # 断开电脑
	_check("断开电脑：电脑垃圾桶里的东西看不到了", not _names(_fs.get_trash_entries(_tablet)).has("电脑上的"))
	_fs.disconnect_drive(_tablet, usb)  # 拔掉 U 盘


## _run() 调用它：属性里有名字、后缀、类型、位置、大小；路径从根目录往里。
func _check_properties_and_path() -> void:
	var properties: Dictionary = _fs.get_properties(_tablet, _intro_uid())  # "介绍"的属性
	_check("属性：\"介绍\"是备忘录类型，在 home / 桌面，大小 0", properties["type_name"] == "DOCUMENT_TYPE_MOME_NAME" and _names(properties["path"]) == ["home", "FOLDER_DESKTOP"] and properties["size"] == 0.0 and properties["is_software"] == false)
	var app: Dictionary = _fs.get_properties(_tablet, _app_uid())  # 思路本的属性
	_check("属性：思路本是软件，大小 1024（物品 ID 表）", app["is_software"] == true and app["size"] == 1024.0 and app["extension"] == "")
	var desktop_properties: Dictionary = _fs.get_properties(_tablet, _fs.get_desktop_uid(_tablet))  # 桌面文件夹的属性
	_check("属性：文件夹有属性，是文件夹，位置是 home", desktop_properties.get("is_folder", false) and _names(desktop_properties["path"]) == ["home"] and desktop_properties["extension"] == "")
	_check("属性：盘没有属性（做容量时再加）", _fs.get_properties(_tablet, _tablet).is_empty())
	_check("路径：根目录是空的，桌面是 home / 桌面", _fs.get_path_entries(_tablet, _tablet).is_empty() and _names(_fs.get_path_entries(_tablet, _fs.get_desktop_uid(_tablet))) == ["home", "FOLDER_DESKTOP"])
	var computer: int = _fs.get_computer_drive_uid()  # 电脑的盘
	_check("路径：没连着的盘里看不到", _fs.get_path_entries(_tablet, computer).is_empty())


## _run() 调用它：文件夹能剪切（里面的东西跟着走）、复制（一层层往里复制，只读文档的副本变成可写、文字是翻好的）、改名、删除（里面的一起进垃圾桶）、看属性（大小是里面加起来）。
func _check_folder_operations() -> void:
	var desktop: int = _fs.get_desktop_uid(_tablet)  # 桌面
	var new_file: int = _fs.get_new_file_folder_uid(_tablet)  # new_file
	var outer: int = _fs.create_folder(_tablet, desktop, "外层")  # 桌面上建"外层"
	var inner: int = _fs.create_folder(_tablet, outer, "里层")  # 里面再建"里层"
	var memo: int = _fs.create_document(_tablet, inner, NEW_ID, "里面的笔记", "字")  # "里层"里放一份备忘录
	_fs.set_clipboard_files(_tablet, [_app_uid()], false)  # 复制思路本
	_fs.paste_clipboard(_tablet, outer, TRANSLATED)  # 粘贴进"外层"，让它有大小
	var outer_properties: Dictionary = _fs.get_properties(_tablet, outer)  # "外层"的属性
	_check("文件夹属性：大小是里面所有东西加起来（思路本 1024 + 备忘录 0）", outer_properties["is_folder"] and outer_properties["size"] == 1024.0 and outer_properties["type_name"] == "")
	_check("文件夹属性：只有名字、位置、大小这些键，没有\"有几个\"", not outer_properties.has("count"))
	_cut_paste(outer, new_file)  # 把"外层"剪切到 new_file
	_check("剪切文件夹：整个挪过去，里面的东西跟着走", _fs._entries[outer].parent_uid == new_file and _fs._entries[inner].parent_uid == outer and _fs._entries[memo].parent_uid == inner)
	_fs.set_clipboard_files(_tablet, [outer], false)  # 复制"外层"
	var copy: int = _fs.paste_clipboard(_tablet, new_file, TRANSLATED)[0]  # 粘贴到同一个地方
	var copy_inner := _first_named(copy, "里层")  # 副本里的"里层"
	_check("复制文件夹：副本叫 外层 (2)，里面一层层都复制了", _name_of(copy) == "外层 (2)" and copy_inner != 0 and _first_named(copy_inner, "里面的笔记") != 0 and _first_named(copy_inner, "里面的笔记") != memo)
	_check("复制文件夹：原来的还在", _fs._entries.has(outer) and _fs._entries[memo].parent_uid == inner)
	_check("复制文件夹：里面的软件也多了一份，照样能用", _count_on_drive(_tablet, APP_ID) == 3 and _fs.can_use_software(_tablet, APP_ID))
	_check("改名文件夹：成功", _fs.rename_entry(_tablet, copy, "副本") == "ok" and _name_of(copy) == "副本")
	_check("改名文件夹：和旁边的文件夹重名，不改", _fs.rename_entry(_tablet, copy, "外层") == "duplicate" and _name_of(copy) == "副本")
	_check("删除文件夹：放进垃圾桶", _fs.get_delete_mode(_tablet, copy) == "trash" and _fs.delete_to_trash(_tablet, copy))
	_check("删除的文件夹：里面的东西跟着进了垃圾桶，打不开了", _fs._is_in_trash(copy_inner) and _fs.get_folder_entries(_tablet, copy).is_empty() and not _fs.can_show_folder(_tablet, copy))
	_check("删除的文件夹里的软件不算：平板里剩 2 份", _count_on_drive(_tablet, APP_ID) == 2)
	_check("垃圾桶里的文件夹不能剪切、复制、改名", not _fs.set_clipboard_files(_tablet, [copy], false) and _fs.rename_entry(_tablet, copy, "x") == "not_allowed")
	var inside_ids: Array[int] = [copy_inner, _first_named(copy_inner, "里面的笔记")]  # 副本里面的东西
	_check("垃圾桶里永久删除文件夹：里面的东西也真的没了", _fs.delete_forever(_tablet, copy) and not _fs._entries.has(copy) and not _fs._entries.has(inside_ids[0]) and not _fs._entries.has(inside_ids[1]))
	_fs.delete_to_trash(_tablet, outer)  # 收拾：把"外层"也删掉
	_fs.empty_trash(_tablet)  # 清空垃圾桶
	_check("收拾完：平板里只剩一份思路本", _count_on_drive(_tablet, APP_ID) == 1)


## _run() 调用它：系统文件夹不能剪切、改名、删除（能复制）；文件夹不能粘贴进它自己或它里面；只读文件和装着它的文件夹能删（用户 2026-12-09 定），还原以后还是只读、还是不能改名。
func _check_folder_guards() -> void:
	var desktop: int = _fs.get_desktop_uid(_tablet)  # 桌面
	var new_file: int = _fs.get_new_file_folder_uid(_tablet)  # new_file
	var home: int = _fs._entries[desktop].parent_uid  # home 是桌面的父级
	var system_folders: Array[int] = [home, desktop, _fs.get_software_uid(_tablet), new_file]  # 四个系统文件夹
	var all_blocked := true  # 先当都挡住了
	for uid in system_folders:  # 一个一个看
		if _fs.set_clipboard_files(_tablet, [uid], true) or _fs.rename_entry(_tablet, uid, "x") != "not_allowed" or _fs.get_delete_mode(_tablet, uid) != "none" or _fs.delete_to_trash(_tablet, uid):  # 剪切、改名、删除有一样成了
			all_blocked = false  # 没挡住
	_check("系统文件夹（home、桌面、软件、new_file）：剪切、改名、删除都不行", all_blocked)
	_check("系统文件夹交出去时带着 protected", _fs.get_folder_entries(_tablet, home).all(func(item: Dictionary) -> bool: return item["protected"]) and not _fs._describe(_fs._entries[_fs.create_folder(_tablet, desktop, "普通")])["protected"])
	_fs.set_clipboard_files(_tablet, [desktop], false)  # 复制桌面文件夹
	var desktop_copy: int = _fs.paste_clipboard(_tablet, new_file, TRANSLATED)[0]  # 粘贴到 new_file
	_check("复制系统文件夹：副本是普通文件夹，名字是翻好的\"桌面\"，可以改名、删除", _name_of(desktop_copy) == "桌面" and _fs.rename_entry(_tablet, desktop_copy, "桌面备份") == "ok")
	_check("复制桌面时里面的\"介绍\"也复制了，副本可以改", _fs.get_document(_tablet, _first_named(desktop_copy, "介绍"))["read_only"] == false)
	var parent: int = _fs.create_folder(_tablet, desktop, "父")  # 建"父"
	var child: int = _fs.create_folder(_tablet, parent, "子")  # 里面建"子"
	_fs.set_clipboard_files(_tablet, [parent], true)  # 剪切"父"
	_check("把文件夹剪切进它自己：跳过，什么都不动", _fs.paste_clipboard(_tablet, parent, TRANSLATED).is_empty() and _fs._entries[parent].parent_uid == desktop)
	_check("把文件夹剪切进它里面的文件夹：跳过", _fs.paste_clipboard(_tablet, child, TRANSLATED).is_empty() and _fs._entries[child].parent_uid == parent)
	_fs.set_clipboard_files(_tablet, [parent], false)  # 复制"父"
	_check("把文件夹复制进它里面：跳过，不会一层套一层", _fs.paste_clipboard(_tablet, child, TRANSLATED).is_empty() and _fs.get_entries_in(child).is_empty())
	var intro: int = _intro_uid()  # 只读的"介绍"
	_cut_paste(intro, parent)  # 把它剪切进"父"
	var grand: int = _fs.create_folder(_tablet, desktop, "祖")  # 再建"祖"
	_cut_paste(parent, grand)  # 把"父"整个放进"祖"
	_check("只读文件能删：\"介绍\"自己、装着它的文件夹、外面一层的文件夹，删除方式都是进垃圾桶", _fs.get_delete_mode(_tablet, intro) == "trash" and _fs.get_delete_mode(_tablet, parent) == "trash" and _fs.get_delete_mode(_tablet, grand) == "trash")
	_check("只读文件进垃圾桶再还原：回到原来的文件夹，还是只读、还是不能改名", _fs.delete_to_trash(_tablet, intro) and _fs.restore_from_trash(_tablet, intro, TRANSLATED) and _fs._entries[intro].parent_uid == parent and _fs.get_document(_tablet, intro)["read_only"] and _fs.rename_entry(_tablet, intro, "x") == "not_allowed")
	_cut_paste(intro, desktop)  # 把"介绍"放回桌面（后面的部分还要用它）
	_fs.delete_to_trash(_tablet, grand)  # 收拾
	_fs.delete_to_trash(_tablet, desktop_copy)  # 收拾
	_fs.delete_to_trash(_tablet, _first_named(desktop, "普通"))  # 收拾
	_fs.empty_trash(_tablet)  # 清空垃圾桶
	_check("收拾完：\"介绍\"回到桌面，思路本只有一份", _intro_uid() != 0 and _count_on_drive(_tablet, APP_ID) == 1)


## _run() 调用它（用户 2026-12-05 定，像 Windows）：还原时原来的文件夹也在垃圾桶里、或者已经永久删掉，就照着原来的名字一层层重新建出来。
func _check_restore_rebuilds_path() -> void:
	var desktop: int = _fs.get_desktop_uid(_tablet)  # 桌面
	var a: int = _fs.create_folder(_tablet, desktop, "甲文件夹")  # 桌面上建"甲文件夹"
	var b: int = _fs.create_folder(_tablet, a, "乙文件夹")  # 里面建"乙文件夹"
	var memo: int = _fs.create_document(_tablet, b, NEW_ID, "深处的笔记", "深处")  # 最里面放一份
	_fs.delete_to_trash(_tablet, memo)  # 先删笔记
	_fs.delete_to_trash(_tablet, a)  # 再删"甲文件夹"（整个进垃圾桶）
	_check("还原：原来的文件夹在垃圾桶里，照样还原成功", _fs.restore_from_trash(_tablet, memo, TRANSLATED))
	var new_a := _first_named(desktop, "甲文件夹")  # 桌面上新的"甲文件夹"
	var new_b := _first_named(new_a, "乙文件夹") if new_a != 0 else 0  # 它里面新的"乙文件夹"
	_check("还原：桌面上重新建了 甲文件夹 / 乙文件夹，笔记放在里面，字还在", new_a != 0 and new_a != a and new_b != 0 and _fs._entries[memo].parent_uid == new_b and _fs.get_document(_tablet, memo)["content"] == "深处")
	_check("还原：垃圾桶里的旧文件夹没动", _fs._is_in_trash(a) and _fs._entries[b].parent_uid == a)
	_fs.delete_to_trash(_tablet, memo)  # 再删笔记
	_fs.delete_to_trash(_tablet, new_a)  # 删掉新的"甲文件夹"
	_fs.delete_forever(_tablet, new_a)  # 永久删掉它
	_check("还原：原来的文件夹已经永久删掉，也重新建出来", _fs.restore_from_trash(_tablet, memo, TRANSLATED) and _fs.get_path_entries(_tablet, _fs._entries[memo].parent_uid).map(func(item: Dictionary) -> String: return item["name"]) == ["home", "FOLDER_DESKTOP", "甲文件夹", "乙文件夹"])
	var kept_a := _first_named(desktop, "甲文件夹")  # 现在桌面上的"甲文件夹"
	var loose: int = _fs.create_document(_tablet, kept_a, NEW_ID, "外面的", "")  # 在它里面放一份
	_fs.delete_to_trash(_tablet, loose)  # 删掉
	_check("还原：原来的文件夹还在，就直接放回去，不多建", _fs.restore_from_trash(_tablet, loose, TRANSLATED) and _fs._entries[loose].parent_uid == kept_a and _fs.get_entries_in(desktop).filter(func(item: Dictionary) -> bool: return item["name"] == "甲文件夹").size() == 1)
	_fs.delete_to_trash(_tablet, kept_a)  # 收拾
	_fs.empty_trash(_tablet)  # 清空垃圾桶


## _run() 调用它：复制、剪切、复制文字时发出 clipboard_changed；剪切来的粘贴完也发（剪贴板空了）；复制来的粘贴不发（剪贴板没变）。
func _check_clipboard_signal() -> void:
	var desktop: int = _fs.get_desktop_uid(_tablet)  # 桌面
	var memo: int = _fs.create_document(_tablet, desktop, NEW_ID, "信号测试", "")  # 建一份
	_clipboard_signals = 0  # 清零
	_fs.set_clipboard_files(_tablet, [memo], false)  # 复制
	_check("复制文件：发出一次剪贴板通知", _clipboard_signals == 1)
	_fs.paste_clipboard(_tablet, desktop, TRANSLATED)  # 粘贴（复制来的）
	_check("粘贴复制来的：不再发（剪贴板没变）", _clipboard_signals == 1)
	_fs.set_clipboard_files(_tablet, [memo], true)  # 剪切
	_fs.paste_clipboard(_tablet, _fs.get_new_file_folder_uid(_tablet), TRANSLATED)  # 粘贴（剪切来的）
	_check("剪切、再粘贴：又发了两次（放进去一次、清空一次）", _clipboard_signals == 3 and _fs.get_clipboard(_tablet)["kind"] == "empty")
	_fs.set_clipboard_text(_tablet, "字")  # 复制文字
	_check("复制文字：也发", _clipboard_signals == 4)
	_check("放不进去时不发", not _fs.set_clipboard_files(_tablet, [_tablet], true) and _clipboard_signals == 4)
	_check("can_show_folder：桌面能，文件不能，不存在的不能", _fs.can_show_folder(_tablet, desktop) and not _fs.can_show_folder(_tablet, memo) and not _fs.can_show_folder(_tablet, 999999))
	var computer: int = _fs.get_computer_drive_uid()  # 电脑的盘
	_fs.connect_drive(_tablet, computer)  # 连上电脑
	var on_computer: int = _fs.create_folder(_tablet, computer, "电脑里的文件夹")  # 在电脑上建一个文件夹
	var could_show: bool = _fs.can_show_folder(_tablet, on_computer)  # 连着时能打开
	_fs.disconnect_drive(_tablet, computer)  # 断开电脑
	_check("can_show_folder：电脑上的文件夹，连着能打开，断开就不能", could_show and not _fs.can_show_folder(_tablet, on_computer))


## 各部分调用它：剪切一个文件，再粘贴到某个地方。
func _cut_paste(uid: int, target: int) -> void:
	_fs.set_clipboard_files(_tablet, [uid], true)  # 剪切
	_fs.paste_clipboard(_tablet, target, TRANSLATED)  # 粘贴


## 各部分调用它：桌面上"介绍"的编号。
func _intro_uid() -> int:
	return _first_with(_fs.get_desktop_uid(_tablet), INTRO_ID)  # 桌面上第一份"介绍"


## 各部分调用它：现在平板上思路本的编号（它会被挪来挪去，所以每次都现找）。
func _app_uid() -> int:
	for entry in _fs._entries.values():  # 把所有的项看一遍
		if entry.def_id == APP_ID and _fs._drive_of(entry.uid) == _tablet and not _fs._is_in_trash(entry.uid):  # 平板上、不在垃圾桶里的思路本
			return entry.uid  # 交回它
	return 0  # 没找到


## 各部分调用它：某个文件夹里第一份某种文件的编号。
func _first_with(folder_uid: int, def_id: StringName) -> int:
	for item: Dictionary in _fs.get_entries_in(folder_uid):  # 一项一项看
		if item["def_id"] == def_id:  # 是这种文件
			return item["uid"]  # 交回它
	return 0  # 没找到


## 各部分调用它：某个文件夹里第一份叫这个名字的东西的编号。
func _first_named(folder_uid: int, entry_name: String) -> int:
	for item: Dictionary in _fs.get_entries_in(folder_uid):  # 一项一项看
		if item["name"] == entry_name:  # 是这个名字
			return item["uid"]  # 交回它
	return 0  # 没找到


## 各部分调用它：某个盘上（不算垃圾桶）有几份某个软件。
func _count_on_drive(drive_uid: int, def_id: StringName) -> int:
	var count := 0  # 先记 0
	for entry in _fs._entries.values():  # 把所有的项看一遍
		if entry.def_id == def_id and _fs._drive_of(entry.uid) == drive_uid and not _fs._is_in_trash(entry.uid):  # 这个盘上、不在垃圾桶里的
			count += 1  # 数一个
	return count  # 交回几份


## 各部分调用它：一项现在的名字。
func _name_of(uid: int) -> String:
	return _fs._entries[uid].name if _fs._entries.has(uid) else ""  # 没了就交回空的


## 各部分调用它：把一列抄本的名字抄出来。
func _names(items: Array) -> Array:
	return items.map(func(item: Dictionary) -> String: return item["name"])  # 只留名字


## 每一条检查调用它：打印 PASS 或 FAIL，记进计数。
func _check(what: String, ok: bool) -> bool:
	print("  %s  %s" % ["PASS" if ok else "FAIL", what])  # 打印结果
	if ok:  # 通过了
		_passes += 1  # 通过数加 1
	else:  # 没通过
		_failures += 1  # 失败数加 1
	return ok  # 交回结果


## _run() 最后调用它：打印总结，有失败就用退出码 1 结束。
func _finish() -> void:
	print("test_file_operations: %d PASS, %d FAIL" % [_passes, _failures])  # 打印总结
	quit(1 if _failures > 0 else 0)  # 结束 Godot
