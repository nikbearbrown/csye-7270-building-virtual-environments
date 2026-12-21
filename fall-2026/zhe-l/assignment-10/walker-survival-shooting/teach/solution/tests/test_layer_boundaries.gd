# ============================================================
# 类声明：继承自谁、整个脚本是做什么的
# ============================================================
extends SceneTree  # 我们从 SceneTree 继承：用 --script 直接运行，不需要场景
## 分层约定（CLAUDE.md 7c，2026-11-29）的扫描测试：软件（apps/）和工具箱（ui/）的代码里不准碰游戏窗口和整个游戏，
## 平板画布上的任何小窗口都不准独占。
## 运行（在工作文件夹里）：./scripts/run-test.sh test_layer_boundaries.gd 60
## 能证明的：代码里没写禁止的东西；场景里的每个小窗口实际上都不独占（连 Godot 的默认值也查到了）。
## 证明不了的：绕着写的情况（比如把 "DisplayServer" 拆成两段字拼起来）、注释符号 # 后面的代码；软件伸手去拿别的节点（get_parent() 这种）也查不出来。
## 它只是帮我们守约定的哨兵，不是真正的隔离。

# ============================================================
# 常量：测试要对照的东西
# ============================================================
const CODE_FOLDERS := ["res://computer_system/apps", "res://computer_system/ui"]  # 要查代码的两个文件夹：软件层、工具箱
const SCENE_FOLDER := "res://computer_system"  # 要查小窗口的文件夹：整个电脑系统，因为它们都画在同一块平板画布上
## 禁止写的东西：左边是要找的写法（正则），右边是为什么不准用。
const FORBIDDEN := {
	"\\bDisplayServer\\b": "游戏窗口本身（输入法、剪贴板、鼠标、窗口大小）归主机层管",
	"\\bInput\\.": "整个游戏的键盘鼠标状态；软件只能用画布送进来的事件",
	"\\bOS\\.": "操作系统级的调用，和平板里的软件无关",
	"\\bEngine\\.": "整个引擎，能绕到游戏的场景树",
	"\\bget_tree\\(": "整个游戏的场景树，能碰到游戏里的任何节点",
	"\\bget_window\\(": "平板画布不是窗口，往上找到的是游戏窗口",
	"\"/root": "用绝对路径拿游戏里的节点",
	"popup_exclusive": "独占弹出：会把游戏窗口的输入全挡住（2026-11-29 改名卡死）",
	"\\bexclusive\\s*=\\s*true": "独占窗口：会把游戏窗口的输入全挡住（2026-11-29 改名卡死）",
}
const BAD_LINE := "\tDisplayServer.window_set_ime_active(true)"  # 自检用：一行故意违反约定的代码
const GOOD_LINE := "\tvar event := InputEventMouseButton.new()  # 这里提到 DisplayServer 只是注释"  # 自检用：一行没问题的代码（注释里的字不算）

# ============================================================
# 成员变量：测试运行中记录的东西
# ============================================================
var _passes := 0  # 通过了几项；最后打印总结
var _failures := 0  # 失败了几项；有失败就用退出码 1 结束

# ============================================================
# 引擎回调：Godot 在固定时机自动调用的函数（入口）
# ============================================================
## 这个脚本作为 SceneTree 启动时，Godot 调用一次。我们从这里开始整个测试。
func _initialize() -> void:
	_check_scanner_works()  # 首先确认哨兵自己没瞎：故意写错的东西它要抓得到
	_check_code()  # 然后查软件和工具箱的代码
	_check_scenes()  # 再查电脑系统里每个场景的小窗口
	_finish()  # 最后打印总结、退出

# ============================================================
# 功能函数：测试的各个部分
# ============================================================
## _initialize() 先调用它：用一行坏代码、一行好代码和一个 Godot 默认的对话框，确认下面两种扫描真的抓得到违规。
## 如果这几项失败，说明扫描本身坏了，后面的"全部通过"也不能信。
func _check_scanner_works() -> void:
	_check("自检：坏代码被抓到", not _find_forbidden(BAD_LINE).is_empty())  # 我们把坏的那行交给扫描，它应该说出违规的原因
	_check("自检：好代码不被冤枉（InputEvent 不算 Input.，注释里的字不算）", _find_forbidden(GOOD_LINE).is_empty())  # 好的那行应该什么都找不到
	var dialog := AcceptDialog.new()  # 我们新建一个什么都没改的对话框：Godot 默认让它独占
	_check("自检：默认的对话框被认出是独占的", not _exclusive_windows(dialog).is_empty())  # 扫描应该把它挑出来
	dialog.free()  # 用完就扔掉


## _initialize() 调用它：把软件和工具箱里每个 .gd 文件一行一行地查，每个文件一项结果；不通过时打印是哪一行、为什么。
func _check_code() -> void:
	for folder in CODE_FOLDERS:  # 我们一个文件夹一个文件夹地查
		for path in _list_files(folder, ".gd"):  # 找出里面（包括子文件夹）所有的脚本
			var problems: Array[String] = []  # 这个文件里找到的违规，最后一起打印
			var lines := FileAccess.get_file_as_string(path).split("\n")  # 把整个文件读出来，拆成一行一行
			for i in lines.size():  # 然后一行一行地看
				for reason in _find_forbidden(lines[i]):  # 这一行每找到一种违规
					problems.append("    第 %d 行：%s（%s）" % [i + 1, lines[i].strip_edges(), reason])  # 我们记下行号、这一行写了什么、为什么不准
			_check("%s 没有碰游戏窗口和整个游戏" % path, problems.is_empty())  # 这个文件一项结果：一个违规都没有才通过
			for problem in problems:  # 如果有违规
				print(problem)  # 我们把每一条打印在结果下面，方便去改


## _initialize() 调用它：把电脑系统里每个场景真的做出来一份，找出里面所有独占的小窗口；每个场景一项结果。
## 我们查做出来的节点，而不是查 .tscn 里的字：没写 exclusive 的对话框用的是 Godot 的默认值（独占），只看字会漏掉。
func _check_scenes() -> void:
	for path in _list_files(SCENE_FOLDER, ".tscn"):  # 我们找出电脑系统里所有的场景
		var scene := load(path) as PackedScene  # 先读进来
		if not _check("%s 能读进来" % path, scene != null):  # 如果读不进来，这个场景没法查
			continue  # 我们跳到下一个场景
		var made := scene.instantiate()  # 然后做出一份（不放进场景树，所以它的 _ready() 不会跑）
		var bad := _exclusive_windows(made)  # 找出里面所有独占的小窗口
		_check("%s 里没有独占的小窗口" % path, bad.is_empty())  # 一个都没有才通过
		for window_name in bad:  # 如果有
			print("    独占的小窗口：%s（场景里要写 exclusive = false）" % window_name)  # 我们打印它在场景里的位置，方便去改
		made.free()  # 查完就扔掉这一份


## _check_scanner_works() 和 _check_code() 调用它：看一行代码里有没有禁止的写法，交回每种违规的原因（没有就是空的）。
## 我们先切掉 # 后面的注释再找，所以注释里提到这些名字不算违规。
func _find_forbidden(line: String) -> Array[String]:
	var code := line.get_slice("#", 0)  # 首先只留下 # 前面真正的代码
	var reasons: Array[String] = []  # 找到的违规原因
	for pattern in FORBIDDEN:  # 然后拿每一种禁止的写法去比
		var regex := RegEx.create_from_string(pattern)  # 把写法变成能用来找的正则
		if regex.search(code) != null:  # 如果这一行代码里有它
			reasons.append(FORBIDDEN[pattern])  # 我们记下为什么不准
	return reasons  # 交回给调用的人：_check_code() 拿它打印，自检拿它判断有没有抓到


## _check_scanner_works() 和 _check_scenes() 调用它：从 node 开始往下找遍每个节点，交回所有独占的小窗口在场景里的位置。
func _exclusive_windows(node: Node) -> Array[String]:
	var found: Array[String] = []  # 找到的独占小窗口
	if node is Window and node.exclusive:  # 如果这个节点是小窗口，而且是独占的
		found.append(String(node.name) if node.owner == null else String(node.owner.get_path_to(node)))  # 我们记下它在场景里的位置（场景根节点就记名字）
	for child in node.get_children():  # 然后看它的每个孩子
		found.append_array(_exclusive_windows(child))  # 孩子下面找到的也一起交上去
	return found  # 交回给调用的人：自检和 _check_scenes() 拿它判断、打印


## _check_code() 和 _check_scenes() 调用它：列出 folder 里（包括所有子文件夹）后缀是 extension 的文件，按名字排好。
func _list_files(folder: String, extension: String) -> Array[String]:
	var files: Array[String] = []  # 找到的文件
	for file_name in DirAccess.get_files_at(folder):  # 首先看这一层的文件
		if file_name.ends_with(extension):  # 如果后缀对
			files.append(folder.path_join(file_name))  # 我们记下完整路径
	for sub_folder in DirAccess.get_directories_at(folder):  # 然后进每个子文件夹
		files.append_array(_list_files(folder.path_join(sub_folder), extension))  # 子文件夹里找到的也加进来
	files.sort()  # 排好顺序，每次打印的顺序都一样
	return files  # 交回给调用的人：_check_code() 查代码，_check_scenes() 查场景


## 每一项检查都调用它：打印这一项通过还是失败，并计数；把结果交回去，调用的人可以接着判断。
func _check(what: String, ok: bool) -> bool:
	print("  %s  %s" % ["PASS" if ok else "FAIL", what])  # 打印这一条的结果
	if ok:  # 如果通过了
		_passes += 1  # 通过数加 1
	else:  # 其他情况下
		_failures += 1  # 失败数加 1
	return ok  # 把结果交回调用的人


## _initialize() 最后调用它：打印总结，有失败就用退出码 1 结束，全部通过用 0；run-test.sh 看这个退出码。
func _finish() -> void:
	print("test_layer_boundaries: %d PASS, %d FAIL" % [_passes, _failures])  # 打印总结
	quit(1 if _failures > 0 else 0)  # 结束 Godot
