# ============================================================
# Class declaration: what it extends, what the whole script does
# ============================================================
extends SceneTree  # Inherits SceneTree: run directly with --script, and it loads the drone test map itself
## Check for exercise E2: when the player character is inside the discovery zone's frame and the distance ≤ discovery distance × √exposed fraction, the drone enters "Discovered" on the very frame it first sees him;
## when he is only inside the suspicion zone (the frame angle is not enough, or the distance is not close enough) it only enters "Suspicious" (brief section 5).
## The learner completes, in _decide_level() of drone_sight.gd, the condition that decides "Discovered".
## Run (in the exercise project folder): godot --headless --fixed-fps 60 --path . --script res://tests/check_e2_discovered.gd
## The scene holds one player character body, standing still; the test map's ceiling lights are on, so the "lights on, standing" cell is used: discovery distance 10 m, suspicion distance 50 m.
## Each case looks only at the frame on which the drone first sees the player character: after that the drone turns toward him and flies over, and the level changes, which other rules govern.
## We check four cases:
##   1. 8 m straight ahead, fully exposed: Discovered;
##   2. 8 m, 30 degrees to the left: inside the suspicion zone's frame (40 degrees to each side) but outside the discovery zone's frame (24 degrees to each side), only Suspicious;
##   3. 12 m straight ahead: inside both frames, but beyond the discovery distance of 10 m, only Suspicious;
##   4. 9 m, most of the body behind a column: only 3/9 is exposed in the discovery zone, discovery distance = 10 × √(3/9) ≈ 5.8 m, only Suspicious.

# ============================================================
# Constants: scene, positions
# ============================================================
const MAP_SCENE := "res://maps/drone_test/drone_test_layout.tscn"  # The test map for the exercises (a separate copy of the subway map)
const HUMANOID_SCENE := "res://characters/human/humanoid/humanoid.tscn"  # The player character's body (without the player brain, so it stands still)
const DRONE_AT := Vector3(2, 2, -10)  # Where the drone hovers in cases 1–3: the central platform, 2 m above the ground, nose facing -Z
const COVER_DRONE_AT := Vector3(0, 2, 10)  # Where the drone is in case 4: on this side of the column at z = 15
const COVER_PLAYER_AT := Vector3(1, 0, 19)  # Where the player character is in case 4: on the other side of the column, 1 m off to the side, so only a small part of him is exposed
const WAIT_FRAMES := 5  # How many frames each case runs: he should be seen on the first frame; the extra frames are only for safety

# ============================================================
# Member variables: counts
# ============================================================
var _passes := 0  # How many checks passed
var _failures := 0  # How many checks failed; at the end this becomes the exit code


# ============================================================
# Inner classes: small nodes used by the check
# ============================================================
## Recorder: its process_physics_priority is large, so every physics frame it runs after the brain (1) and records the level seen on this frame and the brain's final state.
class Recorder extends Node:
	var brain: PatrolDroneBrain  # The brain to record; _new_scene() connects it
	var rows: Array[Dictionary] = []  # One row per physics frame: the sight result and the state; the case functions look in it for the row where he is first seen

	## Godot calls this every physics frame, after the brain: we record this frame's sight result and state.
	func _physics_process(_delta: float) -> void:
		rows.append({"sight": brain.get_sight(), "state": brain.get_state()})  # The sight result the brain computed on this frame, and its state after it has changed state


# ============================================================
# Engine callbacks: functions Godot calls automatically at set times (entry points)
# ============================================================
## Godot calls this once when the script starts as a SceneTree. We start the whole check from here.
func _initialize() -> void:
	_run()  # The checks are all in _run(); it has to wait for physics frames along the way, so it is written as a separate function


# ============================================================
# Functions: the four cases of the check
# ============================================================
## _initialize() calls it: runs the four cases in order, then prints the summary and quits.
func _run() -> void:
	print("== E2 case 1: 8 m straight ahead, fully exposed, should be Discovered ==")  # The group heading in the log
	await _check_front_close()  # Inside the discovery zone and close enough
	print("== E2 case 2: 8 m, 30 degrees to the left, only inside the suspicion zone's frame, should be Suspicious ==")
	await _check_side_angle()  # The angle is not enough
	print("== E2 case 3: 12 m straight ahead, beyond the discovery distance, should be Suspicious ==")
	await _check_front_far()  # The distance is not close enough
	print("== E2 case 4: 9 m, most of the body behind a column, the discovery distance shrinks by √exposed fraction, should be Suspicious ==")
	await _check_partial_cover()  # Little of him is exposed, so the discovery distance shrinks
	_finish()  # Print the summary and quit


## _run() calls it (case 1): the player character is 8 m straight ahead, his whole body inside the discovery zone's frame, and 8 m is within the discovery distance of 10 m, so the drone should enter Discovered.
func _check_front_close() -> void:
	var s := await _new_scene(DRONE_AT, 0.0, DRONE_AT + Vector3(0, -2, -8))  # First we build the scene: the player character stands on the ground 8 m straight in front of the drone
	var row := _first_seen(s)  # We find the frame on which the drone first sees the player character
	if not _check_seen(row):  # Precondition: it really saw him; if it did not, there is no need to check further
		_free(s)  # Take down this copy of the scene
		return  # This case ends here
	_check(row.state == PatrolDroneBrain.State.DISCOVERED,  # On the frame he is first seen, the state should already be Discovered
		"8 m straight ahead, fully exposed: entered Discovered on the very frame he was first seen",
		"The player character is 8 m away, straight ahead, fully exposed: this should be Discovered, but the state is %s: the Discovered condition may not be written yet, it may use the suspicion distance, or it does not check the discovery zone's angle" % _state_name(row.state))
	_free(s)  # Take down this copy of the scene


## _run() calls it (case 2): the player character is 8 m away, 30 degrees to the left: inside the suspicion zone's frame but outside the discovery zone's frame, so the drone should only enter Suspicious.
func _check_side_angle() -> void:
	var side := Vector3(-sin(deg_to_rad(30.0)), 0, -cos(deg_to_rad(30.0))) * 8.0  # The offset 30 degrees to the left at a horizontal distance of 8 m (the nose faces -Z, so left is -X)
	var s := await _new_scene(DRONE_AT, 0.0, DRONE_AT + Vector3(0, -2, 0) + side)  # First we build the scene: the player character stands on the ground there
	var row := _first_seen(s)  # We find the frame on which he is first seen
	if not _check_seen(row):  # Precondition: it really saw him
		_free(s)  # Take down this copy of the scene
		return  # This case ends here
	var sight: DroneSight = row.sight  # The sight result on that frame
	_check(sight.suspicion_exposed > 0.0 and sight.discovery_exposed == 0.0,  # Precondition: he is exposed in the suspicion zone's frame, and not a single point is in the discovery zone's frame (this part is computed by the given code)
		"Precondition: at 30 degrees to the left, the player character is inside the suspicion zone's frame and outside the discovery zone's frame",
		"Precondition failed: suspicion zone exposed %.2f, discovery zone exposed %.2f. This part is not what the exercise asks you to write; first check whether you changed the frame angles or patrol_drone_sight.tres" % [sight.suspicion_exposed, sight.discovery_exposed])
	_check(row.state == PatrolDroneBrain.State.SUSPICIOUS,  # He is only inside the suspicion zone's frame, so it should be Suspicious
		"8 m, 30 degrees to the left: only Suspicious, did not enter Discovered",
		"The player character is 8 m away, 30 degrees to the left, outside the discovery zone's frame (24 degrees to each side), so this should only be Suspicious, but the state is %s: the Discovered condition may use the table's discovery distance (base_distances) directly, without checking whether any point is exposed in the discovery zone's frame" % _state_name(row.state))
	_free(s)  # Take down this copy of the scene


## _run() calls it (case 3): the player character is 12 m straight ahead: inside both frames, but beyond the discovery distance of 10 m, so the drone should only enter Suspicious.
func _check_front_far() -> void:
	var s := await _new_scene(DRONE_AT, 0.0, DRONE_AT + Vector3(0, -2, -12))  # First we build the scene: the player character stands on the ground 12 m straight ahead
	var row := _first_seen(s)  # We find the frame on which he is first seen
	if not _check_seen(row):  # Precondition: it really saw him
		_free(s)  # Take down this copy of the scene
		return  # This case ends here
	var sight: DroneSight = row.sight  # The sight result on that frame
	_check(row.state == PatrolDroneBrain.State.SUSPICIOUS,  # He is beyond the discovery distance, so it should be Suspicious
		"12 m straight ahead: beyond the discovery distance of %.1f m, only Suspicious" % sight.discovery_distance,
		"The player character is %.1f m straight ahead, beyond the discovery distance of %.1f m, so this should only be Suspicious, but the state is %s: the Discovered condition may use the suspicion distance of %.1f m" % [sight.distance, sight.discovery_distance, _state_name(row.state), sight.suspicion_distance])
	_free(s)  # Take down this copy of the scene


## _run() calls it (case 4): most of the player character's body is behind a column, only a small part is exposed in the discovery zone, and the discovery distance shrinks by √exposed fraction to less than his distance, so the drone should only enter Suspicious.
func _check_partial_cover() -> void:
	var s := await _new_scene(COVER_DRONE_AT, PI, COVER_PLAYER_AT)  # First we build the scene: the drone is on this side of the column with its nose facing +Z, the player character is on the other side
	var row := _first_seen(s)  # We find the frame on which he is first seen
	if not _check_seen(row):  # Precondition: it really saw him
		_free(s)  # Take down this copy of the scene
		return  # This case ends here
	var sight: DroneSight = row.sight  # The sight result on that frame
	var shown := roundi(sight.discovery_exposed * sight.points.size())  # How many points are exposed in the discovery zone's frame (used in the messages)
	_check(sight.discovery_exposed > 0.0 and sight.discovery_exposed < 1.0 and sight.discovery_distance < sight.distance and sight.distance <= sight.base_distances.y,  # Precondition: only part of him is exposed, and his distance lies between "the shrunken discovery distance" and "the table's discovery distance"
		"Precondition: %d/9 exposed in the discovery zone, discovery distance shrunk to %.1f m, the player character is at %.1f m, the table's discovery distance is %.1f m" % [shown, sight.discovery_distance, sight.distance, sight.base_distances.y],
		"Precondition failed: discovery zone exposed %.2f, discovery distance %.1f m, the player character at %.1f m. This part is not what the exercise asks you to write; first check whether you changed the rays, the exposed fraction or the column at z = 15 in the test map" % [sight.discovery_exposed, sight.discovery_distance, sight.distance])
	_check(row.state == PatrolDroneBrain.State.SUSPICIOUS,  # Once the discovery distance has shrunk he is not close enough, so it should be Suspicious
		"Most of the body behind the column: %.1f m is beyond the shrunken discovery distance of %.1f m, only Suspicious" % [sight.distance, sight.discovery_distance],
		"With only %d/9 exposed in the discovery zone, the discovery distance is only %.1f × √(%d/9) ≈ %.1f m, so the player character at %.1f m should only be Suspicious, but the state is %s: the Discovered condition may use the table's discovery distance (base_distances) instead of discovery_distance, which has been multiplied by √exposed fraction" % [shown, sight.base_distances.y, shown, sight.discovery_distance, sight.distance, _state_name(row.state)])
	_free(s)  # Take down this copy of the scene


# ============================================================
# Functions: build the scene, find that frame, assert
# ============================================================
## Each case calls it (with await): loads a new copy of the test map, puts the drone at drone_at (facing yaw), removes the patrol route so it hovers in place,
## puts the player character's body at player_at, connects the recorder, and runs WAIT_FRAMES frames. Returns this set of things; the case functions take what they need from it.
func _new_scene(drone_at: Vector3, yaw: float, player_at: Vector3) -> Dictionary:
	var map: Node3D = load(MAP_SCENE).instantiate()  # First we load a new copy of the test map
	var map_player := map.get_node_or_null("Player")  # The test map may hold the player character that can be controlled in the game
	if map_player != null:  # If it does,
		map.remove_child(map_player)  # we first take him out of the map: the check looks only at what we place ourselves, so he cannot be seen by the drone or make footstep noises
		map_player.free()  # Then we delete him (the map is not in the scene tree yet, so we can delete him right away)
	var drone: PatrolDrone = map.get_node("PatrolDrone")  # The drone in the map
	var brain: PatrolDroneBrain = drone.get_node("Brain")  # Its brain
	brain.patrol_route = null  # No patrol: it hovers in place, so what it sees on the first frame is decided only by the positions we place
	drone.position = drone_at  # We put the drone where this case needs it
	drone.rotation.y = yaw  # The direction its nose faces
	var player: Humanoid = load(HUMANOID_SCENE).instantiate()  # We create a player character body
	player.position = player_at  # We put it where this case needs it
	player.add_to_group(PlayerController.PLAYER_GROUP)  # We add it to the players group, so that the drone can find him
	map.add_child(player)  # We put it in the map
	var recorder := Recorder.new()  # We create the recorder
	recorder.brain = brain  # We have it record this drone's brain
	recorder.process_physics_priority = 100  # It runs after the brain (1)
	map.add_child(recorder)  # We put it in the map
	for node in [brain, recorder]:  # The brain and the recorder stay paused at first: only once the physics world has registered the columns and walls do the first frame's rays count
		node.process_mode = Node.PROCESS_MODE_DISABLED  # Paused for now
	root.add_child(map)  # We put the whole map into the scene tree
	await physics_frame  # We wait two physics frames so the newly added colliders all enter the physics world
	await physics_frame
	for node in [brain, recorder]:  # Then both start together
		node.process_mode = Node.PROCESS_MODE_INHERIT  # They run along with their parent
	for i in WAIT_FRAMES + 1:  # We run a few frames, then wait one more frame so the last frame's record is written
		await physics_frame  # We wait until the next physics frame starts
	return {"map": map, "recorder": recorder}  # We hand back this set


## The case functions call it: finds in the record the row on which the drone first sees the player character (at the suspicion level or the discovery level); if he is never seen, it hands back an empty one.
func _first_seen(s: Dictionary) -> Dictionary:
	for row: Dictionary in s.recorder.rows:  # We look from the first frame onward
		if row.sight != null and row.sight.level != DroneSight.Level.NONE:  # If he is seen on this frame,
			return row  # we hand back this row
	return {}  # He was not seen on any frame, so we hand back an empty one


## Each case calls it: the precondition check that the drone really saw the player character. If it fails, the check script, the given code or the test map has been broken.
func _check_seen(row: Dictionary) -> bool:
	_check(not row.is_empty(),  # We should be able to find that frame
		"Precondition: the drone saw the player character",
		"Precondition failed: in %d frames the drone never saw the player character. This part is not what the exercise asks you to write; first check whether you also changed the \"suspicion\" condition, or changed the camera frames or the rays" % WAIT_FRAMES)
	return not row.is_empty()  # We hand back whether he was seen; the case function decides whether to check further


## Called at the end of each case: right away we take this copy of the test map out of the scene tree (otherwise on this frame the next case's drone would still see the old player character), then delete it.
func _free(s: Dictionary) -> void:
	root.remove_child(s.map)  # It leaves the scene tree right away: the old player character also leaves the players group right away
	s.map.queue_free()  # Then we delete it at the end of this frame


## Called when writing failure messages: turns a state into a readable name.
func _state_name(state: PatrolDroneBrain.State) -> String:
	return ["Patrol", "Suspicious", "Discovered"][state]  # We turn the state into its name, in the order of the states


## Every assertion calls it: on a pass it prints PASS and the description, on a failure it prints FAIL and the failure message, and it counts them.
func _check(ok: bool, pass_text: String, fail_text: String) -> void:
	if ok:  # If it passed,
		print("  PASS  " + pass_text)  # we print the pass description
		_passes += 1  # We add one to the pass count
	else:  # Otherwise,
		print("  FAIL  " + fail_text)  # we print the failure message: it tells the learner where the mistake might be
		_failures += 1  # We add one to the failure count; _finish() uses it to set the exit code


## _run() calls it when everything has run: prints the summary and uses the failure count to decide the exit code (0 = all passed, 1 = something failed).
func _finish() -> void:
	print("check_e2: %d PASS, %d FAIL" % [_passes, _failures])  # The last line gives the totals
	quit(1 if _failures > 0 else 0)  # Exit code 1 if anything failed, 0 if everything passed
