# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name DroneGunData  # Global class name: the definition of one kind of drone's gun
extends Resource  # A data file: numbers filled in in the Inspector, saved as .tres
## The definition of the gun under one kind of drone's belly (code rule 1: design values such as the fire rate live in data files, not hard-coded).
## The weapon sheet of the item ID spreadsheet (my Chinese .xlsx, not in this repository) has no enemy guns yet, so for now the values are written by hand in patrol_drone_gun.tres.

# ============================================================
# Exported variables (@export): set in the Inspector
# ============================================================
@export_group("Turning")
@export var turn_speed_degrees: float = 180.0  # The most degrees the gun turns per second (decided by the user on 2026-12-14: twice as fast as the body)
@export var yaw_limit_degrees: float = 40.0  # The most degrees the gun turns to the left or right relative to the body (decided by the user: ±40, the same as the suspicion zone)
@export var pitch_limit_degrees: float = 30.0  # The most degrees the gun turns up or down relative to the body (decided by the user: ±30, the same as the suspicion zone)
@export var aim_tolerance_degrees: float = 1.0  # When the muzzle direction is less than this many degrees off the target, it counts as "aimed" and a three-round burst may start (decided by the user)
@export_group("Rhythm")
@export var shots_per_burst: int = 3  # How many shots in a burst (decided by the user on 2026-12-13: a three-round burst)
@export var shot_interval_seconds: float = 0.1  # How many seconds between two shots within a burst (decided by the user)
@export var burst_pause_seconds: float = 1.0  # How many seconds of pause between the end of a burst and the first shot of the next (decided by the user)
@export_group("Bullets")
@export var shot_range: float = 100.0  # The farthest a bullet flies, in metres; when it hits nothing, the tracer is drawn to here. Temporary value, not decided yet
@export var spread: ShotSpreadData  # How inaccurate it is (shot_spread_data.gd)
@export_group("")
