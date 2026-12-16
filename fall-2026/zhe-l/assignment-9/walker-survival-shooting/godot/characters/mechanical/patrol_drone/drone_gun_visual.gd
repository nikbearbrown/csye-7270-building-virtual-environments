# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name DroneGunVisual  # Global class name: how the drone's gun looks
extends Node3D  # Placed under Visual; together with the model it belongs to the "look"
## The presentation of the drone's gun (code rules 5 and 7: presentation is separate from state, and the look goes under Visual).
## Its only job is to "draw it": make the gun barrel on the model follow the logic gun in the body; each time the body fires a shot (the shot_fired signal), flash the muzzle, draw a tracer and play a gunshot sound.
## It decides nothing: whether to fire and where the shot lands have already been computed by the body; delete or mute this, and the drone still fires with the same results.

# ============================================================
# Exported variables (@export): set in the Inspector
# ============================================================
@export var body: PatrolDrone  # Which drone body this gun belongs to: we read the gun's angles and listen to shot_fired
@export var gun_yaw_model: Node3D  # The node in the model that turns left and right (GunYaw in the glb); when the model is swapped, change this in the Inspector, not in code
@export var gun_pitch_model: Node3D  # The node in the model that turns up and down (GunPitch in the glb)
@export var flash_seconds: float = 0.05  # How long the muzzle flash stays lit (seconds). Temporary value, to be tuned by eye in the game
@export var tracer_seconds: float = 0.05  # How long the tracer stays (seconds). Temporary value, to be tuned by eye in the game

# ============================================================
# Member variables: state used inside this script (leading underscore = internal to this script)
# ============================================================
var _flash_left := 0.0  # How many more seconds the muzzle flash stays lit; at 0 it is hidden
var _tracer_left := 0.0  # How many more seconds the tracer stays; at 0 it is hidden

# ============================================================
# Node references (@onready): child nodes the script uses
# ============================================================
@onready var _flash: Node3D = $MuzzleFlash  # The muzzle flash: a small glowing ball plus a small light; top_level, placed by world coordinates
@onready var _tracer: MeshInstance3D = $Tracer  # The tracer: a thin, long glowing bar, 1 m long, stretched to the distance when drawn; top_level
@onready var _gunshot: AudioStreamPlayer3D = $Gunshot  # The gunshot sound: one 9mm single shot; top_level, moved to the muzzle and played for each shot; up to 3 sounds overlap (in a three-round burst two shots are only 0.1 seconds apart, before the last sound has finished)


# ============================================================
# Engine callbacks: functions Godot calls automatically at set times
# ============================================================
## Godot calls this once when the node enters the scene tree. We start listening to the body's shot_fired, and hide the muzzle flash and the tracer for now.
func _ready() -> void:
	body.shot_fired.connect(_on_shot_fired)  # First we listen to the body: for every shot fired, _on_shot_fired() is called
	_flash.visible = false  # No muzzle flash is visible while not firing
	_tracer.visible = false  # No tracer either


## Godot calls this once per rendered frame. We set the model's gun barrel to the logic gun's angles, then hide the muzzle flash and the tracer once their time is up.
func _process(delta: float) -> void:
	gun_yaw_model.rotation.y = body.get_gun_yaw()  # The model's gun turns left or right exactly as far as the logic gun
	gun_pitch_model.rotation.x = -body.get_gun_pitch()  # Up and down is reversed: the whole model is turned 180 degrees around Y (so the nose faces -Z), so its X axis points the opposite way to the body's X axis
	_flash_left -= delta  # We take this frame off the muzzle flash's remaining time
	_flash.visible = _flash_left > 0.0  # It stays lit while time remains, and is hidden when none is left
	_tracer_left -= delta  # We also take this frame off the tracer's remaining time
	_tracer.visible = _tracer_left > 0.0  # Same as above


# ============================================================
# Functions
# ============================================================
## Each time the body fires a shot it emits shot_fired, and Godot calls this: light the muzzle flash at the muzzle, play a gunshot sound, and draw a tracer from the muzzle to where the bullet stopped.
func _on_shot_fired(from: Vector3, to: Vector3, _hit_character: bool) -> void:
	_flash.global_position = from  # We put the muzzle flash at the muzzle
	_flash_left = flash_seconds  # We start the timer; _process() hides it when the time is up
	_flash.visible = true  # It lights at once
	_play_gunshot.call_deferred(from)  # Then we schedule the gunshot sound: instead of playing it right here, Godot calls _play_gunshot() after this physics step is done, so the cost of playing it is not counted in the brain's frame (brief 4.4)
	var length := from.distance_to(to)  # How long the tracer must be
	if length < 0.001:  # If the bullet touched something as soon as it left the muzzle,
		return  # no tracer is needed, only the muzzle flash and the gunshot sound
	var direction := (to - from) / length  # The tracer's direction
	var up := Vector3.UP if absf(direction.dot(Vector3.UP)) < 0.99 else Vector3.RIGHT  # Placing the bar needs an "up" direction; when the shot goes straight up or down we use "right" instead
	var tracer_basis := Basis.looking_at(direction, up) * Basis.from_scale(Vector3(1.0, 1.0, length))  # We lay the bar's long side (Z) along the shot, then stretch it to the distance
	_tracer.global_transform = Transform3D(tracer_basis, (from + to) * 0.5)  # The bar's centre goes halfway between the muzzle and the hit point
	_tracer_left = tracer_seconds  # We start the timer
	_tracer.visible = true  # It is drawn at once


## After _on_shot_fired() schedules it, Godot calls this when this physics step is done: play a gunshot sound at the muzzle position of that shot.
## Starting to play a sound needs decoding to be prepared, which costs more than lighting the muzzle flash (measured: about 0.35 ms each time), so we move it out of the brain's frame.
func _play_gunshot(at: Vector3) -> void:
	_gunshot.global_position = at  # We put the gunshot sound at the muzzle of that shot, so to the player it sounds as if it comes from the drone
	_gunshot.play()  # We play it once; if the last sound has not finished, it is not cut off but overlaps (the three-round burst rhythm is the rhythm at which the body emits the signal)
