# ============================================================
# Class declaration: the class name, what we extend, what the whole script does
# ============================================================
extends SceneTree  # we extend SceneTree: it runs directly with --script, and it loads the raid map itself
## The tablet's three sound effects (made in Assignment 2, wired into the game on 2026-12-21): with the real tablet key (Tab short press, long press) and real mouse clicks, we count which sound TabletSounds starts to play each time.
## We check the event map decided in Assignment 2: taking it out plays power-on, putting it away plays power-off, switching between one hand and two hands plays nothing, a left click that hits the screen plays the button sound, a right click plays nothing;
## and Assignment 2's predicted failure 3, "the tablet sound plays twice": a long press from put-away straight to two hands plays the power-on sound only once.
## Last we check that "sound never decides game state": with the master volume muted, the tablet is still taken out and put away as usual.
## Usage: ./scripts/run-test.sh test_tablet_sounds.gd 60


# ============================================================
# Constants
# ============================================================
const MAP_SCENE := "res://maps/drone_test/drone_test_layout.tscn"  # the raid map: the player is in it
const SHORT_FRAMES := 5  # how many frames a short press is held (released within 0.4 seconds counts as short)
const LONG_FRAMES := 40  # how many frames a long press is held (more than 0.4 seconds = 24 frames counts as long)
const SETTLE_FRAMES := 60  # how many frames we wait after a state change, so the raise and lower clips finish playing


# ============================================================
# Member variables
# ============================================================
var _passes := 0  # how many checks passed
var _failures := 0  # how many checks failed; at the end it becomes the exit code
var _body: Humanoid = null  # the player's body
var _sounds: TabletSounds = null  # the sound player on the player's tablet
var _heard: Array[AudioStream] = []  # the sounds that started playing in this stretch, in order


# ============================================================
# Engine callbacks
# ============================================================
## Godot calls this once when this script starts as a SceneTree.
func _initialize() -> void:
	_run()


# ============================================================
# Feature functions
# ============================================================
## Called by _initialize(): we load the map, press keys and click in order, and for each stretch we count which sounds played.
func _run() -> void:
	await process_frame  # first we wait for all the autoloads to be ready
	change_scene_to_file(MAP_SCENE)  # switch to the raid map
	await _frames(10)
	_body = get_nodes_in_group(PlayerController.PLAYER_GROUP)[0]  # the player in the map
	_sounds = _body.get_node("Visual/human_model/main_character/rig/Skeleton3D/TabletBone/TabletMount/TabletSounds")  # the sound player on his tablet
	_sounds.sound_started.connect(func(sound: AudioStream) -> void: _heard.append(sound))  # every time a sound starts playing we make a note
	await _frames(30)
	print("== Taking out, switching hands, putting away ==")
	await _press_tablet(SHORT_FRAMES)  # short press: put away → one hand
	_expect("Short press takes it out (one hand)", Humanoid.TabletHold.ONE_HAND, [_sounds.power_on_sound])
	await _press_tablet(LONG_FRAMES)  # long press: one hand → two hands
	_expect("Long press switches to two hands", Humanoid.TabletHold.TWO_HAND, [])
	print("== Clicking the tablet screen ==")
	await _click(MOUSE_BUTTON_LEFT)  # left click in the exact middle of the picture (with two hands the tablet screen is in the middle)
	_expect("Left click hits the screen", Humanoid.TabletHold.TWO_HAND, [_sounds.button_sound])
	await _click(MOUSE_BUTTON_RIGHT)  # right click
	_expect("Right click on the screen (the error sound is not made yet, so no sound)", Humanoid.TabletHold.TWO_HAND, [])
	print("== Putting it away ==")
	await _press_tablet(SHORT_FRAMES)  # short press: two hands → one hand
	_expect("Short press switches back to one hand", Humanoid.TabletHold.ONE_HAND, [])
	await _press_tablet(SHORT_FRAMES)  # short press: one hand → put away
	_expect("Short press puts it away", Humanoid.TabletHold.NONE, [_sounds.power_off_sound])
	print("== Assignment 2's predicted failure 3: playing twice ==")
	await _press_tablet(LONG_FRAMES)  # long press: put away → two hands (for the first 0.4 seconds of holding we do not know yet whether it is a short or a long press)
	_expect("Long press from put-away straight to two hands: power-on plays only once", Humanoid.TabletHold.TWO_HAND, [_sounds.power_on_sound])
	print("== Muting does not change the game ==")
	AudioServer.set_bus_mute(AudioServer.get_bus_index(&"Master"), true)  # mute the master volume
	await _press_tablet(LONG_FRAMES)  # long press: two hands → put away
	_expect("While muted, a long press still puts it away", Humanoid.TabletHold.NONE, [_sounds.power_off_sound])
	await _press_tablet(SHORT_FRAMES)  # short press: put away → one hand
	_expect("While muted, a short press still takes it out", Humanoid.TabletHold.ONE_HAND, [_sounds.power_on_sound])
	AudioServer.set_bus_mute(AudioServer.get_bus_index(&"Master"), false)  # unmute
	_finish()


## Holds the tablet key for frames frames and releases it, then waits for the clip to finish playing. It goes through the brain just like the player pressing Tab.
func _press_tablet(frames: int) -> void:
	_heard.clear()  # we count this stretch from the start
	Input.action_press(&"tablet")  # press
	await _frames(frames)
	Input.action_release(&"tablet")  # release
	await _frames(SETTLE_FRAMES)


## Presses a mouse button in the middle of the picture and releases it (push_input goes into _unhandled_input just like the real mouse).
func _click(button: MouseButton) -> void:
	_heard.clear()  # we count this stretch from the start
	var center := Vector2(root.size) / 2.0  # the middle of the picture
	for pressed: bool in [true, false]:  # first press, then release
		var event := InputEventMouseButton.new()
		event.button_index = button
		event.pressed = pressed
		event.position = center
		event.global_position = center
		root.push_input(event)
		await _frames(2)
	await _frames(5)


## Checks the result of a stretch: the tablet state is right, and the sounds that started in this stretch are exactly expected (both the count and the order are right).
func _expect(label: String, hold: Humanoid.TabletHold, expected: Array) -> void:
	var names := _heard.map(func(s: AudioStream) -> String: return s.resource_path.get_file())  # for printing: which files played
	print("  %s: tablet state %d, played %s" % [label, _body.get_tablet_hold(), names])
	_check(label + ": the tablet state is right", _body.get_tablet_hold() == hold)
	_check(label + ": the sounds are right (%d of them)" % expected.size(), _heard == expected)


## Waits n physics frames.
func _frames(n: int) -> void:
	for i in n:
		await physics_frame


## Records one check: a pass prints PASS, a failure prints FAIL.
func _check(label: String, ok: bool) -> void:
	if ok:
		_passes += 1
		print("  PASS  " + label)
	else:
		_failures += 1
		print("  FAIL  " + label)


## Prints the summary and decides the exit code by whether anything failed.
func _finish() -> void:
	print("test_tablet_sounds: %d PASS, %d FAIL" % [_passes, _failures])
	quit(1 if _failures > 0 else 0)
