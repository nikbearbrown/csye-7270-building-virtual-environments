# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
extends SceneTree  # Extends SceneTree: run directly with --script; it loads the drone test map itself
## Headless test of Assignment 9's patrol drone brain, checking item by item against CHANGE-BRIEF 4.3 "who proves what" (run: ./scripts/run-test.sh test_drone_brain.gd 60).
## Every case reloads the real test map drone_test_layout.tscn (the real drone, the real player-character body, the real columns and lights) and runs real physics frames,
## with a recorder ordered after the brain that records the state and the "seen or not" result every frame; at the end we assert against the records.
## What it checks:
##   R2 field-of-view angle edges (39 / 41 degrees, 23 / 25 degrees, both zones 29 / 31 degrees up and down) and the blind spot straight below;
##   R3 the 6 cells of the distance table; R4 the square root of the exposed fraction, not seen behind a wall;
##   R5 / R8 the state changes on the very physics frame the condition holds;
##   R6 a landing sound within 10 m puts the drone into suspicious on the same frame, beyond 10 m it does not, and with the audio bus muted a second run gives the same result;
##   R7 exactly 180 frames after reaching the suspicious position it goes back to patrol; R10 exactly 600 frames after the last sighting it goes to check, and keeps firing in between;
##   R9 the three-round burst rhythm (6 / 6 / 60 frames), firing only when discovered, the same impact points with the same seed; the central calculation of the firing spread (head 10%, uniform over the disc, movement multiplier);
##   E3's starting point: lights on, running, fully exposed, 30 m is discovered and 36 m is suspicious (the discovery distance of the running cell is 32 m).
## What it cannot prove: whether it looks good (question mark, range rings, muzzle flash, tracer), and whether a real person can predict it; those rely on watching in the game and real-person trials (brief 4.3).
## The player-character body takes no damage: Assignment 9's player character has no health, so there is nothing to check for "no damage", and we write no fake assertion for it here.

# ============================================================
# Constants: scenes, positions and frame counts
# ============================================================
const MAP_SCENE := "res://maps/drone_test/drone_test_layout.tscn"  # Assignment 9's test map (a separate copy of the subway map)
const HUMANOID_SCENE := "res://characters/human/humanoid/humanoid.tscn"  # The player character's body (without the player brain; the test gives it intents itself)
const PLAYER_GROUP := PlayerController.PLAYER_GROUP  # The drone looks for players in this group
const DRONE_AT := Vector3(2, 2, -10)  # Where the drone hovers in most cases: the central platform, 2 m off the ground, nose toward -Z
const LOOK_FRAMES := 180  # brief R7: stop at the point for 3 seconds = 60 frames/s x 3
const LOST_FRAMES := 600  # brief R10: lose track for 10 seconds = 60 frames/s x 10
const SHOT_GAP_IN_BURST := 6  # brief R9: two rounds in a burst are 0.1 s apart = 6 frames
const SHOT_GAP_BETWEEN_BURSTS := 60  # brief R9: a 1 second pause between bursts = 60 frames
const EPS := 0.001  # How close two distances must be to count as equal (metres)

# ============================================================
# Member variables: counts
# ============================================================
var _passes := 0  # How many checks passed
var _failures := 0  # How many checks failed; at the end it becomes the exit code


# ============================================================
# Inner classes: small nodes the test uses
# ============================================================
## Recorder: its process_physics_priority is high, so every physics frame it runs after the player character (0) and the brain (1), and records this frame's final result.
class Recorder extends Node:
	var brain: PatrolDroneBrain  # The brain to record; _new_scene() connects it
	var rows: Array[Dictionary] = []  # One row per physics frame: frame number, state, the level seen, this frame's sight result; every case asserts against it
	var shots: Array[Dictionary] = []  # One row per shot fired: frame number, impact point, the state at the time; used by R9 / R10
	var noises: Array[int] = []  # The frame number of every sound event (we are in the "can hear sounds" group too); used by R6

	## Godot calls this once when the node enters the scene tree: joins the sound-listening group, only to record which frame a sound happens on.
	func _ready() -> void:
		add_to_group(Humanoid.NOISE_LISTENER_GROUP)  # Every time the player character makes a sound, our hear_noise() is called too

	## Godot calls this every physics frame, after the brain: records this frame's state and "seen or not" result.
	func _physics_process(_delta: float) -> void:
		var sight := brain.get_sight()  # Read the sight result the brain worked out this frame (null when there is no player)
		rows.append({  # Recorded as one row:
			"frame": Engine.get_physics_frames(),  # which physics frame
			"state": brain.get_state(),  # the brain's final state this frame
			"level": DroneSight.Level.NONE if sight == null else sight.level,  # which level was seen; no result counts as "not seen"
			"sight": sight,  # the whole sight result, with the exposed fraction, distances and ray count inside
		})

	## Called each time the drone fires a shot (the shot_fired signal, connected by _new_scene()): records this shot.
	func on_shot(_from: Vector3, to: Vector3, _hit: bool) -> void:
		shots.append({"frame": Engine.get_physics_frames(), "to": to, "state": brain.get_state()})  # Which frame it was fired on, where it landed, and what the state was at the time

	## Called each time the player character makes a sound (through the noise_listeners group, the same as the drone brain): records which frame this sound was on.
	func hear_noise(_position: Vector3, _radius: float) -> void:
		noises.append(Engine.get_physics_frames())  # We record only the frame number; where it went off and how far it carries need no record


## Driver: stands in for the player brain and gives the player-character body an intent every physics frame (process_physics_priority = 0, ordered before the drone like the player brain).
class Driver extends Node:
	var body: Humanoid  # The player-character body to drive; _new_scene() connects it
	var move := Vector2.ZERO  # Where it wants to move (like the player brain, relative to look_yaw); the E3 case changes it to sideways
	var look_yaw := 0.0  # The look direction
	var sprint := false  # Whether to run; the E3 case changes it to true
	var jump_frame := -1  # Which physics frame to press jump once on (-1 = no jump); the R6 case sets it to 40
	var frames := 0  # How many frames have been driven so far

	## Godot calls this every physics frame: fills in an intent from the settings above and hands it to the player-character body.
	func _physics_process(delta: float) -> void:
		frames += 1  # First we add one to the driven frame count
		var intent := CharacterIntent.new()  # Create a new empty intent
		intent.move = move  # where to move
		intent.look_yaw = look_yaw  # which way to look
		intent.sprint = sprint  # whether to run
		intent.jump = frames == jump_frame  # jump is pressed once only when the chosen frame arrives
		body.apply_intent(intent, delta)  # Finally we hand it to the player-character body, which walks, jumps and makes sounds


# ============================================================
# Engine callbacks: functions Godot calls automatically at set times (entry points)
# ============================================================
## Godot calls this once when the script starts as the SceneTree. We start the whole test from here.
func _initialize() -> void:
	_run()  # All cases are in _run(); it has to wait for physics frames in between, so it is written as a separate function


# ============================================================
# Functions: the parts of the test
# ============================================================
## _initialize() calls this: runs each group of checks in order, and finally prints the summary and quits.
func _run() -> void:
	print("== R2 field-of-view angle edges (pure calculation) ==")  # The group heading in the log
	_check_angles()  # Field-of-view angle edges: pure calculation, no scene needed
	print("== R3 the 6 cells of the distance table ==")
	_check_table()  # Distance table: only reads data
	print("== R5 / R8 / R4: state changes on the same frame it is seen ==")
	await _check_front_suspicious()  # 20 m ahead -> suspicious on the same frame
	await _check_front_discovered()  # 7 m ahead -> discovered on the same frame
	await _check_partial_cover()  # Half the body behind a column -> square root of the exposed fraction
	await _check_behind_wall()  # Fully behind a column -> not seen
	await _check_dead_zone()  # Straight below -> blind spot
	print("== R6 hearing ==")
	var loud := await _check_landing_noise(Vector3(2, 0, -3), true, "a jump 7 m behind")  # A jump within 10 m: must be heard; we record the relative frame count
	await _check_landing_noise(Vector3(2, 0, 3), false, "a jump 13 m behind")  # A jump beyond 10 m: not heard
	AudioServer.set_bus_mute(0, true)  # Mute the master audio bus and run it again (brief R6: sound must not decide game state)
	var muted := await _check_landing_noise(Vector3(2, 0, -3), true, "a jump 7 m behind after muting")  # The same case after muting; we record the relative frame count too
	AudioServer.set_bus_mute(0, false)  # After the run we turn the sound back on, so it does not affect the later cases
	_check("R6 before and after muting: the time from the landing frame to the suspicious frame is the same (%d / %d)" % [loud, muted], loud == muted and loud >= 0)  # Only if it is exactly the same before and after muting is sound just presentation
	print("== R7 suspicious: back to patrol exactly 3 seconds after reaching the point ==")
	await _check_investigate_timing()  # Look around for 180 frames
	print("== R9 / R10 discover, fire, lose track ==")
	var first := await _check_lost_and_firing()  # First run: every assertion, and we get back all impact points
	var second := await _check_lost_and_firing(true)  # Second run: the same case, only getting back the impact points
	_check("R9 the same seed run twice: the impact points of all %d rounds are exactly the same" % first.size(), first.size() > 0 and first == second)  # Fixed seed = the same result every time
	print("== R9 central calculation of the firing spread ==")
	_check_spread()  # Statistics of the spread: pure calculation
	print("== E3 starting point: running with the lights on ==")
	await _check_running(30.0, DroneSight.Level.DISCOVERED)  # Running, 30 m: discovered
	await _check_running(36.0, DroneSight.Level.SUSPICIOUS)  # Running, 36 m: suspicion (exercise E3 asks the learner to make it discovered)
	_finish()  # Print the summary and quit


## _run() calls this (R2): uses the central calculation _check_frames() directly, puts a point 1 degree on either side of each edge, and checks whether it is in the two frames.
func _check_angles() -> void:
	var data: DroneSightData = load("res://characters/mechanical/patrol_drone/patrol_drone_sight.tres")  # The "how to see" data the drone uses
	var cases := [  # [left/right angle, up/down angle, should be in the suspicion zone, should be in the discovery zone, description]
		[39.0, 0.0, true, false, "39 degrees left/right is inside the suspicion zone"],  # The suspicion zone is 40 degrees to each side
		[41.0, 0.0, false, false, "41 degrees left/right is outside the suspicion zone"],
		[-39.0, 0.0, true, false, "39 degrees to the other side is inside the suspicion zone"],
		[-41.0, 0.0, false, false, "41 degrees to the other side is outside the suspicion zone"],
		[23.0, 0.0, true, true, "23 degrees left/right is inside the discovery zone"],  # The discovery zone is 24 degrees to each side
		[25.0, 0.0, true, false, "25 degrees left/right is outside the discovery zone"],
		[0.0, 29.0, true, true, "29 degrees up is inside the suspicion zone and the discovery zone"],  # Both zones allow a deviation of 30 degrees upward, so 29 degrees should pass in both
		[0.0, 31.0, false, false, "31 degrees up is outside the suspicion zone and the discovery zone"],  # 31 degrees is past the upward edge both zones share
		[0.0, -29.0, true, true, "29 degrees down is inside the suspicion zone and the discovery zone"],  # Both zones allow a deviation of 30 degrees downward, so 29 degrees should pass in both
		[0.0, -31.0, false, false, "31 degrees down is outside the suspicion zone and the discovery zone"],  # 31 degrees is past the downward edge both zones share
		[0.0, -17.0, true, true, "17 degrees down is inside the discovery zone"],  # We keep the sample points inside the range, to confirm that points that were visible before still pass
		[0.0, -19.0, true, true, "19 degrees down is inside the discovery zone"],  # 19 degrees is inside the widened up/down range, so it should take part in the discovery zone's exposed-fraction calculation
	]
	for c in cases:  # We check the cases one by one
		var lr := deg_to_rad(c[0])  # The left/right angle in radians
		var ud := deg_to_rad(c[1])  # The up/down angle in radians
		var result := DroneSight.new()  # We prepare an empty sight result for the central calculation to fill in
		var one_point: Array[Vector3] = [Vector3(sin(lr) * cos(ud), sin(ud), -cos(lr) * cos(ud)) * 5.0]  # A point 5 m in front of the camera, at this angle
		result.points = one_point  # We put in only this one point
		DroneSight._check_frames(data, Transform3D.IDENTITY, result)  # The camera at the origin, facing -Z; the central calculation fills in whether this point is in the two frames
		_check("R2 %s" % c[4], result.in_suspicion_frame[0] == c[2] and result.in_discovery_frame[0] == c[3])  # Both frames must match what we expect


## _run() calls this (R3): the 6 cells of the distance table, by the brief's numbers.
func _check_table() -> void:
	var data: DroneSightData = load("res://characters/mechanical/patrol_drone/patrol_drone_sight.tres")  # The distance table the drone uses
	var still := Humanoid.Movement.STILL  # Standing
	var walk := Humanoid.Movement.WALK  # Walking
	var run := Humanoid.Movement.RUN  # Running
	var cases := [  # [lights on, movement, suspicion distance, discovery distance, description]
		[true, still, 50.0, 10.0, "lights on, standing"], [true, walk, 50.0, 10.0, "lights on, walking"], [true, run, 50.0, 32.0, "lights on, running"],
		[false, still, 25.0, 7.5, "lights off, standing"], [false, walk, 25.0, 7.5, "lights off, walking"], [false, run, 25.0, 25.0, "lights off, running"],
	]
	for c in cases:  # We check the cells one by one
		var d := data.get_distances(c[0], c[1])  # Take this cell from the table: x = suspicion distance, y = discovery distance
		_check("R3 %s = %.1f / %.1f m (read %.1f / %.1f)" % [c[4], c[2], c[3], d.x, d.y], is_equal_approx(d.x, c[2]) and is_equal_approx(d.y, c[3]))  # Both numbers must be right


## _run() calls this (R5): the player character stands 20 m ahead (lights on, fully exposed); on the first frame the drone sees the suspicion level, and on the same frame it is suspicious.
func _check_front_suspicious() -> void:
	var s := await _new_scene(DRONE_AT, 0.0, Vector3(2, 0, -30))  # The drone at z = -10, the player character at z = -30, 20 m straight ahead
	await _wait(3, s)  # Run 3 frames
	var row: Dictionary = _first_row(s, func(r): return r.level != DroneSight.Level.NONE)  # Find the first frame it was seen
	_check("R5 20 m ahead: the level seen is suspicion", not row.is_empty() and row.level == DroneSight.Level.SUSPICIOUS)  # 20 m is inside the 50 m suspicion distance and beyond the 10 m discovery distance
	_check("R5 20 m ahead: on the same frame the suspicion level is seen, the state is suspicious", not row.is_empty() and row.state == PatrolDroneBrain.State.SUSPICIOUS)  # In the same row the state has already changed
	var sight: DroneSight = row.sight if not row.is_empty() else null  # The whole sight result of that frame
	_check("R4 20 m ahead, fully exposed: 9 rays, 9/9 exposed, suspicion distance 50 m", sight != null and sight.rays_cast == 9 and is_equal_approx(sight.suspicion_exposed, 1.0) and is_equal_approx(sight.suspicion_distance, 50.0))  # When fully exposed the distance is not shortened
	_free(s)  # Take this copy of the scene apart


## _run() calls this (R8): the player character stands 7 m ahead; on the first frame the drone sees the discovery level, and on the same frame it is discovered (straight from patrol to discovered).
func _check_front_discovered() -> void:
	var s := await _new_scene(DRONE_AT, 0.0, Vector3(2, 0, -17))  # The player character 7 m straight ahead
	await _wait(3, s)  # Run 3 frames
	var row: Dictionary = _first_row(s, func(r): return r.level != DroneSight.Level.NONE)  # Find the first frame it was seen
	_check("R8 7 m ahead: the level seen is discovery", not row.is_empty() and row.level == DroneSight.Level.DISCOVERED)  # 7 m is inside the 10 m discovery distance
	_check("R8 7 m ahead: on the same frame the discovery level is seen, the state is discovered", not row.is_empty() and row.state == PatrolDroneBrain.State.DISCOVERED)  # Without going through suspicious, discovered on the same frame
	_free(s)  # Take this copy of the scene apart


## _run() calls this (R4): half the player character's body is behind a column (the column is at z = 15): the exposed fraction is between 0 and 1, and both distances are exactly the table distances times the square root of the exposed fraction.
func _check_partial_cover() -> void:
	var s := await _new_scene(Vector3(0, 2, 10), PI, Vector3(1.0, 0, 20))  # The drone on this side of the column, nose toward +Z; the player character on the other side, 1 m off to the side
	await _wait(3, s)  # Run 3 frames
	var sight: DroneSight = s.recorder.rows[-1].sight  # The sight result of the last frame
	var open := 0  # We count ourselves: points in the suspicion zone frame and not blocked
	for i in sight.points.size():  # We look at the points one by one
		if sight.in_suspicion_frame[i] and not sight.blocked[i]:  # If it is in the frame and not blocked,
			open += 1  # it counts as one exposed
	var p := float(open) / sight.points.size()  # The exposed fraction we worked out ourselves
	_check("R4 half the body behind a column: %d/9 exposed, between 0 and 9" % open, open > 0 and open < 9)  # It really is "half"
	_check("R4 suspicion zone exposed fraction = unblocked points / 9", is_equal_approx(sight.suspicion_exposed, p))  # The central calculation matches our own count
	_check("R4 suspicion distance = %.1f x sqrt(%d/9) = %.2f m" % [sight.base_distances.x, open, sight.suspicion_distance], absf(sight.suspicion_distance - sight.base_distances.x * sqrt(p)) < EPS)  # The suspicion distance is shortened by sqrt(p)
	_check("R4 discovery distance = %.1f x sqrt(discovery zone exposed fraction) = %.2f m" % [sight.base_distances.y, sight.discovery_distance], absf(sight.discovery_distance - sight.base_distances.y * sqrt(sight.discovery_exposed)) < EPS)  # The discovery distance is also shortened by the square root
	_free(s)  # Take this copy of the scene apart


## _run() calls this (R4): the player character is fully behind a column: all 9 points are blocked, 0 exposed, and it stays in patrol.
func _check_behind_wall() -> void:
	var s := await _new_scene(Vector3(0, 2, 10), PI, Vector3(0, 0, 20))  # The player character exactly behind the column
	await _wait(60, s)  # Run 1 second
	var sight: DroneSight = s.recorder.rows[-1].sight  # The sight result of the last frame
	var seen: Dictionary = _first_row(s, func(r): return r.level != DroneSight.Level.NONE)  # Whether any frame saw it
	_check("R4 behind the column: rays cast (%d), all blocked, 0 exposed" % sight.rays_cast, sight.rays_cast > 0 and sight.suspicion_exposed == 0.0)  # The points are in the frame (rays were cast), but all are blocked by the column
	_check("R4 behind the column: never seen in 60 frames, stays in patrol", seen.is_empty() and s.recorder.rows[-1].state == PatrolDroneBrain.State.PATROL)  # The state never changed
	_free(s)  # Take this copy of the scene apart


## _run() calls this (R2): the player character is 0.5 m forward of straight below the drone: every point is outside the frame (blind spot), and it stays in patrol.
func _check_dead_zone() -> void:
	var s := await _new_scene(DRONE_AT, 0.0, Vector3(2, 0, -10.5))  # The player character almost straight below the drone
	await _wait(30, s)  # Run half a second
	var sight: DroneSight = s.recorder.rows[-1].sight  # The sight result of the last frame
	var any_in := sight.in_suspicion_frame.has(true)  # Whether any point is in the suspicion zone frame
	_check("R2 straight below: none of the 9 points is in the suspicion zone frame, no rays cast, stays in patrol", not any_in and sight.rays_cast == 0 and s.recorder.rows[-1].state == PatrolDroneBrain.State.PATROL)  # Points outside the frame get no rays and do not count as seen
	_free(s)  # Take this copy of the scene apart


## _run() calls this (R6): the player character stands behind the drone (not seen) and jumps once on frame 40. The landing frame has a sound event; with should_hear it is suspicious on the same frame, otherwise it stays in patrol.
## Returns the number of frames from the start to entering suspicious (-1 when not heard), for comparing before and after muting.
func _check_landing_noise(player_at: Vector3, should_hear: bool, label: String) -> int:
	var s := await _new_scene(DRONE_AT, 0.0, player_at)  # The player character behind the drone (on the +Z side), outside the frame
	s.driver.jump_frame = 40  # Let the driver press jump once on frame 40
	await _wait(150, s)  # Run 2.5 seconds, enough to jump and land again
	var noise_frames: Array[int] = s.recorder.noises  # All the sound frames the recorder recorded
	var landing: int = noise_frames[-1] if not noise_frames.is_empty() else -1  # Standing still, only the landing makes a sound, so the last sound is the landing
	var turned: Dictionary = _first_row(s, func(r): return r.state != PatrolDroneBrain.State.PATROL)  # The first frame it left patrol
	var dist := DRONE_AT.distance_to(player_at)  # The distance from the drone body to the player character's feet, written into the log
	if should_hear:  # If this case should be heard,
		_check("R6 %s (%.1f m from the drone body): there is a landing sound event" % [label, dist], landing >= 0)  # First, there really is a landing sound
		_check("R6 %s: on the landing frame (%d) it becomes suspicious (%d)" % [label, landing, turned.get("frame", -1)], not turned.is_empty() and turned.frame == landing and turned.state == PatrolDroneBrain.State.SUSPICIOUS)  # Then suspicious on the same frame
	else:  # Otherwise, it should not be heard:
		_check("R6 %s (%.1f m from the drone body): there is a landing sound event, but it stays in patrol" % [label, dist], landing >= 0 and turned.is_empty())  # There is a sound, but it does not reach the drone
	var start: int = s.recorder.rows[0].frame  # The frame this case started recording on
	_free(s)  # Take this copy of the scene apart
	return (turned.frame - start) if (should_hear and not turned.is_empty()) else -1  # Hand back the relative frame count: the two runs have different absolute frame numbers, only relative counts can be compared


## _run() calls this (R7): the player character stands 20 m ahead to make the drone suspicious, then is moved far away behind it (not seen, no sound).
## Counting from the frame the drone reaches the suspicious position and starts looking around, it goes back to patrol exactly 180 frames later.
func _check_investigate_timing() -> void:
	var s := await _new_scene(DRONE_AT, 0.0, Vector3(2, 0, -30))  # The player character 20 m ahead: the drone sees the suspicion level and becomes suspicious
	await _wait(2, s)  # Run 2 frames to make it suspicious
	s.player.position = Vector3(2, 0, 40)  # Moved 50 m behind: outside the frame, and not heard either (he does not move, so there are no footsteps)
	await _wait(1200, s)  # Run 20 seconds: enough to fly there, look around for 3 seconds and go back to patrol
	var rows: Array = s.recorder.rows  # All records
	var back := -1  # The frame it went back to patrol
	for i in range(1, rows.size()):  # Starting from the second row, compared with the row before
		if back < 0 and rows[i].state == PatrolDroneBrain.State.PATROL and rows[i - 1].state == PatrolDroneBrain.State.SUSPICIOUS:  # If the previous frame was still suspicious and this frame is patrol,
			back = rows[i].frame  # this is the frame it went back to patrol
	var look_start: int = s.look_start_frame  # The frame it started looking around (recorded by _wait())
	_check("R7 the drone flew to the suspicious position and started looking around (frame %d)" % look_start, look_start >= 0)  # First, it really did start looking around
	_check("R7 back to patrol exactly %d frames after starting to look around (frame %d, difference %d)" % [LOOK_FRAMES, back, back - look_start], back - look_start == LOOK_FRAMES)  # Then neither early nor late, exactly 180 frames
	_free(s)  # Take this copy of the scene apart


## _run() calls this twice (R9 / R10): the player character stands 7 m ahead, and the drone discovers and fires; on frame 120 the player character is moved behind it (not seen, no sound).
## Checks the three-round burst rhythm, firing only when discovered, firing on while it has lost track, and entering suspicious exactly 600 frames after the last sighting. Returns the impact points of all rounds (for comparing seeds).
## When quiet = true it only runs and does not assert (the second run is only to get the impact points).
func _check_lost_and_firing(quiet := false) -> Array:
	var s := await _new_scene(DRONE_AT, 0.0, Vector3(2, 0, -17))  # The player character 7 m ahead: the drone becomes discovered and starts firing
	await _wait(120, s)  # Let it fire for 2 seconds
	s.player.position = Vector3(2, 0, 40)  # Moved 50 m behind: no longer seen
	await _wait(700, s)  # Run another 700 frames: enough to lose track for 600 frames and become suspicious
	var rows: Array = s.recorder.rows  # All records
	var shots: Array = s.recorder.shots  # All rounds
	var last_seen := -1  # The frame of the last sighting (any level)
	var lost_to_suspicious := -1  # The frame it became suspicious after losing track
	for i in rows.size():  # We look at the rows one by one
		if rows[i].level != DroneSight.Level.NONE:  # If it was seen this frame,
			last_seen = rows[i].frame  # we update "the last sighting"
		if lost_to_suspicious < 0 and i > 0 and rows[i - 1].state == PatrolDroneBrain.State.DISCOVERED and rows[i].state == PatrolDroneBrain.State.SUSPICIOUS:  # If the previous frame was discovered and this frame is suspicious,
			lost_to_suspicious = rows[i].frame  # this is the frame it went to check after losing track
	var points: Array = []  # We collect all impact points into one list, to hand back for comparing seeds
	for shot in shots:  # For each round
		points.append(shot.to)  # we record the impact point
	if quiet:  # The second run is only for comparing impact points, so we do not repeat the assertions
		_free(s)  # Take this copy of the scene apart
		return points  # and hand back the impact points directly
	_check("R10 after the last sighting (frame %d), suspicious exactly %d frames later (frame %d)" % [last_seen, LOST_FRAMES, lost_to_suspicious], last_seen >= 0 and lost_to_suspicious - last_seen == LOST_FRAMES)  # Lost track for exactly 10 seconds
	var only_discovered := true  # First we assume every shot was fired in the discovered state
	for shot in shots:  # We check the rounds one by one
		if shot.state != PatrolDroneBrain.State.DISCOVERED:  # If any round was not in the discovered state,
			only_discovered = false  # the assumption does not hold
	_check("R9 fired %d shots, every shot in the discovered state" % shots.size(), shots.size() > 0 and only_discovered)  # It really fired, and only while discovered
	var gaps: Array[int] = []  # How many frames apart two neighbouring rounds are
	for i in range(1, shots.size()):  # Starting from the second round,
		gaps.append(shots[i].frame - shots[i - 1].frame)  # we subtract the previous round's frame number
	var rhythm_ok := gaps.size() >= 5  # There must be at least 5 gaps (more than two bursts) for the rhythm to count as checked
	for i in gaps.size():  # We check the gaps one by one
		var expected := SHOT_GAP_BETWEEN_BURSTS if i % 3 == 2 else SHOT_GAP_IN_BURST  # The 1st and 2nd gaps are within a burst, the 3rd is between bursts, and so on in a cycle
		if gaps[i] != expected:  # If it differs from what we expect,
			rhythm_ok = false  # the rhythm is wrong
	_check("R9 three-round burst rhythm: the gaps are 6, 6, 60, 6, 6, 60 ... (first few: %s)" % str(gaps.slice(0, 7)), rhythm_ok)  # The log shows the first 7 gaps
	var after_lost := shots.filter(func(shot): return shot.frame > last_seen)  # The shots fired after the last sighting
	_check("R10 after losing track it keeps firing at where it last saw the target (%d shots)" % after_lost.size(), after_lost.size() > 0)  # Still firing while it has lost track
	_free(s)  # Take this copy of the scene apart
	return points  # Hand back the impact points for _run() to compare the two runs


## _run() calls this (R9): the central calculation of the firing spread (ShotSpread.pick_point); fires many rounds with a fixed seed for statistics.
func _check_spread() -> void:
	var data: ShotSpreadData = load("res://characters/mechanical/patrol_drone/patrol_drone_gun.tres").spread  # The spread data of the drone's gun
	var rng := RandomNumberGenerator.new()  # The test's own random number generator
	rng.seed = 1  # Fixed seed: the statistics are the same on every run
	var parts: Array[Vector3] = []  # 9 body parts, 10 m apart from each other, so we never mistake which body part a round landed near
	for i in 9:  # Number 0 counts as the head
		parts.append(Vector3(i * 10.0, 0, -10))  # Lined up in a row, all on the line 10 m ahead
	var n := 20000  # Fire 20,000 rounds
	var heads := 0  # How many landed near the head
	var worst := 0.0  # The farthest off the centre (in radii)
	var mean := 0.0  # The mean distance off the centre (in radii)
	var flat := true  # Whether the offsets all lie on the disc perpendicular to the line from the muzzle
	for k in n:  # We fire them one by one
		var p := ShotSpread.pick_point(data, Vector3.ZERO, parts, Humanoid.Movement.STILL, rng)  # The muzzle at the origin, the shooter standing; work out the impact point
		var nearest := 0  # Find which body part this round is nearest to
		for i in 9:  # We compare the body parts one by one
			if p.distance_to(parts[i]) < p.distance_to(parts[nearest]):  # If this one is nearer,
				nearest = i  # we switch to it
		if nearest == 0:  # If the nearest is the head,
			heads += 1  # add one to the head count
		var radius := parts[nearest].length() * data.radius_ratio  # The spread disc radius of this body part = distance x 5%
		var off := p - parts[nearest]  # The offset from the body part to the impact point
		worst = maxf(worst, off.length() / radius)  # Update the farthest offset (in radii)
		mean += off.length() / radius / n  # Add to the mean offset
		if absf(off.dot(parts[nearest].normalized())) > 1e-4:  # If the offset has a component along the line from the muzzle,
			flat = false  # it is not on the disc
	_check("R9 head hit fraction %.3f, within 10%% ± 1.5%%" % (float(heads) / n), absf(float(heads) / n - data.head_chance) < 0.015)  # The head chance is about 10%
	_check("R9 every impact point is on the disc (perpendicular to the line from the muzzle), farthest %.4f radii (no more than 1)" % worst, flat and worst <= 1.0 + 1e-6)  # Never off the disc
	_check("R9 uniform over the disc: mean distance from the centre %.3f radii (a uniform disc gives 2/3)" % mean, absf(mean - 2.0 / 3.0) < 0.02)  # Uniform over the whole disc, the mean distance from the centre is 2/3 of a radius
	var target: Array[Vector3] = [Vector3(0, 0, -10)]  # One body part 10 m away
	for c in [[Humanoid.Movement.STILL, 0.5, "standing"], [Humanoid.Movement.WALK, 0.75, "walking"], [Humanoid.Movement.RUN, 1.0, "running"]]:  # The three shooter movements and their radii
		var far := 0.0  # How many metres the farthest offset is for this movement
		for k in 5000:  # Fire 5000 rounds
			far = maxf(far, ShotSpread.pick_point(data, Vector3.ZERO, target, c[0], rng).distance_to(target[0]))  # Update the farthest offset
		_check("R9 shooter %s: farthest offset at 10 m is %.3f m (radius %.2f m)" % [c[2], far, c[1]], far <= c[1] + 1e-6 and far > c[1] * 0.95)  # Never past the radius, and almost reaching it


## _run() calls this (E3's starting point): lights on, the player character running, fully exposed, standing distance metres ahead. We look at which level the brain works out.
## The player character runs sideways (not changing the front-back distance to the drone); the body records "running", and the brain uses the distance of the running cell.
func _check_running(distance: float, expected: DroneSight.Level) -> void:
	var s := await _new_scene(DRONE_AT, 0.0, Vector3(2, 0, -10 - distance))  # The player character distance metres straight ahead
	s.driver.move = Vector2(1, 0)  # Run sideways, not changing the front-back distance to the drone
	s.driver.sprint = true  # Run held
	await _wait(3, s)  # Run 3 frames
	var sight: DroneSight = s.recorder.rows[-1].sight  # The sight result of the last frame
	var level_name: String = ["not seen", "suspicion", "discovery"][sight.level]  # We turn the level into a word to write into the log
	_check("E3 lights on, running, %.0f m ahead: level is %s (discovery distance %.1f m, actual %.1f m)" % [distance, level_name, sight.discovery_distance, sight.distance], sight.level == expected and s.player.get_movement() == Humanoid.Movement.RUN)  # The level is right, and the player character really is running
	_free(s)  # Take this copy of the scene apart


# ============================================================
# Functions: build the scenes and record
# ============================================================
## Every scene case calls this (with await): loads a fresh copy of the test map, puts the drone at drone_at (facing yaw), removes its patrol route so it hovers in place,
## and puts the player-character body at player_at; then connects the recorder and the driver. Returns this whole set, and the case functions take what they need from it.
func _new_scene(drone_at: Vector3, yaw: float, player_at: Vector3) -> Dictionary:
	var map: Node3D = load(MAP_SCENE).instantiate()  # First we load a fresh copy of the test map
	var drone: PatrolDrone = map.get_node("PatrolDrone")  # The drone in the map
	var brain: PatrolDroneBrain = drone.get_node("Brain")  # Its brain
	brain.patrol_route = null  # No patrol: hover in place, so the case is easier to control (patrol itself is checked by watching in the game, brief 4.3)
	drone.position = drone_at  # Put the drone where this case needs it
	drone.rotation.y = yaw  # The nose direction
	var player: Humanoid = load(HUMANOID_SCENE).instantiate()  # Create a new player-character body
	player.position = player_at  # Put it where this case needs it
	player.add_to_group(PLAYER_GROUP)  # Add it to the players group, so the drone can find him
	map.add_child(player)  # Put it into the map
	var recorder := Recorder.new()  # Create the recorder
	recorder.brain = brain  # Let it record this drone's brain
	recorder.process_physics_priority = 100  # Ordered after the player character (0) and the brain (1)
	map.add_child(recorder)  # Put it into the map
	var driver := Driver.new()  # Create the driver
	driver.body = player  # Let it drive this player character
	map.add_child(driver)  # Put it into the map
	drone.shot_fired.connect(recorder.on_shot)  # Every time the drone fires a shot, the recorder records it
	for node in [brain, recorder, driver]:  # The brain, recorder and driver wait first: only once the physics world has registered the columns and walls do the first frame's rays count
		node.process_mode = Node.PROCESS_MODE_DISABLED  # Wait for now
	root.add_child(map)  # Put the whole map into the scene tree
	await physics_frame  # Wait two physics frames, so all newly added collision bodies enter the physics world
	await physics_frame
	for node in [brain, recorder, driver]:  # Then all three start together
		node.process_mode = Node.PROCESS_MODE_INHERIT  # Run along with the parent
	return {"map": map, "drone": drone, "brain": brain, "player": player, "recorder": recorder, "driver": driver, "look_start_frame": -1}  # Hand back this set; look_start_frame is filled in by _wait()


## The case functions call this: waits frames physics frames; along the way it records the frame the drone first "starts looking around" (used by R7).
func _wait(frames: int, s: Dictionary) -> void:
	for i in frames:  # We wait one frame at a time
		await physics_frame  # Wait until the next physics frame starts
		if s.look_start_frame < 0 and s.brain._look_frames_left == LOOK_FRAMES:  # Right when looking around starts, the frames left are exactly 180 (set on the previous physics frame)
			s.look_start_frame = Engine.get_physics_frames() - 1  # so looking around started on the previous frame
	await physics_frame  # Wait one more frame, so the last frame's record is written too


## The case functions call this: finds the first row in the records that meets the condition; returns an empty dictionary if none does.
func _first_row(s: Dictionary, condition: Callable) -> Dictionary:
	for r in s.recorder.rows:  # We look from the first frame onward
		if condition.call(r):  # If this row meets the condition,
			return r  # we hand back this row
	return {}  # If no row meets it, we hand back an empty one


## Called at the end of each scene case: takes this copy of the test map out of the scene tree at once (otherwise the next case's drone would still see the old player character this frame), then deletes it.
func _free(s: Dictionary) -> void:
	root.remove_child(s.map)  # It leaves the scene tree at once: the old player character also leaves the players group at once
	s.map.queue_free()  # Then it is deleted at the end of this frame


## Every assertion calls this: prints one PASS / FAIL line and counts it.
func _check(label: String, ok: bool) -> void:
	print(("  PASS  " if ok else "  FAIL  ") + label)  # Print PASS if it passed, FAIL if not, followed by the description
	if ok:  # If it passed,
		_passes += 1  # add one to the pass count
	else:  # Otherwise,
		_failures += 1  # add one to the failure count; _finish() uses it to set the exit code


## _run() calls this when everything has run: prints the summary and sets the exit code from the failure count (run-test.sh judges success by the exit code).
func _finish() -> void:
	print("test_drone_brain: %d PASS, %d FAIL" % [_passes, _failures])  # The last line writes the totals
	quit(1 if _failures > 0 else 0)  # Exit code 1 if anything failed, 0 if everything passed
