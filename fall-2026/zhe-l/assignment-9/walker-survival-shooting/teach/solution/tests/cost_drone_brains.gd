# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
extends SceneTree  # Extends SceneTree: run directly with --script
## Assignment 9's CPU budget measurement (brief 4.4). The method follows the assignment's requirement (also the method of Assignment 6's cost_effects.gd):
## first measure an empty scene once as the baseline; each case warms up for 60 frames and is timed for 300 frames, all run under --fixed-fps 60; one process runs it once, and three fresh processes must each run it once.
## Run (three times): for i in 1 2 3; do ./scripts/run-test.sh cost_drone_brains.gd 60 300; cp logs/project-survival-shooting_cost_drone_brains_60fps.log logs/project-survival-shooting_cost_drone_brains_60fps_run$i.log; done
## Three cases, run in order:
##   1 empty scene: only one empty Node3D (the baseline: the main loop plus this script's own timing overhead);
##   2 test map, no drones: the real test map (columns, lights, switch), plus a player-character body standing still;
##   3 test map plus 10 drones: the same as 2, plus 10 drones, all looking at this fully exposed player character (worst case: every drone casts all 9 rays every frame).
## Each case measures the time of "a whole frame" (how long between two rendered frames); 3 minus 2 is the extra time the 10 drones add to a whole frame (brains, bodies and range rings all included).
## Case 3 also times each brain on its own, before and after: it measures one brain frame (look, change state, fill in the intent) plus the body's apply_intent() it calls at the end (fly, turn the gun, the ray for firing),
## and the budget is asserted on this number: per drone per frame mean <= 0.2 ms, the 10 drones' total per frame mean <= 2 ms (12% of a 16.7 ms frame), and the 99th percentile of the per-frame total <= 2 ms.
## A single maximum is pushed up by the operating system's scheduling interrupting us (unrelated to our code), so it is only printed, not asserted.
## The debug view (F3) is off while timing: it starts off, this script never presses F3, and it asserts that all 10 drones' debug views are off.
## Read-only: changes no game file. Headless Godot uses a dummy renderer, so only CPU is measured here; the GPU cost of drawing cannot be measured.

# ============================================================
# Constants: scenes, counts, frame counts, budgets
# ============================================================
const MAP_SCENE := "res://maps/drone_test/drone_test_layout.tscn"  # Assignment 9's test map
const DRONE_SCENE := "res://characters/mechanical/patrol_drone/patrol_drone.tscn"  # Patrol drone
const HUMANOID_SCENE := "res://characters/human/humanoid/humanoid.tscn"  # The player character's body
const DRONE_COUNT := 10  # brief 4.4: at most 10 drones in one scene
const PLAYER_AT := Vector3(2, 0, -30)  # The player character stands on the central platform
const WARMUP_FRAMES := 60  # Each case first runs 60 frames untimed: lets the first-call setup work pass, and lets the drones enter the discovered state (the 60 frames the assignment requires)
const TIMED_FRAMES := 300  # Then 300 frames are timed, 5 seconds at 60 fps (the 300 frames the assignment requires)
const SETTLE_FRAMES := 2  # After deleting one case, wait 2 frames before starting the next
const BUDGET_PER_DRONE_USEC := 200.0  # 0.2 ms per drone per frame
const BUDGET_PER_FRAME_USEC := 2000.0  # 2 ms total per frame for the 10 drones
const CASES := ["empty", "map", "drones"]  # The order of the three cases
const LABELS := {  # What each case is called in the log
	"empty": "1 empty scene",
	"map": "2 test map, no drones",
	"drones": "3 test map plus 10 drones",
}

# ============================================================
# Member variables: counts and measured numbers
# ============================================================
var _passes := 0  # How many checks passed
var _failures := 0  # How many checks failed; at the end it becomes the exit code
var _frame_times := {}  # Case name -> how many microseconds each of the 300 timed frames took; _report() uses it to work out the mean and percentiles
var _timer: BrainTimer = null  # Case 3's brain timer; _build_map() builds it, _report() reads the numbers it recorded
var _end_states := {}  # At the end of case 3's timing, how many drones are in each state; _run_case() records it before deleting the scene
var _debug_shown := 0  # At the end of case 3's timing, how many drones have the debug view on (should be 0); _run_case() records it before deleting the scene
var _running_twice := 0  # At the end of case 3's timing, how many brains are still running their own physics processing (should be 0, otherwise a frame would run twice)


# ============================================================
# Inner classes: the timer
# ============================================================
## Timer: calls _physics_process() for every drone brain, reading the time once before and once after each call.
## The brains' own physics processing is switched off; the timer calls them one by one in the same order (after the player character), so the drones behave the same as usual.
class BrainTimer extends Node:
	var brains: Array[PatrolDroneBrain] = []  # The 10 drones' brains; _build_map() puts them in when building the scene
	var measuring := false  # Whether we record time now; false during warm-up, _run_case() changes it to true after warm-up
	var per_call: Array[int] = []  # The time of each call, once per drone per frame (microseconds); _report() uses it for the mean, percentile and maximum
	var per_frame: Array[int] = []  # The 10 drones' total time per frame (microseconds); _report() compares it with 2 ms
	var rays_full_calls := 0  # The number of calls that cast all 9 rays; used to prove we measured the worst case
	var calls := 0  # How many brain calls in total during timing

	## Godot calls this once per physics frame (priority 1, after the player character, the same place the brains usually have): runs the brains one by one, timing before and after.
	func _physics_process(delta: float) -> void:
		var frame_total := 0  # How many microseconds the 10 drones used this frame in total; it starts from 0
		for brain in brains:  # We run them one drone at a time
			var start := Time.get_ticks_usec()  # Read the time once before the brain
			brain._physics_process(delta)  # Run one frame of this drone's brain (the same function Godot usually calls)
			var used := Time.get_ticks_usec() - start  # Read it once more after the brain; the difference is the time this drone used this frame
			if measuring:  # If warm-up is already over,
				per_call.append(used)  # we record the time of this call
				frame_total += used  # add it to this frame's total
				calls += 1  # and add one to the call count
				var sight := brain.get_sight()  # Then we look at the "seen or not" this brain worked out this time
				if sight != null and sight.rays_cast == 9:  # If all 9 rays were cast,
					rays_full_calls += 1  # we count one "worst case"
		if measuring:  # After all 10 have run, if we are timing,
			per_frame.append(frame_total)  # we record this frame's total


# ============================================================
# Engine callbacks: functions Godot calls automatically at set times (entry points)
# ============================================================
## Godot calls this once when the script starts as the SceneTree. We start from here.
func _initialize() -> void:
	_run()  # The whole measurement is in _run(); it has to wait for frames in between, so it is written as a separate function


# ============================================================
# Functions: build the scenes, time, assert
# ============================================================
## _initialize() calls this: first writes how this run measures, then runs the three cases in order, and finally prints the results and asserts.
func _run() -> void:
	print("Frames: each case warms up for %d frames and is timed for %d frames; Engine.max_fps %d, physics %d frames per second; this is one run in one process, and the assignment requires three fresh processes to run it once each" % [WARMUP_FRAMES, TIMED_FRAMES, Engine.max_fps, Engine.physics_ticks_per_second])  # First we write the method into the log
	print("Headless Godot uses a dummy renderer (%s), so below there is only CPU time" % RenderingServer.get_current_rendering_method())  # Then we say that GPU cannot be measured
	for name in CASES:  # Then we run the three cases one by one
		await _run_case(name)
	_report()  # Work out the results, print, assert
	_finish()  # Print the summary and quit


## _run() calls this: builds one case, warms up, times every frame, records the states to assert, then deletes it.
func _run_case(name: String) -> void:
	var holder := Node3D.new()  # Each case goes under its own empty node, so deleting that node deletes the whole case
	root.add_child(holder)  # First we put the empty node into the scene tree; the "empty scene" has only this
	if name != "empty":  # If this case needs the test map,
		holder.add_child(_build_map(name == "drones"))  # we build the test map and put it in (case 3 comes with 10 drones)
	await physics_frame  # Wait one physics frame: by now every brain's _ready() has run, and Godot has switched their physics processing on
	if name == "drones":  # If this is case 3,
		for brain in _timer.brains:  # we switch off each brain's own physics processing: the timer calls it instead, so it runs only once per frame
			brain.set_physics_process(false)
	for i in WARMUP_FRAMES:  # Then we warm up for 60 frames, untimed
		await process_frame
	if name == "drones":  # After warm-up, if this is case 3,
		_timer.measuring = true  # we let the brain timer start recording too
	var times: Array[int] = []  # This case's time for each frame
	var start := Time.get_ticks_usec()  # Timing a whole frame: start here and measure how long between two rendered frames
	for i in TIMED_FRAMES:  # Time 300 frames
		await process_frame  # Wait one frame; in this frame both physics (including the brain timer) and rendering have run
		var now := Time.get_ticks_usec()  # Read the time once
		times.append(now - start)  # The difference from the last reading is the time this frame took
		start = now  # The next frame counts from here
	_frame_times[name] = times  # Record this case's 300 frames
	if name == "drones":  # If this is case 3, before deleting the scene we first record the states to assert
		_timer.measuring = false  # Stop timing
		for brain in _timer.brains:  # We look at them one by one
			_end_states[brain.get_state()] = _end_states.get(brain.get_state(), 0) + 1  # Add one to the count for this state
			if brain.is_physics_processing():  # If it is still running its own physics processing,
				_running_twice += 1  # a frame ran twice, so we record it
			var overlay: CanvasLayer = brain.get_parent().get_node("Visual/DebugView/Overlay")  # The text layer of this drone's debug view
			if overlay.visible:  # If the debug view is on,
				_debug_shown += 1  # we record it; it should be off while timing
		_timer.get_parent().remove_child(_timer)  # Then we take the timer out of the map so it is not deleted with the case: _report() still needs to read the numbers it recorded
	holder.queue_free()  # Then we delete the whole case
	for i in SETTLE_FRAMES:  # We wait until it is fully deleted before starting the next
		await process_frame


## _run_case() calls this: builds one copy of the test map and swaps in a player-character body standing still; when with_drones is true it also places 10 drones and builds the brain timer.
func _build_map(with_drones: bool) -> Node3D:
	var map: Node3D = load(MAP_SCENE).instantiate()  # First we load one copy of the test map (real columns, real lights)
	for own in ["PatrolDrone", "Player"]:  # We use neither the drone that comes with the test map (with its patrol route) nor the playable player character from the game: we place our own
		var node := map.get_node_or_null(own)  # We look for it in the map
		if node != null:  # If it is there,
			map.remove_child(node)  # we take it out of the map
			node.free()  # and then delete it (the map is not in the scene tree yet, so it can be deleted at once)
	var player: Humanoid = load(HUMANOID_SCENE).instantiate()  # Then we place a player-character body (no brain, standing still)
	player.position = PLAYER_AT  # standing on the central platform
	player.add_to_group(PlayerController.PLAYER_GROUP)  # added to the players group; the drones look for players in this group
	map.add_child(player)  # put into the map
	if not with_drones:  # If this case needs no drones,
		return map  # it is built at this point
	var lights: CeilingLights = map.get_node("CeilingLights")  # We find the map's lights manager, to hand to each drone in a moment
	_timer = BrainTimer.new()  # We build a brain timer
	_timer.process_physics_priority = 1  # The same as the brains usually are: after the player character (0)
	for i in DRONE_COUNT:  # Two rows of 5 drones, about 8 m from the player character, all facing the player character (within the discovery distance, all 9 points in the frame)
		var drone: PatrolDrone = load(DRONE_SCENE).instantiate()  # Create a new drone
		drone.position = Vector3(i % 5, 2.0 + floorf(i / 5.0), PLAYER_AT.z + 8.0)  # The first 5 in a row at 2 m high, the last 5 in a row at 3 m high, 1 m apart left to right
		var to_player := PLAYER_AT - drone.position  # The line from this drone to the player character
		drone.rotation.y = atan2(-to_player.x, -to_player.z)  # Point the nose at the player character (Godot's forward is -Z)
		var brain: PatrolDroneBrain = drone.get_node("Brain")  # Find its brain
		brain.ceiling_lights = lights  # It asks whether the lights are on the same way as in the game
		map.add_child(drone)  # Put it into the map (its patrol route is empty, so it hovers in place)
		_timer.brains.append(brain)  # Hand it to the timer to call
	map.add_child(_timer)  # The timer goes into the map too
	return map  # Built


## _run() calls this at the end: prints the whole frame of the three cases, their differences and the brain timing, then asserts.
func _report() -> void:
	print("")
	print("Whole frame (%d frames, in ms):" % TIMED_FRAMES)  # First we write the whole frame of the three cases
	var frame_means := {}  # Case name -> mean of the whole frame (milliseconds); used below for the differences
	for name in CASES:  # We write them one by one
		var sorted: Array = _frame_times[name].duplicate()  # Copy first and then sort, leaving the original record alone
		sorted.sort()
		frame_means[name] = _mean(sorted) / 1000.0  # The mean, converted to milliseconds
		print("  %s: mean %.3f, 99th percentile %.3f, max %.3f" % [LABELS[name], frame_means[name], _p99(sorted) / 1000.0, sorted[-1] / 1000.0])
	print("  The test map adds %.3f ms over the empty scene; the 10 drones add %.3f ms to a whole frame (brains, bodies and range rings all included; printed only, not asserted)" % [frame_means["map"] - frame_means["empty"], frame_means["drones"] - frame_means["map"]])  # Then we write the differences
	var calls := _timer.per_call.duplicate()  # Then the brain timing: we copy the time of each call, leaving the timer's original record alone
	calls.sort()  # Sorted from small to large: the last one is the maximum, and percentiles are taken by position
	var frames := _timer.per_frame.duplicate()  # We copy the per-frame totals too
	frames.sort()  # and sort them too
	var call_mean := _mean(calls)  # The mean time per drone per frame
	var frame_mean := _mean(frames)  # The mean total per frame for the 10 drones
	print("")
	print("Brains (case 3): %d drones, %d physics frames timed, %d brain calls in total" % [DRONE_COUNT, frames.size(), calls.size()])  # First we write how much was measured
	print("Calls that cast all 9 rays: %d / %d (%.1f%%)" % [_timer.rays_full_calls, _timer.calls, 100.0 * _timer.rays_full_calls / maxi(_timer.calls, 1)])  # Then we write how many times it was the worst case
	print("Per drone per frame: mean %.1f us, 99th percentile %d us, max %d us (budget %.0f us)" % [call_mean, _p99(calls), calls[-1], BUDGET_PER_DRONE_USEC])  # The three numbers per drone
	print("10 drones' total per frame: mean %.1f us, 99th percentile %d us, max %d us (budget %.0f us, one frame 16667 us)" % [frame_mean, _p99(frames), frames[-1], BUDGET_PER_FRAME_USEC])  # The three numbers for the per-frame total
	print("States at the end of timing (0 patrol / 1 suspicious / 2 discovered): %s" % str(_end_states))  # Written into the log: all 10 drones should be in discovered
	_check("All debug views off while timing (on: %d drones)" % _debug_shown, _debug_shown == 0)  # Assertion one: no debug view was drawn while measuring
	_check("Every brain is called only by the timer, its own physics processing is off (still on: %d drones)" % _running_twice, _running_twice == 0)  # Assertion two: nothing ran twice
	_check("Worst case holds: every call cast all 9 rays", _timer.rays_full_calls == _timer.calls and _timer.calls == DRONE_COUNT * TIMED_FRAMES)  # Assertion three: all 3000 calls cast 9 rays
	_check("Per drone per frame mean %.1f us ≤ %.0f us" % [call_mean, BUDGET_PER_DRONE_USEC], call_mean <= BUDGET_PER_DRONE_USEC)  # Assertion four: the mean per drone is within the budget
	_check("10 drones' total per frame mean %.1f us ≤ %.0f us" % [frame_mean, BUDGET_PER_FRAME_USEC], frame_mean <= BUDGET_PER_FRAME_USEC)  # Assertion five: the mean per-frame total is within the budget
	_check("10 drones' total per frame 99th percentile %d us ≤ %.0f us" % [_p99(frames), BUDGET_PER_FRAME_USEC], _p99(frames) <= BUDGET_PER_FRAME_USEC)  # Assertion six: the slowest 1 frame in 100 is within the budget too
	_timer.free()  # All numbers are read, so finally we delete the timer (_run_case() kept it)


## _report() calls this: works out the mean of a group of numbers.
func _mean(values: Array) -> float:
	var total := 0.0  # The total starts from 0
	for v in values:  # We add each number
		total += v  # into the total
	return total / maxi(values.size(), 1)  # The total divided by the count is the mean; with no numbers at all we divide by 1, so we never divide by 0


## _report() calls this: takes the 99th percentile of a sorted group of numbers (the position of the 99th smallest out of 100).
func _p99(sorted_values: Array) -> int:
	return sorted_values[mini(int(sorted_values.size() * 0.99), sorted_values.size() - 1)]  # Take the value at the 99% position; if the position is past the last one, take the last one


## Each assertion in _report() calls this: prints one PASS / FAIL line and counts it.
func _check(label: String, ok: bool) -> void:
	print(("  PASS  " if ok else "  FAIL  ") + label)  # Print PASS if it passed, FAIL if not, followed by the description
	if ok:  # If it passed,
		_passes += 1  # add one to the pass count
	else:  # Otherwise,
		_failures += 1  # add one to the failure count; _finish() uses it to set the exit code


## _run() calls this when everything has run: prints the summary and sets the exit code from the failure count (run-test.sh judges success by the exit code).
func _finish() -> void:
	print("cost_drone_brains: %d PASS, %d FAIL" % [_passes, _failures])  # The last line writes the totals
	quit(1 if _failures > 0 else 0)  # Exit code 1 if anything failed, 0 if everything passed
