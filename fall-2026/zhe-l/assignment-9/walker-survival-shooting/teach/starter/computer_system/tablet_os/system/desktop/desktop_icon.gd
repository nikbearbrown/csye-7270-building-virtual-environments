# ============================================================
# 类声明：类名、继承自谁、整个脚本是做什么的
# ============================================================
class_name DesktopIcon  # 我们给这个脚本起名 DesktopIcon，这样平板系统可以把它当类型使用
extends VBoxContainer  # 桌面图标的外壳是一个 VBoxContainer（上面图片、下面名字），所以我们的脚本也从它继承
## 桌面图标：桌面上的一个图标，上面一张图，下面一行名字。
## 它只负责"显示"和"告诉别人它被双击了"，自己不知道双击以后要打开什么；打开什么由平板系统决定。
## 所以同一个场景可以用来做"此电脑"、垃圾桶、桌面上的文件夹和文件等所有桌面图标。
## 右键它时它也只喊"我被右键了"（context_requested），右键菜单由平板系统打开。

# ============================================================
# 信号：告诉别人"已经发生了什么"
# ============================================================
signal activated  # 玩家双击了这个图标；平板系统听到后决定打开哪个软件
signal context_requested(at_position: Vector2)  # 玩家右键了这个图标，参数是鼠标在平板画面上的位置；平板系统听到后在那里打开右键菜单

# ============================================================
# 导出变量（@export）：显示在检查器里、每个图标可以各自填的东西
# ============================================================
@export var icon_texture: Texture2D  # 这个图标显示的图片；在桌面上放图标时，在检查器里拖一张图进来
@export var name_key: String  # 这个图标下面的名字：填翻译表里的键（比如 UI_THIS_PC），Godot 会按当前语言显示成文字

# ============================================================
# 节点引用（@onready）：场景里会用到的子节点
# ============================================================
@onready var _icon: TextureRect = $Icon  # 上面那张图
@onready var _name_label: Label = $NameLabel  # 下面那行名字

# ============================================================
# 引擎回调：Godot 在特定时机自动调用的函数（相当于程序入口，GDScript 没有 main）
# ============================================================
## Godot 在图标和它的子节点都准备好以后调用一次：我们把检查器里填的图片和名字放到子节点上，玩家就看到了。
func _ready() -> void:
	_icon.texture = icon_texture  # 首先把这个图标自己的图片交给上面的 Icon 显示
	_name_label.text = name_key  # 然后把名字的键交给 NameLabel；Label 会自己去翻译表里找当前语言的文字


## 桌面要显示一个文件或文件夹时，平板系统在把图标放进桌面以后调用这个功能：换上这张图和这个名字。
## 名字是已经翻译好的文字（玩家起的名字本来就不用翻译），所以我们让名字那一行不再自己查翻译表。
func show_entry(texture: Texture2D, display_name: String) -> void:
	_icon.texture = texture  # 首先换上图
	_name_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED  # 然后让名字不再自动翻译
	_name_label.text = display_name  # 最后写上名字，例如"介绍.mome"


## 平板系统要换图（例如垃圾桶从空的变成有东西）时调用这个功能：只换上面那张图，名字不动。
func set_icon_texture(texture: Texture2D) -> void:
	_icon.texture = texture  # 我们换上新图


## 鼠标在图标范围里按键、移动时，Godot 调用这个函数：我们关心"左键双击"（发出 activated）和"右键按下"（发出 context_requested）。
func _gui_input(event: InputEvent) -> void:
	var mouse_button := event as InputEventMouseButton  # 我们先看看这次是不是鼠标按键；不是的话这里得到 null
	if mouse_button == null:  # 如果不是鼠标按键（比如只是鼠标移动）
		return  # 我们什么都不做
	if mouse_button.button_index == MOUSE_BUTTON_LEFT and mouse_button.pressed and mouse_button.double_click:  # 如果是左键、是按下、而且是双击
		accept_event()  # 我们说"这个点击我们处理了"，免得它再传给后面的桌面
		activated.emit()  # 然后告诉平板系统：玩家双击了我；平板系统收到后会打开对应的软件
	elif mouse_button.button_index == MOUSE_BUTTON_RIGHT and mouse_button.pressed:  # 如果是右键按下
		accept_event()  # 我们说"这个点击我们处理了"，免得桌面空白处也打开一次菜单
		context_requested.emit(mouse_button.global_position)  # 然后告诉平板系统：玩家右键了我，鼠标在这里
