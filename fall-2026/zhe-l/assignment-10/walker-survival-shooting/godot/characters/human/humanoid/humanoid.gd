# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name Humanoid  # Global class name: humanoid body
extends CharacterBody3D  # Extends CharacterBody3D: moved by code, handles its own collisions
## Humanoid body: shared by the player and human enemies (code rule 7a).
## Its only job is to "carry out the intent": gravity and jumping, movement, turning, showing the visuals.
## It reads no input and has no camera. A brain (PlayerController, later AI) calls apply_intent() every physics frame.

# ============================================================
# Constants: the three tablet states (design document section 5.8), and the animation states that show them
# ============================================================
enum TabletHold {
	NONE,  # Not holding the tablet: the tablet is put away on the body, switched off
	ONE_HAND,  # Holding the tablet one-handed: the character holds the tablet in one hand; an operable tablet slides in at the bottom right of the screen
	TWO_HAND,  # Holding the tablet two-handed: first person, the tablet raised in front of the eyes, the character cannot move
}
const STATE_RAISE_ONE_HAND := &"raise_1h"  # Animation state (in the AnimationTree state machine): the one-handed raise clip
const STATE_HOLD_ONE_HAND := &"hold_1h"  # Animation state: the one-handed hold pose
const STATE_RAISE_TWO_HAND := &"raise_2h"  # Animation state: the two-handed raise clip (tablet_raise_two_hand, frames 0-28)
const STATE_HOLD_TWO_HAND := &"hold_2h"  # Animation state: the two-handed hold pose
const STATE_SIT := &"sit"  # Animation state: sitting on the step, feet on the two steps below (start screen, sit_on_step)
const STATE_STAND_UP := &"stand_up"  # Animation state: standing straight up from the step (stand_up_from_step, frames 0-30 = 1 second); when it finishes it switches back to "put away on the hip" by itself
const TABLET_PLAYBACK := &"parameters/tablet/playback"  # Where the tablet state machine's player sits in the animation tree (the node called tablet in the root node Locomotion)
const STATE_HIP := &"hip"  # We hand the hands over to the gait only when the tablet is fully put away at the hip.
const RUN_FINGER_TRACKS: Array[NodePath] = [  # We blend in the relaxed finger pose only when changing from walking to running.
	^"rig/Skeleton3D:index1.l", ^"rig/Skeleton3D:c_index2.l", ^"rig/Skeleton3D:c_index3.l", ^"rig/Skeleton3D:index1.r", ^"rig/Skeleton3D:c_index2.r", ^"rig/Skeleton3D:c_index3.r",  # The three deform bones of both index fingers.
	^"rig/Skeleton3D:middle1.l", ^"rig/Skeleton3D:c_middle2.l", ^"rig/Skeleton3D:c_middle3.l", ^"rig/Skeleton3D:middle1.r", ^"rig/Skeleton3D:c_middle2.r", ^"rig/Skeleton3D:c_middle3.r",  # The three deform bones of both middle fingers.
	^"rig/Skeleton3D:ring1.l", ^"rig/Skeleton3D:c_ring2.l", ^"rig/Skeleton3D:c_ring3.l", ^"rig/Skeleton3D:ring1.r", ^"rig/Skeleton3D:c_ring2.r", ^"rig/Skeleton3D:c_ring3.r",  # The three deform bones of both ring fingers.
	^"rig/Skeleton3D:pinky1.l", ^"rig/Skeleton3D:c_pinky2.l", ^"rig/Skeleton3D:c_pinky3.l", ^"rig/Skeleton3D:pinky1.r", ^"rig/Skeleton3D:c_pinky2.r", ^"rig/Skeleton3D:c_pinky3.r",  # The three deform bones of both little fingers.
]
const TABLET_POSE_TRACKS: Array[NodePath] = [  # We hand both arms, the tablet's parent bone and the upper-body pose back to the take-out / put-away action together (the hands do not swing while holding the tablet).
	^"rig/Skeleton3D:root.x",  # The tablet hangs on this pelvis bone; while holding it, the grip point stays aligned.
	^"rig/Skeleton3D:spine_01.x",  # The lumbar spine turns lightly with the stride.
	^"rig/Skeleton3D:spine_02.x",  # The middle spine passes on the waist turn.
	^"rig/Skeleton3D:spine_03.x",  # The upper chest drives the shoulder girdle.
	^"rig/Skeleton3D:neck.x",  # The neck follows the chest.
	^"rig/Skeleton3D:head.x",  # The head keeps its natural orientation.
	^"rig/Skeleton3D:shoulder.l",  # The left shoulder connects the arm that holds the tablet.
	^"rig/Skeleton3D:arm_stretch.l",  # The left upper arm controls the position of the elbow.
	^"rig/Skeleton3D:c_arm_twist_offset.l",  # The left upper-arm helper bone keeps the shape of the sleeve.
	^"rig/Skeleton3D:forearm_stretch.l",  # The left forearm connects the elbow and the wrist.
	^"rig/Skeleton3D:forearm_twist.l",  # The left forearm twist bone drives the cuff.
	^"rig/Skeleton3D:hand.l",  # The left wrist fits the grip point while holding the tablet.
	^"rig/Skeleton3D:shoulder.r",  # The right shoulder is also handed back to the take-out / put-away action: while holding the tablet neither hand swings (decided by the user on 2026-12-21).
	^"rig/Skeleton3D:arm_stretch.r",  # The right upper arm stops swinging too.
	^"rig/Skeleton3D:c_arm_twist_offset.r",  # The right upper-arm helper bone keeps the shape of the sleeve.
	^"rig/Skeleton3D:forearm_stretch.r",  # The right forearm stops swinging too.
	^"rig/Skeleton3D:forearm_twist.r",  # The right forearm twist bone drives the cuff.
	^"rig/Skeleton3D:hand.r",  # The right wrist keeps the look from the take-out / put-away action.
]
const RAISE_TWO_HAND_SEEK := &"parameters/tablet/raise_2h/seek/seek_request"  # The two-handed raise state's "start playing from which time" parameter; _apply_tablet_press() writes the start time here
const MOVE_BLEND := &"parameters/move/blend_amount"  # How much walking is layered on the lower body (0 = all legs of the tablet state machine, 1 = all walking legs); _update_locomotion() writes it every frame
const GAIT_POSITION := &"parameters/gait/blend_position"  # The position in the gait blend space = horizontal speed (m/s); when running is added later, we add a point on this axis
const GAIT_TIME_SCALE := &"parameters/gait_scale/scale"  # How fast the walking clip plays: by the ratio of the speed to the walking speed, so the feet do not slide on the ground
const MIN_GAIT_TIME_SCALE := 0.2  # When just starting or about to stop, the walking clip plays at least at this multiple, so it does not get stuck on one frame
const FROM_ONE_HAND_START := 16.0 / 30.0  # When switching from the one-handed hold to two hands, the two-handed raise starts playing from this moment (frame 16, in seconds): the tablet is just passing the chest then
const INTERACTABLE_GROUP := &"interactables"  # Everything you can press F at (now the wall light switch; later maybe doors and crates) joins this group
## Everything that can hear sounds (now the patrol drone's brain) joins this group; when the body makes a sound, we tell every member of the group one by one.
const NOISE_LISTENER_GROUP := &"noise_listeners"
## Which kind of movement the body is doing this frame. Enemies use it to look up the distance table when they look at the player (decided by the user on 2026-12-13: "standing still" = no movement intent this frame, "run" = sprint in the intent).
enum Movement {
	STILL,  # Standing still: no movement intent this frame
	WALK,  # Walk: a movement intent, run not pressed
	RUN,  # Run: a movement intent, run held
}

# ============================================================
# Signals: announce "what already happened", for presentation and side effects only (rule 3)
# ============================================================
## Emitted after the tablet state changes. The brain listens to it (to slide the demo tablet at the bottom right in and out); the animation state machine does not listen to signals, it reads get_tablet_hold() on its own.
signal tablet_hold_changed(old_hold: TabletHold, new_hold: TabletHold)
## Emitted once on the physics frame the body comes back to the floor from the air (is_on_floor() goes false -> true). Notify-only: it changes nothing.
## The landing dust (effects/landing_dust_trigger.gd) listens to it and replays the dust at the feet.
signal landed
## Emitted once after the body has finished interacting with something by pressing F (in _try_interact(), after the other side's interact() has finished). Notify-only: it changes nothing.
## The player brain listens to it and carries on with presentation on this machine's screen: for example, if the thing interacted with is a combination lock, it switches to the camera straight in front of the lock and pops up the lock's panel.
signal interacted(target: Node3D)

# ============================================================
# Exported variables (@export): feel parameters shown in the Inspector and tuned there
# ============================================================
## Feel parameters (code rule 1a): tuned in the Inspector, not hard-coded.
@export var walk_speed: float = 1.5  # Walk speed, m/s (decided by the user on 2026-12-21: about 1.5, one step every 0.5 seconds, about 0.75 m per step, matching the walking animation and the footstep sound)
@export var sprint_speed: float = 6.0  # Sprint speed, m/s
@export var turn_speed_degrees: float = 720.0  # Turn speed, degrees/s: larger = faster turning
@export var acceleration: float = 42.0  # Horizontal acceleration, m/s^2: the most the speed can change per second; larger = snappier starts and stops
@export var jump_velocity: float = 4.5  # Upward speed at take-off, m/s
## Something that can be interacted with counts as "faced" only when it is within this many degrees to each side of the character's facing (decided by the user on 2026-12-18: you cannot interact with something behind your back; decided on 2026-12-20: 60 degrees to each side).
@export var interact_half_angle_degrees: float = 60.0
## The ray points of the one being looked at (decided by the user on 2026-12-13 / 14): head, chest, hips, left and right elbows, left and right knees, left and right feet, 9 in all, hung on bones so they follow the animation.
## Every enemy casts a ray from its own eyes to these points; unblocked points / 9 = the exposed fraction. Enemies read the positions through get_sight_points().
@export var sight_points: Array[Node3D] = []
@export_group("Sound events")
## A sound event is "something with a sound happened in the game" (position + how far it carries), unrelated to whether a sound file plays: it still happens when muted (brief R6).
@export var walk_step_seconds: float = 0.5  # How long one step takes when walking (decided by the user on 2026-12-13)
@export var run_step_seconds: float = 0.3  # How long one step takes when running (decided by the user on 2026-12-13)
@export var footstep_noise_radius: float = 10.0  # How far the sound of one step carries, metres (decided by the user on 2026-12-13: footsteps and landing are the same level, about 10 m)
@export var landing_noise_radius: float = 10.0  # How far the sound of a landing carries, metres
@export_group("")

# ============================================================
# Member variables: state used inside the script (leading underscore = used only inside this script)
# ============================================================
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")  # Read the gravity from the project settings (default 9.8)
var _facing_yaw := 0.0  # The character's facing (radians, around the Y axis). This is "state"; Visual only displays it (rule 5)
var _tablet_hold := TabletHold.NONE  # The current tablet state. Changed only through _apply_tablet_press() (rule 4)
var _tablet_screen_lit := false  # Whether the screen is lit now (it can be clicked only when lit); _update_tablet_screen() works it out every physics frame from the animation state, and the brain reads it through is_tablet_screen_lit()
var _raising_tablet := false  # Whether the one-handed raise is in progress: set to true when a short press takes the tablet out, and back to false when the raise clip finishes; the brain reads it through is_raising_tablet() to forbid moving while raising
var _using_free_arm_pose := false  # We remember the filter's current choice and update it only when the way the tablet is held changes.
var _using_run_fingers := false  # We remember whether the fingers have been handed to the run pose, so we do not set the filter again every frame.
# Whether the previous physics frame was on the ground, used only for the landed notification. It starts as true: a body that is already standing on the ground when the scene loads does not count as "landing"
var _was_on_floor := true
# Whether the body has stood on the ground at least once, used only for the landed notification. Before that, nothing counts as "back on the ground":
# when the scene loads, the first move may leave the body sunk a tiny bit into the ground for one frame (not counted as on the ground), and only the next frame it is pushed back to the ground
var _has_touched_floor := false
var _movement := Movement.STILL  # Which kind of movement it is doing this frame; apply_intent() records it every frame from the intent, and enemies read it through get_movement(). Record only, it does not affect movement
var _step_frames := 0  # How many physics frames since the last step; _count_footsteps() adds one every frame, and when it is enough for a step it emits one footstep sound and clears it

# ============================================================
# Node references (@onready): the child nodes used in the scene
# ============================================================
# @onready: assigned only after the node has entered the scene tree and its children are ready
@onready var _visual: Node3D = $Visual  # The look node: the character model and the tablet are both under it, and we turn it to show the character's facing
@onready var _human_model: Node3D = $Visual/human_model  # The character model: the protagonist imported from main_character.glb
@onready var _tablet: TabletDevice = $Visual/human_model/main_character/rig/Skeleton3D/TabletBone/TabletMount/TabletDevice  # This character's own tablet; it hangs on the tablet bone of the skeleton, so where the tablet is is decided only by the animation
@onready var _first_person_head: SkeletonModifier3D = $Visual/human_model/main_character/rig/Skeleton3D/FirstPersonHead  # The head shrinker: in first person it shrinks the head away, so the camera is not blocked by our own head
@onready var _animation_tree: AnimationTree = $AnimationTree  # The only authority over the skeleton (so also the only authority over the tablet's position): its state machine switches animations following _tablet_hold
@onready var _tablet_states: AnimationNodeStateMachinePlayback = _animation_tree.get(TABLET_PLAYBACK)  # The state machine's player: we can ask it which animation state it is in now and whether it is still fading
@onready var _move_filter := (_animation_tree.tree_root as AnimationNodeBlendTree).get_node(&"move") as AnimationNodeBlend2  # Every humanoid instance uses its own gait filter.
@onready var _health: HumanHealth = $Health  # The health component: the health of the 11 parts and bleeding
@onready var _equipment: HumanEquipment = $Equipment  # The equipment-slot component: which item the rig, belt, backpack and safe box each wear


# ============================================================
# Feature functions: functions called by the brain, or called inside this script
# ============================================================
## Carry out one intent: gravity and jumping, horizontal movement along the "look direction", turning (facing the look direction when aiming), handling collisions, and finally updating the look.
## Called once every physics frame by the brain (no leading underscore in the name = a public function for outside callers).
## The body (CharacterBody3D) itself does not rotate; the facing is recorded only in _facing_yaw.
func apply_intent(intent: CharacterIntent, delta: float) -> void:
	_movement = _read_movement(intent)  # First we record whether this frame is standing, walking or running; only enemies look at it, and it does not change the movement below
	_apply_tablet_press(intent.tablet_press)  # First handle the tablet key: the turning later in this frame needs the new tablet state
	if intent.interact:  # If the brain says "I want to interact this frame",
		_try_interact()  # we go and find what is near us that can be interacted with, and ask it to do its thing (for example, toggle the light)

	# Gravity and jumping: if not on the ground, accelerate downward; if on the ground and jump was pressed, give an upward speed
	if not is_on_floor():
		velocity.y -= _gravity * delta
	elif intent.jump:
		velocity.y = jump_velocity

	# Horizontal movement: turn "forward/back/left/right" into a direction in the world by the look direction (Godot's forward is -Z)
	var wish := Vector3(intent.move.x, 0.0, -intent.move.y).rotated(Vector3.UP, intent.look_yaw)
	# Target speed = direction x walking or running speed; when the stick is pushed halfway the speed is only half too
	var target := wish.normalized() * (sprint_speed if intent.sprint else walk_speed) * minf(wish.length(), 1.0)
	# The current horizontal speed gradually approaches the target speed (it does not change instantly), so starting and stopping have a little transition
	var horizontal := Vector3(velocity.x, 0.0, velocity.z).move_toward(target, acceleration * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	if intent.aim or _tablet_hold == TabletHold.TWO_HAND:
		# When aiming: the body's facing immediately points to the look direction, and WASD becomes strafing and backing up
		# When holding the tablet with two hands: the body also points to the look direction, so the tablet held in front of the body is exactly in front of the camera
		_facing_yaw = intent.look_yaw
	else:
		_update_facing(wish, delta)  # Normally: when there is movement input, the facing slowly turns toward the movement direction
	move_and_slide()  # Built into CharacterBody3D: move by velocity, slide along walls when hitting them, and stop when landing
	_notify_landing()  # The move has updated is_on_floor(); we see whether this frame is a landing, and if so tell the listeners
	_count_footsteps()  # Then count footsteps: walking or running on the ground, after each period it counts as one step, and we tell the things that can hear
	_update_visual(delta)  # Finally display the new state on the look


## apply_intent() calls this every frame after the landing check: when walking or running on the ground, count footsteps by time (one step every 0.5 seconds walking, every 0.3 seconds running), and emit a sound for each step.
## Standing still, or in the air, there are no footsteps and the count is cleared; so after starting to move we must wait a full interval for the first step.
func _count_footsteps() -> void:
	if _movement == Movement.STILL or not is_on_floor():  # If standing still, or the person is in the air,
		_step_frames = 0  # we clear the count, and there are no footsteps then
		return
	_step_frames += 1  # In all other cases we are walking or running on the ground: one more frame since the last step
	var step_seconds := run_step_seconds if _movement == Movement.RUN else walk_step_seconds  # The interval of one step is different for running and walking
	if _step_frames >= roundi(step_seconds * Engine.physics_ticks_per_second):  # If it is enough for a step (30 frames walking and 18 frames running at 60 frames/second),
		_step_frames = 0  # clear the count and start counting the next step again
		_make_noise(footstep_noise_radius)  # Emit one footstep sound


## Called by _count_footsteps() and _notify_landing(): make one sound at the body's current position, and tell the things that can hear it one by one.
## Notify only: whether to pay attention and whether it can be heard is decided by the listener itself (the drone judges by distance).
func _make_noise(radius: float) -> void:
	get_tree().call_group(NOISE_LISTENER_GROUP, "hear_noise", global_position, radius)  # Tell every member of the group: a sound was made somewhere and how far it carries


## apply_intent() calls this right after move_and_slide(), once every physics frame. If the body was in the air on the previous frame and is on the ground on this one, we emit landed once.
## Notify only: it only reads the ground state, and changes neither movement nor any state.
func _notify_landing() -> void:
	var on_floor := is_on_floor()  # First we read where this move left us: on the ground or in the air
	# If we have stood on the ground before, are on the ground now, and were in the air on the previous frame, then we are back on the ground: this frame is a landing
	if _has_touched_floor and on_floor and not _was_on_floor:
		landed.emit()  # So we announce it once; the landing dust hears it and plays at the feet
		_make_noise(landing_noise_radius)  # Landing is also something that makes a sound: tell the things that can hear
	_was_on_floor = on_floor  # Then we record this frame's state, so that standing still on the next frame is not counted as another landing
	_has_touched_floor = _has_touched_floor or on_floor  # Once we have stood on the ground one time, later landings count; the first touch of the ground when loading does not count


## Make the character's facing (_facing_yaw) turn smoothly toward direction at the speed turn_speed_degrees.
## When direction is zero (no movement input) it does nothing, and the character keeps its old facing.
func _update_facing(direction: Vector3, delta: float) -> void:
	if direction.is_zero_approx():
		return
	# A node turned by theta around the Y axis has forward (-sin theta, 0, -cos theta); we work backwards to get theta
	var target_yaw := atan2(-direction.x, -direction.z)
	# rotate_toward: turns at most a certain angle each time, and automatically takes the shorter side (it does not go all the way round)
	_facing_yaw = rotate_toward(_facing_yaw, target_yaw, deg_to_rad(turn_speed_degrees) * delta)


## Display the state on the look: the facing, and whether the screen is lit. Where the tablet is is decided by the AnimationTree's animation and is not moved here.
## Called once at the end of every physics frame by apply_intent().
func _update_visual(_delta: float) -> void:
	_visual.rotation.y = _facing_yaw  # We turn the model to the recorded facing
	_update_locomotion()  # Decide by this frame's horizontal speed how much walking is layered on the lower body
	_update_tablet_screen()  # Then work out whether the screen can be lit this frame


## Called when the body updates its look: we show the gait only on the ground; when the tablet is put away both arms may swing, and while holding the tablet neither hand swings and the left hand keeps its grip point.
## It only reads the speed (a result the body has already worked out), not the keys (rule 7a), and changes neither speed nor position: animation is only display (rule 5). Called every physics frame by _update_visual().
func _update_locomotion() -> void:
	var free_arms := _tablet_hold == TabletHold.NONE and _tablet_states.get_current_node() == STATE_HIP and _tablet_states.get_fading_from_node() == &""  # We wait until the put-away action and its fade are both finished before we let both arms swing again.
	if free_arms != _using_free_arm_pose:  # If the use of the hands has changed, we adjust this character's filter to match.
		for track in TABLET_POSE_TRACKS:  # We take out one by one the bone tracks that the tablet's grip point depends on.
			_move_filter.set_filter_path(track, free_arms)  # When the tablet is put away the gait is layered on; at other times the tablet pose is kept.
		_using_free_arm_pose = free_arms  # We record this choice so we can compare it on the next frame.
	var speed := Vector2(velocity.x, velocity.z).length()  # We decide the gait by the body's horizontal speed.
	if not is_on_floor() or is_seated() or _tablet_hold == TabletHold.TWO_HAND:  # Off the ground, sitting, or holding the tablet with two hands: in all of these we leave the ground gait.
		speed = 0.0  # We only clear the display weight; the body still moves at its original speed.
	_animation_tree.set(MOVE_BLEND, clampf(speed / walk_speed, 0.0, 1.0))  # The faster we walk, the more the lower body looks like walking; at walking speed it is all walking legs, and when stopped it goes back to the legs of the tablet state machine
	_animation_tree.set(GAIT_POSITION, speed)  # Place it at this speed in the gait blend space: 1.5 m/s is walk, 6 m/s is run, and in between it blends by speed
	var run_fingers := free_arms and speed > walk_speed  # We use the run-pose fingers only when both hands are free and the gait has blended in running.
	if run_fingers != _using_run_fingers:  # We switch once when entering or leaving the run pose.
		for track in RUN_FINGER_TRACKS:  # We take out one by one the tracks that belong to each finger joint.
			_move_filter.set_filter_path(track, run_fingers)  # When running we blend in the loose grip, and in other states we keep the earlier hand shape.
		_using_run_fingers = run_fingers  # We record the result of this switch.
	_animation_tree.set(GAIT_TIME_SCALE, _gait_time_scale(speed))  # How fast the gait clip plays, see _gait_time_scale()


## Called by _update_locomotion() every physics frame: work out at what multiple the gait clips should play, and hand it back to be written into gait_scale.
## The walking and running animations are both made at their own speed (the speed at which the foot moves backward after landing = walking 1.5, running 6 m/s), so we change the speed only when slower than walking or faster than running, so the feet do not slide.
func _gait_time_scale(speed: float) -> float:
	if speed <= walk_speed:  # If slower than the walking speed (just starting, about to stop),
		return maxf(speed / walk_speed, MIN_GAIT_TIME_SCALE)  # we slow the walking down in proportion, but not below the lowest multiple, so the legs do not almost stop moving
	if speed >= sprint_speed:  # If we have reached the running speed (or faster),
		return speed / sprint_speed  # we play running in proportion: exactly at the running speed it is 1x
	return 1.0  # In all other cases (accelerating or decelerating between walking and running) both clips play at their original speed, and the blend space blends between them by speed


## Every physics frame, work out whether the tablet screen is lit (it can be clicked only when lit) and hand it to the tablet; along the way, find out whether the one-handed raise has already finished.
## The rule is "lit only when in place": when put away it goes dark immediately; at other times, the screen is lit only if the animation state machine is exactly in the hold pose matching the tablet state and is not fading.
## So the one-handed raise lights up only on its last frame (frame 20), the two-handed raise lights up only after it finishes, and every 0.2 second fade is dark.
## It only reads the animation state, and neither changes the animation state nor moves the tablet. Called every physics frame by _update_visual().
func _update_tablet_screen() -> void:
	var state := _tablet_states.get_current_node()  # First we ask the state machine which animation state it is in now
	var blending := _tablet_states.get_fading_from_node() != &""  # Then ask whether it is still fading from the previous state
	if _raising_tablet and state == STATE_HOLD_ONE_HAND:  # If we are raising with one hand and the state machine has reached the one-handed hold (the raise clip has finished),
		_raising_tablet = false  # from this frame on the brain lets the player move again
	if _tablet_hold == TabletHold.NONE:  # If the tablet is put away,
		_tablet_screen_lit = false  # the screen is dark from this frame
	else:  # In all other cases, it lights only when it has reached the matching hold pose and is not fading
		var target := STATE_HOLD_ONE_HAND if _tablet_hold == TabletHold.ONE_HAND else STATE_HOLD_TWO_HAND  # For one hand we wait for the one-handed hold, for two hands we wait for the two-handed hold
		_tablet_screen_lit = state == target and not blending  # Only when both conditions are met does it count as in place
	_tablet.set_screen_lit(_tablet_screen_lit)  # Finally hand the lit or dark to the tablet, and the tablet changes the brightness of the screen material


## apply_intent() calls this when interact in the intent is true: find what near us can be interacted with, and ask it to do its thing.
## Whether it can be interacted with is answered by that thing's own can_interact() (a query point, rule 3); what to do is decided by its own interact().
## When there are several nearby, we interact only with the nearest one, so pressing F once makes only one thing happen.
func _try_interact() -> void:
	var target := get_interact_target()  # First ask: which is the nearest one around us that can be interacted with now
	if target != null:  # If there is one
		target.interact(self)  # we ask it to do its thing; a switch receives this request and then goes to toggle the light
		interacted.emit(target)  # Then we announce "just finished interacting with it"; after receiving it, the player brain decides whether this machine's screen should change too (for example, pop up the lock's panel)


## Query point: which is the nearest thing around us that can be interacted with now; if there is none, it hands back null. It only answers and changes nothing.
## Two places use it: _try_interact() (to interact with it when F is pressed), and the player brain every physics frame (to show a hint such as "F: toggle light" on the screen).
## Both ask the same function, so what the hint says is always exactly the one we interact with when F is pressed.
## Things behind our back do not count: they must be within interact_half_angle_degrees to the left and right of the character's facing (_is_facing()), so both the hint and pressing F require turning around first.
func get_interact_target() -> Node3D:
	var nearest: Node3D = null  # First, we have not found anything to interact with yet
	var nearest_distance := INF  # Set the nearest distance to infinity first, so the first one found is surely closer than it
	for target in get_tree().get_nodes_in_group(INTERACTABLE_GROUP):  # We look at every interactable thing in the group,
		if not target.can_interact(self):  # if it says "you are too far from me, no interaction",
			continue  # we skip it and look at the next one
		if not _is_facing(target):  # if it is behind us or to our rear side,
			continue  # we skip it too: no interaction with something at our back
		var distance := global_position.distance_to(target.global_position)  # In all other cases, work out how far it is from the body
		if distance < nearest_distance:  # If it is closer than anything found so far,
			nearest = target  # we record it as "the nearest one"
			nearest_distance = distance  # and record its distance too, because the later ones must be compared with it
	return nearest  # Finally hand back the nearest one (null if none was found)


## Called by get_interact_target() for every interactable thing: whether the character is facing it now. It looks only at the horizontal direction (a thing a bit higher or lower does not matter), only answers, and changes nothing.
## The character's facing uses _facing_yaw (the facing recorded by the body, which the model also turns by), so wherever the player sees the character's face pointing is where it faces.
func _is_facing(target: Node3D) -> bool:
	var to_target := target.global_position - global_position  # First work out the direction from the body to that thing
	to_target.y = 0.0  # We look only at the horizontal direction, height does not count
	if to_target.is_zero_approx():  # If it is exactly above or below the body (front and back cannot be told apart),
		return true  # we treat it as facing
	var forward := Vector3(-sin(_facing_yaw), 0.0, -cos(_facing_yaw))  # Then work out the direction the character's face points (for a node turned by _facing_yaw, forward is this)
	return forward.angle_to(to_target) <= deg_to_rad(interact_half_angle_degrees)  # If the angle between the two directions is no more than the set number of degrees, it counts as facing


## The brain calls this when the camera is moving into the head, to make the body "hide itself" in this machine's view: for now it only shrinks the head away, while the body and hands show as usual, so first person can see its own hands and the tablet.
## It affects only the picture on the machine that calls it, and is not game state (rule 5).
## Called by the player brain when switching to first person (_move_view_blend() in player_controller.gd); in co-op, teammates' machines do not call it, so teammates see a complete head.
func set_visual_visible(visible_locally: bool) -> void:
	_first_person_head.active = not visible_locally  # When the brain says "hide yourself" we turn the head shrinker on, otherwise we turn it off and the head returns to normal


## The brain calls this when popping up and closing the lock's panel: hide or show the whole body (the model and the tablet in the hand) on this machine's view.
## When looking at the panel the camera is placed straight in front of the lock, and it often lands right on ourselves; if we do not hide, it would film the inside of the body.
## It affects only the picture on the machine that calls it, and is not game state (rule 5): collision, hit boxes and animation all carry on as usual; in co-op teammates can still see us.
func set_hidden_locally(hidden: bool) -> void:
	_visual.visible = not hidden  # When the brain says "hide" we make the whole look node invisible, and when it says "show" we show it again


## Return the current tablet state. The brain uses it to decide which inputs can go into the intent this frame; the animation state machine also reads it in its transition conditions.
func get_tablet_hold() -> TabletHold:
	return _tablet_hold


## Query point (rule 3): whether the one-handed raise is still in progress. From the short press that takes the tablet out, until the raise clip finishes.
## The brain asks once every physics frame: when it is true, the player cannot walk, run, jump, aim or interact (raising takes time).
func is_raising_tablet() -> bool:
	return _raising_tablet  # We hand out the recorded "currently raising"


## The start screen (StartMenu) calls this: make the character sit at the position seat (seat is a record point on the step: position = origin at the soles of the feet, orientation = the direction the face points).
## The fixed entry that changes the body's state (rule 4): put the body there, stop it, turn it to seat's orientation, and the animation state machine jumps straight to "sitting".
func sit_down(seat: Transform3D) -> void:
	global_position = seat.origin  # Put the body on the seat (the origin is at the soles; in the sitting animation the buttocks land a bit behind here)
	velocity = Vector3.ZERO  # Stop
	var forward := -seat.basis.z  # The seat's forward (Godot's forward is -Z)
	_facing_yaw = atan2(-forward.x, -forward.z)  # Work out the facing angle; _update_visual() turns the model to it
	_visual.rotation.y = _facing_yaw  # Turn it this very frame, without waiting for the next physics frame
	_tablet_states.start(STATE_SIT)  # The animation state machine jumps straight to "sitting" (no fade)


## The start screen calls this when the player presses "Start game": stand up from sitting. The state machine goes to "stand up", and when it finishes it goes back to "put away on the hip" by itself.
func stand_up() -> void:
	if is_seated():  # We stand up only when sitting
		_tablet_states.travel(STATE_STAND_UP)  # Go to "stand up"; after it plays for 1 second the state machine switches back to hip by itself


## Query point (rule 3): whether the character is sitting or in the middle of standing up. The brain asks once every physics frame: when it is true, no action is put in the intent (the person does not move).
func is_seated() -> bool:
	var state := _tablet_states.get_current_node()  # Which state the state machine is in now
	return state == STATE_SIT or state == STATE_STAND_UP  # Sitting or in the middle of standing up


## Return whether the screen is lit in this physics frame (it can be clicked only when lit). The brain hands it to the demo tablet at the bottom right, so the demo tablet's screen lights up at the same moment.
func is_tablet_screen_lit() -> bool:
	return _tablet_screen_lit  # We hand out the lit or dark we worked out


## The player brain calls this when the game starts, to get the tablet in this character's hand, so it can hand the tablet system's picture to its screen.
## The brain uses it only to hand over the picture (presentation); where the tablet is held and whether it is lit are still decided only by the body itself.
func get_tablet() -> TabletDevice:
	return _tablet  # We hand out the tablet in the hand


## The world item on the ground (picked up with F) and the backpack screen's data entry call this to get this character's equipment-slot component, to ask about or change what is worn and loaded on the body.
func get_equipment() -> HumanEquipment:
	return _equipment  # We hand out the equipment-slot component; changing things still goes only through its fixed functions (equip, auto_store, ...)


## The backpack screen's data entry (health page, using medical items) and debug keys call this to get this character's health component.
func get_health() -> HumanHealth:
	return _health  # We hand out the health component; changing health and stopping bleeding still goes only through its fixed functions


## An enemy's brain calls this when judging "did it see": ask whether this character is standing, walking or running this frame. Read-only.
func get_movement() -> Movement:
	return _movement  # We hand out the movement recorded by apply_intent(); the enemy uses it to find the row in the distance table


## apply_intent() calls this at the start of every frame: judge by the intent whether this frame is standing, walking or running. It only reads the intent and changes nothing.
func _read_movement(intent: CharacterIntent) -> Movement:
	if intent.move.is_zero_approx():  # If there is no movement intent this frame,
		return Movement.STILL  # it counts as standing still (holding the run key without moving also counts as standing)
	if intent.sprint:  # In all other cases, if the run key is held,
		return Movement.RUN  # it counts as running
	return Movement.WALK  # If neither, it counts as walking


## An enemy's brain calls this when judging "did it see": get the positions in the world of the 9 ray points on this character right now.
## Read-only: it changes no state. The points hang on bones, so the positions follow the animation pose of this moment.
func get_sight_points() -> Array[Vector3]:
	var positions: Array[Vector3] = []  # We prepare an empty list to hold the position of each point
	for point in sight_points:  # We look one by one in the order head, chest, hips, ...
		positions.append(point.global_position)  # Put this point's position in the world into the list
	return positions  # Hand it to the enemy; the enemy casts one ray from its eyes to each position and counts how many are not blocked


## Switch the tablet state by this frame's tablet-key result, and if the state changed, emit the tablet_hold_changed signal.
## Called every physics frame by apply_intent(); when press is NONE it does nothing.
func _apply_tablet_press(press: CharacterIntent.TabletPress) -> void:
	if press == CharacterIntent.TabletPress.NONE:
		return
	var old_hold := _tablet_hold
	_tablet_hold = _next_tablet_hold(old_hold, press)
	_raising_tablet = old_hold == TabletHold.NONE and _tablet_hold == TabletHold.ONE_HAND  # Only a short press from put away to one hand starts the one-handed raise; any other switch ends or skips it
	if _raising_tablet:  # If this press started the one-handed raise,
		_tablet_states.start(STATE_RAISE_ONE_HAND, true)  # we make the state machine play the raise clip from the first frame right away; it will stay still for one more frame until the transition condition takes effect
	if _tablet_hold == TabletHold.TWO_HAND and old_hold != TabletHold.TWO_HAND:  # If this press switched to two hands,
		_animation_tree.set(RAISE_TWO_HAND_SEEK, _two_hand_start_time(old_hold))  # we first tell the two-handed raise from which moment to start; the state machine's transition then plays from that moment
	tablet_hold_changed.emit(old_hold, _tablet_hold)


## Look up the switch table (design document section 5.8): current state + short or long press -> new state. It only calculates and changes nothing.
func _next_tablet_hold(current: TabletHold, press: CharacterIntent.TabletPress) -> TabletHold:
	var is_long := press == CharacterIntent.TabletPress.LONG
	match current:  # match is like switch in other languages
		TabletHold.NONE:
			return TabletHold.TWO_HAND if is_long else TabletHold.ONE_HAND
		TabletHold.ONE_HAND:
			return TabletHold.TWO_HAND if is_long else TabletHold.NONE
		_:  # The remaining case: TWO_HAND (_ is like the default of a switch)
			return TabletHold.NONE if is_long else TabletHold.ONE_HAND


## Work out from which moment the two-handed raise should start playing. Called by _apply_tablet_press() on the frame it switches to two hands; it only calculates and changes nothing.
## From the hip: frame 0. If the one-handed raise is still playing: carry on from the same moment, because the first 14 frames of the two raises are identical (starting from frame 16 at the latest).
## Already holding steady with one hand: join from frame 16, when the tablet is just passing the chest, and the state machine's 0.2 second fade smooths over a little difference.
func _two_hand_start_time(old_hold: TabletHold) -> float:
	if old_hold == TabletHold.NONE:  # If the tablet is still hanging at the hip,
		return 0.0  # we start from the beginning: frame 0 is the pose at the hip
	if _tablet_states.get_current_node() == STATE_RAISE_ONE_HAND:  # If the one-handed raise is still playing,
		return minf(_tablet_states.get_current_play_position(), FROM_ONE_HAND_START)  # we carry on from the same moment, but start from frame 16 at the latest
	return FROM_ONE_HAND_START  # In all other cases (already holding steady with one hand), we join from the moment the tablet passes the chest
