# ============================================================
# Class declaration: what it extends, what the whole script does
# ============================================================
extends SceneTree  # Inherits SceneTree: run directly with --script, and it loads the drone test map itself
## Check for exercise E3: the task asks to "make the drone able to recognize the player character running with the lights on at 36 m" (brief section 5).
## The learner changes the discovery distance in the "lights on, running" cell of the distance table patrol_drone_sight.tres, first says how the behaviour will change, then runs this check to confirm it.
## Run (in the exercise project folder): godot --headless --fixed-fps 60 --path . --script res://tests/check_e3_run_distance.gd
## The scene holds one player character body that holds sprint and runs sideways (without changing its front-to-back distance from the drone); the ceiling lights are on, and he is fully exposed.
## We look at the first frame on which the player character is already running and the drone also sees him, and at what state the brain is in.
## We check two cases:
##   1. 36 m straight ahead: must be Discovered (before the change the running cell's discovery distance is 32 m, so it used to be Suspicious);
##   2. 45 m straight ahead: still Suspicious (if the discovery distance is made too large, 45 m also becomes Discovered, which is wrong).
## Do E2 before E3: while E2's condition is empty, the drone never "discovers", and case 1 of this check fails too.

# ============================================================
# Constants: scene, positions
# ============================================================
const MAP_SCENE := "res://maps/drone_test/drone_test_layout.tscn"  # The test map for the exercises (a separate copy of the subway map)
const HUMANOID_SCENE := "res://characters/human/humanoid/humanoid.tscn"  # The player character's body (without the player brain; the check gives it intents itself)
const DRONE_AT := Vector3(2, 2, -10)  # Where the drone hovers: the central platform, 2 m above the ground, nose facing -Z
const MUST_DISCOVER_AT := 36.0  # The task's requirement: running with the lights on, at this distance he must be recognized (metres)
const MUST_STAY_SUSPICIOUS_AT := 45.0  # The task's requirement: running with the lights on, at this distance he is still only Suspicious (metres)
const WAIT_FRAMES := 5  # How many frames each case runs: the player character starts "running" within the first frame or two; the extra frames are only for safety

# ============================================================
# Member variables: counts
# ============================================================
var _passes := 0  # How many checks passed
var _failures := 0  # How many checks failed; at the end this becomes the exit code


# ============================================================
# Inner classes: small nodes used by the check
# ============================================================
## Recorder: its process_physics_priority is large, so every physics frame it runs after the player character (0) and the brain (1),
## and records what movement the player character is doing on this frame, what the drone sees, and the brain's final state.
class Recorder extends Node:
	var brain: PatrolDroneBrain  # The brain to record; _new_scene() connects it
	var player: Humanoid  # The player character's body to record; _new_scene() connects it
	var rows: Array[Dictionary] = []  # One row per physics frame; the case functions look in it for the first row where he "is running and is seen"

	## Godot calls this every physics frame, after the player character and the brain: we record what is happening on this frame.
	func _physics_process(_delta: float) -> void:
		rows.append({"movement": player.get_movement(), "sight": brain.get_sight(), "state": brain.get_state()})  # The player character's movement, the sight result, and the state after it has changed state


## Driver: every physics frame it fills in an intent for the player character (run sideways) and hands it to the player character's body, the same thing the player brain does.
class Driver extends Node:
	var body: Humanoid  # The player character body to drive; _new_scene() connects it

	## Godot calls this every physics frame (before the player character's body carries out its intent): we fill in a "hold sprint and run sideways" intent and hand it to the body.
	func _physics_process(delta: float) -> void:
		var intent := CharacterIntent.new()  # We create an empty intent
		intent.move = Vector2(1, 0)  # Run sideways: this does not change the front-to-back distance from the drone
		intent.sprint = true  # Hold sprint
		body.apply_intent(intent, delta)  # We hand it to the player character's body; the body records "running", so the brain uses the running cell's distances


# ============================================================
# Engine callbacks: functions Godot calls automatically at set times (entry points)
# ============================================================
## Godot calls this once when the script starts as a SceneTree. We start the whole check from here.
func _initialize() -> void:
	_run()  # The checks are all in _run(); it has to wait for physics frames along the way, so it is written as a separate function


# ============================================================
# Functions: the two cases of the check
# ============================================================
## _initialize() calls it: runs the two cases in order, then prints the summary and quits.
func _run() -> void:
	print("== E3 case 1: running with the lights on, %.0f m straight ahead, must be Discovered ==" % MUST_DISCOVER_AT)  # The group heading in the log
	await _check_running_at(MUST_DISCOVER_AT, PatrolDroneBrain.State.DISCOVERED)  # At 36 m he must be recognized
	print("== E3 case 2: running with the lights on, %.0f m straight ahead, still Suspicious ==" % MUST_STAY_SUSPICIOUS_AT)
	await _check_running_at(MUST_STAY_SUSPICIOUS_AT, PatrolDroneBrain.State.SUSPICIOUS)  # At 45 m he is still not recognized
	_finish()  # Print the summary and quit


## _run() calls it (shared by both cases): the player character runs with the lights on, distance metres straight ahead; we check whether the state is expected on the first frame the drone sees him while he is running.
func _check_running_at(distance: float, expected: PatrolDroneBrain.State) -> void:
	var s := await _new_scene(DRONE_AT + Vector3(0, -2, -distance))  # First we build the scene: the player character stands on the ground distance metres straight ahead
	var row := _first_seen_running(s)  # We find the first frame on which the player character is running and the drone also sees him
	_check(not row.is_empty(),  # Precondition: we can find this frame
		"Precondition: the player character is running, and the drone saw him",
		"Precondition failed: in %d frames there is no frame where \"the player character is running and the drone sees him\". You may have made the suspicion distance smaller too (%.0f m must be within the suspicion distance), or changed something somewhere else" % [WAIT_FRAMES, distance])
	if row.is_empty():  # If we did not find it, there is no need to check further
		_free(s)  # Take down this copy of the scene
		return  # This case ends here
	var sight: DroneSight = row.sight  # The sight result on that frame
	_check(is_equal_approx(sight.suspicion_exposed, 1.0) and sight.base_distances.x >= MUST_STAY_SUSPICIOUS_AT,  # Precondition: he is fully exposed, and the lights-on cell is used (the suspicion distance is far enough)
		"Precondition: fully exposed, the lights-on running cell is used (suspicion distance %.0f m, discovery distance %.0f m)" % [sight.base_distances.x, sight.base_distances.y],
		"Precondition failed: exposed %.2f, suspicion distance %.0f m. This exercise changes only the discovery distance of the \"lights on, running\" cell; the suspicion distance must stay as it is" % [sight.suspicion_exposed, sight.base_distances.x])
	if expected == PatrolDroneBrain.State.DISCOVERED:  # Case 1: he must be recognized
		var why := "the running cell's discovery distance is still %.0f m, not large enough" % sight.base_distances.y  # First we assume the distance was not changed enough
		if sight.base_distances.y >= sight.distance:  # But if the discovery distance is already far enough and he is still not recognized,
			why = "the running cell's discovery distance is already %.0f m, which is far enough; the problem is in the condition that decides \"Discovered\": finish E2 first" % sight.base_distances.y  # then E2's condition is not written correctly yet
		_check(row.state == expected,  # It should be Discovered
			"Running with the lights on, %.1f m: Discovered (the running cell's discovery distance is %.0f m)" % [sight.distance, sight.base_distances.y],
			"The player character is running at %.0f m and the drone is still %s: %s" % [distance, _state_name(row.state), why])
	else:  # Case 2: he should not be recognized yet
		_check(row.state == expected,  # It should still be Suspicious
			"Running with the lights on, %.1f m: still Suspicious (the running cell's discovery distance is %.0f m)" % [sight.distance, sight.base_distances.y],
			"The player character is running at %.0f m and the drone is already %s: the running cell's discovery distance was changed to %.0f m, which is too large; the task only asks for him to be recognized at %.0f m" % [distance, _state_name(row.state), sight.base_distances.y, MUST_DISCOVER_AT])
	_free(s)  # Take down this copy of the scene


# ============================================================
# Functions: build the scene, find that frame, assert
# ============================================================
## Both cases call it (with await): loads a new copy of the test map, has the drone hover in place at DRONE_AT with its nose facing -Z,
## puts the player character's body at player_at, connects the driver and the recorder, and runs WAIT_FRAMES frames. Returns this set of things; the case functions take what they need from it.
func _new_scene(player_at: Vector3) -> Dictionary:
	var map: Node3D = load(MAP_SCENE).instantiate()  # First we load a new copy of the test map
	var map_player := map.get_node_or_null("Player")  # The test map may hold the player character that can be controlled in the game
	if map_player != null:  # If it does,
		map.remove_child(map_player)  # we first take him out of the map: the check looks only at what we place ourselves
		map_player.free()  # Then we delete him (the map is not in the scene tree yet, so we can delete him right away)
	var drone: PatrolDrone = map.get_node("PatrolDrone")  # The drone in the map
	var brain: PatrolDroneBrain = drone.get_node("Brain")  # Its brain
	brain.patrol_route = null  # No patrol: it hovers in place
	drone.position = DRONE_AT  # We put the drone at the hover position
	drone.rotation.y = 0.0  # Its nose faces -Z, straight at the player character
	var player: Humanoid = load(HUMANOID_SCENE).instantiate()  # We create a player character body
	player.position = player_at  # We put it where this case needs it
	player.add_to_group(PlayerController.PLAYER_GROUP)  # We add it to the players group, so that the drone can find him
	map.add_child(player)  # We put it in the map
	var driver := Driver.new()  # We create the driver
	driver.body = player  # We have it drive this player character
	driver.process_physics_priority = -1  # It runs before the player character's body (0): this frame's intent is handed over first
	map.add_child(driver)  # We put it in the map
	var recorder := Recorder.new()  # We create the recorder
	recorder.brain = brain  # We have it record this drone's brain
	recorder.player = player  # and this player character
	recorder.process_physics_priority = 100  # It runs after the player character (0) and the brain (1)
	map.add_child(recorder)  # We put it in the map
	for node in [brain, driver, recorder]:  # The brain, the driver and the recorder stay paused at first: only once the physics world has registered the columns and walls do the first frame's rays count
		node.process_mode = Node.PROCESS_MODE_DISABLED  # Paused for now
	root.add_child(map)  # We put the whole map into the scene tree
	await physics_frame  # We wait two physics frames so the newly added colliders all enter the physics world
	await physics_frame
	for node in [brain, driver, recorder]:  # Then all three start together
		node.process_mode = Node.PROCESS_MODE_INHERIT  # They run along with their parent
	for i in WAIT_FRAMES + 1:  # We run a few frames, then wait one more frame so the last frame's record is written
		await physics_frame  # We wait until the next physics frame starts
	return {"map": map, "recorder": recorder}  # We hand back this set


## The case functions call it: finds in the record the first row on which the player character is running and the drone also sees him (at the suspicion level or the discovery level); if there is none, it hands back an empty one.
func _first_seen_running(s: Dictionary) -> Dictionary:
	for row: Dictionary in s.recorder.rows:  # We look from the first frame onward
		if row.movement == Humanoid.Movement.RUN and row.sight != null and row.sight.level != DroneSight.Level.NONE:  # If he is running on this frame and is also seen,
			return row  # we hand back this row
	return {}  # There is no such frame, so we hand back an empty one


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
	print("check_e3: %d PASS, %d FAIL" % [_passes, _failures])  # The last line gives the totals
	quit(1 if _failures > 0 else 0)  # Exit code 1 if anything failed, 0 if everything passed
