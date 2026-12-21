# ============================================================
# Class declaration: the class name, what we extend, what the whole script does
# ============================================================
extends SceneTree  # we extend SceneTree: we run it directly with --script, no scene needed; it loads base.tscn itself
## Test of the keypad lock panel on the door: we load the real base.tscn (a real player, a real brain, a real test door), put the player in front of the lock,
## and use simulated F presses, mouse clicks, the small number keypad and Esc to operate the panel, then see what the lock, the display, the "X" button and the door's look do.
## We never call the lock's press_key() / try_open() / clear_entered() directly; everything goes through the player's input.
## What we check:
##   1 F opens the panel and the "X" appears; clicking the number keys with the mouse and the small number keypad both enter digits, the row of digits on the main keyboard does not count;
##   2 clicking the door handle with a wrong code: the entry is cleared, the display flashes the wrong digits a few times and then goes back to dashes, the lock stays locked;
##   3 clicking the "X", pressing Esc and walking out of range all close the panel and clear the half-typed digits;
##   4 clicking the door handle with the right code: the lock opens, the collision that blocks the way turns off, the panel closes by itself after a moment, and the prompt becomes "close door";
##      when the model has animations, HandleTurn plays first and then DoorOpen (the real animations Codex made in the model); on a wrong code HandleRattle plays;
##   5 pressing F with the door open closes it: if the door has not finished opening, the close animation starts from the same angle and runs back; the collision returns, the lock locks again, and pressing F again shows the panel;
##   6 Locke capture: the recording the lock hands over has the right length and carries no code, and Locke's Fourier transform reads the code out with the correct slicing; a lock with an empty code picks a random one by itself.
## Run: ./scripts/run-test.sh test_keypad_lock_panel.gd 60
## What it cannot prove: whether the picture looks right (headless does not draw), whether the real Codex animations look good;
## whether the mouse was locked again (headless does not support changing the mouse mode; the "Not supported by this display server" in the log is printed by that and by the search for keyboard letters).

# ============================================================
# Constants: scene, timing
# ============================================================
const BASE_SCENE := "res://maps/test_all/base.tscn"  # the real main scene, the same one the game runs
const SETTLE_FRAMES := 20  # how many frames we wait after placing the player, so he lands and enters the lock's range
const STEP_FRAMES := 3  # how many frames we wait after each action, so the brain, the lock and the display have all finished handling it
const FLASH_DONE_FRAMES := 70  # how many frames we wait after a wrong code (about 1.2 seconds), so the flashing has certainly finished (3 flashes x 0.3 seconds = 0.9 seconds)
const FAR_AWAY := 3.0  # how far (metres) we move the player away, certainly outside the lock's range

var _failures := 0  # how many checks failed; at the end we turn it into the exit code
var _passes := 0  # how many checks passed
var _player: Humanoid  # the real player body
var _brain: PlayerController  # the real player brain
var _lock: KeypadLock  # the lock on the test door
var _display: Node3D  # the lock's display (keypad_lock_display.gd)
var _visual: Node3D  # the door's look (locked_door_visual.gd)
var _rejected: Array[String] = []  # every time the lock sends entry_rejected we record the wrong digits
var _opened_count := 0  # how many times the lock sent opened


# ============================================================
# Engine callbacks
# ============================================================
## Godot calls this once when the script starts as a SceneTree. We start the whole test from here.
func _initialize() -> void:
	_run()


# ============================================================
# Feature functions: the parts of the test
# ============================================================
## Called by _initialize(): we build the scene, then test one part after another, and at the end print the summary and exit.
func _run() -> void:
	var scene := (load(BASE_SCENE) as PackedScene).instantiate()  # first we load the real main scene
	root.add_child(scene)  # put it into the scene tree
	await _frames(2)  # wait for it to be ready
	_player = get_nodes_in_group(&"players")[0] as Humanoid  # the player's body is in the players group
	_brain = _player.get_node("PlayerController") as PlayerController  # the brain is a child node of the body
	var door := scene.get_node("TestDoor")  # the test door
	_lock = door.get_node("Lock") as KeypadLock  # the lock on the door
	_display = _lock.model.get_node("KeypadLock/Display")  # the display on the lock model
	_visual = door.get_node("Visual")  # the door's look
	_lock.entry_rejected.connect(func(wrong: String) -> void: _rejected.append(wrong))  # record every wrong code
	_lock.opened.connect(func() -> void: _opened_count += 1)  # record how many times it opened
	await _stand_at_lock()  # then put the player in front of the lock

	await _test_facing_away()
	await _test_one_hand()
	await _test_input_and_wrong_code()
	await _test_close_ways()
	await _test_open()
	await _test_capture()
	print("PASS %d  FAIL %d" % [_passes, _failures])
	quit(1 if _failures > 0 else 0)  # if anything failed we use exit code 1


## 0: standing in range in front of the lock but with our back to it: no interact prompt, and pressing F does not pop up the panel (decided by the user on 2026-12-18). At the end we turn back to face the lock.
func _test_facing_away() -> void:
	var facing := _player._facing_yaw  # remember the direction we face now, towards the lock
	_player._facing_yaw = facing + PI  # turn around, our back to the lock
	await _frames(2)  # wait for the brain to update the interact prompt once
	_check(_brain._interact_prompt._label.text == "", "With our back to the lock there is no interact prompt (%s)" % _brain._interact_prompt._label.text)
	await _press_key(KEY_F)  # press F with our back turned
	_check(_brain._lock_panel == null, "Pressing F with our back to the lock does not pop up the panel")
	_player._facing_yaw = facing  # turn back to face the lock
	await _frames(2)
	_check(_brain._interact_prompt._label.text.ends_with(tr("UI_INTERACT_SHOW_KEYPAD")), "Turned back to face the lock, the prompt shows again (%s)" % _brain._interact_prompt._label.text)


## 0b: holding the tablet in one hand can also press F (decided by the user on 2026-12-19): there is a prompt, F pops up the panel, and after pressing F again to close it the tablet is still in the hand. At the end we put the tablet away.
func _test_one_hand() -> void:
	await _press_key(KEY_TAB)  # short press of the tablet key: take the tablet out in one hand
	await _wait_raised()  # wait for the one-hand raise to finish playing (we cannot interact during the raise frames)
	_check(_player.get_tablet_hold() == Humanoid.TabletHold.ONE_HAND, "After a short press of Tab we hold the tablet in one hand")
	_check(_brain._interact_prompt._label.text.ends_with(tr("UI_INTERACT_SHOW_KEYPAD")), "There is also a prompt while holding the tablet in one hand (%s)" % _brain._interact_prompt._label.text)
	await _press_key(KEY_F)  # press F while holding it in one hand
	_check(_brain._lock_panel == _lock, "Pressing F with the tablet in one hand pops up the lock's panel")
	await _press_key(KEY_F)  # press F again to close the panel
	_check(_brain._lock_panel == null and _player.get_tablet_hold() == Humanoid.TabletHold.ONE_HAND, "Pressing F again closes the panel, the tablet is still in the hand")
	await _press_key(KEY_TAB)  # short press of the tablet key: put the tablet away
	await _frames(SETTLE_FRAMES * 2)  # wait for the animation of putting it back on the belt to finish
	_check(_player.get_tablet_hold() == Humanoid.TabletHold.NONE, "Another short press of Tab puts the tablet away")


## 1 and 2: open with F, click keys, the small keypad, the main keyboard digits, and click the door handle with a wrong code.
func _test_input_and_wrong_code() -> void:
	await _press_key(KEY_F)  # press F
	_check(_brain._lock_panel == _lock, "F opened this lock's panel")
	_check(_hud_shown(), "When the panel is open the X in the top right appears")
	await _click_mesh(_lock.model.get_node("KeypadLock/Key_9"))  # click key 9 with the mouse
	await _press_key(KEY_KP_8)  # press 8 on the small number keypad
	await _press_key(KEY_5)  # the 5 on the main keyboard row (should not count)
	_check(_lock.get_entered() == "98", "The mouse click on 9 and the keypad 8 both went in, the main keyboard 5 did not count (the entry is %s)" % _lock.get_entered())
	await _click_mesh(_lock.model.get_node("KeypadLock/HandlePivot/Lever"))  # click the door handle: the code is wrong
	_check(_lock.get_entered() == "", "After a wrong code the lock cleared the entry")
	_check(_rejected == ["98"], "The lock reported the wrong entry was 98 (%s)" % [_rejected])
	_check(not _lock.is_open(), "After a wrong code the lock is still locked")
	_check(_visual._lock_player.current_animation == &"HandleRattle", "After a wrong code the door handle plays the can't-turn animation")
	_check(_digit_text(0) == "9" and _digit_text(1) == "8" and not _slot_visible(0), "While the flash is lit the display shows the wrong 9 8")
	await _frames(FLASH_DONE_FRAMES)  # wait for the flashing to finish
	_check(_digit_text(0) == "" and _slot_visible(0) and _slot_visible(3), "After the flashing it returns to four dashes")
	_check(_brain._lock_panel == _lock, "After a wrong code the panel is still open, so we can keep typing")


## 3: clicking X, pressing Esc and walking out of range all close the panel and clear the half-typed digits. The panel is open at this point.
func _test_close_ways() -> void:
	await _press_key(KEY_KP_1)  # type one digit
	await _click_control(_brain._lock_panel_hud.get_node("CloseButton"))  # click X
	_check(_brain._lock_panel == null, "Clicking X closed the panel")
	_check(not _hud_shown(), "After closing, the X is hidden")
	_check(_lock.get_entered() == "", "Clicking X to close the panel cleared the half-typed digits")
	await _press_key(KEY_F)  # open it again
	await _press_key(KEY_KP_2)  # type one digit
	await _press_key(KEY_ESCAPE)  # Esc
	_check(_brain._lock_panel == null and _lock.get_entered() == "", "Esc closes the panel and clears it")
	await _press_key(KEY_F)  # open it again
	await _press_key(KEY_KP_3)  # type one digit
	_player.global_position += _lock.global_basis.z * FAR_AWAY  # push the player straight out in front of the lock (as if something else pushed him away)
	await _frames(STEP_FRAMES)  # wait for the physics to update the range
	_check(_brain._lock_panel == null and _lock.get_entered() == "", "Walking out of range closes the panel by itself and clears it")
	await _stand_at_lock()  # put him back in front of the lock


## 4: click the door handle with the right code, and look at the lock's state and the order the look plays things in.
func _test_open() -> void:
	var lock_player: AnimationPlayer = _visual._lock_player  # the animation player inside the lock model (Godot built it when importing the .glb)
	var door_player: AnimationPlayer = _visual._door_player  # the animation player inside the door model
	_check(lock_player != null and door_player != null, "Both models have an animation player")
	await _press_key(KEY_F)  # open the panel
	for digit in _lock.code:  # type the code digit by digit on the small keypad
		await _press_key(KEY_KP_0 + int(digit))
	await _click_mesh(_lock.model.get_node("KeypadLock/HandlePivot/Lever"))  # click the door handle
	_check(_lock.is_open() and _opened_count == 1, "With the right code the lock opened (opened was sent %d times)" % _opened_count)
	_check(_lock.blocker.disabled, "The collision that blocks the way turned off")
	_check(lock_player.current_animation == &"HandleTurn" and not door_player.is_playing(), "First the handle turns, the door has not moved yet")
	_check(_brain._lock_panel == _lock, "Right after unlocking the panel is still open, so the player sees the handle clearly")
	await _frames(int((lock_player.get_animation(&"HandleTurn").length + 0.1) * 60))  # wait for the handle to finish turning
	_check(door_player.current_animation == &"DoorOpen", "After the handle finishes turning the door opens")
	await _frames(int(_brain.unlocked_panel_seconds * 60) - int((lock_player.get_animation(&"HandleTurn").length + 0.1) * 60))  # wait further until the panel's stay time is up (counted from clicking the handle)
	_check(_brain._lock_panel == null, "A moment after unlocking the panel closes by itself")
	_check(_brain._interact_prompt._label.text.ends_with(tr("UI_INTERACT_CLOSE_DOOR")), "With the door open the prompt becomes close door (%s)" % _brain._interact_prompt._label.text)
	await _test_close_door(door_player)


## 5: pressing F to close the door while it is still opening outward. Called by _test_open() right after the panel closed by itself.
func _test_close_door(door_player: AnimationPlayer) -> void:
	var closed_count := [0]  # how many times the lock sent closed (kept in an array so the small function below can change it)
	_lock.closed.connect(func() -> void: closed_count[0] += 1)
	var open_left := door_player.current_animation_length - door_player.current_animation_position  # how many seconds of the open animation were left before pressing F
	_check(door_player.current_animation == &"DoorOpen" and open_left > 0.05, "When F was pressed the door had not finished opening (%.2f seconds left)" % open_left)
	await _press_key(KEY_F)  # press F to close the door
	_check(not _lock.is_open() and closed_count[0] == 1, "Pressing F closed the door and the lock locked again")
	_check(not _lock.blocker.disabled, "The collision that blocks the way came back")
	_check(_brain._lock_panel == null, "Closing the door did not pop up the lock's panel")
	_check(door_player.current_animation == &"DoorClose", "The close animation plays")
	_check(door_player.current_animation_position < open_left + 0.1, "The close starts from the door's angle at that moment (the close reached %.2f seconds, the open had %.2f seconds left)" % [door_player.current_animation_position, open_left])
	await _frames(int(door_player.current_animation_length * 60))  # wait for the door to finish closing
	await _press_key(KEY_F)  # press F again
	_check(_brain._lock_panel == _lock and _lock.get_entered() == "", "After the door closed, pressing F shows the panel again, and the code must be typed again")
	await _press_key(KEY_ESCAPE)  # close the panel


## 6: Locke capture. First with the test door (its code is empty in the scene and random on every run), then place a new door with an empty code.
func _test_capture() -> void:
	var recording := _lock.capture()  # capture once, the way Locke does
	var samples: PackedFloat32Array = recording[KeypadLock.KEY_SAMPLES]
	var rate: int = recording[KeypadLock.KEY_SAMPLE_RATE]
	var symbol := _lock._symbol_seconds  # how many seconds each digit of this lock sends (the test peeks; the player has to find it in the waveform)
	var expected := (symbol * _lock.code.length() * KeypadLock.MIN_CYCLES + _lock.tail_seconds) * rate  # how many samples two rounds + the tail should have
	_check(samples.size() == expected, "The recording length is two rounds + the tail (%d samples)" % samples.size())
	_check(recording[KeypadLock.KEY_DIGIT_COUNT] == 4 and not recording.has("code"), "The recording says the code has 4 digits and does not contain the code")
	_check(_read_code(samples, rate, symbol, 4) == _lock.code, "Sliced the correct way, the code reads out as %s" % _read_code(samples, rate, symbol, 4))
	var door := (load("res://world/doors/test_door.tscn") as PackedScene).instantiate()  # place one more new door
	var lock := door.get_node("Lock") as KeypadLock
	lock.code = ""  # the code is empty
	root.add_child(door)  # when it enters the scene tree the lock's _ready() picks a random one
	_check(lock.code.length() == 4 and lock.code.is_valid_int(), "A lock with an empty code picked a random 4-digit code by itself (%s)" % lock.code)
	var random_recording := lock.capture()
	_check(_read_code(random_recording[KeypadLock.KEY_SAMPLES], rate, lock._symbol_seconds, 4) == lock.code, "The random code can be read out too")
	door.queue_free()


## Reads the first round of the recording with Locke's Fourier transform: we cut one piece per digit, see which frequency is highest, and turn it back into a digit (10 Hz is 0).
func _read_code(samples: PackedFloat32Array, rate: int, symbol: int, count: int) -> String:
	var result := ""  # start from empty
	for i in count:  # read digit by digit
		var best_hz := 0  # the highest frequency in this piece
		var best := -1.0  # its height
		for hz in range(LockeSignal.LOWEST_HZ, LockeSignal.HIGHEST_HZ + 1):  # we look at every frequency from 1 to 10 Hz
			var amplitude := LockeMath.amplitude_at(samples, i * symbol * rate, symbol * rate, rate, hz)  # how high this piece is at this frequency
			if amplitude > best:  # if it is higher than the highest so far
				best = amplitude
				best_hz = hz
		result += str(0 if best_hz == LockeSignal.ZERO_DIGIT_HZ else best_hz)  # 10 Hz is 0, any other frequency is the digit itself
	return result


# ============================================================
# Small helpers
# ============================================================
## Puts the player half a metre in front of the lock, facing the lock, standing on the ground, and waits for him to settle.
func _stand_at_lock() -> void:
	var spot := _lock.global_position + _lock.global_basis.z * 0.5  # half a metre straight in front of the lock (the lock's front faces its own +Z)
	_player.global_position = Vector3(spot.x, _lock.get_parent().global_position.y + 0.05, spot.z)  # the height is a tiny bit above the door's ground
	var to_lock := -_lock.global_basis.z  # the direction from the player looking at the lock (the lock's front faces +Z, so looking at it is -Z)
	_player._facing_yaw = atan2(-to_lock.x, -to_lock.z)  # make the character face the lock: with our back to it we cannot press F (decided by the user on 2026-12-18)
	_player.velocity = Vector3.ZERO  # no leftover speed from before
	await _frames(SETTLE_FRAMES)  # wait for him to land and enter the lock's range


## Presses a key on the keyboard and releases it (both the position and the letter are filled with this key), then waits a few frames.
func _press_key(key: Key) -> void:
	var down := InputEventKey.new()  # first we make a "key down" event
	down.keycode = key  # the letter printed on the key (Esc's ui_cancel is recognised by this)
	down.physical_keycode = key  # the key's position on the keyboard (F and the small number keypad are recognised by this)
	down.pressed = true  # it is a press
	Input.parse_input_event(down)  # hand it to Godot, as if the real keyboard was pressed
	await _frames(1)  # hold it for one frame
	var up := down.duplicate() as InputEventKey  # then we copy it to be the "release"
	up.pressed = false  # it is a release
	Input.parse_input_event(up)  # hand it to Godot
	await _frames(STEP_FRAMES)  # wait for the brain, the lock and the display to finish handling it


## Clicks the exact middle of a mesh with the mouse: first we work out where it is on the screen with the player camera (logical size 2048 x 1152), then convert that to pixels on the window and click.
func _click_mesh(mesh: MeshInstance3D) -> void:
	var center := mesh.global_transform * mesh.get_aabb().get_center()  # where the centre of the mesh's bounding box is in the world
	await _click_logical(_brain._camera.unproject_position(center))  # wherever the player camera sees it on the screen, we click there


## Clicks the exact middle of a button with the mouse (its position is already in the logical size).
func _click_control(control: Control) -> void:
	await _click_logical(control.get_global_rect().get_center())  # the centre of the button's rectangle


## Presses and releases the left mouse button at a position in the logical size. When the window is smaller than the logical size, the event must use pixels on the window, so we convert first.
func _click_logical(logical: Vector2) -> void:
	var window_position := root.get_final_transform() * logical  # first we convert the position in the logical size into pixels on the window
	var down := InputEventMouseButton.new()  # make a "mouse down" event
	down.button_index = MOUSE_BUTTON_LEFT  # the left button
	down.position = window_position  # at this position
	down.global_position = window_position
	down.pressed = true  # it is a press
	Input.parse_input_event(down)  # hand it to Godot
	await _frames(1)  # hold it for one frame
	var up := down.duplicate() as InputEventMouseButton  # then we copy it to be the "release" (a button only counts as clicked if both press and release are on it)
	up.pressed = false
	Input.parse_input_event(up)
	await _frames(STEP_FRAMES)  # wait for the handling to finish


## Waits for the one-hand raise to finish playing: we stop once the body says "not raising", waiting at most 120 frames (2 seconds).
func _wait_raised() -> void:
	for i in 120:  # wait frame by frame
		if not _player.is_raising_tablet():  # if the raise has finished playing,
			return  # we stop waiting
		await _frames(1)


## Whether the "X" in the top right is currently shown.
func _hud_shown() -> bool:
	return (_brain._lock_panel_hud as CanvasLayer).visible  # it counts if the whole layer is shown


## What the label of digit i on the display says.
func _digit_text(i: int) -> String:
	return _display._digits[i].text  # the label the display puts in front of the digit marker


## Whether the dash of digit i on the display is shown.
func _slot_visible(i: int) -> bool:
	return _display._slots[i].visible  # the digit marker in the model


## Waits count physics frames, then one more process frame (so the camera and animations in _process also take a step).
func _frames(count: int) -> void:
	for i in count:  # wait this many physics frames
		await physics_frame
	await process_frame  # then wait one more process frame


## Records one check: if it passed we count a pass, if not we count a failure, and we print both.
func _check(ok: bool, what: String) -> void:
	if ok:  # if it passed,
		_passes += 1  # we count a pass
		print("PASS  ", what)
	else:  # in other cases,
		_failures += 1  # we count a failure
		print("FAIL  ", what)
