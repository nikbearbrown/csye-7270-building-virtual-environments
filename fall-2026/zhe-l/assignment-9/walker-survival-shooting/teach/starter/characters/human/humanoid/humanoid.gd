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
const RAISE_TWO_HAND_SEEK := &"parameters/raise_2h/seek/seek_request"  # The two-handed raise state's "start playing from which time" parameter; _apply_tablet_press() writes the start time here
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

# ============================================================
# Exported variables (@export): feel parameters shown in the Inspector and tuned there
# ============================================================
## Feel parameters (code rule 1a): tuned in the Inspector, not hard-coded.
@export var walk_speed: float = 3.5  # Walk speed, m/s
@export var sprint_speed: float = 6.0  # Sprint speed, m/s
@export var turn_speed_degrees: float = 720.0  # Turn speed, degrees/s: larger = faster turning
@export var acceleration: float = 42.0  # Horizontal acceleration, m/s^2: the most the speed can change per second; larger = snappier starts and stops
@export var jump_velocity: float = 4.5  # Upward speed at take-off, m/s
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
# Member variables: state used inside this script (leading underscore = internal to this script)
# ============================================================
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")  # Gravity from the project settings (default 9.8)
var _facing_yaw := 0.0  # Character facing (radians, around Y). This is "state"; Visual only displays it (rule 5)
var _tablet_hold := TabletHold.NONE  # The current tablet state. Changed only through _apply_tablet_press() (rule 4)
var _tablet_screen_lit := false  # Whether the screen is lit now (only then is it clickable); worked out every physics frame by _update_tablet_screen() from the animation state, and the brain reads it through is_tablet_screen_lit()
var _raising_tablet := false  # Whether the one-handed raise is under way: set to true when a short press takes the tablet out, back to false when the raise clip has finished; the brain reads it through is_raising_tablet() to forbid walking while raising
# Last physics frame's floor state, only for the landed notification. It starts true: a body standing on the floor when the scene loads has not "landed"
var _was_on_floor := true
# Whether the body has stood on the floor at least once, only for the landed notification. Until then nothing counts as "coming back to the floor":
# on scene load the first move can leave the body just inside the floor (not on it) for one frame, before it is pushed back onto it the next frame
var _has_touched_floor := false
var _movement := Movement.STILL  # Which kind of movement this frame is; apply_intent() records it from the intent every frame, and enemies read it through get_movement(). Record only, it does not affect the movement
var _step_frames := 0  # How many physics frames since the last step; _count_footsteps() adds one every frame, and once a step is full it makes one footstep sound and resets to zero

# ============================================================
# Node references (@onready): child nodes the script uses
# ============================================================
# @onready: assigned after the node enters the scene tree and its children are ready
@onready var _visual: Node3D = $Visual  # Visual node: the character model and the tablet are under it; rotating it shows the facing
@onready var _human_model: Node3D = $Visual/human_model  # Character model: the player character imported from main_character.glb
@onready var _tablet: TabletDevice = $Visual/human_model/main_character/rig/Skeleton3D/TabletBone/TabletMount/TabletDevice  # This character's own tablet; it hangs on the rig's tablet bone, so only the animation decides where it is
@onready var _first_person_head: SkeletonModifier3D = $Visual/human_model/main_character/rig/Skeleton3D/FirstPersonHead  # Head shrinker: in first person it shrinks the head away, so the camera is not blocked by our own head
@onready var _animation_tree: AnimationTree = $AnimationTree  # The one authority over the skeleton (and so over the tablet's position): its state machine switches animations following _tablet_hold
@onready var _tablet_states: AnimationNodeStateMachinePlayback = _animation_tree.get("parameters/playback")  # The state machine's playback: we can ask it which animation state it is in now, and whether it is still blending


# ============================================================
# Functions: called by a brain, or from inside this script
# ============================================================
## Carries out one intent: gravity and jumping, horizontal movement along the look direction, turning (facing the look direction while aiming), collisions, then updates the visuals.
## Called once per physics frame by the brain (no underscore = a public function for outside callers).
## The body (CharacterBody3D) itself never rotates; the facing is only stored in _facing_yaw.
func apply_intent(intent: CharacterIntent, delta: float) -> void:
	_movement = _read_movement(intent)  # First we record whether this frame is standing, walking or running; only enemies look at it, it does not change the movement below
	_apply_tablet_press(intent.tablet_press)  # Tablet key first: the turning later in this frame uses the new tablet state
	if intent.interact:  # If the brain says "I want to interact this frame",
		_try_interact()  # we look for something nearby we can interact with and ask it to do its thing (for example, switch the lights)

	# Gravity and jumping: accelerate down when off the floor; on the floor with jump pressed, give an upward speed
	if not is_on_floor():
		velocity.y -= _gravity * delta
	elif intent.jump:
		velocity.y = jump_velocity

	# Horizontal movement: turn "forward/back/left/right" into a world direction along the look direction (Godot's forward is -Z)
	var wish := Vector3(intent.move.x, 0.0, -intent.move.y).rotated(Vector3.UP, intent.look_yaw)
	# Target speed = direction x walk or sprint speed; a half-pushed stick gives half the speed
	var target := wish.normalized() * (sprint_speed if intent.sprint else walk_speed) * minf(wish.length(), 1.0)
	# The current horizontal speed approaches the target gradually (not instantly), so starts and stops have a short transition
	var horizontal := Vector3(velocity.x, 0.0, velocity.z).move_toward(target, acceleration * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	if intent.aim or _tablet_hold == TabletHold.TWO_HAND:
		# While aiming: the body faces the look direction at once, and WASD becomes strafing and backing up
		# While holding the tablet two-handed: the body also faces the look direction, so the tablet held in front of it sits right in front of the camera
		_facing_yaw = intent.look_yaw
	else:
		_update_facing(wish, delta)  # Normally: with movement input, the facing turns gradually toward the move direction
	move_and_slide()  # Built into CharacterBody3D: moves by velocity, slides along walls, stops on landing
	_notify_landing()  # Now that the move has updated is_on_floor(), we check whether this frame is a landing, and if so we tell the listeners
	_count_footsteps()  # Then we count footsteps: walking or running on the floor, every so often counts as one step, and we tell whatever can hear it
	_update_visual(delta)  # Finally, show the new state on the visuals


## apply_intent() calls this every frame after the landing check: while walking or running on the floor, we count footsteps by time (walking one step per 0.5 s, running one step per 0.3 s), and each step makes one sound.
## Standing still, or in the air, is not a footstep, and the count resets to zero; so after starting to move, a full interval must pass before the first step counts.
func _count_footsteps() -> void:
	if _movement == Movement.STILL or not is_on_floor():  # If we are standing still, or in the air,
		_step_frames = 0  # we reset the count to zero; there are no footsteps right now
		return
	_step_frames += 1  # Otherwise we are walking or running on the floor: one more frame since the last step
	var step_seconds := run_step_seconds if _movement == Movement.RUN else walk_step_seconds  # Running and walking have different step intervals
	if _step_frames >= roundi(step_seconds * Engine.physics_ticks_per_second):  # If a step is full (at 60 frames/s, 30 frames walking, 18 frames running),
		_step_frames = 0  # we reset the count to zero and start counting the next step
		_make_noise(footstep_noise_radius)  # and make one footstep sound


## _count_footsteps() and _notify_landing() call this: makes one sound at the body's current position and tells whatever can hear it, one by one.
## Notify-only: whether to pay attention and whether it is heard is decided by the listener itself (the drone judges by distance).
func _make_noise(radius: float) -> void:
	get_tree().call_group(NOISE_LISTENER_GROUP, "hear_noise", global_position, radius)  # We tell every member of the group: where a sound went off and how far it carries


## apply_intent() calls this right after move_and_slide(), once per physics frame. If the body was in the air last frame and is on the floor now, we emit landed once.
## Notify-only: it only reads the floor state, and changes neither the movement nor any state.
func _notify_landing() -> void:
	var on_floor := is_on_floor()  # First we read where the move just left us: on the floor or in the air
	# If we have stood on the floor before, are on it now, and were in the air last frame, we have come back to the floor: this frame is the landing
	if _has_touched_floor and on_floor and not _was_on_floor:
		landed.emit()  # So we announce it once; the landing dust hears it and plays at the feet
		_make_noise(landing_noise_radius)  # A landing is also something with a sound: we tell whatever can hear it
	_was_on_floor = on_floor  # Then we remember this frame's state, so next frame standing still does not count as landing again
	_has_touched_floor = _has_touched_floor or on_floor  # Once we have stood on the floor, later landings count; the first touch on load does not


## Turns the character facing (_facing_yaw) smoothly toward direction at turn_speed_degrees.
## When direction is zero (no movement input) it does nothing, and the character keeps its facing.
func _update_facing(direction: Vector3, delta: float) -> void:
	if direction.is_zero_approx():
		return
	# A node turned theta around Y faces (-sin theta, 0, -cos theta); solve back for theta
	var target_yaw := atan2(-direction.x, -direction.z)
	# rotate_toward: turns at most one step each time and automatically takes the shorter way (never the long way round)
	_facing_yaw = rotate_toward(_facing_yaw, target_yaw, deg_to_rad(turn_speed_degrees) * delta)


## Shows the state on the visuals: the facing, and whether the screen is lit. Where the tablet is comes from the AnimationTree's animation, it is not moved here.
## Called once at the end of apply_intent() every physics frame.
func _update_visual(_delta: float) -> void:
	_visual.rotation.y = _facing_yaw  # We turn the model to the stored facing
	_update_tablet_screen()  # Then we work out whether the screen may be lit this frame


## Works out, every physics frame, whether the tablet screen is lit (only then is it clickable) and hands that to the tablet; along the way it notices whether the one-handed raise has finished.
## The rule is "light once in place": put away = dark at once; otherwise the screen is lit only when the animation state machine is exactly in the hold pose that matches the tablet state, with no blend running.
## So the one-handed raise lights only on its last frame (frame 20), the two-handed raise lights only once it has finished, and every 0.2 s blend is dark.
## It only reads the animation state; it never writes it, and it never moves the tablet. Called by _update_visual() every physics frame.
func _update_tablet_screen() -> void:
	var state := _tablet_states.get_current_node()  # First we ask the state machine which animation state it is in now
	var blending := _tablet_states.get_fading_from_node() != &""  # Then we ask whether it is still blending over from the previous state
	if _raising_tablet and state == STATE_HOLD_ONE_HAND:  # If we are in the one-handed raise and the state machine has already reached the one-handed hold (the raise clip has finished),
		_raising_tablet = false  # from this frame the brain lets the player walk again
	if _tablet_hold == TabletHold.NONE:  # If the tablet is put away,
		_tablet_screen_lit = false  # the screen is dark from this very frame
	else:  # Otherwise it is lit only once the matching hold pose is reached with no blend running
		var target := STATE_HOLD_ONE_HAND if _tablet_hold == TabletHold.ONE_HAND else STATE_HOLD_TWO_HAND  # One hand waits for the one-handed hold, two hands wait for the two-handed hold
		_tablet_screen_lit = state == target and not blending  # Only when both conditions hold does it count as in place
	_tablet.set_screen_lit(_tablet_screen_lit)  # Finally we hand lit or dark to the tablet, which changes its screen material's brightness


## apply_intent() calls this when the intent's interact is true: find something nearby to interact with and ask it to do its thing.
## Whether interaction is allowed is answered by that thing's own can_interact() (a query point, rule 3); what happens is decided by its own interact().
## If several are nearby at once, we interact only with the nearest one, so one press of F does exactly one thing.
func _try_interact() -> void:
	var nearest: Node3D = null  # First, we have not found anything to interact with yet
	var nearest_distance := INF  # The nearest distance starts at infinity, so the first one we find is always nearer
	for target in get_tree().get_nodes_in_group(INTERACTABLE_GROUP):  # We look at everything in the interactable group,
		if not target.can_interact(self):  # and if it says "you are too far away to interact with me",
			continue  # we skip it and look at the next one
		var distance := global_position.distance_to(target.global_position)  # Otherwise, we work out how far it is from the body
		if distance < nearest_distance:  # If it is nearer than everything found so far,
			nearest = target  # we remember it as "the nearest one"
			nearest_distance = distance  # and remember its distance, for the next ones to compare against
	if nearest != null:  # Finally, if we found one,
		nearest.interact(self)  # we ask it to do its thing; the switch receives this request and then switches the lights


## The brain calls this when the camera moves into the head, so the body "hides itself" in this machine's picture: now we only shrink the head away; the body and hands still show, so in first person we can see our own hands and the tablet.
## Only affects the picture on the machine that calls it; not game state (rule 5).
## Called by the player brain when switching to first person (_move_view_blend() in player_controller.gd); in co-op, teammates' machines don't call it, so the head they see is whole.
func set_visual_visible(visible_locally: bool) -> void:
	_first_person_head.active = not visible_locally  # When the brain says "hide yourself" we turn the head shrinker on, otherwise we turn it off and the head goes back to normal


## Returns the current tablet state. The brain uses it to decide which inputs may go into the intent this frame; the animation state machine also reads it in its transition conditions.
func get_tablet_hold() -> TabletHold:
	return _tablet_hold


## Query point (rule 3): is the one-handed raise still under way? From the short press that takes the tablet out until the raise clip has finished.
## The brain asks it every physics frame: while it is true, the player may not walk, run, jump, aim or interact (raising takes time).
func is_raising_tablet() -> bool:
	return _raising_tablet  # We hand out the stored "raising"


## Returns whether the screen is lit (only then is it clickable) this physics frame. The brain passes it to the demo tablet at the bottom right, so the demo tablet's screen lights at the same moment.
func is_tablet_screen_lit() -> bool:
	return _tablet_screen_lit  # We hand out the worked-out lit or dark


## The player brain calls this at the start of the game to get the tablet in this character's hand, so it can hand the tablet OS's picture to its screen.
## The brain uses it only to hand over the picture (presentation); where the tablet is held and whether it is lit are still decided only by the body itself.
func get_tablet() -> TabletDevice:
	return _tablet  # We hand out the tablet in this character's hand


## An enemy's brain calls this when judging "seen or not": asks whether this character is standing, walking or running this frame. Read-only.
func get_movement() -> Movement:
	return _movement  # We hand out the movement apply_intent() recorded; the enemy uses it to find that row in the distance table


## apply_intent() calls this at the start of every frame: judges from the intent whether this frame is standing, walking or running. It only reads the intent and changes nothing.
func _read_movement(intent: CharacterIntent) -> Movement:
	if intent.move.is_zero_approx():  # If there is no movement intent this frame,
		return Movement.STILL  # it counts as standing still (holding the run key without moving also counts as standing)
	if intent.sprint:  # Otherwise, if run is held,
		return Movement.RUN  # it counts as running
	return Movement.WALK  # If neither, it counts as walking


## An enemy's brain calls this when judging "seen or not": gets where this character's 9 ray points are in the world right now.
## Read-only: changes no state. The points hang on bones, so the positions follow this moment's animation pose.
func get_sight_points() -> Array[Vector3]:
	var positions: Array[Vector3] = []  # We prepare an empty list to hold each point's position
	for point in sight_points:  # We go through them one by one in the order head, chest, hips...
		positions.append(point.global_position)  # and put this point's position in the world into the list
	return positions  # We hand it to the enemy; the enemy casts a ray from its eyes to each position and counts how many are not blocked


## Switches the tablet state by this frame's tablet key result, and emits tablet_hold_changed when the state changed.
## Called by apply_intent() every physics frame; does nothing when press is NONE.
func _apply_tablet_press(press: CharacterIntent.TabletPress) -> void:
	if press == CharacterIntent.TabletPress.NONE:
		return
	var old_hold := _tablet_hold
	_tablet_hold = _next_tablet_hold(old_hold, press)
	_raising_tablet = old_hold == TabletHold.NONE and _tablet_hold == TabletHold.ONE_HAND  # Only a short press from put away to one hand starts the one-handed raise; any other change ends or skips it
	if _raising_tablet:  # If this press starts the one-handed raise,
		_tablet_states.start(STATE_RAISE_ONE_HAND, true)  # we make the state machine play the raise clip from its first frame right now; waiting for the transition condition to take effect would hold still for one extra frame
	if _tablet_hold == TabletHold.TWO_HAND and old_hold != TabletHold.TWO_HAND:  # If this press switches to two hands,
		_animation_tree.set(RAISE_TWO_HAND_SEEK, _two_hand_start_time(old_hold))  # we first tell the two-handed raise from which moment to start; the state machine's transition then plays from that moment
	tablet_hold_changed.emit(old_hold, _tablet_hold)


## Looks up the switching table (design document section 5.8): current state + short or long press -> new state. Calculation only, changes nothing.
func _next_tablet_hold(current: TabletHold, press: CharacterIntent.TabletPress) -> TabletHold:
	var is_long := press == CharacterIntent.TabletPress.LONG
	match current:  # match is the switch of other languages
		TabletHold.NONE:
			return TabletHold.TWO_HAND if is_long else TabletHold.ONE_HAND
		TabletHold.ONE_HAND:
			return TabletHold.TWO_HAND if is_long else TabletHold.NONE
		_:  # The remaining case: TWO_HAND (_ is switch's default)
			return TabletHold.NONE if is_long else TabletHold.ONE_HAND


## Works out from which moment the two-handed raise should start playing. Called by _apply_tablet_press() on the frame that switches to two hands; calculation only, changes nothing.
## Starting from the hip: frame 0. The one-handed raise still playing: carry on from the same moment, because the first 14 frames of the two raises are identical (start from frame 16 at the latest).
## Already in the one-handed hold: join at frame 16, when the tablet is just passing the chest; the state machine's 0.2 s blend makes up the small difference.
func _two_hand_start_time(old_hold: TabletHold) -> float:
	if old_hold == TabletHold.NONE:  # If the tablet is still hanging on the hip,
		return 0.0  # we start from the beginning: frame 0 is the hip pose
	if _tablet_states.get_current_node() == STATE_RAISE_ONE_HAND:  # If the one-handed raise is still playing,
		return minf(_tablet_states.get_current_play_position(), FROM_ONE_HAND_START)  # we carry on from the same moment, but start from frame 16 at the latest
	return FROM_ONE_HAND_START  # Otherwise (already in the one-handed hold), we join at the moment the tablet passes the chest
