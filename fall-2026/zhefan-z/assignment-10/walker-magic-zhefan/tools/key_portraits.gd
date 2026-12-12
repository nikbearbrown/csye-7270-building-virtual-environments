extends SceneTree
## A10 (prompt-3 step 6 and 8): bakes the story and title portraits once, from Zhefan's generated Assignment 8 art
## (Gemini, green screen, no alpha), into small keyed PNGs under res://assets/portraits/. Run once; the outputs are
## committed, the sources are not (they stay on branch zhefan-z/assignment-8, pitch/art/; see
## assets/portraits/SOURCES.md for the exact paths and blob ids).
## Per output: crop the source (a fixed rectangle, or the subject's bounding box padded to a square), resize to the
## output size (Lanczos), then key the green: spill = g - max(r, b); opaque at spill <= 0.10, transparent at >= 0.30,
## linear in between; where spill > 0, g is set to max(r, b) (despill). No palette mapping: these are portraits, shown
## 1:1 in the 640x360 viewport.
## From fall-2026/zhefan-z/assignment-10/ (the sources extracted first with git show, outside the repository):
##   <godot> --headless --path walker-magic-zhefan --script res://tools/key_portraits.gd -- <source-dir>
## Prints one line per output: name, source, crop, size, transparent and partly transparent pixel counts.

const OUT_DIR := "res://assets/portraits"
const KEY_LOW := 0.10
const KEY_HIGH := 0.30
## name: [source file, crop rect (x, y, w, h) or "bbox", output size]
const JOBS := {
	"witch_curious": ["witch_expressions.png", Rect2i(128, 0, 768, 768), Vector2i(128, 128)],
	"witch_determined": ["witch_expressions.png", Rect2i(1152, 0, 768, 768), Vector2i(128, 128)],
	"witch_victorious": ["witch_expressions.png", Rect2i(128, 1024, 768, 768), Vector2i(128, 128)],
	"witch_title": ["witch_fullbody_smile.png", "bbox", Vector2i(0, 320)],
	"wolf_snarl": ["wolf_snarl.png", "bbox", Vector2i(128, 128)],
	"wolf_calm": ["wolf_calm.png", "bbox", Vector2i(128, 128)],
}


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		push_error("usage: -- <source-dir>")
		quit(1)
		return
	var src_dir: String = args[0].replace("\\", "/")
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	for name: String in JOBS:
		var job: Array = JOBS[name]
		var img := Image.load_from_file(src_dir + "/" + job[0])
		if img == null:
			push_error("cannot load " + job[0])
			quit(1)
			return
		img.convert(Image.FORMAT_RGBA8)
		var rect: Rect2i = _bbox(img, job[2]) if typeof(job[1]) == TYPE_STRING else job[1]
		var part := img.get_region(rect)
		var size: Vector2i = job[2]
		if size.x == 0:
			size.x = roundi(float(rect.size.x) * size.y / rect.size.y)
		# Fit inside the output, keeping the crop's aspect (it can differ where the crop met the image's edge); the
		# rest of the output is transparent, the subject centred and standing on the bottom edge.
		var fit := minf(float(size.x) / rect.size.x, float(size.y) / rect.size.y)
		var fitted := Vector2i(mini(size.x, roundi(rect.size.x * fit)), mini(size.y, roundi(rect.size.y * fit)))
		part.resize(fitted.x, fitted.y, Image.INTERPOLATE_LANCZOS)
		var counts := _key(part)
		var out := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
		out.fill(Color(0, 0, 0, 0))
		out.blit_rect(part, Rect2i(Vector2i.ZERO, fitted), Vector2i((size.x - fitted.x) / 2, size.y - fitted.y))
		part = out
		part.save_png(OUT_DIR + "/" + name + ".png")
		print("PORTRAIT %s source=%s crop=%s size=%dx%d transparent=%d partial=%d" % [name, job[0], rect, size.x,
			size.y, counts[0], counts[1]])
	quit(0)


## The subject's bounding box (pixels that are not green screen), found on a 1/8 copy, padded by 4 %, then widened or
## heightened to the output's aspect.
func _bbox(img: Image, out_size: Vector2i) -> Rect2i:
	var small := img.duplicate() as Image
	var f := 8
	small.resize(img.get_width() / f, img.get_height() / f, Image.INTERPOLATE_BILINEAR)
	var lo := Vector2i(small.get_width(), small.get_height())
	var hi := Vector2i(-1, -1)
	for y in small.get_height():
		for x in small.get_width():
			var c := small.get_pixel(x, y)
			if c.g - maxf(c.r, c.b) < KEY_HIGH:
				lo = Vector2i(mini(lo.x, x), mini(lo.y, y))
				hi = Vector2i(maxi(hi.x, x), maxi(hi.y, y))
	var r := Rect2(Vector2(lo * f), Vector2((hi - lo + Vector2i.ONE) * f))
	r = r.grow(maxf(r.size.x, r.size.y) * 0.04)
	var aspect := 0.0 if out_size.x == 0 else float(out_size.x) / out_size.y
	if aspect > 0.0:
		if r.size.x / r.size.y < aspect:
			r = r.grow_individual((r.size.y * aspect - r.size.x) / 2.0, 0, (r.size.y * aspect - r.size.x) / 2.0, 0)
		else:
			r = r.grow_individual(0, (r.size.x / aspect - r.size.y) / 2.0, 0, (r.size.x / aspect - r.size.y) / 2.0)
	var full := Rect2(Vector2.ZERO, Vector2(img.get_width(), img.get_height()))
	r = r.intersection(full)
	return Rect2i(r)


## Keys the green screen in place; returns [transparent pixels, partly transparent pixels].
func _key(img: Image) -> Array:
	var clear := 0
	var partial := 0
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			var spill := c.g - maxf(c.r, c.b)
			var a := clampf(1.0 - (spill - KEY_LOW) / (KEY_HIGH - KEY_LOW), 0.0, 1.0)
			if spill > 0.0:
				c.g = maxf(c.r, c.b)
			c.a = a
			if a <= 0.0:
				clear += 1
				c = Color(0, 0, 0, 0)
			elif a < 1.0:
				partial += 1
			img.set_pixel(x, y, c)
	return [clear, partial]
