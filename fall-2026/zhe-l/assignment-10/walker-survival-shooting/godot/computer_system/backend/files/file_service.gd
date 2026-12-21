# ============================================================
# 类声明：继承自谁、整个脚本是做什么的
# ============================================================
extends Node  # 我们从 Node 继承，因为它要挂成 Autoload（全局单例），游戏一开始就在场景树里，谁都能叫它 FileService
## 后台的文件服务：所有平板、电脑、外接设备里的盘、文件夹、文件"放在哪里"都由它保管（设计文档 5.2，代码规则第 6a 条）。
## 界面（桌面、此电脑窗口）只能向它提问（get_ 开头的函数），或者发请求（connect_drive() 这类）；界面自己不保存、不修改这些数据。
## 它交出去的结果都是普通的 Dictionary，不交出内部的 Entry 对象，这样以后后台搬到另一个进程、或者存成 JSON 存档，接口都不用改。
## 每个设备的盘都有自己的记录，一直在后台，断开也不会删掉（用户 2026-11-13 决定）。
## 每台平板是一台"设备"，有自己的存储、桌面和挂载列表；联机时每个玩家的平板都不一样，所以问问题时都要说明是哪台设备（代码规则第 6 条：没有全局的"那个玩家"）。
## 文件系统参考 Linux（用户 2026-11-24 决定）：平板自己的存储就是根目录（此电脑）；根目录里有一个主文件夹 home（像 Steam Deck 的 deck），桌面和软件两个文件夹放在 home 里面（用户 2026-11-25 决定）；
## home 里还有一个 new_file 文件夹：软件新建的文件（例如思路本的新备忘录）第一次保存时放在这里，因为桌面能放的图标有限、又不能滚动（用户 2026-11-27 决定）；
## 电脑、U 盘这些盘连上以后，用它们的卷标作为一个文件夹出现在根目录里，断开就消失。没有盘符。
## 每台设备还有自己的剪贴板（游戏自己的，不用电脑真实的剪贴板）：一次只放一样东西（文字或文件），不存档（用户 2026-11-25 决定）。
## 盘分三种：平板自己的存储、基地电脑的盘、移动设备（U 盘、光碟）。平板和电脑的盘里各有一个垃圾桶，删除的东西先放进去；移动设备没有垃圾桶，删除就直接没了。
## "软件在哪"表记着每个软件放在哪些盘上：每做完一次文件操作，就把所有东西数一遍、重新记一次；问"能不能用"时只看这张表（用户 2026-11-25 定这张表，2026-12-05 定"只要有就能用"、不再限制只能有一份）。
## 平板和电脑是同一台设备（用户 2026-12-05 说明）：平板插在电脑桌上就是电脑模式，电脑桌的存储作为"基地电脑"这个盘接上来；拿下来就是平板模式，这个盘断开。
## 文件操作（新建文件夹、剪切、复制、粘贴、重命名、删除、还原、属性）都是对这里的请求：我们先检查能不能做，再改数据，然后发出 entries_changed 通知界面刷新。
## 文件夹和文件一样能剪切、复制、改名、删除、看属性（用户 2026-12-05 定）；但 home、桌面、软件、new_file 这四个系统文件夹不能剪切、改名、删除（只能复制），不然桌面、预装都没地方放了。
## 现在里面是开局的预置内容（一台测试平板：软件文件夹里装着思路本、桌面上放着"介绍"备忘录；还有电脑的盘）；以后有存档了，就改成从存档读。
## 注意：它挂成 Autoload 时的名字就是 FileService，所以这里不写 class_name，否则两个名字会撞车。

# ============================================================
# 常量：定义一次永远不变的值
# ============================================================
const NO_PARENT := 0  # "没有父级"用 0 表示：盘是最上层，它的父级就是 0；所以真正的编号从 1 开始
const NO_DEVICE := 0  # "没有这台设备"也用 0 表示：设备编号就是它自己存储（根目录）的编号，真正的编号从 1 开始
const FIRST_UID := 1  # 第一项拿到的编号；之后每加一项就加 1
const KIND_DRIVE := "drive"  # 这一项是一个盘（平板自己的存储、电脑的、外接设备的）
const KIND_FOLDER := "folder"  # 这一项是一个文件夹，里面可以再放文件和文件夹
const KIND_FILE := "file"  # 这一项是一个文件（软件或文档），它的 def_id 指向 FileData 的 id
const DEFINITION_FOLDERS: Array[String] = [  # 转换脚本把每种文件的定义 .tres 写在这几个文件夹里，文件名是小写的 ID（例如 mome_app.tres）
	"res://computer_system/file_types/data/software/",  # 软件的定义
	"res://items/documents/",  # 文档的定义（世界里、U 盘里的文档，不是平板自带的）
]
const DEFINITION_EXTENSION := ".tres"  # 定义文件的后缀
const NO_DRIVE_LABEL := ""  # 平板自己的存储不需要卷标：它就是根目录，窗口在根目录时显示"此电脑"
const COMPUTER_DRIVE_LABEL := "DRIVE_BASE_COMPUTER"  # 基地电脑那个盘的卷标。我们存的是翻译表里的键：界面用 tr() 把它变成"基地电脑"或"Base Computer"（用户 2026-11-24 决定）
const HOME_FOLDER_NAME := "home"  # 主文件夹的名字。它像 Linux 的 home，不管玩家用什么语言都叫 home，所以存的就是文字，不是翻译键（用户 2026-11-25 决定）
const SOFTWARE_FOLDER_NAME := "FOLDER_SOFTWARE"  # 软件文件夹的名字。存的是翻译键：界面用 tr() 把它变成"软件"或"Software"；平板自带和以后装上的软件都放在这里
const DESKTOP_FOLDER_NAME := "FOLDER_DESKTOP"  # 桌面文件夹的名字。我们存的是翻译表里的键，不是文字：界面显示时用 tr() 把它变成"桌面"或"Desktop"（桌面是平板根目录里的一个文件夹，用户 2026-11-11 决定）
const NEW_FILE_FOLDER_NAME := "new_file"  # 放新建文件的文件夹的名字。和 home 一样不管玩家用什么语言都叫 new_file，所以存的就是文字，不是翻译键（用户 2026-11-27 决定）
const PRESET_SOFTWARE: Array[StringName] = [&"MOME_APP", &"LOCKE_UNLOCK_APP"]  # 开局预装在测试平板"软件"文件夹里的软件（def_id）：思路本（用户 2026-11-25 决定）；洛克只是测试期间预装，正式游戏里从这里删掉，玩家要自己找到它（用户 2026-12-18 定）
const SYSTEM_SOFTWARE: Array[StringName] = [&"BAGPACK_APP"]  # 平板系统自带的软件（def_id）：背包。每台新平板的"软件"文件夹和桌面上各放一份，这两份不能剪切、改名、删除，只能复制（用户 2026-12-18 定）
const PRESET_DESKTOP_FILES: Array[StringName] = [&"MOME_DOCUMENT_INTRO"]  # 开局放在测试平板桌面上的文件（def_id）：只读的"介绍"备忘录（用户 2026-11-25 决定）
const FIRST_DUPLICATE_NUMBER := 2  # 重名时从几开始编号：第二份叫"新建备忘录 (2)"，像 Windows
const DUPLICATE_NAME_FORMAT := "%s (%d)"  # 重名时名字的样子：原来的名字 + 空格 + 括号里的编号
const CLIPBOARD_EMPTY := "empty"  # 剪贴板里什么都没有：这台设备还没复制过东西
const CLIPBOARD_TEXT := "text"  # 剪贴板里放着一段文字
const CLIPBOARD_FILES := "files"  # 剪贴板里放着文件：键 "uids" 是这些文件的编号，"cut" 说明是剪切（true）还是复制（false）。文字和文件共用一个剪贴板（用户 2026-11-25 决定）
const KIND_TRASH := "trash"  # 这一项是一个盘自己的垃圾桶：一个特别的文件夹，放被删除的东西。此电脑的列表里不出现它，只从桌面的垃圾桶图标进去看
const TRASH_FOLDER_NAME := "trash"  # 垃圾桶文件夹在后台里的名字；玩家看不到它（界面显示的是"垃圾桶"），只是给这一项一个名字
const DRIVE_TABLET := "tablet"  # 盘的种类：平板自己的存储。里面的软件随时能用
const DRIVE_COMPUTER := "computer"  # 盘的种类：基地电脑的盘，也就是电脑桌里的存储。里面的软件只有平板插在电脑桌上（电脑模式）时能用
const DRIVE_REMOVABLE := "removable"  # 盘的种类：U 盘、光碟这些移动设备。里面的软件不能用；它没有垃圾桶，删除就直接没了
const DELETE_TO_TRASH := "trash"  # get_delete_mode() 的回答：删除 = 放进垃圾桶
const DELETE_FOREVER := "forever"  # get_delete_mode() 的回答：删除 = 直接没了（移动设备上），界面要先警告
const DELETE_NOT_ALLOWED := "none"  # get_delete_mode() 的回答：不能删（只读文件、系统文件夹、里面有只读文件的文件夹、盘、已经在垃圾桶里……）
const RENAME_OK := "ok"  # rename_entry() 的回答：改好了
const RENAME_EMPTY := "empty"  # rename_entry() 的回答：新名字是空的，没改
const RENAME_INVALID := "invalid"  # rename_entry() 的回答：新名字里有不能用的字符，没改
const RENAME_DUPLICATE := "duplicate"  # rename_entry() 的回答：同一个文件夹里已经有同名同后缀的，没改
const RENAME_NOT_ALLOWED := "not_allowed"  # rename_entry() 的回答：这一项不能改名（只读文件、系统文件夹、盘、在垃圾桶里……），没改
const NAME_FORBIDDEN_CHARACTERS: Array[String] = ["/"]  # 名字里不能有的字符：斜杠是路径的分隔（像 Linux）
const WRITABLE_TEMPLATES: Dictionary[String, StringName] = {".mome": &"MOME_DOCUMENT_NEW"}  # 复制一份只读文档时，副本改指哪一份可写底稿：按后缀找（玩家的备忘录都指回 MOME_DOCUMENT_NEW，用户 2026-11-27 决定）。以后有新的文档类型就加一行
const SAVE_VERSION := 1  # 平板文件这一份存档（tablet_files.json）的版本号。存档的样子改了就加 1，并在 load_save_data() 前面加一步"从旧版本升级上来"
const SAVE_BAD := "bad_save"  # load_save_data() 的回答：这份数据的内容不对（brief 3.4 第 5 步有一条没过），GameFlow 按"损坏"处理
const INK_PNG_SIGNATURE: Array[int] = [0x89, 0x50, 0x4E, 0x47]  # PNG 图片开头的四个字节；红笔层解出来的字节不是这样开头，就算"红笔层解不开"

# ============================================================
# 信号：后台已经发生的变化，通知界面重新显示
# ============================================================
signal drives_changed(device_uid: int)  # 某台设备连着的盘变了（有盘连上或断开了），也就是它根目录里的东西变了，参数说明是哪台。显示这台设备的此电脑窗口听到以后重新列一次；它只用来刷新画面，不决定任何事
signal entries_changed(folder_uid: int)  # 某个文件夹（或盘、垃圾桶）里的东西变了：新建、粘贴、改名、删除、还原以后发出，参数是哪个文件夹。此电脑窗口、桌面听到以后重新列一次；也只用来刷新画面
signal clipboard_changed(device_uid: int)  # 某台设备的剪贴板换了东西（复制、剪切，或者剪切来的东西粘贴完清空了），参数是哪台。此电脑窗口、桌面听到以后重新列一次，把剪切了的东西画成半透明；也只用来刷新画面

# ============================================================
# 成员变量：脚本内部使用的状态（下划线开头 = 只在本脚本内部用）
# ============================================================
var _entries: Dictionary[int, Entry] = {}  # 所有的项：编号 → 这一项。盘、文件夹、文件都放在这一张表里，靠 parent_uid 连成一棵树
var _next_uid := FIRST_UID  # 下一项该拿到的编号；只有 _add_entry() 会用它、加它，所以编号永远不会重复
var _mounted_drives: Dictionary[int, Array] = {}  # 每台设备的挂载列表：设备编号 → 现在连着它的盘的编号，按连上的先后排。不含平板自己（它是根目录）。只有 create_tablet()、connect_drive()、disconnect_drive() 会改它，get_folder_entries() 读它
var _desktop_uids: Dictionary[int, int] = {}  # 每台设备的桌面：设备编号 → 它的桌面文件夹编号；create_tablet() 记下，get_desktop_uid() 交出去
var _software_uids: Dictionary[int, int] = {}  # 每台设备的软件文件夹：设备编号 → 它的软件文件夹编号；create_tablet() 记下，get_software_uid() 交出去
var _new_file_uids: Dictionary[int, int] = {}  # 每台设备的 new_file 文件夹：设备编号 → 它的编号；create_tablet() 记下，get_new_file_folder_uid() 交出去
var _computer_drive_uid := NO_PARENT  # 基地电脑那个盘的编号；_build_preset_data() 建好以后记下来，get_computer_drive_uid() 交出去
var _definitions: Dictionary[StringName, FileData] = {}  # 已经读过的定义：def_id → 那份 .tres；只有 _get_definition() 会往里放，定义在游戏里永远不变，读一次就够
var _clipboards: Dictionary[int, Dictionary] = {}  # 每台设备的剪贴板：设备编号 → 里面放着的东西（{"kind": CLIPBOARD_TEXT, "text": 文字} 或 {"kind": CLIPBOARD_FILES, "uids": [...], "cut": 是不是剪切}）。还没复制过的设备不在表里。set_clipboard_text()、set_clipboard_files() 换掉它，剪切来的文件粘贴以后清掉它，get_clipboard() 读它
var _drive_types: Dictionary[int, String] = {}  # 每个盘是哪一种：盘的编号 → DRIVE_TABLET / DRIVE_COMPUTER / DRIVE_REMOVABLE；_add_drive() 记下，删除、能不能用软件都要看它
var _trash_uids: Dictionary[int, int] = {}  # 每个盘的垃圾桶：盘的编号 → 它的垃圾桶文件夹编号；移动设备没有垃圾桶，不在表里。_add_drive() 记下
var _software_places: Dictionary[StringName, Array] = {}  # "软件在哪"表：软件 id → 放着它（至少一份）的盘的编号（垃圾桶里的不算）。只有 _record_all_software_places() 改它（每做完一次文件操作），can_use_software() 只读它，不去翻文件夹（用户 2026-11-25、12-05 决定）
var _system_folders: Dictionary[int, bool] = {}  # 系统文件夹：编号 → true。create_tablet() 把 home、桌面、软件、new_file 记进来；它们不能剪切、改名、删除，_describe() 交出去的 "protected" 就看它
var _system_files: Dictionary[int, bool] = {}  # 系统自带软件的那几份：编号 → true。create_tablet() 把每台平板自带的背包（软件文件夹和桌面各一份）记进来；和系统文件夹一样不能剪切、改名、删除，复制出来的副本不算
var _test_tablet_uid := NO_DEVICE  # 临时：预置内容里那台测试平板的编号。以后玩家有了自己的平板，就由平板系统把设备编号交给软件，这个变量和 get_test_tablet_uid() 一起删掉

# ============================================================
# 内部类：只在这个脚本里用的小类
# ============================================================
## 文件系统里的一项（盘、文件夹或文件）。只在后台内部用，交给外面时会先用 to_dict() 变成普通数据。
class Entry:
	var uid: int  # 这一项的唯一编号
	var parent_uid: int  # 它放在哪一项里面；盘放在最上层，所以是 NO_PARENT
	var kind: String  # 它是哪种：KIND_DRIVE、KIND_FOLDER 或 KIND_FILE
	var name: String  # 盘的卷标、文件夹的名字；文件的名字以后从 FileData 的 display_name 来，这里可以空着
	var def_id: StringName  # 只有文件才用：它是哪种文件，对应 FileData 的 id；盘和文件夹留空
	var content: String = ""  # 只有可写的文档才用：玩家写的字，原样存（不是翻译键）。只读的剧情文档不用它，文字看定义；save_document() 改它，get_document() 读它
	var ink: PackedByteArray = PackedByteArray()  # 只有可写的文档才用：红笔层，存成一张 PNG 图片的字节（空的 = 没画过）；save_ink() 改它，get_document() 交出去
	var trash_from: int = 0  # 只有垃圾桶里的东西才用：删除之前它放在哪个文件夹；restore_from_trash() 把它放回那里
	var trash_from_path: Array[String] = []  # 只有垃圾桶里的东西才用：删除之前从盘往里一层层的文件夹名字；原来的文件夹没了时，restore_from_trash() 照着它重新建出来（用户 2026-12-05 定，像 Windows）

	## _add_entry() 新建一项时调用：我们把五样东西一次填好。
	func _init(new_uid: int, new_parent_uid: int, new_kind: String, new_name: String, new_def_id: StringName) -> void:
		uid = new_uid  # 我们记下它的编号
		parent_uid = new_parent_uid  # 记下它放在哪一项里面
		kind = new_kind  # 记下它是盘、文件夹还是文件
		name = new_name  # 记下它的名字
		def_id = new_def_id  # 记下它是哪种文件（盘和文件夹这里是空的）

	## 后台把一项交给外面之前调用：我们把它抄成一份普通的 Dictionary，外面改这份抄本，也改不到后台里的真数据。
	func to_dict() -> Dictionary:
		return {"uid": uid, "parent_uid": parent_uid, "kind": kind, "name": name, "def_id": def_id}  # 五样东西原样抄进去，键名和变量名一样

# ============================================================
# 引擎回调：Godot 在特定时机自动调用的函数（相当于程序入口，GDScript 没有 main）
# ============================================================
## Godot 在游戏一开始把这个 Autoload 放进场景树后调用一次：我们先把开局的预置内容建好，之后谁来问都有东西可答。
func _ready() -> void:
	_build_preset_data()  # 我们建出一台测试平板（根目录、home、桌面、软件，预装思路本、桌面放"介绍"）和电脑的盘

# ============================================================
# 功能函数：给界面调用的查询和请求，以及本脚本内部用的函数
# ============================================================
## 以后开新档、或者联机时来了一个新玩家，会调用这个功能：我们给他建一台新平板，交回它的设备编号。
## 新平板有自己的存储（就是它的根目录，里面有一个看不见的垃圾桶）、根目录里的主文件夹 home、home 里的桌面、软件、new_file 三个文件夹，和一张空的挂载列表。
## 系统自带的软件（SYSTEM_SOFTWARE，现在是背包）在软件文件夹和桌面上各有一份，受保护；别的软件不预装（用户 2026-12-09 定）。
func create_tablet() -> int:
	var tablet_uid := _add_drive(NO_DRIVE_LABEL, DRIVE_TABLET)  # 首先建这台平板自己的存储（连同它的垃圾桶）；它的编号就是这台设备的编号，也是它根目录的编号
	_mounted_drives[tablet_uid] = []  # 然后给它一张空的挂载列表：一开始什么盘都没连；connect_drive() 以后往里加
	var home_uid := _add_entry(tablet_uid, KIND_FOLDER, HOME_FOLDER_NAME)  # 再在根目录里建主文件夹 home；玩家自己的东西都在它下面
	_desktop_uids[tablet_uid] = _add_entry(home_uid, KIND_FOLDER, DESKTOP_FOLDER_NAME)  # 在 home 里建桌面文件夹，并记下编号，get_desktop_uid() 会把它交出去
	_software_uids[tablet_uid] = _add_entry(home_uid, KIND_FOLDER, SOFTWARE_FOLDER_NAME)  # 在 home 里建软件文件夹，并记下编号，get_software_uid() 会把它交出去；预装和以后安装的软件都放进这里
	_new_file_uids[tablet_uid] = _add_entry(home_uid, KIND_FOLDER, NEW_FILE_FOLDER_NAME)  # 在 home 里建 new_file 文件夹，并记下编号，get_new_file_folder_uid() 会把它交出去；一开始是空的
	for folder_uid in [home_uid, _desktop_uids[tablet_uid], _software_uids[tablet_uid], _new_file_uids[tablet_uid]]:  # 然后把这四个文件夹一个一个拿出来
		_system_folders[folder_uid] = true  # 记成系统文件夹：玩家不能剪切、改名、删掉它们
	for def_id in SYSTEM_SOFTWARE:  # 然后我们把系统自带的软件一个一个拿出来（现在只有背包）
		for folder_uid in [_software_uids[tablet_uid], _desktop_uids[tablet_uid]]:  # 软件文件夹和桌面各放一份
			var file_uid := _add_file(folder_uid, def_id)  # 放一份；_add_file() 顺便把"软件在哪"表重新数一遍，这台平板就能用它了
			if file_uid != NO_PARENT:  # 如果放成了（找得到定义）
				_system_files[file_uid] = true  # 记成系统自带的：玩家不能剪切、改名、删掉这一份
	return tablet_uid  # 最后把设备编号交回去；以后谁要问这台平板的事，都拿这个编号来问


## 此电脑窗口会调用这个功能：问某台设备上某个文件夹里直接放着什么（不往更深的文件夹里找）。
## 问的是根目录（文件夹编号 = 设备编号）时，交回平板自己根目录里的东西，后面再接上现在连着的盘；问别的文件夹时，交回它里面的东西。
## 这台设备看不见的地方（没连着的盘、别的玩家的平板、根本不存在的编号、文件）一律交回空列表。
func get_folder_entries(device_uid: int, folder_uid: int) -> Array[Dictionary]:
	if not _can_device_see(device_uid, folder_uid):  # 如果这台设备看不见这个文件夹
		return []  # 我们什么都不交出去
	if _entries[folder_uid].kind == KIND_FILE or _is_in_trash(folder_uid):  # 如果问的是一个文件（它里面不能放东西），或者这个文件夹已经被删进了垃圾桶（垃圾桶里的文件夹不能打开，像 Windows）
		return []  # 我们也交回空列表
	var result := get_entries_in(folder_uid)  # 首先我们列出这个文件夹里直接放着的东西；问根目录时，就是平板自己根目录里的文件夹和文件
	if folder_uid == device_uid:  # 如果问的正好是这台设备的根目录
		for drive_uid: int in _mounted_drives[device_uid]:  # 我们再把连着它的盘按连上的先后一个一个拿出来
			result.append(_describe(_entries[drive_uid]))  # 每个盘抄一份接在后面；此电脑窗口会用它的卷标当文件夹的名字显示
	return result  # 最后交给此电脑窗口，它把这些项一行一行列出来


## 此电脑窗口每次重新列之前调用这个功能：问它现在显示的这个文件夹还能不能打开。看得见、是文件夹或盘、又不在垃圾桶里才能。
## 不能的时候（文件夹被删进垃圾桶、盘断开了），窗口就退回根目录（"此电脑"）。
func can_show_folder(device_uid: int, folder_uid: int) -> bool:
	if not _can_device_see(device_uid, folder_uid):  # 如果这台设备看不见它（不存在、盘断开了）
		return false  # 不能打开
	var kind := _entries[folder_uid].kind  # 再看它是哪一种
	return (kind == KIND_FOLDER or kind == KIND_DRIVE) and not _is_in_trash(folder_uid)  # 是文件夹或盘、又不在垃圾桶里，才能打开


## 桌面会调用这个功能，get_folder_entries() 也用它：列出某一项里面直接放着的东西（不往更深的文件夹里找）。盘里的垃圾桶不列出来（它只从桌面的垃圾桶图标看）。
## 交出去的是每一项的抄本（Dictionary，键见 _describe()），按它们被建出来的先后排好。它不检查是哪台设备在问，所以给软件用的是 get_folder_entries()。
func get_entries_in(parent_uid: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []  # 我们先准备一个空的结果列表
	for entry in _children_of(parent_uid):  # 然后把直接放在这一项里面的东西一个一个拿出来
		if entry.kind != KIND_TRASH:  # 如果它不是垃圾桶
			result.append(_describe(entry))  # 我们就把它的抄本放进结果
	return result  # 最后把结果交给提问的人；顺序就是建出来的顺序


## 桌面界面以后会调用这个功能：问某台设备的桌面文件夹编号，再拿它去调用 get_entries_in()，就知道桌面上有什么。
func get_desktop_uid(device_uid: int) -> int:
	return _desktop_uids.get(device_uid, NO_PARENT)


## 预装软件时会调用这个功能（以后安装软件也会）：问某台设备的软件文件夹编号，软件就放进这个文件夹。没有这台设备时交回 0。
func get_software_uid(device_uid: int) -> int:
	return _software_uids.get(device_uid, NO_PARENT)


## 思路本里一份新备忘录第一次保存时调用这个功能（以后别的软件新建文件也会）：问某台设备的 new_file 文件夹编号，新文件就建在这里。没有这台设备时交回 0。
func get_new_file_folder_uid(device_uid: int) -> int:
	return _new_file_uids.get(device_uid, NO_PARENT)  # 我们交回 create_tablet() 记下的编号；软件原样把它交给 create_document()


## 思路本开一份新备忘录时调用这个功能：问某种文件（def_id）叫什么。我们交回它定义里的名字，也就是物品 ID 表里的名字（翻译键），由软件按玩家的语言翻译。
## 名字只写在物品 ID 表一个地方，软件自己不再抄一份（用户 2026-11-27 决定）。找不到这种文件时交回空字符串。
func get_definition_name(def_id: StringName) -> String:
	var definition := _get_definition(def_id)  # 首先找到这种文件的定义
	if definition == null:  # 如果找不到
		return ""  # 我们交回空的
	return definition.display_name  # 其他情况下交回定义里的名字（翻译键，例如 MOME_DOCUMENT_NEW_NAME）


## 以后"平板连接电脑"的动作会调用这个功能：问电脑那个盘的编号，再拿它去调用 connect_drive()。
func get_computer_drive_uid() -> int:
	return _computer_drive_uid


## 临时：现在还没有"玩家拿到自己的平板"，此电脑窗口先用这个功能拿到预置内容里那台测试平板的编号。以后删掉。
func get_test_tablet_uid() -> int:
	return _test_tablet_uid


## 以后"连上电脑""插上外接设备"的动作会调用这个功能（怎么连、在哪儿连还没定）：我们把这个盘挂到这台设备上，它就作为一个文件夹出现在这台设备的根目录里。
## 一个盘同一时间只能连在一台设备上【待确认：联机时电脑能不能同时连好几台平板】；平板自己的存储不能挂到别的设备上。
## 交回 true 表示真的连上了，否则什么都不改，交回 false。
func connect_drive(device_uid: int, drive_uid: int) -> bool:
	if not _mounted_drives.has(device_uid):  # 如果没有这台设备
		return false  # 我们什么都不改，告诉调用的人"连不上"
	if not _entries.has(drive_uid) or _entries[drive_uid].kind != KIND_DRIVE:  # 如果这个盘的编号不存在，或者它根本不是一个盘
		return false  # 我们什么都不改，告诉调用的人"连不上"
	if _mounted_drives.has(drive_uid):  # 如果这个盘是某台平板自己的存储（它本身就是一台设备）
		return false  # 我们什么都不改，告诉调用的人"连不上"
	if _find_device_of(drive_uid) != NO_DEVICE:  # 如果这个盘已经连在某台设备上（这台或者别的玩家那台）
		return false  # 我们什么都不改，告诉调用的人"连不上"
	_mounted_drives[device_uid].append(drive_uid)  # 其他情况下，我们把它接在这台设备挂载列表的最后；之后 get_folder_entries() 问根目录时就会把它交出去
	drives_changed.emit(device_uid)  # 再通知界面：这台设备根目录里的东西变了；显示这台设备的此电脑窗口听到以后会重新列一次
	return true  # 最后告诉调用的人：连上了


## 以后"断开电脑""拔掉外接设备"的动作会调用这个功能：我们把这个盘从这台设备的挂载列表里拿掉，它就从根目录里消失。
## 盘里的数据还留在它自己的记录里，没有被删掉。平板自己的存储不在挂载列表里，所以拔不掉。交回 true 表示真的断开了，否则交回 false。
func disconnect_drive(device_uid: int, drive_uid: int) -> bool:
	if not _mounted_drives.has(device_uid):  # 如果没有这台设备
		return false  # 我们什么都不改，告诉调用的人"没有变化"
	if not _mounted_drives[device_uid].has(drive_uid):  # 如果这个盘没连在这台设备上（平板自己的存储也算在这里）
		return false  # 我们什么都不改，告诉调用的人"没有变化"
	_mounted_drives[device_uid].erase(drive_uid)  # 其他情况下，我们把它从挂载列表里拿掉；之后 get_folder_entries() 就不交出它，也不让这台设备再往它里面看
	drives_changed.emit(device_uid)  # 再通知界面：这台设备根目录里的东西变了；显示这台设备的此电脑窗口听到以后会重新列一次
	return true  # 最后告诉调用的人：断开了


## 软件里玩家选"复制"或"剪切"一段文字时会调用这个功能（第一个是思路本的右键菜单）：我们把这段文字放进这台设备的剪贴板。
## 剪贴板一次只放一样东西（像 Windows）：原来放着的东西被换掉。只有这台设备的软件粘贴得到它，别的设备、别的玩家的平板都粘贴不到。
## 交回 true 表示放进去了；没有这台设备就什么都不改，交回 false。
func set_clipboard_text(device_uid: int, text: String) -> bool:
	if not _mounted_drives.has(device_uid):  # 如果没有这台设备
		return false  # 我们什么都不改，告诉调用的人"没放进去"
	_clipboards[device_uid] = {"kind": CLIPBOARD_TEXT, "text": text}  # 其他情况下，我们把这台设备的剪贴板整个换成这段文字；之后 get_clipboard() 就把它交出去
	clipboard_changed.emit(device_uid)  # 再通知界面：剪贴板换了东西；原来剪切了的文件不再是半透明
	return true  # 最后告诉调用的人：放进去了


## 软件里玩家要"粘贴"时会调用这个功能（右键菜单打开时也会问它，剪贴板空着就把"粘贴"变灰）：问这台设备的剪贴板里现在放着什么。
## 交回的是抄本：放着文字时是 {"kind": CLIPBOARD_TEXT, "text": 文字}；放着文件时是 {"kind": CLIPBOARD_FILES, "uids": [编号…], "cut": 是不是剪切}；
## 空着、或者没有这台设备时是 {"kind": CLIPBOARD_EMPTY}。软件按 kind 决定怎么粘贴（思路本只粘贴文字，此电脑和桌面只粘贴文件）。
func get_clipboard(device_uid: int) -> Dictionary:
	if not _clipboards.has(device_uid):  # 如果这台设备还没复制过东西（或者根本没有这台设备）
		return {"kind": CLIPBOARD_EMPTY}  # 我们告诉它：剪贴板是空的
	return _clipboards[device_uid].duplicate(true)  # 其他情况下，我们交出一份抄本（连里面的编号列表也一起抄）；软件改这份抄本，也改不到剪贴板里的东西


## 此电脑或桌面的右键菜单里点"剪切"或"复制"时调用这个功能：我们把这些文件、文件夹的编号放进这台设备的剪贴板，原来放着的东西（文字或文件）被换掉。
## 剪切时东西还留在原地，粘贴时才真的挪过去；剪切了不粘贴，就什么都不发生（用户 2026-11-25 定）。名字里的"文件"也包括文件夹（用户 2026-12-05 定文件夹能剪切、复制）。
## 看不见的、盘、在垃圾桶里的不能放；系统文件夹只能复制、不能剪切。不能放时什么都不改，交回 false。
func set_clipboard_files(device_uid: int, file_uids: Array, cut: bool) -> bool:
	if not _mounted_drives.has(device_uid) or file_uids.is_empty():  # 如果没有这台设备，或者一个文件都没给
		return false  # 我们什么都不改
	for uid: int in file_uids:  # 然后把每一项检查一遍（file_uids 是普通的数组：请求只带普通数据）
		if not _can_device_see(device_uid, uid) or _is_in_trash(uid):  # 如果看不见它，或者它在垃圾桶里
			return false  # 我们什么都不改
		var kind := _entries[uid].kind  # 再看它是哪一种
		if kind != KIND_FILE and kind != KIND_FOLDER:  # 如果它既不是文件也不是文件夹（是盘）
			return false  # 我们什么都不改
		if cut and _is_protected(uid):  # 如果要剪切的是系统文件夹，或者系统自带软件的那一份
			return false  # 我们什么都不改：它们不能挪走
	_clipboards[device_uid] = {"kind": CLIPBOARD_FILES, "uids": file_uids.duplicate(), "cut": cut}  # 都没问题，我们把剪贴板整个换成这些东西；之后"粘贴"就按它来
	clipboard_changed.emit(device_uid)  # 再通知界面：剪贴板换了东西；剪切的话，这些东西马上变成半透明
	return true  # 最后告诉调用的人：放进去了


## 此电脑或桌面的右键菜单里点"粘贴"时调用这个功能：把这台设备剪贴板里的文件放进某个文件夹，交回放进去的那些文件的编号。
## 剪切来的：挪过去（本来就在这个文件夹里就不动），粘贴完剪贴板清空；复制来的：复制一份，剪贴板不变，可以再粘贴。重名自动加 (2)。
## 复制只读的剧情文档：副本可以改，它变成玩家自己的备忘录（指回可写底稿），名字和文字存成复制那一刻这个玩家看到的那种语言（用户 2026-11-25、11-27 定）。
## translated 是界面按玩家的语言翻好的字（翻译键 → 文字）：后台不知道每个玩家用什么语言，所以由界面翻好交进来。
## 文件夹连同里面的东西一起挪、一起复制；不能把文件夹放进它自己或者它里面的文件夹（像 Windows 说"目标文件夹是源文件夹的子文件夹"），这一项就跳过。
## 软件可以有好几份，粘贴完我们把所有软件在哪重新数一遍（用户 2026-12-05 定）。
func paste_clipboard(device_uid: int, folder_uid: int, translated: Dictionary) -> Array[int]:
	var result: Array[int] = []  # 首先准备一张空的"放进去了哪些"
	var clipboard: Dictionary = _clipboards.get(device_uid, {})  # 然后拿出这台设备的剪贴板（没复制过就是空的）
	if clipboard.get("kind", CLIPBOARD_EMPTY) != CLIPBOARD_FILES or not _can_hold_files(device_uid, folder_uid):  # 如果剪贴板里不是文件，或者这个地方不能放东西
		return result  # 我们什么都不做
	for uid: int in clipboard["uids"]:  # 我们把剪贴板里的文件一个一个拿出来
		if not _entries.has(uid) or not _can_device_see(device_uid, uid) or _is_in_trash(uid):  # 如果它已经没了、现在看不见（盘拔掉了）、或者被删进了垃圾桶
			continue  # 跳过它
		if _is_inside(folder_uid, uid):  # 如果要放进去的地方就是它自己，或者在它里面（把文件夹往它自己里面放）
			continue  # 也跳过它：不然会一层套一层没完没了
		if clipboard["cut"]:  # 如果是剪切来的
			_move_entry(uid, folder_uid, translated)  # 我们把它挪过去
			result.append(uid)  # 挪过去的还是原来那一份，编号不变
		else:  # 其他情况下（复制来的）
			var copy_uid := _copy_entry(uid, folder_uid, translated)  # 我们复制一份放过去
			if copy_uid != NO_PARENT:  # 如果真的复制成了
				result.append(copy_uid)  # 记下副本的编号
	if clipboard["cut"]:  # 如果是剪切来的
		_clipboards.erase(device_uid)  # 粘贴完我们把剪贴板清空（像 Windows），免得再粘贴一次
		clipboard_changed.emit(device_uid)  # 通知界面：剪贴板空了，没有半透明的东西了
	_record_all_software_places()  # 东西挪了、多了，我们把所有软件在哪重新数一遍
	return result  # 最后交回放进去的那些东西


## 此电脑或桌面的右键菜单里点"新建 ▸ 文件夹"时调用这个功能：在某个文件夹里建一个新文件夹，交回它的编号（用户 2026-11-25 定：玩家可以自己建文件夹）。
## base_name 是界面按玩家的语言起好的名字（例如"新建文件夹"），我们原样存成文字，重名加 (2)。这个地方不能放东西时什么都不建，交回 NO_PARENT（0）。
func create_folder(device_uid: int, parent_uid: int, base_name: String) -> int:
	if not _can_hold_files(device_uid, parent_uid):  # 如果这个地方不能放东西（看不见、是文件、在垃圾桶里）
		return NO_PARENT  # 我们什么都不建
	var uid := _add_entry(parent_uid, KIND_FOLDER, _unique_name(parent_uid, base_name, ""))  # 其他情况下，我们建一个文件夹：名字挑一个没人用的（文件夹没有后缀）
	entries_changed.emit(parent_uid)  # 然后通知界面：这个文件夹里多了一个
	return uid  # 最后交回新文件夹的编号


## 此电脑或桌面的右键菜单里点"重命名"、在改名面板里按"确定"时调用这个功能：把一个文件或文件夹改成新名字（不带后缀，后缀一直从定义来）。交回结果：
## RENAME_OK 改好了；RENAME_EMPTY 名字是空的；RENAME_INVALID 名字里有斜杠；RENAME_DUPLICATE 这个文件夹里已经有同名同后缀的，我们不改（用户 2026-12-05 定，像 Linux）；
## RENAME_NOT_ALLOWED 这一项不能改名：只读文件（用户 2026-11-25 定）、系统文件夹、盘、垃圾桶里的都不能。改名以后名字存成文字。
func rename_entry(device_uid: int, uid: int, new_name: String) -> String:
	if not _can_device_see(device_uid, uid) or _is_in_trash(uid):  # 如果看不见它，或者它在垃圾桶里
		return RENAME_NOT_ALLOWED  # 不能改
	var entry := _entries[uid]  # 其他情况下，我们先找到这一项
	var definition := _get_definition(entry.def_id)  # 再找到它的定义
	if (entry.kind != KIND_FILE and entry.kind != KIND_FOLDER) or _is_protected(uid) or (definition is DocumentData and definition.read_only):  # 如果它既不是文件也不是文件夹、是系统文件夹或系统自带的软件，或者是只读的剧情文档
		return RENAME_NOT_ALLOWED  # 不能改
	var clean_name := new_name.strip_edges()  # 然后去掉新名字前后的空格
	if clean_name.is_empty():  # 如果去掉以后什么都不剩
		return RENAME_EMPTY  # 告诉界面：名字不能是空的
	for character in NAME_FORBIDDEN_CHARACTERS:  # 再把不能用的字符一个一个拿出来
		if clean_name.contains(character):  # 如果新名字里有它
			return RENAME_INVALID  # 告诉界面：名字里有不能用的字符
	var extension := _extension_of(definition)  # 这一项的后缀（软件是空的）
	for item: Dictionary in get_entries_in(entry.parent_uid):  # 我们把同一个文件夹里的东西一个一个拿出来
		if item["uid"] != uid and item["name"] + item["extension"] == clean_name + extension:  # 如果别的东西已经叫这个全名
			return RENAME_DUPLICATE  # 告诉界面：重名了，我们不改
	entry.name = clean_name  # 都没问题，我们把名字改成新名字（存成文字）
	entries_changed.emit(entry.parent_uid)  # 然后通知界面：这个文件夹里有东西改名了
	return RENAME_OK  # 最后告诉界面：改好了


## 右键菜单打开时调用这个功能（决定"删除"变不变灰、点了以后先不先警告）：问删除这一项会怎样。
## DELETE_TO_TRASH 放进垃圾桶（平板和电脑的盘）；DELETE_FOREVER 直接没了（U 盘、光碟没有垃圾桶，界面先警告"无法找回"）；
## DELETE_NOT_ALLOWED 不能删：系统文件夹、盘、已经在垃圾桶里的（在垃圾桶里用 delete_forever()）、看不见的。文件夹连同里面的东西一起删（用户 2026-12-05 定文件夹能删）。
## 只读文件和装着它的文件夹都能删（用户 2026-12-09 定：只读文件在游戏里还能重新找到；只读只管不能改内容、不能改名）。
func get_delete_mode(device_uid: int, uid: int) -> String:
	if not _can_device_see(device_uid, uid) or _is_in_trash(uid):  # 如果看不见它，或者它已经在垃圾桶里
		return DELETE_NOT_ALLOWED  # 不能这样删
	var entry := _entries[uid]  # 其他情况下，我们先找到这一项
	if (entry.kind != KIND_FILE and entry.kind != KIND_FOLDER) or _is_protected(uid):  # 如果它既不是文件也不是文件夹（是盘、垃圾桶），或者是系统文件夹、系统自带的软件
		return DELETE_NOT_ALLOWED  # 不能删
	if _trash_uids.has(_drive_of(uid)):  # 如果它所在的盘有垃圾桶（平板、电脑）
		return DELETE_TO_TRASH  # 删除 = 放进垃圾桶
	return DELETE_FOREVER  # 其他情况下（U 盘、光碟）：删除 = 直接没了


## 右键菜单里点"删除"（而且 get_delete_mode() 说是放进垃圾桶）时调用这个功能：把这个文件或文件夹放进它所在的盘的垃圾桶，记下它原来在哪。交回 true 表示放进去了。
## 我们同时记下原来那条路上每一层文件夹的名字：原来的文件夹以后也没了，还原时照着名字重新建出来。
## 在垃圾桶里它照样占着容量；软件放进垃圾桶以后就不能用了（"软件在哪"表不算垃圾桶里的），文件夹里的软件也一样。
func delete_to_trash(device_uid: int, uid: int) -> bool:
	if get_delete_mode(device_uid, uid) != DELETE_TO_TRASH:  # 如果它不是"放进垃圾桶"这一种
		return false  # 我们什么都不改
	var entry := _entries[uid]  # 其他情况下，我们先找到这一项
	var old_parent := entry.parent_uid  # 记下它原来放在哪个文件夹
	var trash_uid: int = _trash_uids[_drive_of(uid)]  # 找到它所在的盘的垃圾桶
	entry.trash_from = old_parent  # 在它身上记下原来的位置；"还原"时放回这里
	entry.trash_from_path = _path_names(old_parent)  # 再记下原来那条路上每一层文件夹的名字；原来的文件夹没了时照着它重新建
	entry.parent_uid = trash_uid  # 然后把它挪进垃圾桶（垃圾桶里允许同名，不改名字）
	_record_all_software_places()  # 我们把所有软件在哪重新数一遍；垃圾桶里的不算，所以这台平板可能就不能用某个软件了
	entries_changed.emit(old_parent)  # 通知界面：原来的文件夹里少了一个
	entries_changed.emit(trash_uid)  # 也通知：垃圾桶里多了一个（桌面的垃圾桶图标变成"有东西"）
	return true  # 最后告诉调用的人：放进去了


## 两种时候调用这个功能：在垃圾桶里点"删除"；或者在 U 盘、光碟上删除、玩家在警告里点了"确定"。这一项真的消失，交回 true。
## 其他情况（平板、电脑上还没进垃圾桶的，或者不能删的）什么都不改，交回 false。
func delete_forever(device_uid: int, uid: int) -> bool:
	if not _can_device_see(device_uid, uid):  # 如果看不见它
		return false  # 我们什么都不改
	var entry := _entries[uid]  # 其他情况下，我们先找到这一项
	var directly_in_trash := _trash_uids.values().has(entry.parent_uid)  # 它是不是直接放在某个垃圾桶里
	if not directly_in_trash and get_delete_mode(device_uid, uid) != DELETE_FOREVER:  # 如果它既不在垃圾桶里，又不是 U 盘上能直接删的
		return false  # 我们什么都不改
	var parent_uid := entry.parent_uid  # 记下它放在哪里，等一下通知界面
	_remove_entry(uid)  # 然后把它从后台里拿掉（文件夹连同里面的东西）
	_record_all_software_places()  # 把所有软件在哪重新数一遍（U 盘上的软件删掉了，那里就不记它了）
	entries_changed.emit(parent_uid)  # 通知界面：那里少了一个
	return true  # 最后告诉调用的人：删掉了


## 桌面的垃圾桶图标、垃圾桶窗口调用这个功能：交回这台设备能看到的垃圾桶里的东西，平板自己的和连着的电脑的合在一起（像 Windows，用户 2026-11-25 定）。
func get_trash_entries(device_uid: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []  # 首先准备一个空的结果列表
	if not _mounted_drives.has(device_uid):  # 如果没有这台设备
		return result  # 交回空的
	var drives: Array = [device_uid] + _mounted_drives[device_uid]  # 这台设备能看到的盘：它自己的存储，加上连着的盘
	for drive_uid: int in drives:  # 我们把这些盘一个一个拿出来
		if _trash_uids.has(drive_uid):  # 如果这个盘有垃圾桶（U 盘没有）
			for entry in _children_of(_trash_uids[drive_uid]):  # 我们把它垃圾桶里的东西一个一个拿出来
				result.append(_describe(entry))  # 抄一份放进结果
	return result  # 最后交回去


## 垃圾桶窗口里右键点"还原"时调用这个功能：把垃圾桶里的这一项放回它原来的文件夹（重名加 (2)）。交回 true 表示放回去了。
## 原来的文件夹已经没了（被删掉、或者也在垃圾桶里），我们照着删除时记下的名字，从盘开始一层层找；哪一层没有，就新建一个同名的文件夹（用户 2026-12-05 定，像 Windows 和 Linux）。
func restore_from_trash(device_uid: int, uid: int, translated: Dictionary) -> bool:
	if not _can_device_see(device_uid, uid):  # 如果看不见它
		return false  # 我们什么都不改
	var entry := _entries[uid]  # 其他情况下，我们先找到这一项
	var trash_uid := entry.parent_uid  # 它现在放在哪（应该是某个垃圾桶）
	if not _trash_uids.values().has(trash_uid):  # 如果它不是直接放在垃圾桶里
		return false  # 我们什么都不改
	var target_uid := entry.trash_from  # 它原来放在哪个文件夹
	if not _entries.has(target_uid) or _is_in_trash(target_uid):  # 如果原来的文件夹已经没了（或者也在垃圾桶里）
		target_uid = _rebuild_path(_drive_of(trash_uid), entry.trash_from_path)  # 我们照着记下的名字，从这个盘开始一层层找回或者重新建出那个文件夹
	entry.name = _unique_name(target_uid, entry.name, _extension_of(_get_definition(entry.def_id)), translated)  # 然后在原来的文件夹里挑一个没人用的名字
	entry.parent_uid = target_uid  # 把它放回去
	entry.trash_from = NO_PARENT  # 它不在垃圾桶里了，原来的位置不用再记
	entry.trash_from_path = []  # 原来那条路的名字也不用再记
	_record_all_software_places()  # 把所有软件在哪重新数一遍；软件放回平板以后又能用了
	entries_changed.emit(trash_uid)  # 通知界面：垃圾桶里少了一个
	entries_changed.emit(target_uid)  # 也通知：原来的文件夹里多了一个
	return true  # 最后告诉调用的人：放回去了


## 垃圾桶窗口的空白处右键点"清空垃圾桶"时调用这个功能：把这台设备能看到的垃圾桶里的东西全部真的删掉，交回删了几个。
func empty_trash(device_uid: int) -> int:
	var count := 0  # 首先记着删了几个
	for item in get_trash_entries(device_uid):  # 我们把能看到的垃圾桶里的东西一个一个拿出来
		if delete_forever(device_uid, item["uid"]):  # 一个一个真的删掉；如果删成了
			count += 1  # 数一个
	return count  # 最后交回删了几个


## 右键菜单里点"属性"时调用这个功能：交回一个文件或文件夹的属性，键是 "name"（名字）、"extension"（后缀）、"is_software"（是不是软件）、"is_folder"（是不是文件夹）、
## "type_name"（文档类型的名字，翻译键，例如"备忘录"；软件、文件夹是空的）、"path"（它所在的文件夹，从根目录往里每一层的抄本）、"size"（占多少存储，单位 KB：文件是定义里的 storage_size，文件夹是里面所有东西加起来）。
## 不显示只读（用户 2026-11-25 定）；文件夹不显示里面有几个（用户 2026-12-07 定）。看不见、是盘时交回空的（盘的已用 / 可用等做容量时再加）。
func get_properties(device_uid: int, uid: int) -> Dictionary:
	if not _can_device_see(device_uid, uid):  # 如果看不见它
		return {}  # 我们交回空的
	var entry := _entries[uid]  # 其他情况下，我们先找到这一项
	if entry.kind == KIND_FOLDER:  # 如果它是文件夹
		return {  # 我们抄一份文件夹的属性交出去
			"name": entry.name,  # 名字（系统文件夹是翻译键，玩家建的是文字）
			"extension": "",  # 文件夹没有后缀
			"is_software": false,  # 不是软件
			"is_folder": true,  # 是文件夹；界面"类型"写"文件夹"
			"type_name": "",  # 没有文档类型
			"path": get_path_entries(device_uid, entry.parent_uid),  # 它所在的文件夹，从根目录往里每一层
			"size": _folder_size(uid),  # 里面所有文件加起来多大
		}
	if entry.kind != KIND_FILE:  # 如果它也不是文件（是盘、垃圾桶）
		return {}  # 交回空的
	var definition := _get_definition(entry.def_id)  # 再找到它的定义
	var type_name := ""  # 类型的名字：先当它是空的
	var document := definition as DocumentData  # 看它是不是文档
	if document != null and document.document_type != null:  # 如果是文档，而且挂着文档类型
		type_name = document.document_type.display_name  # 类型的名字就是文档类型的名字（翻译键，例如 DOCUMENT_TYPE_MOME_NAME）
	return {  # 最后抄一份交出去
		"name": entry.name,  # 名字（翻译键或文字，界面用 tr() 显示）
		"extension": _extension_of(definition),  # 后缀
		"is_software": definition is SoftwareData,  # 是不是软件；界面显示"软件"
		"is_folder": false,  # 不是文件夹
		"type_name": type_name,  # 文档类型的名字
		"path": get_path_entries(device_uid, entry.parent_uid),  # 它所在的文件夹，从根目录往里每一层
		"size": definition.storage_size if definition != null else 0.0,  # 占多少存储；备忘录是 0
	}


## 属性窗口、桌面上双击文件夹（此电脑从那里打开）时调用这个功能：交回从这台设备的根目录走到某个文件夹要经过的每一层（包括它自己），每一层是一份抄本。
## 根目录自己不在里面（交回空列表 = 就在根目录）；在连着的盘里时，第一层是那个盘。和此电脑窗口记着的"走过的路"是同一个样子。
func get_path_entries(device_uid: int, folder_uid: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []  # 首先准备一个空列表
	if not _can_device_see(device_uid, folder_uid):  # 如果看不见它
		return result  # 交回空的
	var current := folder_uid  # 我们从这个文件夹自己开始
	while current != device_uid and current != NO_PARENT:  # 只要还没走到这台平板的根目录（也没走出最上层）
		result.push_front(_describe(_entries[current]))  # 我们把这一层的抄本放到最前面（越往上的越靠前）
		current = _entries[current].parent_uid  # 再往上走一层
	return result  # 最后交回去，例如 [home, 桌面]


## 以后玩家捡到 U 盘、光碟时调用这个功能（现在只有测试用；U 盘、光碟的卷标【待填】）：建一个移动设备的盘，交回它的编号。它没有垃圾桶，里面的软件不能用。
func create_removable_drive(label: String) -> int:
	return _add_drive(label, DRIVE_REMOVABLE)  # 我们交给 _add_drive() 建，种类是移动设备


## 思路本里玩家点"保存"时会调用这个功能：把窗口里的文字存进这一份文件。交回 true 表示存好了。


## 思路本打开一份文档时会调用这个功能（以后看照片之类的软件也一样）：交回这份文档的抄本，键是 "name"（名字）、"extension"（后缀）、"content"（文字）、"read_only"（是不是只读）、"ink"（红笔层）。
## 这台设备看不见它、它不是文件、或者它不是文档（比如是软件）时，交回空的 Dictionary，软件就知道打不开。
## 只读的剧情文档：文字是定义里的翻译键，软件用 tr() 显示。可写的文档（玩家自己的备忘录）：文字是这一份文件身上存的原文，软件原样显示。
func get_document(device_uid: int, file_uid: int) -> Dictionary:
	if not _can_device_see(device_uid, file_uid):  # 如果这台设备看不见这个文件（不存在、在别人的平板上、在没连着的盘里）
		return {}  # 我们什么都不交出去
	var entry := _entries[file_uid]  # 其他情况下，我们先找到这一项
	var definition := _get_definition(entry.def_id) as DocumentData  # 再按它的 def_id 找到定义；如果定义是软件不是文档，as 会得到 null
	if entry.kind != KIND_FILE or definition == null:  # 如果它不是文件，或者找不到文档的定义
		return {}  # 我们也什么都不交出去
	return {  # 最后照着定义抄一份交出去；软件拿到的是抄本，改了也碰不到后台
		"name": entry.name,  # 名字用实例上的（预置的文件就是定义里的名字翻译键；以后改名改的就是它）
		"extension": _extension_of(definition),  # 后缀从文档类型来，例如 ".mome"
		"content": definition.content if definition.read_only else entry.content,  # 文字：只读的用定义里的翻译键；可写的用这一份文件身上玩家写的字
		"read_only": definition.read_only,  # 是不是只读：只看定义，实例上不记（见 game-map file-system.md）
		"ink": PackedByteArray() if definition.read_only else entry.ink,  # 红笔层（PNG 图片的字节）：只读的剧情文档没有；玩家的备忘录交出它身上存的那一层，空的 = 没画过
	}


## 玩家在此电脑里双击一个文件时，平板系统调用这个功能：问这个文件用哪个软件打开，交回那个软件的 id（例如 MOME_APP）。
## 文档：交回定义里的"打开方式"（物品 ID 表的 打开方式 那一列）；玩家自己的备忘录指回底稿，所以也是思路本。
## 软件本身：交回它自己的 id（双击思路本就是打开思路本，用户 2026-11-27 定）。
## 这台设备看不见它、它不是文件、或者找不到定义，就交回空的 &""，平板系统就知道打不开。这台平板能不能用那个软件，第 11 步再问。
func get_open_with(device_uid: int, file_uid: int) -> StringName:
	if not _can_device_see(device_uid, file_uid):  # 如果这台设备看不见这个文件
		return &""  # 我们交回空的
	var entry := _entries[file_uid]  # 其他情况下，我们先找到这一项
	if entry.kind != KIND_FILE:  # 如果它不是文件（是文件夹或盘）
		return &""  # 也交回空的；文件夹由此电脑自己进去，不用软件打开
	return _open_with_of(_get_definition(entry.def_id))  # 再按它的定义回答：文档交回打开方式，软件交回它自己，找不到定义交回空的


## 这台平板要打开一个文件之前（平板系统在此电脑、桌面里双击文件时）调用这个功能：问这台平板现在能不能打开它。
## 先问用哪个软件打开（get_open_with()），再问这台平板现在能不能用那个软件（can_use_software()）；两样都行才能打开（第 11 步，用户 2026-11-25 定）。
func can_open_file(device_uid: int, file_uid: int) -> bool:
	var software_id := get_open_with(device_uid, file_uid)  # 首先问用哪个软件打开
	if software_id == &"":  # 如果说不出来（看不见、不是文件、找不到定义）
		return false  # 打不开
	return can_use_software(device_uid, software_id)  # 其他情况下，看这台平板能不能用那个软件


## can_open_file()、右键菜单决定要不要放"新建 ▸ 备忘录"时调用这个功能：问这台平板现在能不能用某个软件。我们只看"软件在哪"表，不去翻文件夹。
## 规矩（用户 2026-11-25 定，12-05 说明）：软件在平板自己的存储里 = 随时能用；在电脑桌的存储（基地电脑的盘）里 = 只有平板插在电脑桌上（电脑模式）时能用；
## 在 U 盘、光碟里 = 不能用（移动介质只能放文档、视频给人看），要先复制到平板或电脑桌里。同一个软件有几份都没关系，只要有一份在能用的地方就行。
func can_use_software(device_uid: int, software_id: StringName) -> bool:
	if not _mounted_drives.has(device_uid):  # 如果没有这台设备
		return false  # 不能用
	for drive_uid: int in _software_places.get(software_id, []):  # 我们把放着这个软件的盘一个一个拿出来
		if drive_uid == device_uid:  # 如果它就在这台平板自己的存储里
			return true  # 能用
		if _drive_types.get(drive_uid, "") == DRIVE_COMPUTER and _mounted_drives[device_uid].has(drive_uid):  # 如果它在电脑桌的存储里，而且这台平板正插在电脑桌上（那个盘连着它）
			return true  # 也能用
	return false  # 都看完了也没有能用的地方（没装、只在 U 盘里、平板拿下来了）


## 思路本里玩家点"保存"时会调用这个功能：把窗口里的文字存进这一份文件。交回 true 表示存好了。
## 这台设备看不见它、它不是文档、或者它是只读的，就什么都不改，交回 false（思路本的保存按钮对只读文档本来就是灰的，这里再挡一次）。
func save_document(device_uid: int, file_uid: int, text: String) -> bool:
	if not _can_device_see(device_uid, file_uid):  # 如果这台设备看不见这个文件
		return false  # 我们什么都不改，告诉调用的人"没存上"
	var entry := _entries[file_uid]  # 其他情况下，我们先找到这一项
	var definition := _get_definition(entry.def_id) as DocumentData  # 再按它的 def_id 找到文档的定义；不是文档就是 null
	if entry.kind != KIND_FILE or definition == null or definition.read_only:  # 如果它不是文件、不是文档、或者是只读的
		return false  # 我们什么都不改，告诉调用的人"没存上"
	entry.content = text  # 其他情况下，我们把玩家的字存进这一份文件；之后谁再 get_document() 拿到的就是这些字
	return true  # 最后告诉调用的人：存好了


## 思路本里玩家点"保存"时，存完文字以后调用这个功能：把红笔层（一张 PNG 图片的字节，空的 = 没画）存进这一份文件。交回 true 表示存好了。
## 和 save_document() 一样：看不见、不是文档、只读的，什么都不改，交回 false。
func save_ink(device_uid: int, file_uid: int, ink: PackedByteArray) -> bool:
	if not _can_device_see(device_uid, file_uid):  # 如果这台设备看不见这个文件
		return false  # 我们什么都不改
	var entry := _entries[file_uid]  # 其他情况下，我们先找到这一项
	var definition := _get_definition(entry.def_id) as DocumentData  # 再找到文档的定义；不是文档就是 null
	if entry.kind != KIND_FILE or definition == null or definition.read_only:  # 如果它不是文件、不是文档、或者是只读的
		return false  # 我们什么都不改
	entry.ink = ink  # 其他情况下，我们把这一层存进这一份文件；之后 get_document() 交出去的就是它
	return true  # 最后告诉调用的人：存好了


## 思路本里一份还没有文件的新备忘录第一次点"保存"时会调用这个功能（以后右键"新建"也会用它）：在某个文件夹里建一份新文档，交回它的编号。
## def_id 是它指回的定义（玩家的备忘录指回底稿 MOME_DOCUMENT_NEW）；base_name 是软件按玩家当时的语言起好的名字（例如"新建备忘录"），
## 我们原样存成文字，这个文件夹里已经有同名同后缀的就自动加 (2)、(3)……；text 是要存进去的字。
## 这台设备看不见这个文件夹、它不是文件夹、或者定义不是可写的文档，就什么都不建，交回 NO_PARENT（0）。
func create_document(device_uid: int, folder_uid: int, def_id: StringName, base_name: String, text: String) -> int:
	if not _can_hold_files(device_uid, folder_uid):  # 如果这台设备看不见这个文件夹，或者它里面不能放东西（是文件、在垃圾桶里）
		return NO_PARENT  # 我们什么都不建，告诉调用的人"没建成"
	var definition := _get_definition(def_id) as DocumentData  # 然后找到它要指回的文档定义；不是文档就是 null
	if definition == null or definition.read_only:  # 如果找不到，或者是只读的（玩家自己的文件必须能改）
		return NO_PARENT  # 我们也什么都不建
	var unique_name := _unique_name(folder_uid, base_name, _extension_of(definition))  # 再给它挑一个这个文件夹里没人用的名字，例如"新建备忘录 (2)"
	var uid := _add_entry(folder_uid, KIND_FILE, unique_name, def_id)  # 建出这一份文件：名字是文字（不是翻译键），def_id 指回定义，后缀和打开它的软件都从定义来
	_entries[uid].content = text  # 把玩家的字存进去；之后 get_document() 交出去的就是这些字
	entries_changed.emit(folder_uid)  # 再通知界面：这个文件夹里多了一份；正在显示它的此电脑窗口、桌面会重新列一次
	return uid  # 最后交回新编号；思路本记住它，下一次保存就直接 save_document() 存回这一份


## create_document()、create_folder()、粘贴、还原起名字时调用这个功能：交回一个在这个文件夹里没人用的名字。
## 名字 + 后缀都一样才算重名（"新建备忘录.mome"和一个叫"新建备忘录"的文件夹不算）。没重名就用原来的名字；重名就从 (2) 开始往上试，第一个没人用的就是它。
## translated 是界面翻好的字（翻译键 → 文字）：原来的名字是翻译键（例如思路本）又重名时，我们用翻好的字加编号，变成"思路本 (2)"，而不是"MOME_APP_NAME (2)"。
func _unique_name(folder_uid: int, base_name: String, extension: String, translated: Dictionary = {}) -> String:
	var taken: Dictionary[String, bool] = {}  # 首先准备一张"已经有人用的全名"表：名字 + 后缀 → true
	for item: Dictionary in get_entries_in(folder_uid):  # 我们把这个文件夹里的东西一项一项拿出来
		taken[item["name"] + item["extension"]] = true  # 把它的全名记进表里
	var candidate := base_name  # 先试原来的名字
	var number := FIRST_DUPLICATE_NUMBER  # 如果重名，下一个要试的编号是 2
	var numbered_base: String = translated.get(base_name, base_name)  # 要加编号时用的名字：原来的名字是翻译键时用翻好的字，否则就是它自己
	while taken.has(candidate + extension):  # 只要这个名字 + 后缀已经有人用了
		candidate = DUPLICATE_NAME_FORMAT % [numbered_base, number]  # 我们就换成"名字 (编号)"再试
		number += 1  # 编号往上加 1，留给下一次
	return candidate  # 最后交回第一个没人用的名字（不带后缀，后缀一直从定义来）


## get_folder_entries()、get_entries_in() 把一项交给界面之前调用这个功能：我们把它抄成普通的 Dictionary，再补上后缀。
## 键是 "uid"、"parent_uid"、"kind"、"name"、"def_id"、"extension"、"read_only"、"open_with"、"drive_type"、"protected"；盘、文件夹、软件的后缀是空的，文档的后缀从它的文档类型来。此电脑窗口把名字和后缀连起来显示，例如"介绍.mome"。
func _describe(entry: Entry) -> Dictionary:
	var result := entry.to_dict()  # 首先抄出这一项自己记着的五样东西
	var definition := _get_definition(entry.def_id)  # 然后找到它的定义（盘、文件夹没有定义，是 null）
	result["extension"] = _extension_of(definition)  # 补上后缀；没有定义（盘、文件夹）就是空的
	result["read_only"] = definition is DocumentData and definition.read_only  # 补上是不是只读：只有只读的剧情文档是 true；右键菜单拿它决定"重命名"变不变灰，此电脑拿它挑带锁的图标
	result["open_with"] = _open_with_of(definition)  # 补上用哪个软件打开（文档 = 打开方式，软件 = 它自己，盘和文件夹是空的）；此电脑、桌面拿它挑图标
	result["drive_type"] = _drive_types.get(entry.uid, "")  # 补上盘的种类（只有盘才有，其他是空的）；此电脑拿它分开电脑和 U 盘的图标
	result["protected"] = _is_protected(entry.uid)  # 补上是不是受保护的（系统文件夹 home、桌面、软件、new_file，或者系统自带的背包）；右键菜单拿它把"剪切""重命名""删除"变灰
	return result  # 最后交回去


## 剪切、改名、删除之前，和 _describe() 交出 "protected" 时调用这个功能：问这一项受不受保护（系统文件夹，或者系统自带软件的那一份）。
func _is_protected(uid: int) -> bool:
	return _system_folders.has(uid) or _system_files.has(uid)  # 两张记录里有一张记着它，就受保护


## _describe() 和 get_open_with() 调用这个功能：按一份定义回答用哪个软件打开它。文档交回定义里的打开方式；软件交回它自己的 id；其他（没有定义）交回空的。
func _open_with_of(definition: FileData) -> StringName:
	if definition is DocumentData:  # 如果它是一份文档
		return definition.open_with  # 交回定义里写的打开方式（物品 ID 表的 打开方式 那一列）
	if definition is SoftwareData:  # 如果它是一个软件
		return definition.id  # 交回它自己的 id：打开的就是它
	return &""  # 都不是：交回空的


## _describe() 和 get_document() 调用这个功能：交回一种文件的后缀。只有文档有后缀（从它的文档类型来，例如 ".mome"）；软件、没有定义的东西交回空字符串。
func _extension_of(definition: FileData) -> String:
	var document := definition as DocumentData  # 我们先看这份定义是不是文档；不是的话 document 是 null
	if document == null or document.document_type == null:  # 如果不是文档，或者这份文档没挂文档类型
		return ""  # 就没有后缀
	return document.document_type.extension  # 其他情况下，交回它文档类型上写的后缀


## 后台要知道一个文件"是哪种文件"时调用这个功能（_describe()、get_document() 用它）：按 def_id 找到它的定义 .tres，读出来交回；找不到交回 null。
## 我们到转换脚本写定义的那几个文件夹里，按"小写 ID + .tres"去找。读过一次就记在 _definitions 里，下次直接交出去。
func _get_definition(def_id: StringName) -> FileData:
	if def_id == &"":  # 如果这一项没有 def_id（盘、文件夹，以后玩家自己写的文件也没有）
		return null  # 它就没有定义
	if _definitions.has(def_id):  # 如果这种文件我们已经读过
		return _definitions[def_id]  # 直接交出记下的那份
	for folder in DEFINITION_FOLDERS:  # 其他情况下，我们把放定义的文件夹一个一个拿出来
		var path := folder + String(def_id).to_lower() + DEFINITION_EXTENSION  # 拼出它在这个文件夹里应该叫什么，例如 res://items/documents/mome_document_intro.tres
		if ResourceLoader.exists(path):  # 如果这个文件真的在
			_definitions[def_id] = load(path) as FileData  # 我们读进来，记下
			return _definitions[def_id]  # 交出去
	push_warning("FileService：找不到定义 %s（转换脚本生成了吗？）" % def_id)  # 哪儿都没找到：在输出面板里提醒一下，多半是表格改了但没重新跑转换脚本
	return null  # 交回 null，调用的人当作"没有定义"处理


## get_folder_entries()、get_document() 回答之前调用：我们判断这台设备能不能看见这一项。
## 我们顺着 parent_uid 一层一层往上找，找到它最上层的那个盘：这个盘是设备自己的存储，或者正连在这台设备上，就看得见。
func _can_device_see(device_uid: int, uid: int) -> bool:
	if not _mounted_drives.has(device_uid) or not _entries.has(uid):  # 如果没有这台设备，或者这个编号根本不存在
		return false  # 那就看不见
	var drive_uid := _drive_of(uid)  # 我们先找到它放在哪个盘上
	return drive_uid == device_uid or _mounted_drives[device_uid].has(drive_uid)  # 这个盘是平板自己的根目录，或者在它的挂载列表里，才看得见


## _can_device_see()、"软件在哪"表、删除时调用这个功能：顺着 parent_uid 一层一层往上找，交回这一项放在哪个盘上（盘自己就交回它自己）。
func _drive_of(uid: int) -> int:
	var top_uid := uid  # 我们先从这一项自己开始
	while _entries[top_uid].parent_uid != NO_PARENT:  # 只要它上面还有一层
		top_uid = _entries[top_uid].parent_uid  # 我们就往上走一层；走到底时 top_uid 就是它所在的那个盘
	return top_uid  # 交回这个盘


## 很多请求先调用这个功能：这一项是不是在垃圾桶里（它自己是垃圾桶、或者它上面某一层是垃圾桶）。垃圾桶里的东西不能改名、不能再删一次、不算"装着的软件"。
func _is_in_trash(uid: int) -> bool:
	var current := uid  # 我们先从这一项自己开始
	while current != NO_PARENT:  # 只要还没走到最上面
		if _entries[current].kind == KIND_TRASH:  # 如果这一层是垃圾桶
			return true  # 它就在垃圾桶里
		current = _entries[current].parent_uid  # 其他情况下往上走一层
	return false  # 走到最上面也没碰到垃圾桶


## get_entries_in()、垃圾桶、删除调用这个功能：交回直接放在某一项里面的东西（后台内部的 Entry，不交给外面）。
func _children_of(parent_uid: int) -> Array[Entry]:
	var result: Array[Entry] = []  # 我们先准备一个空列表
	for entry: Entry in _entries.values():  # 然后把所有的项一个一个拿出来看
		if entry.parent_uid == parent_uid:  # 如果它正好放在这一项里面
			result.append(entry)  # 放进结果
	return result  # 交回去；顺序就是建出来的顺序


## 新建、粘贴之前调用这个功能：问这台设备能不能往某一项里面放东西。要看得见、是文件夹或盘、而且不在垃圾桶里。
func _can_hold_files(device_uid: int, folder_uid: int) -> bool:
	if not _can_device_see(device_uid, folder_uid):  # 如果看不见它
		return false  # 不能放
	var kind := _entries[folder_uid].kind  # 再看它是哪一种
	return (kind == KIND_FOLDER or kind == KIND_DRIVE) and not _is_in_trash(folder_uid)  # 文件夹或盘、又不在垃圾桶里，才能放


## connect_drive() 检查"这个盘是不是已经连在别处"时调用：我们在每台设备的挂载列表里找它，交回连着它的那台设备；哪儿都没连就交回 NO_DEVICE。
func _find_device_of(drive_uid: int) -> int:
	for device_uid: int in _mounted_drives:  # 我们把每台设备一台一台拿出来看
		if _mounted_drives[device_uid].has(drive_uid):  # 如果这台设备的挂载列表里有这个盘
			return device_uid  # 它就连在这台设备上，交回这台设备
	return NO_DEVICE  # 所有设备都看完了也没找到，说明它哪儿都没连


## paste_clipboard() 调用这个功能：uid 这一项是不是就是 ancestor_uid，或者放在它里面（往上一层层找）。用来挡住"把文件夹放进它自己里面"。
func _is_inside(uid: int, ancestor_uid: int) -> bool:
	var current := uid  # 我们从这一项自己开始
	while current != NO_PARENT:  # 只要还没走到最上面
		if current == ancestor_uid:  # 如果这一层就是那个文件夹
			return true  # 它就在里面（或者就是它自己）
		current = _entries[current].parent_uid  # 其他情况下往上走一层
	return false  # 走到最上面也没碰到


## get_properties() 看文件夹时调用这个功能：交回文件夹里面所有文件加起来多大（单位 KB，一层层往里加）。
func _folder_size(uid: int) -> float:
	var total := 0.0  # 首先从 0 开始加
	for child in _children_of(uid):  # 我们把里面的东西一个一个拿出来
		if child.kind == KIND_FOLDER:  # 如果是文件夹
			total += _folder_size(child.uid)  # 加上它里面所有东西的大小
		else:  # 其他情况下（文件）
			var definition := _get_definition(child.def_id)  # 找到它的定义
			total += definition.storage_size if definition != null else 0.0  # 加上定义里写的大小
	return total  # 交回加起来的大小


## delete_to_trash() 调用这个功能：交回从盘往里走到某个文件夹，每一层文件夹的名字（不含盘自己）。例如 ["home", "FOLDER_DESKTOP", "资料"]。
func _path_names(folder_uid: int) -> Array[String]:
	var names: Array[String] = []  # 首先准备一个空列表
	var current := folder_uid  # 我们从这个文件夹自己开始
	while _entries[current].kind != KIND_DRIVE:  # 只要还没走到盘
		names.push_front(_entries[current].name)  # 把这一层的名字放到最前面（越往上的越靠前）
		current = _entries[current].parent_uid  # 再往上走一层
	return names  # 交回去；restore_from_trash() 以后照着它找回或重新建出这条路


## restore_from_trash() 发现原来的文件夹没了时调用这个功能：从这个盘开始，照着名字一层层往里找文件夹，哪一层没有就新建一个同名的，最后交回走到的那个文件夹。
## 已经在垃圾桶里的文件夹不算（get_entries_in() 本来就不列垃圾桶；被删的文件夹在垃圾桶里，不在原来的地方）。
func _rebuild_path(drive_uid: int, names: Array[String]) -> int:
	var current := drive_uid  # 我们从盘开始
	for folder_name in names:  # 把记下的名字一层一层拿出来
		var found := NO_PARENT  # 先当这一层还没找到
		for child in _children_of(current):  # 在现在这一层里一个一个找
			if child.kind == KIND_FOLDER and child.name == folder_name:  # 如果有一个同名的文件夹
				found = child.uid  # 就是它
				break  # 不用再找了
		if found == NO_PARENT:  # 如果这一层没有
			found = _add_entry(current, KIND_FOLDER, _unique_name(current, folder_name, ""))  # 我们新建一个同名的文件夹（万一有同名的文件，挑一个没人用的名字）
			entries_changed.emit(current)  # 通知界面：这里多了一个文件夹
		current = found  # 往里走一层
	return current  # 交回走到的那个文件夹：要还原的东西就放进这里


## 本脚本内部建新的一项时调用：我们发一个新编号，建好这一项，放进总表，再把编号交回去。
## 以后粘贴、新建文件夹都会经过这里，所以"发编号"只有这一个地方，编号不会重复（代码规则第 4 条）。
func _add_entry(parent_uid: int, kind: String, entry_name: String, def_id: StringName = &"") -> int:
	var entry := Entry.new(_next_uid, parent_uid, kind, entry_name, def_id)  # 我们首先用下一个空着的编号建出这一项
	_entries[entry.uid] = entry  # 然后把它放进总表，以后按编号就能找到它
	_next_uid += 1  # 再把"下一个编号"往后挪一位，留给下一项
	return entry.uid  # 最后把这一项的编号交回去，调用的人可以拿它当别的项的父级


## create_tablet()、_build_preset_data()、create_removable_drive() 建一个盘时调用这个功能：建出这个盘，记下它是哪一种；平板和电脑的盘再在里面建一个垃圾桶。交回盘的编号。
func _add_drive(label: String, drive_type: String) -> int:
	var drive_uid := _add_entry(NO_PARENT, KIND_DRIVE, label)  # 首先建出这个盘：它在最上层，卷标是 label
	_drive_types[drive_uid] = drive_type  # 然后记下它是哪一种；删除、能不能用软件都要看它
	if drive_type != DRIVE_REMOVABLE:  # 如果它不是移动设备（是平板或电脑）
		_trash_uids[drive_uid] = _add_entry(drive_uid, KIND_TRASH, TRASH_FOLDER_NAME)  # 我们在它里面建一个垃圾桶，并记下编号；删除的东西先放进这里
	return drive_uid  # 最后交回盘的编号


## paste_clipboard() 粘贴剪切来的东西时调用这个功能：把一项挪到另一个文件夹（本来就在那里就不动），重名加 (2)。文件夹里面的东西跟着它一起走（它们的 parent_uid 指着它，不用改）。
func _move_entry(uid: int, target_uid: int, translated: Dictionary) -> void:
	var entry := _entries[uid]  # 首先找到这一项
	if entry.parent_uid == target_uid:  # 如果它本来就在这个文件夹里
		return  # 我们什么都不做（像 Windows）
	var old_parent := entry.parent_uid  # 记下它原来在哪
	entry.name = _unique_name(target_uid, entry.name, _extension_of(_get_definition(entry.def_id)), translated)  # 然后在目标文件夹里挑一个没人用的名字
	entry.parent_uid = target_uid  # 把它挪过去
	entries_changed.emit(old_parent)  # 通知界面：原来的文件夹里少了一个
	entries_changed.emit(target_uid)  # 也通知：目标文件夹里多了一个


## paste_clipboard() 粘贴复制来的东西时调用这个功能：在目标文件夹里复制一份，交回副本的编号（复制不成交回 NO_PARENT）。
## 可写的文档：副本指回同一份底稿，字和红笔层都抄过去。只读的剧情文档：副本可以改，改指可写底稿（WRITABLE_TEMPLATES），名字和文字用 translated 里翻好的字，没有红笔层。
## 软件：照样复制一份（软件可以有好几份，用户 2026-12-05 定）。文件夹：建一个同名的新文件夹，再把里面的东西一样一样复制进去（一层层往里）。
func _copy_entry(uid: int, target_uid: int, translated: Dictionary) -> int:
	var entry := _entries[uid]  # 首先找到被复制的这一项
	if entry.kind == KIND_FOLDER:  # 如果它是一个文件夹
		var folder_name: String = translated.get(entry.name, entry.name)  # 新文件夹的名字：原来是翻译键（例如系统的"桌面"）就换成这个玩家看到的字，像只读文档的副本一样
		var folder_copy := _add_entry(target_uid, KIND_FOLDER, _unique_name(target_uid, folder_name, "", translated))  # 我们在目标里建一个新文件夹：名字挑一个没人用的（复制出来的是普通文件夹，不是系统文件夹）
		for child in _children_of(uid):  # 然后把原来文件夹里的东西一个一个拿出来
			_copy_entry(child.uid, folder_copy, translated)  # 复制进新文件夹（里面还有文件夹的，会一层层往里复制）
		entries_changed.emit(target_uid)  # 通知界面：目标文件夹里多了一个
		return folder_copy  # 交回新文件夹的编号
	var definition := _get_definition(entry.def_id)  # 和它的定义
	var def_id := entry.def_id  # 副本指回哪个定义：先当它和原件一样
	var base_name := entry.name  # 副本的名字：先当它和原件一样
	var content := entry.content  # 副本的文字：先抄原件身上的
	var ink := entry.ink  # 副本的红笔层：先抄原件身上的
	var document := definition as DocumentData  # 看它是不是文档
	if document != null and document.read_only:  # 如果原件是只读的剧情文档
		def_id = WRITABLE_TEMPLATES.get(_extension_of(document), &"")  # 副本改指这种文档的可写底稿
		if def_id == &"":  # 如果这种文档还没有可写底稿
			return NO_PARENT  # 我们不复制
		base_name = translated.get(entry.name, entry.name)  # 名字换成这个玩家看到的那种语言的字
		content = translated.get(document.content, document.content)  # 文字也换成这个玩家看到的那种语言的字（以后换语言，副本不跟着变）
		ink = PackedByteArray()  # 剧情文档没有红笔层
	var copy_uid := _add_entry(target_uid, KIND_FILE, _unique_name(target_uid, base_name, _extension_of(_get_definition(def_id)), translated), def_id)  # 然后建出副本：名字挑一个没人用的
	_entries[copy_uid].content = content  # 把文字放进副本
	_entries[copy_uid].ink = ink  # 把红笔层放进副本
	entries_changed.emit(target_uid)  # 通知界面：目标文件夹里多了一个
	return copy_uid  # 最后交回副本的编号


## 每做完一次会挪动、增加、删除东西的文件操作（粘贴、删除、永久删除、还原、预装）以后调用这个功能：我们把后台里所有东西数一遍，重新记下每个软件放在哪些盘上。
## 只要一个盘上有一份不在垃圾桶里的，就记下这个盘；同一个软件有几份都行（用户 2026-12-05 定："只要有就给用"）。
## 每次都从头数，所以删掉其中一份、另一份还在时，表里照样有这个盘（不会只盯着当初记下的那一份）。本机实测一万项数一遍约 4 毫秒，只在操作后数一次，不是每帧。
func _record_all_software_places() -> void:
	_software_places.clear()  # 首先把旧的表整张清掉
	for entry: Entry in _entries.values():  # 然后把所有的项一个一个拿出来看
		if entry.kind != KIND_FILE or not (_get_definition(entry.def_id) is SoftwareData):  # 如果它不是软件
			continue  # 跳过
		if _is_in_trash(entry.uid):  # 如果它在垃圾桶里（或者在垃圾桶里的文件夹里）
			continue  # 也跳过：删掉的软件不能用
		var places: Array = _software_places.get_or_add(entry.def_id, [])  # 拿出这个软件那一行（还没有就先放一行空的）
		var drive_uid := _drive_of(entry.uid)  # 找到这一份放在哪个盘上
		if not places.has(drive_uid):  # 如果这个盘还没记过
			places.append(drive_uid)  # 就记下来；之后 can_use_software() 按它回答


## delete_forever() 调用这个功能：把一项从后台里拿掉（如果是文件夹，里面的东西也一起拿掉）。
## 只有这里会真的删记录；剪贴板里还记着它的编号也没关系，粘贴时会跳过已经没了的。
func _remove_entry(uid: int) -> void:
	for child in _children_of(uid):  # 首先把放在它里面的东西一个一个拿出来
		_remove_entry(child.uid)  # 先删掉它们（里面还有东西的，会一层层往里删）
	_entries.erase(uid)  # 然后把它自己从总表里拿掉


## 预置内容要放一个文件时调用这个功能（以后安装软件、把世界里捡到的文档存进平板也会用它）：按 def_id 在某个文件夹里放一份这种文件，交回它的编号。
## 文件的名字抄定义里的 display_name（翻译键）；找不到定义就什么都不放，交回 NO_PARENT。
func _add_file(parent_uid: int, def_id: StringName) -> int:
	var definition := _get_definition(def_id)  # 首先找到这种文件的定义
	if definition == null:  # 如果找不到（表格改了没重新跑转换脚本，_get_definition() 已经在输出面板里提醒过）
		return NO_PARENT  # 我们什么都不放
	var uid := _add_entry(parent_uid, KIND_FILE, definition.display_name, def_id)  # 其他情况下，我们建一个文件实例：名字用定义里的翻译键，def_id 让后台以后能找回它的定义
	var document := definition as DocumentData  # 再看它是不是文档；不是的话 document 是 null
	if document != null and not document.read_only:  # 如果它是可写的文档（比如"新建备忘录"底稿）
		_entries[uid].content = document.content  # 我们把定义里的文字抄到这一份文件身上当作开头；以后玩家保存改的就是这一份，不碰定义
	if definition is SoftwareData:  # 如果放进去的是一个软件（预装、以后安装）
		_record_all_software_places()  # 我们把所有软件在哪重新数一遍；之后 can_use_software() 就知道这台平板能用它了
	return uid  # 最后交回新编号


## _ready() 调用一次：我们建出开局的预置内容。以后有了存档，这里改成从存档读。
func _build_preset_data() -> void:
	_test_tablet_uid = create_tablet()  # 首先建一台测试平板（根目录、home、桌面、软件），记下它的编号，此电脑窗口暂时靠 get_test_tablet_uid() 拿到它
	for def_id in PRESET_SOFTWARE:  # 然后我们把要预装的软件一个一个拿出来
		_add_file(get_software_uid(_test_tablet_uid), def_id)  # 放进测试平板的"软件"文件夹；此电脑里打开 home / 软件 就能看到"思路本"
	for def_id in PRESET_DESKTOP_FILES:  # 再把要放在桌面上的文件一个一个拿出来
		_add_file(get_desktop_uid(_test_tablet_uid), def_id)  # 放进测试平板的桌面文件夹；此电脑里打开 home / 桌面 就能看到"介绍.mome"
	_computer_drive_uid = _add_drive(COMPUTER_DRIVE_LABEL, DRIVE_COMPUTER)  # 最后建基地电脑的盘（连同它的垃圾桶），卷标是"基地电脑"，并记下编号；它一直在电脑里，但还没连到任何平板上，所以平板的根目录里一开始看不见它



# ============================================================
# 功能函数：存档（作业 10 brief 第 3 节）
# ============================================================
## 宿主 GameFlow 在存档时刻调用这个功能：交回要存进 tablet_files.json 的内容（brief 3.1 的"存"），全是普通数据。
## 用编号当键的表写成 [[键, 值], …] 的数组：JSON 会把数字键变成文字，写成数组读回来就不用猜。红笔层的 PNG 字节转成 Base64 文字（brief 3.2）。
## 不存：定义缓存、"软件在哪"表（读完重算）、剪贴板（brief 3.1，用户 2026-12-20 定）。
func to_save_data() -> Dictionary:
	var entries: Array = []  # 首先我们准备一个空列表，放每一项的抄本
	for entry: Entry in _entries.values():  # 我们一项项看
		var ink_text := ""  # 红笔层先当作没画过
		if not entry.ink.is_empty():  # 如果玩家画过，
			ink_text = Marshalls.raw_to_base64(entry.ink)  # 我们把 PNG 字节转成文字，JSON 才装得下
		entries.append({  # 然后把这一项抄成普通数据放进列表
			"uid": entry.uid, "parent_uid": entry.parent_uid, "kind": entry.kind, "name": entry.name,
			"def_id": String(entry.def_id), "content": entry.content, "ink": ink_text,
			"trash_from": entry.trash_from, "trash_from_path": Array(entry.trash_from_path),
		})
	return {  # 最后把各张表一起交给 GameFlow；它再加上版本号和存档编号，写进 tablet_files.json
		"next_uid": _next_uid,  # 下一个编号，读回来以后新建的项才不会撞旧号
		"entries": entries,  # 每一项
		"mounted_drives": _to_pairs(_mounted_drives),  # 每台设备连着哪些盘
		"desktop_uids": _to_pairs(_desktop_uids),  # 每台设备的桌面
		"software_uids": _to_pairs(_software_uids),  # 每台设备的软件文件夹
		"new_file_uids": _to_pairs(_new_file_uids),  # 每台设备的 new_file 文件夹
		"computer_drive_uid": _computer_drive_uid,  # 基地电脑的盘
		"drive_types": _to_pairs(_drive_types),  # 每个盘是哪一种
		"trash_uids": _to_pairs(_trash_uids),  # 每个盘的垃圾桶
		"system_folders": _system_folders.keys(),  # 不能动的系统文件夹
		"system_files": _system_files.keys(),  # 不能动的系统自带软件
		"test_tablet_uid": _test_tablet_uid,  # 临时：测试平板是哪一台
	}


## 宿主 GameFlow 读到一份版本对的 tablet_files.json 以后调用这个功能（brief 3.4 第 5、6 步）：
## 先把整份数据检查一遍，全都建在临时变量里，后台的真数据一点都不动；全部通过才一次换进来，然后重算"软件在哪"表。交回空字符串表示换好了。
## 有一条不过就什么都不换，交回 SAVE_BAD。定义找不到的文件不算坏（用户 2026-12-20 定）：照常读进来，_get_definition() 会在输出面板提醒。
func load_save_data(data: Dictionary) -> String:
	var built := _check_save_data(data)  # 首先检查整份数据，建出一套临时的表
	if built.is_empty():  # 如果有一条不过，
		return SAVE_BAD  # 我们什么都不换，告诉 GameFlow 这份是坏的
	_entries = built["entries"]  # 其他情况下我们一次换进来：每一项
	_next_uid = built["next_uid"]  # 下一个编号
	_mounted_drives = built["mounted_drives"]  # 挂载列表
	_desktop_uids = built["desktop_uids"]  # 桌面
	_software_uids = built["software_uids"]  # 软件文件夹
	_new_file_uids = built["new_file_uids"]  # new_file 文件夹
	_computer_drive_uid = built["computer_drive_uid"]  # 基地电脑的盘
	_drive_types = built["drive_types"]  # 盘的种类
	_trash_uids = built["trash_uids"]  # 垃圾桶
	_system_folders = built["system_folders"]  # 系统文件夹
	_system_files = built["system_files"]  # 系统自带软件
	_test_tablet_uid = built["test_tablet_uid"]  # 测试平板
	_clipboards.clear()  # 剪贴板不存档：读档以后是空的，像关过机
	_record_all_software_places()  # 最后重算"软件在哪"表；之后 can_use_software() 照它回答
	return ""  # 告诉 GameFlow 换好了


## load_save_data() 调用：检查整份数据（brief 3.4 第 5 步），全部通过就交回建好的临时表，有一条不过就交回空字典。
func _check_save_data(data: Dictionary) -> Dictionary:
	var raw_entries: Variant = data.get("entries")  # 首先拿出每一项
	var next_uid: Variant = ItemCodec.as_int(data.get("next_uid"))  # 和下一个编号（JSON 里是小数，我们变回整数）
	if not raw_entries is Array or next_uid == null:  # 如果缺了，或者类型不对，
		return {}  # 这份是坏的
	var entries: Dictionary[int, Entry] = {}  # 我们在临时的总表里建出每一项
	for raw: Variant in raw_entries:  # 一项项看
		var entry := _check_entry(raw)  # 检查这一项、建出来
		if entry == null or entries.has(entry.uid):  # 如果它坏了，或者编号和前面的重复，
			return {}  # 这份是坏的
		entries[entry.uid] = entry  # 放进临时总表
	for entry: Entry in entries.values():  # 然后看每一项放在哪里
		if (entry.kind == KIND_DRIVE) != (entry.parent_uid == NO_PARENT):  # 只有盘放在最上层，别的都要有上级
			return {}
		if entry.parent_uid != NO_PARENT and not entries.has(entry.parent_uid):  # 上级要真的存在
			return {}
		if not _reaches_drive(entry, entries):  # 顺着上级往上走不能绕圈，最后要走到一个盘
			return {}
		if entry.uid >= next_uid:  # 下一个编号要比所有编号都大，新号才不会撞旧号
			return {}
	var drive_types: Variant = _check_pairs(data.get("drive_types"), entries, "")  # 然后看盘的种类：键是盘，值是种类文字
	if drive_types == null:  # 如果这张表坏了，
		return {}
	for uid: int in drive_types:  # 盘的种类只能是三种之一
		if not drive_types[uid] in [DRIVE_TABLET, DRIVE_COMPUTER, DRIVE_REMOVABLE]:
			return {}
	for entry: Entry in entries.values():  # 而且每个盘都要有种类
		if entry.kind == KIND_DRIVE and not drive_types.has(entry.uid):
			return {}
	var mounted: Variant = _check_pairs(data.get("mounted_drives"), entries, "drives")  # 挂载列表：值是一串盘的编号
	var desktops: Variant = _check_pairs(data.get("desktop_uids"), entries, KIND_FOLDER)  # 桌面：值是文件夹
	var software: Variant = _check_pairs(data.get("software_uids"), entries, KIND_FOLDER)  # 软件文件夹
	var new_files: Variant = _check_pairs(data.get("new_file_uids"), entries, KIND_FOLDER)  # new_file 文件夹
	var trashes: Variant = _check_pairs(data.get("trash_uids"), entries, KIND_TRASH)  # 每个盘的垃圾桶
	if mounted == null or desktops == null or software == null or new_files == null or trashes == null:  # 有一张坏了，
		return {}
	for table: Dictionary in [mounted, desktops, software, new_files]:  # 这几张表的键都要是平板
		for device: int in table:
			if drive_types[device] != DRIVE_TABLET:
				return {}
	var system_folders: Variant = _check_uid_set(data.get("system_folders"), entries, KIND_FOLDER)  # 系统文件夹都要是文件夹
	var system_files: Variant = _check_uid_set(data.get("system_files"), entries, KIND_FILE)  # 系统自带软件都要是文件
	var computer_drive: Variant = ItemCodec.as_int(data.get("computer_drive_uid"))  # 基地电脑的盘
	var test_tablet: Variant = ItemCodec.as_int(data.get("test_tablet_uid"))  # 测试平板
	if system_folders == null or system_files == null or computer_drive == null or test_tablet == null:  # 有一样坏了，
		return {}
	if computer_drive != NO_PARENT and drive_types.get(computer_drive, "") != DRIVE_COMPUTER:  # 电脑盘要是电脑那种盘
		return {}
	if test_tablet != NO_DEVICE and drive_types.get(test_tablet, "") != DRIVE_TABLET:  # 测试平板要是平板那种盘
		return {}
	return {  # 全部通过：交回这套临时表，load_save_data() 一次换进去
		"entries": entries, "next_uid": next_uid, "mounted_drives": mounted, "desktop_uids": desktops,
		"software_uids": software, "new_file_uids": new_files, "computer_drive_uid": computer_drive,
		"drive_types": drive_types, "trash_uids": trashes, "system_folders": system_folders,
		"system_files": system_files, "test_tablet_uid": test_tablet,
	}


## _check_save_data() 调用：检查存档里的一项，对了就建出一个 Entry 交回，不对交回 null。
func _check_entry(raw: Variant) -> Entry:
	if not raw is Dictionary:  # 一项要是一个字典
		return null
	var uid: Variant = ItemCodec.as_int(raw.get("uid"))  # 编号
	var parent: Variant = ItemCodec.as_int(raw.get("parent_uid"))  # 上级
	var trash_from: Variant = ItemCodec.as_int(raw.get("trash_from"))  # 删除前在哪个文件夹
	var kind: Variant = raw.get("kind")  # 种类
	var entry_name: Variant = raw.get("name")  # 名字
	var def_id: Variant = raw.get("def_id")  # 是哪种文件
	var content: Variant = raw.get("content")  # 玩家写的字
	var ink_text: Variant = raw.get("ink")  # 红笔层的文字
	var path: Variant = raw.get("trash_from_path")  # 删除前的路径
	if uid == null or uid < FIRST_UID or parent == null or parent < NO_PARENT or trash_from == null:  # 编号要是 1 以上的整数，上级是 0 以上的整数
		return null
	if not kind in [KIND_DRIVE, KIND_FOLDER, KIND_FILE, KIND_TRASH]:  # 种类只能是四种之一
		return null
	if not entry_name is String or not def_id is String or not content is String or not ink_text is String or not path is Array:  # 文字字段要是文字，路径要是列表
		return null
	if (kind == KIND_FILE) == (def_id == ""):  # 只有文件有 def_id，而且文件一定有
		return null
	var trash_path: Array[String] = []  # 我们把删除前的路径抄成文字列表
	for part: Variant in path:  # 一层层看
		if not part is String:  # 每一层都要是文字
			return null
		trash_path.append(part)
	var ink := PackedByteArray()  # 红笔层先当作没画过
	if ink_text != "":  # 如果存档里有红笔层，
		ink = Marshalls.base64_to_raw(ink_text)  # 我们把文字解回字节
		if ink.size() < INK_PNG_SIGNATURE.size() or Array(ink.slice(0, INK_PNG_SIGNATURE.size())) != INK_PNG_SIGNATURE:  # 解不出来，或者不是 PNG 开头，
			return null  # 红笔层解不开 = 这份坏了（brief 3.4）
	var entry := Entry.new(uid, parent, kind, entry_name, StringName(def_id))  # 都对了：建出这一项
	entry.content = content  # 填上玩家写的字
	entry.ink = ink  # 填上红笔层
	entry.trash_from = trash_from  # 填上删除前在哪
	entry.trash_from_path = trash_path  # 填上删除前的路径
	return entry  # 交给 _check_save_data() 放进临时总表


## _check_save_data() 调用：顺着 parent_uid 往上走，不绕圈、最后走到一个盘就交回 true。
func _reaches_drive(entry: Entry, entries: Dictionary[int, Entry]) -> bool:
	var seen := {}  # 我们记下走过的编号
	var current := entry  # 从这一项开始
	while current.kind != KIND_DRIVE:  # 还没走到盘，就一直往上
		if seen.has(current.uid):  # 如果又回到走过的地方，
			return false  # 绕圈了
		seen[current.uid] = true  # 记下这里走过了
		if not entries.has(current.parent_uid):  # 上级不在，
			return false  # 走不到盘
		current = entries[current.parent_uid]  # 往上走一层
	return true  # 走到了盘


## _check_save_data() 调用：检查一张写成 [[键, 值], …] 的表，键都要是盘（设备编号也是它根目录那个盘的编号）。
## value_kind 是值应该是什么："" = 盘的种类文字；"drives" = 一串盘的编号；其他 = 那一种项的编号。对了交回建好的带类型字典，不对交回 null。
func _check_pairs(raw: Variant, entries: Dictionary[int, Entry], value_kind: String) -> Variant:
	if not raw is Array:  # 这张表要是一个列表
		return null
	var table := {}  # 我们先建一张普通字典
	for pair: Variant in raw:  # 一对对看
		if not pair is Array or pair.size() != 2:  # 每一对要正好两样
			return null
		var key: Variant = ItemCodec.as_int(pair[0])  # 键变回整数
		if key == null or not entries.has(key) or entries[key].kind != KIND_DRIVE or table.has(key):  # 键要是存在的盘，而且不重复
			return null
		var value: Variant = _check_pair_value(pair[1], entries, value_kind)  # 检查值
		if value == null:  # 值不对，
			return null
		table[key] = value  # 放进去
	return _typed_table(table, value_kind)  # 最后换成后台变量用的那种带类型的字典


## _check_pairs() 调用：检查一对里的值，对了交回整理好的值，不对交回 null。value_kind 的意思同 _check_pairs()。
func _check_pair_value(value: Variant, entries: Dictionary[int, Entry], value_kind: String) -> Variant:
	if value_kind == "":  # 如果值应该是文字，
		return value if value is String else null  # 是文字就原样交回
	if value_kind == "drives":  # 如果值应该是一串盘，
		if not value is Array:  # 要是列表
			return null
		var drives: Array = []  # 我们一个个变回整数
		for raw_drive: Variant in value:
			var drive: Variant = ItemCodec.as_int(raw_drive)  # 变回整数
			if drive == null or not entries.has(drive) or entries[drive].kind != KIND_DRIVE:  # 每个都要是存在的盘
				return null
			drives.append(drive)
		return drives  # 交回这一串
	var uid: Variant = ItemCodec.as_int(value)  # 其他情况下值是某一种项的编号
	if uid == null or not entries.has(uid) or entries[uid].kind != value_kind:  # 要存在、种类对
		return null
	return uid


## _check_pairs() 调用：把检查好的普通字典换成后台变量用的那种带类型的字典，load_save_data() 才能直接换进去。
func _typed_table(table: Dictionary, value_kind: String) -> Variant:
	if value_kind == "":  # 值是文字的表（盘的种类）
		var strings: Dictionary[int, String] = {}
		strings.assign(table)  # 抄进带类型的字典
		return strings
	if value_kind == "drives":  # 值是一串盘的表（挂载列表）
		var arrays: Dictionary[int, Array] = {}
		arrays.assign(table)
		return arrays
	var ints: Dictionary[int, int] = {}  # 其他的表值都是编号
	ints.assign(table)
	return ints


## _check_save_data() 调用：检查一串编号（系统文件夹、系统软件），每个都要是 kind 那种项。对了交回 {编号: true}，不对交回 null。
func _check_uid_set(raw: Variant, entries: Dictionary[int, Entry], kind: String) -> Variant:
	if not raw is Array:  # 要是一个列表
		return null
	var result: Dictionary[int, bool] = {}  # 我们建出 {编号: true}
	for raw_uid: Variant in raw:  # 一个个看
		var uid: Variant = ItemCodec.as_int(raw_uid)  # 变回整数
		if uid == null or not entries.has(uid) or entries[uid].kind != kind:  # 要存在、种类对
			return null
		result[uid] = true  # 记进去
	return result


## to_save_data() 调用：把一张用编号当键的表写成 [[键, 值], …]，JSON 读回来不会把键变成文字。
func _to_pairs(table: Dictionary) -> Array:
	var pairs: Array = []  # 我们准备一个空列表
	for key: Variant in table:  # 每一个键
		pairs.append([key, table[key]])  # 和它的值放成一对
	return pairs
