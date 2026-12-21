# ============================================================
# 类声明：类名、继承自谁、整个脚本是做什么的
# ============================================================
class_name ContextMenu  # 我们给它起名 ContextMenu：平板里所有右键菜单都用这一个"壳"
extends PopupMenu  # 我们从 Godot 自带的弹出菜单继承：摆一列选项、点到外面自己关、点了哪一项就发出 id_pressed，这些它本来就会
## 平板系统的右键菜单壳。它在 computer_system/ui/ 工具箱里，所有软件和桌面都直接用它，不各写一套（项目规则 7b，用户 2026-11-25 决定）。
## 壳不知道菜单里有什么：调用的人每次打开时交给它一张菜单项清单，它照着摆出来，在鼠标的位置弹出，碰到画面边缘就往里挪。
## 玩家点了哪一项，壳用 PopupMenu 自带的 id_pressed(编号) 信号告诉调用的人；点了以后做什么，由调用的人决定。
## 菜单的文字由调用的人给翻译键，壳按玩家的语言显示；壳自己没有翻译表。
## 某一项可以带一张子菜单清单（例如"新建 ▸ 文件夹 / 备忘录"）：鼠标停在它上面时子菜单弹出来；子菜单里点了哪一项，壳照样用 id_pressed 交回它的编号。

# ============================================================
# 常量：定义一次永远不变的值
# ============================================================
const KEY_ID := "id"  # 菜单项清单里"编号"这个键：调用的人自己定编号，玩家点了以后，id_pressed 交回的就是它
const KEY_TEXT := "text"  # "文字"这个键：放翻译键，例如 UI_MOME_COPY；壳显示时翻成玩家的语言
const KEY_DISABLED := "disabled"  # "变灰"这个键：true = 这一项看得见但点不了；不写就当作能点
const KEY_SUBMENU := "submenu"  # "子菜单"这个键：放一张同样格式的菜单项清单，这一项就变成带 ▸ 的子菜单；不写就是普通的一项

# ============================================================
# 成员变量：脚本内部使用的状态（下划线开头 = 只在本脚本内部用）
# ============================================================
var _submenus: Array[PopupMenu] = []  # 这一次菜单里造出来的子菜单；下一次打开前 open_at() 把它们拆掉，免得越积越多

# ============================================================
# 引擎回调：Godot 在固定时机自动调用的函数（入口）
# ============================================================
## 菜单进场景树、准备好以后 Godot 调用一次：我们开始留意"菜单失去焦点"，好在玩家点到菜单外面时把它收起来。
func _ready() -> void:
	focus_exited.connect(_on_some_menu_focus_exited)  # 外面这一层菜单失去焦点时（玩家点到了别处，或者鼠标进了子菜单），叫我们的 _on_some_menu_focus_exited() 去看一眼

# ============================================================
# 功能函数：给别人调用，或者由本脚本内部调用的函数
# ============================================================
## 软件或桌面在玩家右键时调用这个功能：交进来这一次的菜单项清单和鼠标位置，我们把菜单摆好，在那里弹出来。
## items 里每一项是 {"id": 编号, "text": 翻译键, "disabled": 是否变灰}；at_position 是鼠标在平板画面上的位置。
func open_at(items: Array[Dictionary], at_position: Vector2) -> void:
	clear()  # 首先把上一次留下的菜单项全部清掉，同一个壳可以一次次反复用
	for submenu in _submenus:  # 上一次造的子菜单也一个一个拿出来
		submenu.queue_free()  # 拆掉
	_submenus.clear()  # 名单也清空
	_add_items(self, items)  # 然后把这一次的菜单项摆进菜单（带子菜单的会再摆一层）
	reset_size()  # 让菜单缩回最小，弹出时它再按这一次的内容长到刚好的大小（不缩的话会留着上一次的大小）
	position = Vector2i(at_position)  # 先把菜单的左上角放在鼠标处
	popup()  # 然后弹出来；弹出时菜单按这一次的菜单项算好真正的宽和高。玩家点了某一项，PopupMenu 自己发出 id_pressed(编号) 并关掉菜单，点到外面也会关掉
	position = _fit_inside(position, size)  # 再按真正的大小检查一遍：会超出画面就往里挪。这都在同一帧里，玩家看不到它挪的过程
	_forget_pressed_button.call_deferred()  # 最后，等这一帧处理完，我们让平板画布忘掉"右键是按在谁身上的"（原因见 _forget_pressed_button()）


## open_at() 弹出菜单后（这一帧的末尾）调用这个功能：让菜单所在的那块画面忘掉"鼠标键正按在哪个按钮、列表上"。
## 为什么要这样：玩家右键按下时，画面记住"右键按在此电脑的列表上"，要等松开才忘。可菜单正是在按下时弹出来的，松开右键这一下被菜单接走了，画面一直等不到。
## 在这之后画面把每一次点击都先交给那个列表，"返回上一层"、关闭、最小化全都点不动。真正的窗口失去焦点时 Godot 会自动忘掉，平板系统画在一块画布（SubViewport）上，不是窗口，只好由我们来提醒。
func _forget_pressed_button() -> void:
	get_parent().get_viewport().notification(NOTIFICATION_WM_WINDOW_FOCUS_OUT)  # 我们告诉菜单所在的那块画面"你失去焦点了"：它就像真的窗口一样，把按着的键当作已经松开，交还鼠标；之后点哪里就是哪里


## 外面这一层菜单或者某个子菜单失去焦点时调用这个功能（_ready() 和 _add_items() 里接上的）：我们等这一帧处理完再看。
## 不马上看，是因为鼠标从外层移进子菜单时，外层先失去焦点、子菜单才拿到焦点；等一下才看得出焦点是去了子菜单，还是去了菜单外面。
func _on_some_menu_focus_exited() -> void:
	_close_if_clicked_outside.call_deferred()  # 我们把"看一眼"排到这一帧的末尾


## _on_some_menu_focus_exited() 排到帧末调用这个功能：如果外层菜单和所有子菜单都没有焦点了，说明玩家点到了菜单外面，我们把整个菜单收起来。
## 真正的窗口里 Godot 自己会这样做；平板系统画在一块画布上，Godot 不会，所以由我们来做。效果和 Windows 一样：右键菜单弹出来后点别处，菜单就收起。
func _close_if_clicked_outside() -> void:
	if not visible:  # 如果菜单已经收起来了（玩家点了某一项、按了 Esc）
		return  # 我们什么都不做
	if has_focus():  # 如果焦点又回到了外层菜单（鼠标从子菜单回到外层）
		return  # 菜单还在用，不收
	for submenu in _submenus:  # 我们把子菜单一个一个拿出来
		if submenu.visible and submenu.has_focus():  # 如果焦点在某个打开着的子菜单上（鼠标进了"新建 ▸"）
			return  # 菜单还在用，不收
	_hide_all()  # 其他情况下，焦点去了菜单外面：我们把外层和子菜单全部收起来


## open_at() 调用这个功能（子菜单也用它）：把一张菜单项清单摆进某一个菜单里。带"子菜单"的项，我们新造一个小菜单，把它的清单摆进去，再挂在这一项上。
func _add_items(menu: PopupMenu, items: Array) -> void:
	for item: Dictionary in items:  # 我们把清单里的每一项按先后拿出来
		if item.has(KEY_SUBMENU):  # 如果这一项带着子菜单
			var submenu := PopupMenu.new()  # 我们新造一个小菜单
			menu.add_child(submenu)  # 放进这个菜单里面（它的字体、颜色跟着平板系统的主题走）
			_submenus.append(submenu)  # 记下来，下次打开前拆掉
			_add_items(submenu, item[KEY_SUBMENU])  # 把子菜单的清单摆进小菜单
			submenu.id_pressed.connect(_on_submenu_id_pressed)  # 小菜单里点了哪一项，就叫我们的 _on_submenu_id_pressed()
			submenu.focus_exited.connect(_on_some_menu_focus_exited)  # 小菜单失去焦点时，也叫 _on_some_menu_focus_exited() 去看一眼：玩家可能是在子菜单开着时点到了外面
			submenu.visibility_changed.connect(_on_submenu_visibility_changed.bind(submenu))  # 小菜单出现或收起时，叫 _on_submenu_visibility_changed()，看它是不是在外层已经收起后又冒了出来
			menu.add_submenu_node_item(item[KEY_TEXT], submenu, item[KEY_ID])  # 再在菜单里加一项，鼠标停上去就弹出这个小菜单
		else:  # 其他情况下（普通的一项）
			menu.add_item(item[KEY_TEXT], item[KEY_ID])  # 加进菜单：文字是翻译键（PopupMenu 画的时候会按玩家的语言翻译），编号是调用的人定的
		menu.set_item_disabled(menu.get_item_count() - 1, item.get(KEY_DISABLED, false))  # 再把刚加的这一项设成能点或者变灰；清单里没写"变灰"就当作能点


## 玩家在某个子菜单里点了一项（小菜单发出 id_pressed）时调用这个功能：我们用整个菜单的 id_pressed 把编号交给调用的人，就像点的是外面那一层。
func _on_submenu_id_pressed(item_id: int) -> void:
	id_pressed.emit(item_id)  # 我们发出壳自己的 id_pressed；调用的人只听这一个信号就够了
	_hide_all.call_deferred()  # 然后等这一帧处理完，把外层和子菜单全部收起来。不马上收：马上收的话，外层先关了，子菜单自己的收起会落空，它会一直开着、吃掉之后的点击


## 某个子菜单出现或收起时调用这个功能（_add_items() 里接上的）：如果它在外层菜单已经收起以后又冒了出来，我们马上把它收回去。
## 为什么会冒出来：外层菜单有个"鼠标停在'新建'上一会儿就打开子菜单"的计时器，外层收起后它还在走，时间一到就把子菜单又打开了（Godot 自带菜单的做法）。
## 不收的话，这个孤零零的子菜单会一直开着，吃掉之后右键文件的点击。
func _on_submenu_visibility_changed(submenu: PopupMenu) -> void:
	if submenu.visible and not visible:  # 如果子菜单出现了，可是外层菜单已经收起来了
		submenu.hide.call_deferred()  # 我们等这一帧处理完把它收回去（它正在弹出的半路上，马上收会被它自己接着弹出盖掉）


## _on_submenu_id_pressed() 和 _close_if_clicked_outside() 调用这个功能：把每一个子菜单和外层菜单都收起来。
func _hide_all() -> void:
	for submenu in _submenus:  # 我们把子菜单一个一个拿出来
		submenu.hide()  # 收起来（已经收起的不受影响）
	hide()  # 最后收起外层菜单


## open_at() 弹出之前调用这个功能：给一个想放的左上角和菜单大小，我们交回一个让整个菜单都待在画面里的左上角。
## 右边放不下就往左挪，下边放不下就往上挪；画面比菜单还小时，至少让菜单的左上角露出来。
func _fit_inside(wanted: Vector2i, menu_size: Vector2i) -> Vector2i:
	var area := Rect2i(get_parent().get_viewport().get_visible_rect())  # 首先找到菜单能待的地方：它所在的那块画面（在平板里就是平板系统的画布，1280 × 768）
	var result := wanted  # 先假设就放在想放的地方
	result.x = maxi(area.position.x, mini(wanted.x, area.end.x - menu_size.x))  # 如果右边会超出，我们往左挪到刚好贴着右边；但不会挪出画面左边
	result.y = maxi(area.position.y, mini(wanted.y, area.end.y - menu_size.y))  # 如果下边会超出，我们往上挪到刚好贴着下边；但不会挪出画面上边
	return result  # 最后交回挪好的位置，open_at() 把菜单放在这里
