# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
extends SceneTree  # Extends SceneTree: run directly with --script, no scene needed; it builds each case itself
## Assignment 6's cost script: the CPU time per frame of the two effects in CHANGE-BRIEF ("Price predictions and budget"), measured in headless Godot.
## Copied from Assignment 6 (course repo assignment-6/walker-survival-shooting/godot/tests/cost_effects.gd, written by the agent in Assignment 6 and committed as it was),
## and in Assignment 10 (2026-12-21) copied into the working project, to measure again on the final game and compare with the Assignment 6 numbers (Assignment 10's Frame budget).
## What changed: only one path. BASE_SCENE went from "res://base.tscn" to "res://maps/test_all/base.tscn",
## because after Assignment 6 base.tscn was moved into maps/test_all/ (and the game's main scene became game/boot/boot.tscn);
## the node names in the scene (Player, LandingDust, LandingDust/Dust, LightDust) did not change, so the node paths stay the same.
## The method, frame counts, cases and checks were not changed; in my working copy the comments and print messages are in Chinese; this repository copy has them back in English.
## The original description: adapted from the course Chapter 9 Example 09 script (examples/09-particle-effects/tests/particle_cost.gd): warm up 60 frames, time 300 frames,
## repeat each case 3 times. Changes: the cases are this game's; every frame is timed on its own, so we can report the spread; the repeats run in rotation (cases 1, 2, 3, 4, 5, then another round),
## so the effect of the machine slowly speeding up and slowing down is averaged onto every case.
## Cases:
##   1 empty scene: only one empty Node3D (the baseline: the main loop plus this script's own timing overhead);
##   2 base, both effects off: the real base.tscn; LandingDust is never triggered, LightDust is hidden (its listener script stops spawning new particles);
##   3 Effect A at its most: the same as 2, plus one Dust + GroundRing puff alive in every timed frame (brief: at most 1 puff, 25 particles);
##   4 Effect B at its heaviest: the real base.tscn just as it loads, lights on, LightDust shown and spawning (the amount is read from the scene);
##   5 control (added, not an effect): an empty Node3D plus a 10,000-particle CPUParticles3D, to prove this ruler can measure CPU cost.
## Run: ./scripts/run-test.sh cost_effects.gd 60 300. It must use --fixed-fps: without it, a headless frame sleeps until
## application/run/low_processor_mode_sleep_usec (6,900 microseconds), and every case reads about 6.9 ms (the lesson from that course chapter).
## Read-only: changes no effect or gameplay file. To keep one puff alive in case 3, it emits Player.landed itself, which is exactly the signal the body emits on landing;
## only the landing dust's trigger script listens to it. It hides LightDust the way "other code" would.
## What cannot be measured: the GPU. Headless Godot uses a dummy renderer, so GPU particle simulation, pre-warm and all drawing do not run, and both effects are GPUParticles3D;
## their budget is GPU time, which has to be read with real GPU rendering.

# ============================================================
# Constants: scenes, frame counts, the control's size
# ============================================================
const BASE_SCENE := "res://maps/test_all/base.tscn"  # The real base scene (in Assignment 6 it was at res://base.tscn, later moved here)
const WARM_UP_FRAMES := 60  # How many frames each case settles for first, untimed (the same as Example 09)
const TIMED_FRAMES := 300  # How many frames each repeat is timed for (the same as Example 09); 5 seconds at 60 fps
const REPEATS := 3  # How many times each case is repeated (the same as Example 09)
const SETTLE_FRAMES := 2  # How many frames we wait after deleting one case, before starting the next
const RETRIGGER_FRAMES := 48  # Case 3 lands once every 0.8 seconds: half of Dust's lifetime (1.6 seconds), so one puff is always alive
const DUST_LIFETIME_FRAMES := 96  # Dust's lifetime is 1.6 seconds, 96 frames at 60 fps; a puff older than this is already gone
const CONTROL_AMOUNT := 10000  # The particle count of the control's CPUParticles3D
const CASES := ["empty", "base_off", "effect_a", "effect_b", "control"]  # The order inside each round
const LABELS := {  # What each case is called in the output
	"empty": "1 empty scene",
	"base_off": "2 base.tscn, both effects off",
	"effect_a": "3 base.tscn, Effect A: one puff alive",
	"effect_b": "4 base.tscn, Effect B: lights on, spawning",
	"control": "5 control: CPUParticles3D x 10000 (added)",
}

# ============================================================
# Member variables: measured numbers and the state read back
# ============================================================
var _frames := {}  # Case name -> the time of every timed frame of every repeat, in microseconds; _stats() uses it to work out the spread
var _means := {}  # Case name -> the mean of each repeat, in milliseconds; _stats() uses it to work out the mean and the repeat range
var _notes := {}  # Case name -> the state read back at the end of the last repeat; _report() prints it, to prove the case really was what it says


# ============================================================
# Engine callbacks: functions Godot calls automatically at set times
# ============================================================
## Godot calls this once when the script starts. We put off the real run until the next moment, so the tree is built first and then we add things to it.
func _initialize() -> void:
	call_deferred("_run")  # We put off the run; after that _run() runs every case through


# ============================================================
# Feature functions: run, the cases, timing
# ============================================================
## _initialize() calls this, deferred. It first prints what this ruler is, then runs every case REPEATS times in rotation, and finally prints the results.
func _run() -> void:
	print("Rendering method: ", RenderingServer.get_current_rendering_method())  # First we say which renderer this run used
	print("Graphics card: '", RenderingServer.get_video_adapter_name(), "'")  # Empty when headless: there is no real graphics card behind it
	print("Headless Godot uses a dummy renderer; GPU particle simulation, pre-warm and all drawing were not measured; below there is only CPU time.")  # Then we write into the log what cannot be measured
	print("Frames: each case warms up for %d frames, is timed for %d frames, repeated %d times, in rotation; Engine.max_fps %d, physics %d frames per second" % [WARM_UP_FRAMES, TIMED_FRAMES, REPEATS, Engine.max_fps, Engine.physics_ticks_per_second])  # Then we write the frame settings into the log
	for name in CASES:  # Then we build an empty record for each case
		_frames[name] = []  # This case's time for each frame; _run_case() adds to it later
		_means[name] = []  # This case's mean for each repeat; _run_case() adds to it later
	for repeat in REPEATS:  # Each round runs every case once
		for name in CASES:  # One after another in CASES order
			await _run_case(name, repeat)  # We wait for this one to finish before starting the next
	_report()  # Then we print the numbers and the comparisons
	quit(0)  # Finally we quit normally


## _run() calls this. It builds one case, warms up, times, reads back the state, then deletes it.
func _run_case(name: String, repeat: int) -> void:
	var holder := Node3D.new()  # Each case hangs under its own container, so deleting the container deletes the whole case
	root.add_child(holder)  # We put the container into the tree
	var base: Node = null  # The game scene; only the cases that use base have it
	if name in ["base_off", "effect_a", "effect_b"]:  # If this case needs the game scene, we load the real base.tscn
		base = (load(BASE_SCENE) as PackedScene).instantiate()  # We instantiate the real base scene
		holder.add_child(base)  # Put it into the container
		await process_frame  # Wait one frame, so every _ready() has run and the listener script has asked CeilingLights once
		if name != "effect_b":  # If Effect B should be off, we hide it; its listener script stops spawning (it is on when loaded)
			(base.get_node("LightDust") as GPUParticles3D).visible = false  # Hide LightDust the way other code would
	elif name == "control":  # If it is the control, we add a spawning CPUParticles3D to the empty container
		var cpu := CPUParticles3D.new()  # One CPU particle node: its simulation runs on the CPU, so this ruler should be able to measure it
		cpu.amount = CONTROL_AMOUNT  # 10,000 particles
		cpu.lifetime = 1.0  # Each lives for 1 second
		cpu.initial_velocity_min = 0.5  # Make the particles move, so the simulation has work to do
		cpu.initial_velocity_max = 1.0  # The upper limit of the initial velocity
		cpu.emitting = true  # Start spawning
		holder.add_child(cpu)  # Put it into the container
	var landings := {"count": 0, "since": 0}  # Only for case 3: how many landings we announced, and how many frames since the last one
	var finished := {"count": 0}  # Only for case 3: how many Dust puffs ended during timing; 0 means one puff is alive in every frame
	if name == "effect_a":  # If it is case 3, we count how many times Dust ended
		(base.get_node("LandingDust/Dust") as GPUParticles3D).finished.connect(func() -> void: finished.count += 1)  # Each time a puff ends, the count goes up by one; _read_state() prints it later
	for i in WARM_UP_FRAMES:  # Then we let this case settle; case 3 starts landing here, so the first timed frame already has a puff
		_tick_landing(name, base, landings)  # Case 3 lands once when it is time, other cases do nothing
		await process_frame  # Wait one frame
	finished.count = 0  # We count only the puffs that ended during timing
	var times: Array = _frames[name]  # This case's per-frame record, which we add to below
	var start := Time.get_ticks_usec()  # Then we time every frame on its own: how long between two process_frame signals
	var total := 0  # The microseconds of all timed frames of this repeat added up
	for i in TIMED_FRAMES:  # Time 300 frames
		_tick_landing(name, base, landings)  # Case 3 lands when it is time, as before
		await process_frame  # Wait for one frame to pass
		var now := Time.get_ticks_usec()  # The moment this frame ended
		times.append(now - start)  # The wall-clock time of one frame, in microseconds; the spread below is worked out from these
		total += now - start  # Add it to this repeat's sum
		start = now  # The next frame counts from here
	(_means[name] as Array).append(total / 1000.0 / TIMED_FRAMES)  # This repeat's mean, milliseconds per frame; _stats() uses it later
	if repeat == REPEATS - 1:  # If it is the last repeat, we read back the state, so the output says what each case really looked like
		_notes[name] = _read_state(name, base, holder, landings, finished)  # Store it, _report() prints it
	holder.queue_free()  # Then we delete this case
	for i in SETTLE_FRAMES:  # Then we let the tree settle for a few frames before starting the next one
		await process_frame  # Wait one frame


## _run_case() calls this every frame. In case 3, every RETRIGGER_FRAMES frames we announce a landing, as the body does when it lands,
## and the trigger script replays a puff at the feet; nothing else moves in this case.
func _tick_landing(name: String, base: Node, landings: Dictionary) -> void:
	if name != "effect_a":  # If it is not case 3, we do nothing
		return
	if landings.count == 0 or landings.since >= RETRIGGER_FRAMES:  # Land once on the first frame, and after that once every 0.8 seconds
		(base.get_node("Player") as Humanoid).landed.emit()  # We emit "landed" on behalf of the body; the landing dust's trigger script hears it and plays a puff
		landings.count += 1  # Add one to the landing count; _read_state() prints it later
		landings.since = 0  # Count frames again from this landing
	landings.since += 1  # One more frame has passed since the last landing


## _run_case() calls this on the last repeat. Returns one line saying the state of the two effects in this case.
func _read_state(name: String, base: Node, holder: Node, landings: Dictionary, finished: Dictionary) -> String:
	if base == null:  # If this case has no game scene (the empty scene and the control), we only report how many children the container has
		return "Children in this case: %d" % holder.get_child_count()
	var light := base.get_node("LightDust") as GPUParticles3D  # Effect B's node
	var line := "LightDust visible %s, emitting %s, amount %d" % [light.visible, light.emitting, light.amount]  # First we write Effect B's state
	if name == "effect_a":  # If it is case 3, we also write the landing count and the number of puffs that ended during timing
		line += "; announced %d landings (one every %d frames), Dust puffs that ended during timing: %d (0 = one puff alive in every frame)" % [landings.count, RETRIGGER_FRAMES, finished.count]
	else:  # In other cases, we say the landing dust was never triggered
		line += "; LandingDust was never triggered"
	return line  # Hand it back to _run_case() to store


## _run() calls this at the end. Prints each case's mean and spread, then compares the pairs that should differ and the pairs that should not.
func _report() -> void:
	print("")
	print("Each case (milliseconds per frame; mean of the %d repeat means; min-max of the repeat means; per-frame standard deviation, 95th percentile and max over all %d frames):" % [REPEATS, REPEATS * TIMED_FRAMES])
	var stats := {}  # Case name -> the numbers _stats() worked out, which _compare() below uses
	for name in CASES:  # Each case prints one line of numbers and one line of state
		stats[name] = _stats(name)  # Work out this case's statistics
		var s: Dictionary = stats[name]
		print("  %-44s mean %.4f  [%.4f-%.4f]  sd %.4f  p95 %.4f  max %.4f" % [LABELS[name], s.mean, s.lo, s.hi, s.sd, s.p95, s.max])
		print("      %s" % _notes[name])  # The state read back at the end of this case's last repeat
	print("")
	print("Differences (b - a, milliseconds per frame), with noise: the wider repeat-mean range of the two cases:")
	_compare(stats, "empty", "base_off", "should differ: the game scene has physics, the player character and scripts")  # Ruler check one: the game scene should cost more than the empty scene
	_compare(stats, "empty", "control", "should differ: 10,000 CPU particles (ruler check)")  # Ruler check two: CPU particles should be measurable
	_compare(stats, "base_off", "effect_a", "brief predicts within 0.05 ms headless (GPU node)")  # Effect A's CPU share
	_compare(stats, "base_off", "effect_b", "brief predicts within 0.05 ms headless (GPU node)")  # Effect B's CPU share


## _report() calls this. Works out one case's mean, repeat range and per-frame spread, in milliseconds.
func _stats(name: String) -> Dictionary:
	var means: Array = _means[name]  # The mean of each repeat
	var frames: Array = (_frames[name] as Array).duplicate()  # The time of every frame, copied, because we sort it below
	var mean := 0.0
	for m in means:  # First we add up the repeat means
		mean += m
	mean /= means.size()  # Then divide by the number of repeats, to get the mean of the means
	var frame_mean := 0.0
	for f in frames:  # Then we work out the mean of all frames (microseconds), for the standard deviation
		frame_mean += f
	frame_mean /= frames.size()
	var variance := 0.0
	for f in frames:  # Then we work out how far each frame is from the mean, to get the variance
		variance += (f - frame_mean) * (f - frame_mean)
	variance /= frames.size()
	frames.sort()  # Sort, so we can take the 95th percentile and the max
	return {  # Hand back to _report(): mean, smallest repeat, largest repeat, standard deviation, p95, max, all converted to milliseconds
		"mean": mean, "lo": means.min(), "hi": means.max(),
		"sd": sqrt(variance) / 1000.0,
		"p95": frames[int(frames.size() * 0.95)] / 1000.0,
		"max": frames[-1] / 1000.0,
	}


## _report() calls this. Prints the difference of a pair of cases, and if the difference is within the noise, says plainly that the two are the same.
func _compare(stats: Dictionary, a: String, b: String, expectation: String) -> void:
	var sa: Dictionary = stats[a]
	var sb: Dictionary = stats[b]
	var diff: float = sb.mean - sa.mean  # The milliseconds b costs more than a
	var noise: float = maxf(sa.hi - sa.lo, sb.hi - sb.lo)  # Noise: the wider repeat-mean range of the two cases
	var verdict := "within the noise, the same" if absf(diff) <= noise else "different"  # If the difference does not exceed the noise, we say the same, otherwise different
	print("  %s -> %s: %+.4f ms (noise %.4f) %s; %s" % [a, b, diff, noise, verdict, expectation])
