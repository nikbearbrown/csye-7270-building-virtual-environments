# ============================================================
# Class declaration: what it extends, what the whole script does
# ============================================================
extends SceneTree  # Inherits SceneTree: run directly with --script, and it loads the drone test map itself
## Check for exercise E1: after the drone reaches the suspicious position, it is back in Patrol on physics frame 180 (3 s), not earlier and not later (brief section 5).
## The learner completes, in _investigate() of patrol_drone_brain.gd, "once it arrives, start counting 3 seconds, and when the count is done, go back to Patrol".
## Run (in the exercise project folder): godot --headless --fixed-fps 60 --path . --script res://tests/check_e1_suspicious_to_patrol.gd
## No player character is placed in the scene (if the test map holds the game's player character, we take it out first): we make "a noise right below the drone" ourselves in place of the player character, by calling the brain's hear_noise().
## The sound is right below, so on the frame the drone enters Suspicious it has already "arrived" at the suspicious position and does not need to fly; the arrival frame is the frame it enters Suspicious,
## so the check does not rely on the learner's code to decide "when it arrived".
## We check two cases:
##   1. One noise: on frame 179 after entering Suspicious it is still Suspicious, on frame 180 it is Patrol;
##   2. On frame 100 of looking around, another noise at the same place: the 3 seconds must be counted again from this noise (learner challenge 4: the timer is not reset).

# ============================================================
# Constants: scene, positions and frame counts
# ============================================================
const MAP_SCENE := "res://maps/drone_test/drone_test_layout.tscn"  # The test map for the exercises (a separate copy of the subway map)
const DRONE_AT := Vector3(2, 2, -10)  # Where the drone hovers: the central platform, 2 m above the ground
const NOISE_AT := Vector3(2, 0, -10)  # Where the noise is made: the ground right below the drone, at horizontal distance 0
const NOISE_RADIUS := 10.0  # How far this noise carries (10 m, the same as the player character's footsteps and landing)
const LOOK_FRAMES := 180  # Looking around for 3 seconds after arriving = 60 frames/second × 3
const SECOND_NOISE_AFTER := 100  # Case 2: on which frame of looking around the second noise is made

# ============================================================
# Member variables: counts
# ============================================================
var _passes := 0  # How many checks passed
var _failures := 0  # How many checks failed; at the end this becomes the exit code


# ============================================================
# Inner classes: small nodes used by the check
# ============================================================
## Recorder: its process_physics_priority is large, so every physics frame it runs after the brain (1) and records the brain's final state for this frame.
class Recorder extends Node:
	var brain: PatrolDroneBrain  # The brain to record; _new_scene() connects it
	var states := {}  # Frame number → the final state on that frame; the case functions look it up by frame number

	## Godot calls this every physics frame, after the brain: we record this frame's state.
	func _physics_process(_delta: float) -> void:
		states[Engine.get_physics_frames()] = brain.get_state()  # The state the brain is in on this frame, after it has changed state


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
	print("== E1 case 1: reached the suspicious position, back to Patrol after 3 seconds ==")  # The group heading in the log
	await _check_one_noise()  # One noise
	print("== E1 case 2: another noise while looking around, the 3 seconds must be counted again ==")
	await _check_second_noise()  # Another noise halfway through looking around
	_finish()  # Print the summary and quit


## _run() calls it (case 1): one noise right below, then we look at the frame on which it returns to Patrol.
func _check_one_noise() -> void:
	var s := await _new_scene()  # First we build a new copy of the test map
	var arrive := await _make_noise(s)  # We make one noise right below; we get back the frame on which the brain handled this noise, which is also the arrival frame
	await _wait(LOOK_FRAMES + 20)  # Then we wait the full 3 seconds plus 20 more frames
	var states: Dictionary = s.recorder.states  # The state on every frame
	_check_entered(states, arrive)  # Precondition: on this frame it really entered Suspicious (this part is given code, not written by the learner)
	var before = states.get(arrive + LOOK_FRAMES - 1)  # The state on frame 179
	var after = states.get(arrive + LOOK_FRAMES)  # The state on frame 180
	_check(before == PatrolDroneBrain.State.SUSPICIOUS,  # On frame 179 it should still be Suspicious
		"Frame %d after arriving: still Suspicious (it has not looked around for the full 3 seconds yet)" % (LOOK_FRAMES - 1),
		"On frame %d after arriving the state is already %s: it went back too early; the timer may count too few frames, or it does not wait the full 3 seconds" % [LOOK_FRAMES - 1, _state_name(before)])
	_check(after == PatrolDroneBrain.State.PATROL,  # On frame 180 it should be Patrol
		"Frame %d after arriving: back in Patrol" % LOOK_FRAMES,
		"3 seconds after reaching the suspicious position the drone should be back in Patrol, but on frame %d the state is still %s: the condition for returning to Patrol is missing, or the timer did not start on arrival" % [LOOK_FRAMES, _state_name(after)])
	_free(s)  # Take down this copy of the scene


## _run() calls it (case 2): one noise, then on frame 100 of looking around another noise at the same place; we check that the return to Patrol is counted again from the second noise.
func _check_second_noise() -> void:
	var s := await _new_scene()  # First we build a new copy of the test map
	var first := await _make_noise(s)  # The first noise: it enters Suspicious and arrives
	for i in SECOND_NOISE_AFTER - 1:  # We wait 99 frames one by one (not with _wait(): it waits one extra frame);
		await physics_frame  # _make_noise() below waits one more frame, so the second noise lands exactly on frame 100 after arrival
	var second := await _make_noise(s)  # The second noise: the suspicious position is replaced by a new one (at the same place), so the count must start again
	await _wait(LOOK_FRAMES + 20)  # Then we wait the full 3 seconds plus 20 more frames
	var states: Dictionary = s.recorder.states  # The state on every frame
	_check_entered(states, first)  # Precondition: the first noise made it enter Suspicious
	_check(second - first == SECOND_NOISE_AFTER,  # Precondition: the second noise really is on frame 100 of looking around
		"The second noise is on frame %d after arrival" % SECOND_NOISE_AFTER,
		"A problem in the check script itself: the second noise is on frame %d after arrival, not frame %d" % [second - first, SECOND_NOISE_AFTER])
	var old_end = states.get(first + LOOK_FRAMES)  # Frame 180 counted from the first noise
	var before = states.get(second + LOOK_FRAMES - 1)  # Frame 179 counted from the second noise
	var after = states.get(second + LOOK_FRAMES)  # Frame 180 counted from the second noise
	_check(old_end == PatrolDroneBrain.State.SUSPICIOUS and before == PatrolDroneBrain.State.SUSPICIOUS,  # By the first noise's timing it should not return to Patrol, and on frame 179 after the second noise it should not either
		"Counted again after the second noise: frame %d counted from the first noise and frame %d after the second noise are both still Suspicious" % [LOOK_FRAMES, LOOK_FRAMES - 1],
		"After hearing a sound again (a new suspicious position) the 3 seconds should be counted again, but frame %d counted from the first noise is %s and frame %d after the second noise is %s: the timer did not restart when the suspicious position was replaced by a new one" % [LOOK_FRAMES, _state_name(old_end), LOOK_FRAMES - 1, _state_name(before)])
	_check(after == PatrolDroneBrain.State.PATROL,  # Frame 180 after the second noise should be Patrol
		"Frame %d after the second noise: back in Patrol" % LOOK_FRAMES,
		"3 seconds after the second noise the drone should be back in Patrol, but on frame %d the state is still %s: the condition for returning to Patrol is missing, or the timer did not start on arrival" % [LOOK_FRAMES, _state_name(after)])
	_free(s)  # Take down this copy of the scene


# ============================================================
# Functions: build the scene, make a noise, record, assert
# ============================================================
## Both cases call it (with await): loads a new copy of the test map, removes the patrol route so the drone hovers in place, and connects the recorder.
## Returns this set of things; the case functions take what they need from it.
func _new_scene() -> Dictionary:
	var map: Node3D = load(MAP_SCENE).instantiate()  # First we load a new copy of the test map
	var map_player := map.get_node_or_null("Player")  # The test map may hold the player character that can be controlled in the game
	if map_player != null:  # If it does,
		map.remove_child(map_player)  # we first take him out of the map: the check looks only at what we place ourselves, so he cannot be seen by the drone or make footstep noises
		map_player.free()  # Then we delete him (the map is not in the scene tree yet, so we can delete him right away)
	var drone: PatrolDrone = map.get_node("PatrolDrone")  # The drone in the map
	var brain: PatrolDroneBrain = drone.get_node("Brain")  # Its brain
	brain.patrol_route = null  # No patrol: it hovers in place, and after returning to Patrol it also stays in place
	drone.position = DRONE_AT  # We put the drone at the hover position
	var recorder := Recorder.new()  # We create the recorder
	recorder.brain = brain  # We have it record this drone's brain
	recorder.process_physics_priority = 100  # It runs after the brain (1)
	map.add_child(recorder)  # We put it in the map
	root.add_child(map)  # We put the whole map into the scene tree
	await physics_frame  # We wait two physics frames so everything newly added starts running
	await physics_frame
	return {"map": map, "brain": brain, "recorder": recorder}  # We hand back this set


## The case functions call it (with await): waits until the next physics frame starts, then makes a noise right below the drone in place of the player character.
## The physics_frame signal is emitted at the very start of a physics frame, before any node runs, so the brain's _update_state() uses this noise in the same frame. Returns this frame's number.
func _make_noise(s: Dictionary) -> int:
	await physics_frame  # We wait until the next physics frame starts
	s.brain.hear_noise(NOISE_AT, NOISE_RADIUS)  # As when the player character lands, we tell the brain where a noise was made and how far it carries
	return Engine.get_physics_frames()  # This frame's number: the brain enters Suspicious on this frame, and the recorder also records this frame under this number


## The case functions call it: waits frames physics frames, then one more frame so the last frame's record is also written.
func _wait(frames: int) -> void:
	for i in frames + 1:  # We wait frame by frame
		await physics_frame  # We wait until the next physics frame starts


## Both cases call it: the precondition check that the brain entered Suspicious on the frame of the noise. This part is given code; if it fails, the check script or the given code has been broken.
func _check_entered(states: Dictionary, frame: int) -> void:
	var state = states.get(frame)  # The state on the frame of the noise
	_check(state == PatrolDroneBrain.State.SUSPICIOUS,  # It should be Suspicious
		"Precondition: on the frame the noise right below was heard, the drone entered Suspicious",
		"Precondition failed: on the frame the noise right below was heard, the state is %s, not Suspicious. This part is not what the exercise asks you to write; first check whether you changed _update_state() or hear_noise()" % _state_name(state))


## Called at the end of each case: right away we take this copy of the test map out of the scene tree, then delete it; the next case uses a new copy.
func _free(s: Dictionary) -> void:
	root.remove_child(s.map)  # It leaves the scene tree right away
	s.map.queue_free()  # Then we delete it at the end of this frame


## Called when writing failure messages: turns a state into a readable name; when there is no record it says "no record".
func _state_name(state) -> String:
	if state == null:  # If there is no record for that frame,
		return "(no record)"  # we say so; it means the check script did not wait enough frames
	return ["Patrol", "Suspicious", "Discovered"][state]  # Otherwise we turn the state into its name, in the order of the states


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
	print("check_e1: %d PASS, %d FAIL" % [_passes, _failures])  # The last line gives the totals
	quit(1 if _failures > 0 else 0)  # Exit code 1 if anything failed, 0 if everything passed
