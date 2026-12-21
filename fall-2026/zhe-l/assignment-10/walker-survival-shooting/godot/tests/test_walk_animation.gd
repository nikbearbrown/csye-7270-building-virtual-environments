# ============================================================
# Class declaration: the class name, what we extend, what the whole script does
# ============================================================
extends SceneTree  # we extend SceneTree: it runs directly with --script, and it loads the raid map itself
## Walk animation (wanted by the user on 2026-12-21, an alert way of walking): we check the ground gait's pelvis, legs, arm swing and the tablet grip point.
## We check frame by frame the walk and run speeds, the gait blend, both knees, the grip point, leaving the gait in the air and recovering on landing.
## It only reads the animation tree's parameters, the body's speed and the positions of the sight points on the bones; keys are simulated with Input.action_press() (going through the brain just like the player pressing W).
## Usage: ./scripts/run-test.sh test_walk_animation.gd 60


# ============================================================
# Constants
# ============================================================
const MAP_SCENE := "res://maps/drone_test/drone_test_layout.tscn"  # the raid map: the player spawns in the SouthRight tunnel, with flat ground ahead
const START := Vector3(5.0, -1.5, 66.0)  # where the player stands when the test starts: the flat ground between the rails at the tunnel end of the right-hand track
const EPS := 0.01  # how much two numbers may differ and still count as the same
const WALK_FRAMES := 60  # we watch a whole walking cycle over 60 physics frames.
const SETTLE_FRAMES := 50  # we wait for the tablet pose or the landing state to settle before reading the bones.
const SHORT_PRESS_FRAMES := 3  # we use a three-frame short press to switch between put away and one-hand tablet.
const MAX_WALK_DROP := 0.045  # we allow a slight knee bend under load; the pelvis must not keep dropping nearly ten centimetres like the old version.
const MIN_WRIST_SWING := 0.12  # we check the arm swing by the wrist's forward and back travel relative to the body, in metres.
const MAX_HELD_WRIST_SWING := 0.02  # when walking with the tablet, each wrist may move forward and back by at most this much (metres); more than that counts as still swinging the arms (decided by the user on 2026-12-21: no hand swing while holding the tablet).
const MAX_KNEE_ANGLE := 170.0  # we make the forward-swinging leg keep a visible margin of knee bend.
const MIN_PALM_FORWARD := 0.10  # we require the palm direction to keep a measurable component in front of the character.
const MIN_REAR_REACH := 0.045  # we require each wrist, on its back swing, to pass the shoulder line on the same side by at least 4.5 centimetres.
const MIN_OPPOSITE_REACH := 0.8  # we require that when a foot is furthest forward, the opposite hand has reached eighty percent of its own forward swing.
const MIN_RUN_TURN := 5.0  # we require the hips and the rib cage each to turn at least five degrees in opposite directions in the same frame, so we can see the torso taking part in the run.


# ============================================================
# Member variables
# ============================================================
var _passes := 0  # how many checks passed
var _failures := 0  # how many checks failed; at the end it becomes the exit code
var _body: Humanoid = null  # the player's body
var _tree: AnimationTree = null  # the player's animation tree
var _skeleton: Skeleton3D  # we read the final blended skeleton to check the pose seen on screen.


# ============================================================
# Engine callbacks
# ============================================================
## Godot calls this once when this script starts as a SceneTree.
func _initialize() -> void:
	_run()


# ============================================================
# Feature functions
# ============================================================
## Called by _initialize(): we load the map, check standing, walking, stopping, running and sitting in order, then print the summary and exit.
func _run() -> void:
	await process_frame  # first we wait for all the autoloads to be ready
	change_scene_to_file(MAP_SCENE)  # switch to the raid map
	await _frames(10)  # wait for all the nodes to enter the scene tree
	_body = get_nodes_in_group(PlayerController.PLAYER_GROUP)[0]  # the player in the map
	_tree = _body.get_node("AnimationTree")  # its animation tree
	_skeleton = _body.get_node("Visual/human_model/main_character/rig/Skeleton3D")  # we use the real skeleton that drives the character mesh.
	var sounds := _body.find_child("TabletSounds", true, false)  # we find the separate sound player in this test scene.
	sounds.queue_free()  # we check the poses with a muted character, so the background is not still decoding audio when the fixed-frame-rate test ends; the sound effects are run separately by test_tablet_sounds.
	_body.global_position = START  # place the player on the flat ground
	_find_brain().look_toward(0.0)  # the camera faces -Z, so pressing W walks along the rails into the station (ahead there is more than ten metres of flat ground; a run of more than 6 metres towards the deep end of the tunnel would hit the end wall)
	await _frames(30)  # let him settle
	_check_standing()
	await _check_walking()
	await _check_stopping()
	await _check_sprinting()
	await _check_ground_and_arms()  # we check the start-up height, leaving the gait in the air, landing again, and the tablet hand.
	await _check_seated()
	_finish()


## Standing: the lower body does not layer a walk on top.
func _check_standing() -> void:
	print("== Standing ==")
	_check("While standing the walk layer weight is 0", _blend() < EPS)


## Holding W to walk: the speed reaches walking speed, the walk layer is fully on, the clip plays at 1x, the feet moved forward and back within one cycle; the upper body's tablet state is still "at the waist".
func _check_walking() -> void:
	print("== Walking ==")
	Input.action_press(&"move_forward")  # hold W
	await _frames(20)  # starting off
	var foot_min := INF  # within one cycle, the furthest forward and furthest back position of the right foot along the body's front-back direction
	var foot_max := -INF
	var max_knee := 0.0  # we record the largest knee angle of the two legs over the gait cycle.
	var rear_reach := Vector2(-INF, -INF)  # we keep separately how far the left and right wrists swing back past the shoulder line at most.
	var least_palm_forward := INF  # we keep the smallest forward component of the two palms over the whole stretch.
	for i in 60:  # then 60 more frames of walking = one walking cycle (1 second, the game runs 60 frames per second)
		await physics_frame
		var arms := _arm_pose_sample()  # we read the current back-swing distance and palm direction of the left and right wrists.
		rear_reach = rear_reach.max(Vector2(arms.x, arms.y))  # each side keeps its own back-swing peak.
		least_palm_forward = minf(least_palm_forward, arms.z)  # we check the whole cycle, not just one good-looking frame.
		max_knee = maxf(max_knee, _largest_knee_angle())  # we check both legs, and the displayed poses between two frames of the source animation.
		var foot: Vector3 = _body.to_local(_body.get_node("Visual/human_model/main_character/rig/Skeleton3D/SightPoint_FootR").global_position)  # where the right foot is relative to the body
		foot_min = minf(foot_min, foot.z)
		foot_max = maxf(foot_max, foot.z)
	_check("The left and right wrists take turns swinging past the shoulder line", rear_reach.x > MIN_REAR_REACH and rear_reach.y > MIN_REAR_REACH)  # we check that both arms can open into a back swing.
	_check("The palms face slightly forward over the whole cycle", least_palm_forward > MIN_PALM_FORWARD)  # we check the real palm direction by the positions of the finger bases on the mesh.
	var speed := Vector2(_body.velocity.x, _body.velocity.z).length()  # the horizontal speed
	print("  speed %.3f m/s, walk layer %.3f, gait position %.3f, playback rate %.3f, the right foot swung %.3f m forward and back" % [speed, _blend(), _tree.get(Humanoid.GAIT_POSITION), _tree.get(Humanoid.GAIT_TIME_SCALE), foot_max - foot_min])
	_check("Once going, the speed is the walking speed 1.5 m/s", absf(speed - _body.walk_speed) < EPS)
	_check("The walk layer is fully on (1)", absf(_blend() - 1.0) < EPS)
	_check("Gait position = speed", absf(_tree.get(Humanoid.GAIT_POSITION) - speed) < EPS)
	_check("Over the whole gait cycle the knees keep a margin of bend", max_knee < MAX_KNEE_ANGLE)  # we stop the forward-swinging leg from straightening to a lock.
	_check("The walk clip plays at 1x", absf(_tree.get(Humanoid.GAIT_TIME_SCALE) - 1.0) < EPS)
	_check("Within one cycle the right foot swung forward and back by more than 0.6 m (the legs really walk)", foot_max - foot_min > 0.6)
	_check("The upper body's tablet state is still \"at the waist\"", (_tree.get(Humanoid.TABLET_PLAYBACK) as AnimationNodeStateMachinePlayback).get_current_node() == &"hip")


## Releasing W: the speed drops to 0 and the walk layer goes back to 0.
func _check_stopping() -> void:
	print("== Stopping ==")
	Input.action_release(&"move_forward")  # release W
	await _frames(20)  # come to a full stop
	_check("After stopping the walk layer goes back to 0", _blend() < EPS)


## Holding Shift and W to run: the gait position reaches the running speed, the clip plays at 1x (the run animation run is itself made for 6 metres per second), the feet moved forward and back within one running cycle; the lower-body layer is still fully on.
func _check_sprinting() -> void:
	print("== Running ==")
	Input.action_press(&"move_forward")
	Input.action_press(&"sprint")
	await _frames(30)  # speed up to the running speed
	var foot_min := INF  # within one running cycle, the furthest forward and furthest back position of the right foot along the body's front-back direction
	var foot_max := -INF
	var max_knee := 0.0  # we record the largest knee angle of the two legs over the gait cycle.
	var hip_start := _world_bone_basis(&"root.x")  # we remember the pelvis's starting orientation, to measure its turning over the whole stride.
	var chest_start := _world_bone_basis(&"spine_03.x")  # we remember the rib cage's own starting orientation.
	var strongest_counterturn := 0.0  # we record the smaller of the two turn angles when the hips and the chest turn in opposite directions.
	var leg_leads: Array[float] = []  # we save the front-back difference of the two feet in each frame.
	var arm_leads: Array[float] = []  # we save the front-back difference of the two hands in the same order, so frames of different steps are not stitched into one stride.
	var rear_reach := Vector2(-INF, -INF)  # we keep separately how far the left and right wrists swing back past the shoulder line at most.
	var least_palm_forward := INF  # we keep the smallest forward component of the two palms over the whole stretch.
	for i in 36:  # then 36 more frames of running = one running cycle (0.6 seconds)
		await physics_frame
		var arms := _arm_pose_sample()  # we read the current back-swing distance and palm direction of the left and right wrists.
		rear_reach = rear_reach.max(Vector2(arms.x, arms.y))  # each side keeps its own back-swing peak.
		least_palm_forward = minf(least_palm_forward, arms.z)  # we check the whole cycle, not just one good-looking frame.
		leg_leads.append(_bone_position(&"foot.l").z - _bone_position(&"foot.r").z)  # along the body's front-back axis we take the left foot's position relative to the right foot.
		arm_leads.append(_bone_position(&"hand.l").z - _bone_position(&"hand.r").z)  # in the same direction we take the left hand's position relative to the right hand.
		var hip_axis := _world_bone_basis(&"root.x") * hip_start.inverse() * Vector3.RIGHT  # we turn the lateral axis along with the pelvis from the starting pose to now.
		var chest_axis := _world_bone_basis(&"spine_03.x") * chest_start.inverse() * Vector3.RIGHT  # we make the same lateral axis follow the rib cage.
		var hip_turn := rad_to_deg(atan2(-hip_axis.z, hip_axis.x))  # from above we measure the pelvis's signed turn angle in the horizontal plane.
		var chest_turn := rad_to_deg(atan2(-chest_axis.z, chest_axis.x))  # we measure the rib cage's signed turn angle in the same frame.
		if hip_turn * chest_turn < 0.0:  # turn angles of opposite signs mean the pelvis and the rib cage are turning in different directions.
			strongest_counterturn = maxf(strongest_counterturn, minf(absf(hip_turn), absf(chest_turn)))  # we require both places to have really moved.
		max_knee = maxf(max_knee, _largest_knee_angle())  # we check both legs, and the displayed poses between two frames of the source animation.
		var foot: Vector3 = _body.to_local(_body.get_node("Visual/human_model/main_character/rig/Skeleton3D/SightPoint_FootR").global_position)  # where the right foot is relative to the body
		foot_min = minf(foot_min, foot.z)
		foot_max = maxf(foot_max, foot.z)
	_check("The left and right wrists take turns swinging past the shoulder line", rear_reach.x > MIN_REAR_REACH and rear_reach.y > MIN_REAR_REACH)  # we check that both arms can open into a back swing.
	_check("The palms face slightly forward over the whole cycle", least_palm_forward > MIN_PALM_FORWARD)  # we check the real palm direction by the positions of the finger bases on the mesh.
	var speed := Vector2(_body.velocity.x, _body.velocity.z).length()  # the horizontal speed
	print("  speed %.3f m/s, gait position %.3f, playback rate %.3f, the right foot swung %.3f m forward and back" % [speed, _tree.get(Humanoid.GAIT_POSITION), _tree.get(Humanoid.GAIT_TIME_SCALE), foot_max - foot_min])
	print("  While running the hips and chest turn in opposite directions, both reaching %.1f degrees" % strongest_counterturn)  # we leave the measured result of the skeleton while it runs.
	var first_step := leg_leads.find(leg_leads.max())  # we find the frame where the two feet are spread furthest apart in one direction.
	var second_step := leg_leads.find(leg_leads.min())  # we find the largest stride in the other direction after the legs switch.
	_check("At the first stride the opposite hand has already swung forward", arm_leads.min() < -EPS and arm_leads[first_step] <= arm_leads.min() * MIN_OPPOSITE_REACH)  # we check that the hand and the foot go in opposite directions and the arm swing is in place.
	_check("After the legs switch the other hand swings forward in step", arm_leads.max() > EPS and arm_leads[second_step] >= arm_leads.max() * MIN_OPPOSITE_REACH)  # we check the other half of the cycle on its own.
	_check("While running the pelvis and rib cage turn in opposite directions", strongest_counterturn >= MIN_RUN_TURN)  # we stop the old pose, with the limbs moving and the torso frozen, from coming back.
	_check("Once running, the speed is the running speed 6 m/s", absf(speed - _body.sprint_speed) < EPS)
	_check("While running the lower-body layer is fully on", absf(_blend() - 1.0) < EPS)
	_check("Gait position = running speed (only run is left)", absf(_tree.get(Humanoid.GAIT_POSITION) - _body.sprint_speed) < EPS)
	_check("Over the whole gait cycle the knees keep a margin of bend", max_knee < MAX_KNEE_ANGLE)  # we stop the forward-swinging leg from straightening to a lock.
	_check("The run clip plays at 1x", absf(_tree.get(Humanoid.GAIT_TIME_SCALE) - 1.0) < EPS)
	_check("Within one running cycle the right foot swung forward and back by more than 0.8 m", foot_max - foot_min > 0.8)
	Input.action_release(&"sprint")
	Input.action_release(&"move_forward")
	await _frames(20)


## Called by the knee and arm swing checks: we convert the position of the bone named bone_name into body coordinates, which removes the change in the reading caused by the whole character moving.
func _bone_position(bone_name: StringName) -> Vector3:
	var index := _skeleton.find_bone(bone_name)  # we find the number of the bone in the current pose by its name.
	return _body.to_local(_skeleton.to_global(_skeleton.get_bone_global_pose(index).origin))  # we only measure the bone's position relative to the character, in metres.


## Called every frame by the walk and run tests: we measure the back-swing distance and the palm direction using the character's direction of motion and the real positions of the finger bases.
func _arm_pose_sample() -> Vector3:
	var forward := (_body.global_basis.inverse() * _body.velocity).slide(Vector3.UP).normalized()  # in body coordinates we take the horizontal forward direction.
	var sample := Vector3(0.0, 0.0, INF)  # the first two components hold the back swing of the left and right wrists, the last holds the smaller forward component of the two palms.
	for index in 2:  # we check the character's own left hand and right hand separately.
		var side := ".l" if index == 0 else ".r"  # we take the bone suffix for the current side.
		var wrist := _bone_position("hand" + side)  # we measure the direction of the metacarpal bones from the wrist.
		var along := _bone_position("middle1" + side) - wrist  # we take the palm-length direction from the wrist to the base of the middle finger.
		var across := _bone_position("index1" + side) - _bone_position("pinky1" + side)  # we mark the palm-width direction with the bases of the index and the little finger.
		var palm := along.cross(across).normalized()  # from the two directions we get the normal of the palm surface.
		if index == 1:  # the left and right hands are mirror images, so for the right hand the normal is flipped to point to the palm side.
			palm = -palm  # we bring the measurements of both sides to the same palm direction.
		sample[index] = (_bone_position("shoulder" + side) - wrist).dot(forward)  # a positive value means the wrist has swung back past the shoulder line.
		sample.z = minf(sample.z, palm.dot(forward))  # we keep the smaller forward component of the two hands.
	return sample  # we hand back the back swing of both sides and the palm direction, so the whole cycle can be checked again.


## Called by _check_sprinting(): we read the orientation in the world of the deform bone bone_name, so the measurement includes the final animation blend.
func _world_bone_basis(bone_name: StringName) -> Basis:
	var index := _skeleton.find_bone(bone_name)  # we find the number of the bone that drives the model.
	return (_skeleton.global_basis * _skeleton.get_bone_global_pose(index).basis).orthonormalized()  # we remove the model's scale and keep only the orientation.


## Called by the walk and run cycle checks: we work out the larger knee angle from the bones that drive the mesh.
func _largest_knee_angle() -> float:
	var largest := 0.0  # we keep the straighter of the two legs in this frame.
	for side: String in [".l", ".r"]:  # we read the left leg and the right leg separately.
		var knee := _bone_position("leg_stretch" + side)  # the start of the shin deform bone is at the knee.
		var thigh := _bone_position("thigh_stretch" + side) - knee  # we take the direction from the knee to the thigh.
		var shin := _bone_position("foot" + side) - knee  # we take the direction from the knee to the ankle.
		largest = maxf(largest, rad_to_deg(thigh.angle_to(shin)))  # we convert the knee angle to degrees before comparing.
	return largest  # we hand the larger knee angle to the gait check.


## Called by _run() after the run: we make the player actually walk, jump and hold the tablet, and check the pose that ends up shown.
func _check_ground_and_arms() -> void:
	var standing_hip := _bone_position(&"root.x").y  # we use this character's own standing pose as the height baseline.
	for holding in [false, true]:  # we watch a whole gait cycle separately with both hands free and with the left hand holding the tablet.
		if holding:  # if we are to test holding the tablet, we first hold the tablet steady on the spot.
			Input.action_press(&"tablet")  # we press the tablet key.
			await _frames(SHORT_PRESS_FRAMES)  # we keep it a short press.
			Input.action_release(&"tablet")  # we release, so the character switches to one hand.
			await _frames(SETTLE_FRAMES)  # we wait for the real raising motion to finish playing.
		var grip := _bone_position(&"hand.l") - _bone_position(&"tablet")  # we remember the grip relationship at rest.
		var wrist_min := Vector2(INF, INF)  # the two components record the furthest forward position of the left and right hand.
		var wrist_max := Vector2(-INF, -INF)  # the two components record the furthest back position of the left and right hand.
		var max_grip_error := 0.0  # we accumulate the largest distance the left hand drifts from the tablet.
		var lowest_hip := standing_hip  # we accumulate the lowest pelvis height during the weight-bearing phase.
		Input.action_press(&"move_forward")  # we move forward over the flat ground.
		for frame in WALK_FRAMES:  # we read the animation tree's final result in every physics frame.
			await physics_frame  # we wait for the body to move and the skeleton to update.
			var wrists := Vector2(_bone_position(&"hand.l").z, _bone_position(&"hand.r").z)  # we take the front-back positions of the two wrists.
			wrist_min = wrist_min.min(wrists)  # we keep the minimum of each.
			wrist_max = wrist_max.max(wrists)  # we keep the maximum of each.
			lowest_hip = minf(lowest_hip, _bone_position(&"root.x").y)  # we keep the deepest sink.
			max_grip_error = maxf(max_grip_error, (_bone_position(&"hand.l") - _bone_position(&"tablet")).distance_to(grip))  # we measure the largest deviation of the grip point across the whole stride.
		if holding:  # when holding the tablet in one hand, we check that neither hand swings and the left hand's grip point does not move.
			_check("Walking with the tablet in one hand, the right hand does not swing", wrist_max.y - wrist_min.y < MAX_HELD_WRIST_SWING)  # only if the right wrist hardly moves forward and back does it count as not swinging the arm
			_check("Walking with the tablet in one hand, the left hand does not swing", wrist_max.x - wrist_min.x < MAX_HELD_WRIST_SWING)  # the left wrist is the same
			_check("Walking with one hand, the left hand keeps its grip point", _body.get_tablet_hold() == Humanoid.TabletHold.ONE_HAND and max_grip_error < EPS)  # we verify both the way of holding and the actual bones.
		else:  # when the tablet is put away, we check the arms, the pelvis and the jump.
			_check("With the tablet put away the right hand has a forward and back swing", wrist_max.y - wrist_min.y > MIN_WRIST_SWING)  # with the hands empty the right arm must swing with the steps
			_check("With the tablet put away the left hand swings too", wrist_max.x - wrist_min.x > MIN_WRIST_SWING)  # we confirm the left hand was not filtered out.
			_check("While walking the pelvis stays close to the standing pose", standing_hip - lowest_hip < MAX_WALK_DROP)  # we stop the old, continuous sinking from coming back.
			Input.action_press(&"sprint")  # we make the character speed up and then jump.
			await _frames(SHORT_PRESS_FRAMES)  # we give the horizontal speed a few frames to grow.
			Input.action_press(&"jump")  # we trigger a real jump.
			await _frames(SHORT_PRESS_FRAMES)  # we wait for the character to leave the ground.
			Input.action_release(&"jump")  # we keep the forward running input.
			_check("In the air moving forward, the ground gait is left", not _body.is_on_floor() and _body.velocity.length() > EPS and _blend() < EPS)  # we rule out a false pass caused by stopping on the spot.
			await _frames(WALK_FRAMES)  # we wait for the character to land on the ground again.
			_check("Landing and carrying on running, the gait recovers", _body.is_on_floor() and _blend() > 1.0 - EPS)  # we confirm the gait can recover after landing.
			Input.action_release(&"sprint")  # we end this stretch of running.
		Input.action_release(&"move_forward")  # we let the character stand still before testing the next item.
		await _frames(SETTLE_FRAMES)  # we wait for the speed to drop to zero.
	Input.action_press(&"tablet")  # we put the tablet back at the waist before starting the original sitting test.
	await _frames(SHORT_PRESS_FRAMES)  # we keep it a short press.
	Input.action_release(&"tablet")  # we end this short press.
	await _frames(SETTLE_FRAMES)  # we wait for the taking out and putting away and the UI animation to end.


## Called last by _run(): we make the character sit down and check the gait weight.
func _check_seated() -> void:
	print("== Sitting ==")
	_body.sit_down(_body.global_transform)  # sit down on the spot (this is what the start screen uses)
	await _frames(10)
	_check("While sitting the walk layer is 0", _blend() < EPS)


## Finds the player's brain.
func _find_brain() -> PlayerController:
	for child in _body.get_children():  # we look at the player's child nodes one by one
		if child is PlayerController:  # the one that is the player's brain is it
			return child
	return null


## Reads the weight of the walk layer.
func _blend() -> float:
	return _tree.get(Humanoid.MOVE_BLEND)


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
	print("test_walk_animation: %d PASS, %d FAIL" % [_passes, _failures])
	quit(1 if _failures > 0 else 0)
