class_name Session
extends RefCounted
## A10 (CHANGE-BRIEF section 4, the front door): one game started from the title screen's Start. Static variables, so
## no autoload: they last for the whole run of the game, across scene changes.
## - `active`: a game was started from Start. Only then do the story scenes play and does the great wolf's fall lead
##   to the end screen; a scene a test (or an earlier suite) loads directly runs exactly as before.
## - Each story scene plays once per game (first_time()); a restart or a reload does not replay it.
## - `last_result`: the fight's result (BestTime.record()) for the end screen.
## The title screen ends the game (end()) whenever it starts.

const TITLE := "res://game/title.tscn"
const LEVEL_1 := "res://game/main.tscn"
const BOSS_ROOM := "res://game/boss_room.tscn"
const END_SCREEN := "res://game/end_screen.tscn"
const GALLERY := "res://game/gallery.tscn"

static var active := false
static var last_result := {}
static var _seen := {}


static func start() -> void:
	active = true
	last_result = {}
	_seen = {}


static func end() -> void:
	active = false
	_seen = {}


## True once per game for each story scene, and only in a game started from Start.
static func first_time(scene_id: String) -> bool:
	if not active or _seen.has(scene_id):
		return false
	_seen[scene_id] = true
	return true
