# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
extends Node3D  # Attached to the Visual node of the door scene (the door and lock models are both under it); it only handles the picture and does not decide whether the door is open
## The animation of the door with the code lock (presentation, rule 5): when the lock emits opened, first we turn the door handle (HandleTurn), and when that is done we open the door (DoorOpen);
## when the lock emits entry_rejected, we make the door handle "click-clack" and refuse to turn (HandleRattle); when the lock emits closed, we close the door (DoorClose).
## The animations are in the models (keyframes made in Blender, exported together with the .glb): the lock model's AnimationPlayer has two handle animations, and the door model's AnimationPlayer has the door-opening animation.
## If an animation is not in the model yet (Codex has not made it), we skip it; the door still counts as open (that is the lock's job), the picture just does not move.

# ============================================================
# Constants: values defined once that never change
# ============================================================
const HANDLE_TURN_CLIP := &"HandleTurn"  # The name of the "turn the door handle" animation in the lock model: played when the code is right
const HANDLE_RATTLE_CLIP := &"HandleRattle"  # The name of the "door handle will not turn, click-clack" animation in the lock model: played when the code is wrong
const DOOR_OPEN_CLIP := &"DoorOpen"  # The name of the "door opens" animation in the door model: played after the handle has turned
const DOOR_CLOSE_CLIP := &"DoorClose"  # The name of the "door closes" animation in the door model: played when the player presses F to close the door; it is exactly DoorOpen played backwards
const PLAYER_NODE_NAME := "AnimationPlayer"  # The name Godot gives the player it builds for the animations in a model when importing a .glb (it exists only if the model has animations)

# ============================================================
# Exported variables (@export): things wired up in the inspector
# ============================================================
@export var lock: KeypadLock  # The lock on this door; we listen to its opened and entry_rejected
@export var door_model: Node3D  # The door model (service_door.glb); the door-opening animation is in its AnimationPlayer
@export var lock_model: Node3D  # The lock model (keypad_lock.glb); the two door-handle animations are in its AnimationPlayer

# ============================================================
# Member variables: things used inside the script
# ============================================================
var _door_player: AnimationPlayer = null  # The door model's animation player; null when the model has no animations
var _lock_player: AnimationPlayer = null  # The lock model's animation player; null when the model has no animations

# ============================================================
# Engine callbacks: Godot calls these automatically at certain moments
# ============================================================
## Called once by Godot after the door enters the scene tree. We find the animation players of the two models, then start listening to the lock.
func _ready() -> void:
	_door_player = door_model.get_node_or_null(PLAYER_NODE_NAME) as AnimationPlayer  # First we look for the door model's animation player (with no animations it cannot be found, so it is null)
	_lock_player = lock_model.get_node_or_null(PLAYER_NODE_NAME) as AnimationPlayer  # Then we look for the lock model's animation player
	lock.opened.connect(_on_lock_opened)  # Then we start listening to the lock: when the lock opens, we play the handle turn and open the door
	lock.entry_rejected.connect(_on_entry_rejected)  # When a wrong code is typed, we play the handle that will not turn
	lock.closed.connect(_on_lock_closed)  # When the door closes, we play the door closing

# ============================================================
# Feature functions
# ============================================================
## Called when the lock emits opened: first play the door handle turning, wait until it finishes, then play the door opening.
func _on_lock_opened() -> void:
	if _has_clip(_lock_player, HANDLE_TURN_CLIP):  # If the lock model has the "turn the door handle" animation,
		_lock_player.play(HANDLE_TURN_CLIP)  # we play it,
		await _lock_player.animation_finished  # and wait for it to finish before going on
	if _has_clip(_door_player, DOOR_OPEN_CLIP):  # Then, if the door model has the "door opens" animation,
		_door_player.play(DOOR_OPEN_CLIP)  # we play it, and the door swings open


## Called when the lock emits entry_rejected: play the door handle refusing to turn, clicking and clacking a few times.
func _on_entry_rejected(_wrong_entry: String) -> void:
	if _has_clip(_lock_player, HANDLE_RATTLE_CLIP):  # If the lock model has this animation,
		_lock_player.stop()  # we first stop whatever is playing (when the handle is tried twice in a row, we twist it again from the start)
		_lock_player.play(HANDLE_RATTLE_CLIP)  # then we play it


## Called when the lock emits closed: play the door closing.
## If the door has not finished opening (the door-opening animation is still playing), we start from the place in the closing animation where "the door is at the same angle", so the door does not jump to fully open first and then close back.
func _on_lock_closed() -> void:
	if not _has_clip(_door_player, DOOR_CLOSE_CLIP):  # If the door model has no closing animation,
		return  # we do nothing
	var start := 0.0  # First, assuming the door is fully open, the closing animation plays from the start
	if _door_player.current_animation == DOOR_OPEN_CLIP:  # If the door-opening animation is still playing (the door is half open),
		start = _door_player.current_animation_length - _door_player.current_animation_position  # The seconds still left in the opening is the second the closing starts from: the two are equally long, and closing is opening played backwards
	_door_player.play(DOOR_CLOSE_CLIP)  # Then we play the closing animation
	_door_player.seek(start, true)  # We jump to the computed position, and this frame already puts the door there


## Called by _on_lock_opened(), _on_entry_rejected() and _on_lock_closed(): asks whether this animation player has this animation. A null player (the model has no animation at all) counts as not having it.
func _has_clip(player: AnimationPlayer, clip: StringName) -> bool:
	return player != null and player.has_animation(clip)  # It counts as having it only if the player exists and has an animation with this name
