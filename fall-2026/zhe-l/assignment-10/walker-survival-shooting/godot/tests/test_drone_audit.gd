# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
extends SceneTree  # Extends SceneTree: run directly with --script, it loads the raid map itself
## The audit Assignment 10 requires (brief section 1): a case neither Assignment 9's tests nor the agent's tests covered: while the player character is looking at the lock panel, can the drone still see him?
## While looking at the lock panel, Humanoid.set_hidden_locally(true) hides the player character's look on this machine, and the 9 sight points hang on bones inside that look.
## "Hidden on this machine" should only be about the picture; it must not make the enemy unable to see. Following the Module 14 way: only read get_state(), the exposed fraction and the positions, and print the positions.
## It also measures predicted failure number 4 of brief section 6: the exposed fraction with the extraction door closed, open, and with loose parts in between (this is not the audit itself).
## Usage: ./scripts/run-test.sh test_drone_audit.gd 60


# ============================================================
# Constants
# ============================================================
const RAID_MAP := "res://maps/drone_test/drone_test_layout.tscn"  # The raid map (Assignment 9's test map, used directly as the raid map in Assignment 10)
const DRONE_AT := Vector3(-5.0, 0.3, 59.0)  # Where the drone hovers during the audit: inside the SouthLeft tunnel, 7 m in front of the extraction door, 1.8 m above the tunnel floor
const BEHIND_DOOR := Vector3(-5.0, -1.5, 68.0)  # A position in the extraction point behind the door
const SITTING_DROP := 0.3  # After sitting down, the head must be at least this much lower than when standing (metres) for the bone pose to count as having followed the animation
const EPS := 0.001  # How close two exposed fractions must be to count as the same


# ============================================================
# Member variables
# ============================================================
var _passes := 0  # How many checks passed
var _failures := 0  # How many checks failed; at the end it becomes the exit code
var _map: Node = null  # The raid map
var _drone: PatrolDrone = null  # The drone body in the map
var _brain: PatrolDroneBrain = null  # The drone's brain
var _player: Humanoid = null  # The player character's body
var _player_brain: PlayerController = null  # The player character's brain: it opens the lock panel
var _lock: KeypadLock = null  # The keypad lock on the extraction door


# ============================================================
# Engine callbacks
# ============================================================
## Godot calls this once when this script starts as the SceneTree.
func _initialize() -> void:
	_run()


# ============================================================
# Feature functions
# ============================================================
## _initialize() calls this: loads the raid map, does the audit and the three side measurements in order, and finally prints the summary and quits.
func _run() -> void:
	await process_frame  # First we wait until the autoloads are ready
	change_scene_to_file(RAID_MAP)  # Switch to the raid map
	await _frames(10)  # Wait until every node in the map is in the scene tree and has run _ready()
	_map = current_scene  # Remember the map
	_drone = _map.get_node("PatrolDrone")  # The only drone in the map
	_brain = _drone.get_node("Brain")  # Its brain
	_player = get_nodes_in_group(PlayerController.PLAYER_GROUP)[0]  # The player character in the map
	_player_brain = _find_player_brain()  # The player character's brain
	_lock = _map.get_node("Extraction/ExitDoor/Lock")  # The lock on the extraction door
	_freeze_drone()  # First we park the drone in front of the door, facing the lock; we call the central calculation ourselves to measure the exposed fraction
	await _check_lock_panel()  # Audit: can it still see him while he looks at the lock panel
	await _check_pose_while_hidden()  # The risk to verify in the audit: while hidden, does the bone pose still update
	await _check_loot_between()  # Side measurement: loose parts in between
	await _check_exit_door()  # Side measurement: the extraction door closed and open
	_finish()  # Print the summary and exit according to the result


## Audit: the player character stands in front of the lock, inside the drone's discovery zone; first we measure the exposed fraction once, then open the lock panel and measure once more; the two must be the same;
## then we let the drone's brain really run, and see whether it goes into "discovered" while the panel is open.
func _check_lock_panel() -> void:
	print("== Audit: can the drone still see him while he looks at the lock panel ==")
	var spot := await _find_lock_spot()  # Find a position from which pressing F opens the lock panel
	_check("Found a position in front of the lock from which the panel can be opened", spot != Vector3.INF)
	_aim_drone_at_player()  # The drone's nose points at the player character
	await _frames(2)
	var before := _measure()  # Measure once while the panel is not open
	_print_sight("panel closed", before)
	_check("Panel closed: inside the discovery zone, it is \"discovered\"", before.level == DroneSight.Level.DISCOVERED)
	_player.interacted.emit(_lock)  # The body has finished interacting with F; the player character's brain hears it and pops up the lock panel
	await _frames(10)
	_check("Lock panel open: the player character's look is hidden on this machine", not _player.get_node("Visual").visible)
	var during := _measure()  # Measure again while the panel is open
	_print_sight("panel open", during)
	_check("Panel open: the exposed fraction is the same as when closed (suspicion zone)", absf(during.suspicion_exposed - before.suspicion_exposed) < EPS)
	_check("Panel open: the exposed fraction is the same as when closed (discovery zone)", absf(during.discovery_exposed - before.discovery_exposed) < EPS)
	_check("Panel open: still \"discovered\"", during.level == DroneSight.Level.DISCOVERED)
	_drone.set_physics_process(true)  # Let the drone's body and brain really run
	_brain.set_physics_process(true)
	await _frames(30)  # The brain looks for half a second
	print("  Drone at %s, player character at %s, state %d" % [_drone.global_position, _player.global_position, _brain.get_state()])
	_check("While the panel is open, the real brain goes into \"discovered\"", _brain.get_state() == PatrolDroneBrain.State.DISCOVERED)
	_check("The panel stayed open (the brain did not close it for another reason)", not _player.get_node("Visual").visible)
	_player_brain._close_lock_panel()  # Close the panel, and the body shows again
	_freeze_drone()  # Park the drone in front of the door again, to keep measuring afterwards


## The risk the audit has to verify (brief section 6): while the look is not shown, does the bone pose still update. If not, the 9 points would stay where they were the moment he was hidden.
## Method: after hiding, make the player character sit down; the head point must drop with it.
func _check_pose_while_hidden() -> void:
	print("== Audit: while hidden, do the sight points still follow the animation ==")
	var standing_head := _player.get_sight_points()[0].y - _player.global_position.y  # How high the head is above the soles when standing
	_player.set_hidden_locally(true)  # Hide on this machine, as when looking at the lock panel
	_player.sit_down(_player.global_transform)  # Sit down on the spot (the sitting pose of the start screen)
	await _frames(40)
	var sitting_head := _player.get_sight_points()[0].y - _player.global_position.y  # How high the head is above the soles when sitting
	print("  Head above the soles: standing %.3f m, sitting while hidden %.3f m" % [standing_head, sitting_head])
	_check("Sitting while hidden, the head point dropped with it (the bone pose updates as usual)", standing_head - sitting_head > SITTING_DROP)
	_player.set_hidden_locally(false)  # Show again
	_player.stand_up()  # Stand up
	await _frames(60)


## Side measurement (predicted failure number 4): loose parts (things on the ground that can be picked up) between the drone and the player character must not block the sight.
func _check_loot_between() -> void:
	print("== Side measurement: loose parts in between ==")
	_player.global_position = Vector3(-5.0, -1.5, 63.0)  # The player character stands in front of the door
	_aim_drone_at_player()
	await _frames(2)
	var item: Node3D = _map.get_node("Loot/IronBoard")  # Take an iron plate as the example
	var item_home := item.global_position  # Remember its original position
	var clear := _measure()  # With nothing in between
	item.global_position = _drone.get_eye_transform().origin.lerp(_player.global_position + Vector3.UP, 0.5)  # Put the iron plate exactly in the middle of the line of sight
	await _frames(2)
	var blocked_by_item := _measure()  # With the iron plate in between
	_print_sight("no loose parts in between", clear)
	_print_sight("iron plate exactly in the middle of the line of sight (%s)" % item.global_position, blocked_by_item)
	_check("Loose parts do not block the sight: the exposed fraction is the same", absf(clear.suspicion_exposed - blocked_by_item.suspicion_exposed) < EPS)
	item.global_position = item_home  # Put it back


## Side measurement (predicted failure number 4): the player character stands in the extraction point behind the door; while the door is locked it blocks him and he cannot be seen; once the door is open he can.
func _check_exit_door() -> void:
	print("== Side measurement: the extraction door closed and open ==")
	_player.global_position = BEHIND_DOOR  # The player character stands behind the door
	_aim_drone_at_player()
	await _frames(2)
	var closed := _measure()  # Door closed
	_print_sight("door closed", closed)
	_check("Door closed: not a single point can be seen", closed.suspicion_exposed < EPS)
	_check("Door closed: not seen", closed.level == DroneSight.Level.NONE)
	for digit: String in _lock.code:  # Enter the code
		_lock.press_key(int(digit))
	_lock.try_open()  # Turn the door handle, and the door opens
	await _frames(120)  # Wait until the door has finished opening
	var opened := _measure()  # Door open
	_print_sight("door open", opened)
	_check("Door open: the player character can be seen", opened.suspicion_exposed > EPS)
	_check("Door open: not \"not seen\"", opened.level != DroneSight.Level.NONE)


## Finds the player character's brain (the PlayerController under the player character's body).
func _find_player_brain() -> PlayerController:
	for child in _player.get_children():  # We look at the player character's children one by one
		if child is PlayerController:  # The one that is the player's brain is it
			return child
	return null


## Parks the drone at DRONE_AT: switching off the body's and brain's physics frames means it does not fly, turn or fire; we call the central calculation ourselves.
func _freeze_drone() -> void:
	_brain.set_physics_process(false)  # The brain no longer decides every frame
	_drone.set_physics_process(false)  # The body no longer moves
	_drone.global_position = DRONE_AT  # Put it in front of the door


## Turns the drone's nose toward the middle of the player character's body (1 m above the soles).
func _aim_drone_at_player() -> void:
	var target := _player.global_position + Vector3.UP  # The middle of the player character's body
	_drone.global_transform = Transform3D(Basis.looking_at(target - DRONE_AT, Vector3.UP), DRONE_AT)  # The nose (-Z) points at it


## Calls the central calculation DroneSight.calculate() once with the same parameters as the brain, and hands back the result (lights on).
func _measure() -> DroneSight:
	var exclude: Array[RID] = [_drone.get_rid(), _player.get_rid()]  # As with the brain, the rays skip the drone's and the player character's own colliders
	var space := _drone.get_world_3d().direct_space_state  # The physics world the rays are cast in
	return DroneSight.calculate(_brain.sight_data, _drone.get_eye_transform(), space, _player, true, exclude)


## In front of the lock, tries a few positions from near to far, and finds one where the lock says "can interact"; if none is found, hands back Vector3.INF.
func _find_lock_spot() -> Vector3:
	for i in 20:  # Starting 0.2 m from the door and going outward, stepping back 0.1 m each time
		var spot := Vector3(-5.0, -1.5, 65.8 - 0.1 * i)  # The door is at z = 66
		_player.global_position = spot
		await _frames(2)  # Wait for the physics update of the overlap with the range
		if _lock.can_interact(_player):  # If the lock says it can interact,
			return spot  # we use this position
	return Vector3.INF


## Prints one measurement: the drone's and the player character's positions, the two exposed fractions and the level (Module 14: print the positions).
func _print_sight(label: String, sight: DroneSight) -> void:
	print("  %s: drone camera %s, player character %s, distance %.2f m, suspicion-zone exposure %.3f, discovery-zone exposure %.3f, level %d" % [label, _drone.get_eye_transform().origin, _player.global_position, sight.distance, sight.suspicion_exposed, sight.discovery_exposed, sight.level])


## Waits n physics frames.
func _frames(n: int) -> void:
	for i in n:
		await physics_frame


## Records one check: prints PASS if it passed, FAIL if not.
func _check(label: String, ok: bool) -> void:
	if ok:
		_passes += 1
		print("  PASS  " + label)
	else:
		_failures += 1
		print("  FAIL  " + label)


## Prints the summary, and sets the exit code by whether anything failed.
func _finish() -> void:
	print("test_drone_audit: %d PASS, %d FAIL" % [_passes, _failures])
	quit(1 if _failures > 0 else 0)
