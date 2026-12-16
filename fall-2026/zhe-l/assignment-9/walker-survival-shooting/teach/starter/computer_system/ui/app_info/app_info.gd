# ============================================================
# 类声明：类名、继承自谁、整个脚本是做什么的
# ============================================================
class_name AppInfo  # 我们给它起名 AppInfo：每个软件文件夹里的"软件说明"都是它
extends Resource  # 它是一份数据（存成 .tres），不放进场景树
## 软件说明（用户 2026-11-25 定）：每个软件的文件夹里放一份，说清楚"我是哪个软件、我的图标、我管的文档用什么图标、我能新建哪种文档"。
## 平板系统读它，交给此电脑和桌面：它们按它给软件和文档挑图标，右键"新建 ▸"按它列出能新建的文档。
## 表格（物品 ID 表）里不记图标，所以图标写在这里；软件和文档的名字、数字还是以表格为准。

# ============================================================
# 导出变量（@export）：显示在检查器里、会存进 .tres 的数据
# ============================================================
@export var software_id: StringName = &""  # 这是哪个软件：物品 ID 表里的软件 ID，例如 MOME_APP
@export var app_icon: Texture2D  # 软件自己的图标：此电脑、桌面上显示这个软件时用它
@export var document_icon: Texture2D  # 这个软件管的文档（可以改的）用的图标，例如普通的备忘录
@export var read_only_document_icon: Texture2D  # 这个软件管的只读文档用的图标，例如带锁的剧情备忘录
@export var new_document_def_id: StringName = &""  # 右键"新建 ▸"新建这种文档时用哪份底稿（物品 ID 表里的文档 ID）；空的 = 这个软件不出现在"新建 ▸"里
@export var new_document_menu_key: String = ""  # "新建 ▸"里这一项写什么：翻译键，用文档类型的名字，例如 DOCUMENT_TYPE_MOME_NAME（备忘录）

# ============================================================
# 功能函数：给别人调用的函数
# ============================================================
## 此电脑窗口和桌面要给一个文件挑图标时调用这个功能：在软件说明名单里找它的图标。找不到交回 null，由调用的人用自己的通用图标。
## 是某个软件本身，用那个软件的图标；是某个软件管的文档（由它打开），用文档的图标，只读的用带锁的那张（用户 2026-11-25 定：每份文件不单独记图标）。
static func find_icon(entry: Dictionary, app_infos: Array) -> Texture2D:
	for info: AppInfo in app_infos:  # 我们把软件说明一份一份拿出来
		if entry.get("def_id", &"") == info.software_id and info.app_icon != null:  # 如果这个文件就是这个软件本身，而且说明里有软件图标
			return info.app_icon  # 交回软件图标
		if entry.get("open_with", &"") == info.software_id:  # 如果这个文件由这个软件打开（它管的文档）
			var icon: Texture2D = info.read_only_document_icon if entry.get("read_only", false) else info.document_icon  # 只读的拿带锁的那张，可写的拿普通那张
			if icon != null:  # 如果说明里有这张图
				return icon  # 交回它
	return null  # 都没找到：交回 null
