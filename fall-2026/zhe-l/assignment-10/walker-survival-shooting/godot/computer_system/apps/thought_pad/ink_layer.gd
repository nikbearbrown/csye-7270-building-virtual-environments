# ============================================================
# 类声明：类名、继承自谁、整个脚本是做什么的
# ============================================================
class_name InkLayer  # 我们给它起名 InkLayer：思路本里盖在文字上面的那一层红笔
extends Control  # 它是一块透明的画布，铺在文字框上面
## 思路本的红笔层（memo.md 第 13–16 步，用户 2026-11-25 定）：只有红色一种颜色，单独一层画在文字上面，用来强调标记。
## 它是一张透明图片（用户 2026-11-25 定的技术打算）：画 = 把经过的像素涂红，擦 = 把经过的像素变回透明（像真橡皮，只擦经过的那一小段），清屏 = 整张图扔掉。
## 没有撤销（用户 2026-12-07 定：不要撤销，换成清屏）。
## 图片按"整篇文档"的位置记：文字框往下滚，红笔跟着一起往上走（像纸上的批注）；改了字以后，红笔不跟着字移动，要玩家自己重新画。
## 它自己不保存：窗口点"保存"时用 get_ink() 拿走一份 PNG 图片的字节，交给数据入口存起来；打开文件时用 load_ink() 放回来。

# ============================================================
# 常量：定义一次永远不变的值
# ============================================================
enum Tool { NONE, PEN, ERASER }  # 现在拿着什么：什么都不拿（鼠标交给文字框打字、选字）、红笔、橡皮

# ============================================================
# 导出变量（@export）：显示在检查器里、可以直接换的东西（手感，不是游戏数据）
# ============================================================
@export var pen_color := Color(0.85, 0.1, 0.12)  # 红笔的颜色（只有这一种红）
@export var pen_radius := 2.0  # 红笔笔尖的半径（像素）；画出来的线大约 5 像素粗【待确认】
@export var eraser_radius := 10.0  # 橡皮的半径（像素）；一次擦掉大约 21 像素宽的一道【待确认】
@export var max_height := 8192  # 这层图片最高多少像素：文档再长也不再往下长，免得占太多内存

# ============================================================
# 成员变量：脚本内部使用的状态（下划线开头 = 只在本脚本内部用）
# ============================================================
var _tool := Tool.NONE  # 现在拿着什么；set_tool() 改它
var _image: Image = null  # 红笔层这张图（按整篇文档的位置）；还没画过时是 null
var _texture: ImageTexture = null  # 把图交给显卡画出来用的贴图；图变了就更新它
var _texture_dirty := false  # 图改过了、贴图还没更新；_draw() 里更新
var _drawing := false  # 现在是不是正按着左键在画（或擦）
var _last_point := Vector2.ZERO  # 上一个画到的点（整篇文档的位置）；鼠标移动时从它连到新的点

# ============================================================
# 节点引用（@onready）：场景里会用到的节点
# ============================================================
@onready var _text_edit: TextEdit = get_parent()  # 下面的文字框（红笔层是它的子节点）；我们从它读往下滚了多少

# ============================================================
# 引擎回调：Godot 在特定时机自动调用的函数（相当于程序入口，GDScript 没有 main）
# ============================================================
## Godot 在红笔层准备好以后调用一次：文字框一滚动，我们就重画，让红笔跟着文字一起走。
func _ready() -> void:
	_text_edit.get_v_scroll_bar().value_changed.connect(func(_value: float) -> void: queue_redraw())  # 文字框的竖滚动条一动，我们就重画一次
	mouse_filter = Control.MOUSE_FILTER_IGNORE  # 一开始什么都不拿：鼠标直接交给下面的文字框


## Godot 要画这一层时调用：我们把红笔层的图画出来，往上挪"文字框已经往下滚了多少"。
func _draw() -> void:
	if _image == null:  # 如果还没画过
		return  # 什么都不画
	if _texture_dirty or _texture == null:  # 如果图改过了（或者还没做贴图）
		_refresh_texture()  # 先把贴图更新好
	draw_texture(_texture, Vector2(0, -_scroll_pixels()))  # 再画出来：文档的第 0 行对齐文字框的第 0 行，所以往上挪滚动的距离


## 鼠标在红笔层上动作时，Godot 调用这个函数（只有拿着红笔或橡皮时，红笔层才收鼠标）：左键按下开始画，拖着画，松开结束；滚轮不管，交给文字框滚动。
func _gui_input(event: InputEvent) -> void:
	var button := event as InputEventMouseButton  # 首先看它是不是鼠标按键
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:  # 如果是左键
		if button.pressed:  # 按下
			_begin_stroke(button.position)  # 开始一笔
		else:  # 松开
			_drawing = false  # 这一笔结束
		accept_event()  # 这个点击我们用了，文字框收不到（拿着笔时不会选字、不会出光标）
		return  # 结束
	var motion := event as InputEventMouseMotion  # 再看它是不是鼠标移动
	if motion != null and _drawing:  # 如果是移动，而且正在画
		if motion.button_mask & MOUSE_BUTTON_MASK_LEFT == 0:  # 如果左键其实已经松开了（松开时鼠标在屏幕外面，没收到松开）
			_drawing = false  # 这一笔就结束
			return  # 不再画
		_continue_stroke(motion.position)  # 否则从上一个点连到这里
		accept_event()  # 这个移动我们用了

# ============================================================
# 功能函数：给别人调用，或者由本脚本内部调用的函数
# ============================================================
## 思路本窗口点"红笔""橡皮"按钮时调用这个功能：换手里的工具。拿着笔时红笔层收鼠标（文字框不能打字选字），什么都不拿时鼠标交回文字框。
func set_tool(tool: Tool) -> void:
	_tool = tool  # 首先记下拿着什么
	_drawing = false  # 换工具时，正在画的那一笔结束
	mouse_filter = Control.MOUSE_FILTER_IGNORE if tool == Tool.NONE else Control.MOUSE_FILTER_PASS  # 什么都不拿：不收鼠标；拿着笔：收鼠标（没用的事件，例如滚轮，再往下交给文字框）
	mouse_default_cursor_shape = Control.CURSOR_ARROW if tool == Tool.NONE else Control.CURSOR_CROSS  # 拿着笔时鼠标变成十字


## 思路本窗口打开一份文件时调用这个功能：换上这份文件存的红笔层（PNG 图片的字节；空的 = 没画过）。
func load_ink(png: PackedByteArray) -> void:
	_image = null  # 首先当它没画过
	if not png.is_empty():  # 如果存着一层
		var loaded := Image.new()  # 新建一张空图
		if loaded.load_png_from_buffer(png) == OK:  # 把字节读成图；如果读成了
			loaded.convert(Image.FORMAT_RGBA8)  # 换成带透明度的格式，画、擦都用它
			_image = loaded  # 就用它
	_texture = null  # 贴图重新做
	queue_redraw()  # 重画


## 思路本窗口点"保存"、判断有没有没保存的改动时调用这个功能：交回红笔层的 PNG 图片字节。没画过、或者全擦掉了，交回空的。
func get_ink() -> PackedByteArray:
	if _image == null or _image.is_invisible():  # 如果没画过，或者整张都是透明的
		return PackedByteArray()  # 交回空的（和"没画过"一样）
	return _image.save_png_to_buffer()  # 其他情况下存成 PNG 的字节交回去


## 思路本窗口点"清屏"按钮时调用这个功能：把整层红笔一下子擦掉，文字不动。不先问（用户 2026-12-07 定）。
## 擦掉的还没存：点"保存"才算数；关窗口时选"不保存"，下次打开还是原来的红笔（窗口比较 get_ink() 和上一次存好的，就知道有没有改动）。
func clear_all() -> void:
	_image = null  # 我们把整张图扔掉，就和没画过一样；get_ink() 之后交回空的
	_drawing = false  # 正在画的那一笔也结束
	_texture = null  # 贴图也不要了
	queue_redraw()  # 重画：屏幕上的红笔全没了


## 鼠标左键按下时调用这个功能：从这一点开始画（或擦）。
func _begin_stroke(local_point: Vector2) -> void:
	if _tool == Tool.NONE:  # 如果手里什么都没拿
		return  # 不画
	_drawing = true  # 首先记下：正在画
	_last_point = _to_document(local_point)  # 记下这一点在整篇文档里的位置
	_stamp(_last_point)  # 在这一点上按一下


## 按着左键拖动时调用这个功能：从上一个点到这一个点连成一条线（一路按过去，中间不留空）。
func _continue_stroke(local_point: Vector2) -> void:
	var point := _to_document(local_point)  # 首先算出这一点在整篇文档里的位置
	var radius := pen_radius if _tool == Tool.PEN else eraser_radius  # 笔尖（或橡皮）有多大
	var steps := maxi(1, ceili(_last_point.distance_to(point) / maxf(1.0, radius * 0.5)))  # 两点之间要按几下：每隔半个笔尖按一下，线才连得上
	for step in range(1, steps + 1):  # 我们一步一步往前走
		_stamp(_last_point.lerp(point, float(step) / steps))  # 在线上的这一点按一下
	_last_point = point  # 最后记下这一点，下一次从这里接着连


## 画、擦每按一下时调用这个功能：在这一点上按一个圆。红笔涂红，橡皮把像素变回透明。
func _stamp(point: Vector2) -> void:
	var radius := pen_radius if _tool == Tool.PEN else eraser_radius  # 首先看笔尖有多大
	if _tool == Tool.ERASER and _image == null:  # 如果拿着橡皮，可是还没画过
		return  # 没东西可擦
	_ensure_image(int(point.y + radius) + 1)  # 然后保证图够大（文档往下写长了，图也跟着长）
	var color := pen_color if _tool == Tool.PEN else Color(0, 0, 0, 0)  # 红笔涂红色，橡皮涂"透明"
	var r := int(ceil(radius))  # 圆的半径取整
	for dy in range(-r, r + 1):  # 我们一行一行地涂这个圆
		var half := int(sqrt(maxf(0.0, radius * radius - dy * dy)))  # 这一行圆有多宽的一半
		_image.fill_rect(Rect2i(int(point.x) - half, int(point.y) + dy, half * 2 + 1, 1), color)  # 涂这一行（超出图的部分自己裁掉）
	_texture_dirty = true  # 记下：图改过了，贴图要更新
	queue_redraw()  # 请 Godot 重画


## _stamp() 调用这个功能：保证图至少这么高、和红笔层一样宽；不够就换一张更大的，把原来画的抄过去。
func _ensure_image(min_height: int) -> void:
	var width := maxi(1, int(size.x))  # 图的宽度：和红笔层一样宽
	var height := clampi(maxi(min_height, int(size.y)), 1, max_height)  # 图的高度：至少一屏高，最多 max_height
	if _image != null and _image.get_height() >= height:  # 如果已经够高了
		return  # 不用换
	var bigger := Image.create_empty(maxi(width, _image.get_width() if _image != null else 0), height, false, Image.FORMAT_RGBA8)  # 新建一张更大的透明图
	if _image != null:  # 如果原来画过
		bigger.blit_rect(_image, Rect2i(Vector2i.ZERO, _image.get_size()), Vector2i.ZERO)  # 把原来画的抄到左上角
	_image = bigger  # 换成新图
	_texture = null  # 大小变了，贴图要重新做


## _draw() 调用这个功能：把图交给贴图。大小没变就直接更新，变了就重新做一张。
func _refresh_texture() -> void:
	if _texture == null or _texture.get_size() != Vector2(_image.get_size()):  # 如果还没有贴图，或者大小变了
		_texture = ImageTexture.create_from_image(_image)  # 重新做一张
	else:  # 其他情况下
		_texture.update(_image)  # 直接把新的图交给它
	_texture_dirty = false  # 贴图已经是最新的


## 画、擦的时候调用这个功能：把"红笔层上的位置"换成"整篇文档里的位置"（加上文字框往下滚了多少）。
func _to_document(local_point: Vector2) -> Vector2:
	return local_point + Vector2(0, _scroll_pixels())  # 往下滚了多少，就往下加多少


## _draw()、_to_document() 调用这个功能：文字框现在往下滚了多少像素（滚了几行 × 每行多高）。
func _scroll_pixels() -> float:
	return _text_edit.get_v_scroll() * _text_edit.get_line_height()  # 滚动的行数乘上一行的高度
