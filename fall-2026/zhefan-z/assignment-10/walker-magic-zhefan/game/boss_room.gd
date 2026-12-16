extends Node2D
## A9: the boss room (level 2), loaded from level 1's Cleared screen with Enter (game/main.gd continue_if_cleared).
## Greybox: one screen, floor, two walls and a rock in the middle that blocks sight only (CHANGE-BRIEF scenario 2:
## the player behind it is out of the great wolf's sight; nothing collides with it). The player spawns at the left.
## A10 (CHANGE-BRIEF revisions 2 and 3): the rock blocks the great wolf's sight even from inside, and stops the great
## wolf's body (WOLF_STOP_LAYER); it still stops nothing else, the player included. Revision 5: it stops her
## fireballs too (Player.fireball_stop_mask), and she can hide behind it (features/level/rock_look.gd).
## Session flow as in level 1: HP 0 -> reload this room; Esc pause; M / N mute; when the great wolf is down, R
## fights it again. Enter does nothing here (there is no level 3).

const RELOAD_DELAY := 1.2   # as level 1 (game/main.gd)
## A10: in a game from the title, the after-scene opens this many ticks after the great wolf falls (1 s to see it).
const AFTER_STORY_DELAY := 60
## Physics layer 6 (bit 5): sight blockers. Only line-of-sight rays read it.
const SIGHT_LAYER := 1 << 5
## A10 (CHANGE-BRIEF revision 3): physics layer 7 (bit 6), also on the rock: only the great wolf collides with it
## (GreatWolf.ROCK_STOP_LAYER), so the rock stops the great wolf and nothing else.
const WOLF_STOP_LAYER := 1 << 6
## A10 (CHANGE-BRIEF revision 4, after Zhefan's playtest): in this room the mage's fireball interval is doubled,
## 0.35 s -> 0.70 s (21 -> 42 physics ticks). Set on the player on entry; level 1 keeps Tuning.CAST_COOLDOWN.
const BOSS_CAST_COOLDOWN := Tuning.CAST_COOLDOWN * 2.0

## Tests set this so a fail or restart does not reload the scene underneath them.
var test_mode := false
var failed_reason := ""
var cleared := false        # the great wolf is down
var restart_requested := false
var continue_requested := false   # never set here; kept so SessionInput's calls have a target
## A10: the fight's clock, counted in this room's own physics callback, so it stops while the game is paused
## (Engine.get_physics_frames() does not). 0 on the room's first tick; on the wolf's DEAD tick it is the fight's time.
var fight_tick := -1
## A10: what BestTime.record() returned for this fight ({} until the wolf falls).
var fight_result := {}
## A10: Quit in the pause menu, in test_mode (recorded instead of quitting).
var quit_requested := false
## A10: the pause menu (ui/pause_menu.gd), added under UI in _ready.
var pause_menu: PauseMenu
## A10, a game started from the title (Session.active): ticks left before the after-scene opens once the wolf is down.
var _after_countdown := -1

@onready var player: CharacterBody2D = $Player
@onready var hud: Control = $UI/HUD
@onready var audio: AudioDirector = $AudioDirector
@onready var boss: Node = get_node_or_null("Level/GreatWolf")


func _enter_tree() -> void:
	Controls.ensure()


func _ready() -> void:
	player.cast_cooldown_time = BOSS_CAST_COOLDOWN
	# A10 (CHANGE-BRIEF revision 5): the rock stops her fireballs; hiding behind it is only defence.
	player.fireball_stop_mask = SIGHT_LAYER
	# A10: the ready cue above her hat (ui/cast_ready_cue.gd); added here, so player.tscn is unchanged. Revision 6:
	# two bars, the fireball's and the dash's, in both rooms (level 1 adds them in game/main.gd).
	CastReadyCue.attach(player)
	player.failed.connect(_on_player_failed)
	player.hurt.connect(_on_player_hurt)
	hud.set_hp(player.hp, Tuning.MAX_HP)
	hud.set_mutes(is_bus_muted("Music"), is_bus_muted("SFX"))
	var bosses := [boss] if boss else []
	if boss:
		boss.target = player
		boss.defeated.connect(_on_boss_defeated)
		# A10 (revision 6): "INTERRUPT!" and "ARMOURED" over the wolf, on the HUD (ui/move_feedback.gd).
		var feedback := MoveFeedback.new()
		feedback.boss = boss
		feedback.hud = hud
		add_child(feedback)
	audio.connect_game(player, bosses)
	# A10: the best time (CHANGE-BRIEF section 3). Reads only if a save path is set; warns on the HUD if the file is
	# damaged, newer or unreadable.
	BestTime.load_best()
	hud.show_save_warning(BestTime.warning)
	pause_menu = PauseMenu.new()
	$UI.add_child(pause_menu)
	pause_menu.resume_chosen.connect(toggle_pause)
	pause_menu.restart_chosen.connect(restart_room)
	pause_menu.title_chosen.connect(go_to_title)
	pause_menu.quit_chosen.connect(quit_game)
	# A10: in a game from the title, the before-scene, once per game. It pauses the tree, so the fight's clock below
	# and the great wolf's tree start only when it closes.
	# Revision 6: the tips card comes first; the before scene opens as it closes (still paused: no tick runs between).
	if Session.first_time("before"):
		StoryScene.play(self, "tips").finished.connect(func() -> void: StoryScene.play(self, "before"))


func _physics_process(_delta: float) -> void:
	fight_tick += 1
	if _after_countdown > 0:
		_after_countdown -= 1
		if _after_countdown == 0:
			_after_countdown = -1
			StoryScene.play(self, "after").finished.connect(_to_end_screen)


func toggle_pause() -> void:
	if cleared or not failed_reason.is_empty():
		return
	var tree := get_tree()
	tree.paused = not tree.paused
	hud.show_paused(tree.paused)
	audio.set_paused(tree.paused)
	if tree.paused:
		pause_menu.open()
	else:
		pause_menu.close()


## A10, the pause menu: Restart reloads this room; Title goes to the title screen; Quit ends the game (in test_mode it
## is only recorded).
func restart_room() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func go_to_title() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(Session.TITLE)


func quit_game() -> void:
	if test_mode:
		quit_requested = true
		return
	get_tree().quit()


func toggle_mute(bus_name: String) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_mute(idx, not AudioServer.is_bus_mute(idx))
	hud.set_mutes(is_bus_muted("Music"), is_bus_muted("SFX"))


func is_bus_muted(bus_name: String) -> bool:
	return AudioServer.is_bus_mute(AudioServer.get_bus_index(bus_name))


func restart_if_cleared() -> void:
	if not cleared:
		return
	if test_mode:
		restart_requested = true
		return
	get_tree().paused = false
	get_tree().reload_current_scene()


func continue_if_cleared() -> void:
	pass


func _on_player_hurt(hp: int) -> void:
	hud.set_hp(hp, Tuning.MAX_HP)


func _on_player_failed(reason: String) -> void:
	failed_reason = reason
	hud.show_fail(reason)
	if test_mode:
		return
	await get_tree().create_timer(RELOAD_DELAY).timeout
	get_tree().reload_current_scene()


func _on_boss_defeated() -> void:
	if not failed_reason.is_empty():
		return
	cleared = true
	# A10: the fight's time goes to the save code here; the tree never sees it.
	fight_result = BestTime.record(fight_tick)
	hud.show_boss_down(fight_result)
	hud.show_save_warning(BestTime.warning)
	if Session.active:
		_after_countdown = AFTER_STORY_DELAY


## A10: after the after-scene, the end screen shows this fight's result.
func _to_end_screen() -> void:
	Session.last_result = fight_result
	get_tree().change_scene_to_file(Session.END_SCREEN)
