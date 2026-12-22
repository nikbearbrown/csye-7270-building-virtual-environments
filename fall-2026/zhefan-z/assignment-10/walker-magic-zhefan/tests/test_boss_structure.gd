extends SceneTree
## Assignment 9, B2: how the great wolf is built (CHANGE-BRIEF.md "The tree" and B2 of the plan). Reads structure only:
## it never ticks the tree, never calls a condition or action, and never runs the game loop with the wolf in it.
## - the tree is the brief's: a root Selector over five branches in priority order, each branch's leaves by name;
## - Sequence and Selector are the library's (features/ai/bt/), the leaves are conditions and actions;
## - the brief's numbers: 10 HP, lunge 2 HP, range 160 px, TELEGRAPH 45, LUNGE 24, RECOVER 40, STAGGER 40 ticks;
## - the A2 wolf images at 2x; one AnimationPlayer on the physics callback; a clip per state, every clip keying the
##   same tracks, the timed states' clips as long as the state; the telegraph clips show the eye glow and the warning
##   line, no other clip does; the stagger clip has its own pose (rotation);
## - R3 revised (2026-12-08 evening): the armoured telegraph's clip is the telegraph clip with the line and the eye
##   glow in gold, the ordinary one's line red;
## - no boss or tree script writes a property the clips key (a scan of the source, checked against a planted write);
## - the RandomNumberGenerator is seeded from rng_seed.
## From fall-2026/zhefan-z/assignment-9/:
##   ./scripts/run-test.sh test_boss_structure.gd 60
## Prints one JSON line per check and "WALKER TESTS: N checks / F failures"; exit code 1 on any failure.

const SCENE := "res://features/boss/great_wolf.tscn"
const SCRIPTS := ["res://features/boss/great_wolf.gd", "res://features/boss/great_wolf_tree.gd",
	"res://game/boss_room.gd"]
const WOLF_IMAGES := ["res://assets/sprites/wolf/wolf_run.png", "res://assets/sprites/wolf/wolf_lunge.png",
	"res://assets/sprites/wolf/wolf_down.png"]

var results: Array[Dictionary] = []
var failures := 0


func _initialize() -> void:
	call_deferred("run")


func check(id: String, passed: bool, observed: Dictionary) -> void:
	results.append({"id": id, "status": "PASS" if passed else "FAIL", "observed": observed})
	if not passed:
		failures += 1
	print(JSON.stringify(results.back()))


func shape(n: BTNode) -> Variant:
	var kids := n.get_children()
	if kids.is_empty():
		return n.name
	var kind := "Selector" if n is BTSelector else ("Sequence" if n is BTSequence else "?")
	return {"%s %s" % [kind, n.name]: kids.map(shape)}


## Lines writing one of `props` on a node path the clips key, in `src`.
func keyed_writes(src: String, paths: Array, props: Array) -> Array:
	var hits := []
	var lines := src.split("\n")
	for i in lines.size():
		var code := lines[i].split("#")[0]
		for path: String in paths:
			var leaf := path.get_file()
			for prop: String in props:
				var pat := "(?i)(?:\\$" + path.replace("/", "\\/") + "|" + leaf + ")\\S*\\." + prop + "\\s*(?:=|\\+=|-=)(?!=)"
				if RegEx.create_from_string(pat).search(code):
					hits.append("%d: %s" % [i + 1, lines[i].strip_edges()])
				if RegEx.create_from_string("(?i)" + leaf + "\\S*\\.set(?:_deferred)?\\(\\s*&?\"" + prop).search(code):
					hits.append("%d: %s" % [i + 1, lines[i].strip_edges()])
	return hits


func run() -> void:
	var tree := GreatWolfTree.build(RandomNumberGenerator.new())
	var want := {"Selector Root": [
		{"Sequence Die branch": ["Dead?", "Die"]},
		{"Sequence Stagger branch": ["Hit while telegraphing?", "Stagger"]},
		{"Sequence Attack branch": ["Player in lunge range and visible?", "Lunge ready?", "Telegraph", "Lunge",
			"Recover"]},
		{"Sequence Hit chase branch": ["Was hit?", "Chase"]},
		{"Sequence Sight chase branch": ["Player visible?", "Pause", "Chase"]},
		"Patrol"]}
	var got = shape(tree)
	check("tree-is-the-briefs-in-priority-order", JSON.stringify(got) == JSON.stringify(want), {"tree": got})

	var leaves := {}
	for branch: BTNode in tree.get_children():
		for leaf: BTNode in ([branch] if branch.get_children().is_empty() else branch.get_children()):
			leaves[leaf.name] = "condition" if leaf is BTCondition else ("action" if leaf is BTAction else "leaf")
	var conditions := leaves.keys().filter(func(k: String) -> bool: return k.ends_with("?"))
	var kinds_ok := not conditions.is_empty()
	for k: String in leaves:
		if k in conditions and leaves[k] != "condition":
			kinds_ok = false
		if k in ["Die", "Stagger", "Telegraph", "Lunge", "Recover"] and leaves[k] != "action":
			kinds_ok = false
	check("questions-are-condition-leaves-timed-states-are-actions", kinds_ok, {"leaves": leaves})

	var timed := {}
	for branch: BTNode in tree.get_children():
		for leaf: BTNode in branch.get_children():
			if leaf is BTAction:
				timed[leaf.name] = (leaf as BTAction).duration
	check("brief-numbers", GreatWolf.MAX_HP == 10 and GreatWolf.LUNGE_DAMAGE == 2 and GreatWolf.LUNGE_RANGE == 160.0
		and timed == {"Die": 0, "Stagger": 40, "Telegraph": 45, "Lunge": 24, "Recover": 40},
		{"hp": GreatWolf.MAX_HP, "lunge_damage": GreatWolf.LUNGE_DAMAGE, "range": GreatWolf.LUNGE_RANGE,
			"action_ticks": timed})

	var wolf: GreatWolf = load(SCENE).instantiate()
	var body := wolf.get_node("Facing/Body") as Node2D
	var players := wolf.find_children("*", "AnimationPlayer", true, false)
	var ap := wolf.get_node("AnimationPlayer") as AnimationPlayer
	check("one-animation-player-on-the-physics-callback", players.size() == 1
		and ap.callback_mode_process == AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
		and ap.process_physics_priority < 0, {"players": players.size(), "callback": ap.callback_mode_process,
			"priority": ap.process_physics_priority})

	var tracks := {}
	var textures := {}
	var missing := []
	for st: int in GreatWolf.State.values():
		var clip: StringName = GreatWolf.CLIPS[st]
		if not ap.has_animation(clip):
			missing.append(clip)
			continue
		var a := ap.get_animation(clip)
		var paths := []
		for i in a.get_track_count():
			paths.append(str(a.track_get_path(i)))
			if str(a.track_get_path(i)).ends_with(":texture"):
				for k in a.track_get_key_count(i):
					textures[(a.track_get_key_value(i, k) as Texture2D).resource_path] = true
		paths.sort()
		tracks[clip] = paths
	var same := tracks.values().all(func(p: Array) -> bool: return p == tracks.values()[0])
	check("every-state-has-a-clip-keying-the-same-tracks", missing.is_empty() and same,
		{"missing": missing, "tracks": tracks.values()[0] if same else tracks})
	check("a2-wolf-images-at-2x", body.scale == Vector2(2, 2)
		and textures.keys().all(func(t: String) -> bool: return t in WOLF_IMAGES) and textures.size() == 3,
		{"scale": body.scale, "textures": textures.keys()})

	var lengths := {}
	for clip: StringName in [&"telegraph", &"lunge", &"recover", &"stagger"]:
		lengths[clip] = roundi(ap.get_animation(clip).length * 60.0)
	check("timed-clips-last-their-state", lengths == {&"telegraph": 45, &"lunge": 24, &"recover": 40, &"stagger": 40},
		{"ticks": lengths})

	var shows := {}
	for clip: StringName in ap.get_animation_list():
		var a := ap.get_animation(clip)
		var row := {}
		for node: String in ["Eyes", "WarningLine"]:
			var i := a.find_track(NodePath("Facing/%s:visible" % ("Body/Eyes" if node == "Eyes" else node)),
				Animation.TYPE_VALUE)
			row[node] = i >= 0 and a.track_get_key_value(i, 0) == true
		var r := a.find_track(NodePath("Facing/Body/Sprite2D:rotation"), Animation.TYPE_VALUE)
		row["rotation"] = a.track_get_key_value(r, 0)
		shows[str(clip)] = row
	var only_telegraph := true
	var stagger_rot: float = shows["stagger"].rotation
	var own_pose := true
	for c: String in shows:
		var is_t := c in ["telegraph", str(GreatWolf.ARMOURED_TELEGRAPH_CLIP)]   # R3 revised: two telegraph clips
		if (shows[c].Eyes and shows[c].WarningLine) != is_t or (shows[c].Eyes or shows[c].WarningLine) != is_t:
			only_telegraph = false
		if c != "stagger" and shows[c].rotation == stagger_rot:
			own_pose = false
	check("telegraph-shows-eyes-and-warning-line-only-it", only_telegraph, {"clips": shows})
	check("stagger-has-its-own-pose", own_pose and absf(stagger_rot) > 0.1, {"stagger_rotation": stagger_rot})

	# R3 revised: the armoured clip is the telegraph clip, key for key, except the two modulate tracks, which are gold
	# (red ~1, green ~0.8, blue low) where the ordinary line is red (green low).
	var t := ap.get_animation(&"telegraph")
	var g := ap.get_animation(GreatWolf.ARMOURED_TELEGRAPH_CLIP) if ap.has_animation(GreatWolf.ARMOURED_TELEGRAPH_CLIP) \
		else null
	var diffs := []
	var golds := {}
	var gold_ok := g != null and g.length == t.length and g.get_track_count() == t.get_track_count()
	if gold_ok:
		for i in t.get_track_count():
			var path := str(t.track_get_path(i))
			var j := g.find_track(t.track_get_path(i), Animation.TYPE_VALUE)
			if j < 0 or g.track_get_key_count(j) != t.track_get_key_count(i):
				gold_ok = false
				continue
			for k in t.track_get_key_count(i):
				var tv: Variant = t.track_get_key_value(i, k)
				var gv: Variant = g.track_get_key_value(j, k)
				if not is_equal_approx(t.track_get_key_time(i, k), g.track_get_key_time(j, k)):
					gold_ok = false
				if path.ends_with(":modulate"):
					var gc: Color = gv
					golds[path] = [gc.r, gc.g, gc.b]
					gold_ok = gold_ok and gc.r > 0.9 and gc.g > 0.7 and gc.g < 0.9 and gc.b < 0.35
					if path == "Facing/WarningLine:modulate":
						var tc: Color = tv
						gold_ok = gold_ok and tc.r > 0.9 and tc.g < 0.4
				elif tv != gv:
					diffs.append(path)
	var line_white := (wolf.get_node("Facing/WarningLine") as Line2D).default_color == Color.WHITE \
		and (wolf.get_node("Facing/WarningLine/Head") as Line2D).default_color == Color.WHITE
	check("armoured-telegraph-is-the-telegraph-in-gold", gold_ok and diffs.is_empty() and line_white,
		{"gold_modulates": golds, "other_differences": diffs, "line_base_white": line_white})

	var keyed_paths := []
	for p: String in tracks.values()[0]:
		if not p.get_slice(":", 0) in keyed_paths:
			keyed_paths.append(p.get_slice(":", 0))
	var props := ["texture", "position", "rotation", "visible", "modulate"]
	var offenders := {}
	for path: String in SCRIPTS:
		var hits := keyed_writes(FileAccess.get_file_as_string(path), keyed_paths, props)
		if not hits.is_empty():
			offenders[path] = hits
	var planted := keyed_writes("\t$Facing/Body/Sprite2D.texture = null\n\teyes.visible = true", keyed_paths,
		props).size() == 2 and keyed_writes("\tWarningLine.set(\"modulate\", c)", keyed_paths, props).size() == 1
	check("no-boss-script-writes-a-keyed-property", offenders.is_empty() and planted,
		{"scanned": SCRIPTS, "offenders": offenders, "scanner_finds_planted_writes": planted})

	wolf.rng_seed = 1234
	wolf.process_mode = Node.PROCESS_MODE_DISABLED   # _ready runs; the loop never ticks it
	root.add_child(wolf)
	check("rng-seeded-from-rng-seed", wolf.rng.seed == 1234 and wolf.hp == 10 and wolf.is_physics_processing()
		and not wolf.is_processing(), {"seed": wolf.rng.seed, "hp": wolf.hp,
			"physics": wolf.is_physics_processing(), "process": wolf.is_processing()})
	wolf.queue_free()
	await process_frame

	print("WALKER TESTS: %d checks / %d failures" % [results.size(), failures])
	quit(1 if failures else 0)
