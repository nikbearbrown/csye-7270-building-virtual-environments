# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name DroneGunData  # Global class name: the definition of one kind of drone's gun
extends Resource  # A data file: fill in the numbers in the inspector, save as .tres
## The definition of the gun on the belly of one kind of drone (code rule 1: design numbers such as fire rate live in data files, not hard-coded).
## The weapons sheet of the spreadsheet (the item ID list .xlsx) has no enemy guns yet, so for now it is written by hand in patrol_drone_gun.tres.

# ============================================================
# Exported variables (@export): set in the inspector
# ============================================================
@export_group("Turning")
@export var turn_speed_degrees: float = 180.0  # The most degrees per second the gun can turn (decided by the user on 2026-12-14: twice as fast as the body)
@export var yaw_limit_degrees: float = 40.0  # The most degrees the gun can turn left and right relative to the body (the user decided: the same ±40 as the suspicion zone)
@export var pitch_limit_degrees: float = 30.0  # The most degrees the gun can turn up and down relative to the body (the user decided: the same ±30 as the suspicion zone)
@export var aim_tolerance_degrees: float = 1.0  # If the muzzle direction is off the target by less than this many degrees, it counts as "aimed" and a three-round burst can start (the user decided)
@export_group("Rhythm")
@export var shots_per_burst: int = 3  # How many rounds in one burst (decided by the user on 2026-12-13: three-round burst)
@export var shot_interval_seconds: float = 0.1  # How many seconds between two rounds in a burst (the user decided)
@export var burst_pause_seconds: float = 1.0  # How many seconds to pause from the end of one burst to the first round of the next (the user decided)
@export_group("Bullet")
@export var shot_range: float = 100.0  # How many metres a bullet flies at most; when nothing is hit, the tracer line is drawn to here. Temporary value, not decided yet
@export var spread: ShotSpreadData  # How inaccurate the shooting is (shot_spread_data.gd)
@export_group("")
