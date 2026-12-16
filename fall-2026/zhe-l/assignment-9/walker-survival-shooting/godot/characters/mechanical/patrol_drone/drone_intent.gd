# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name DroneIntent  # Global class name: the patrol drone's intent
extends RefCounted  # Reference-counted object: freed automatically when nothing uses it any more, no manual free() needed
## The patrol drone's "intent": what the drone wants to do this frame (code rules 6 and 7a).
## It holds only data, no logic. The drone's brain fills it in and hands it to the drone body's apply_intent() to carry out.
## It does not use the humanoid CharacterIntent: the drone does not jump, run or hold a tablet, and it "flies toward a point in the world" instead of "walking relative to where it looks".

# ============================================================
# Member variables: the contents of the intent
# ============================================================
var move := Vector3.ZERO  # Where it wants to fly: a horizontal direction in the world (y is not used), length 0 = stop, 1 = full speed; the body turns it into a velocity
var look_yaw := 0.0  # The facing the body wants to turn to (radians, around Y); the lens follows the body, so this is "where it wants to look". The body turns there slowly at 90 degrees per second
var aim := false  # Whether it wants to aim with the gun: when true the gun turns to face the centre of aim_points; when false the gun slowly returns to centre (toward the front of the nose)
var aim_points: Array[Vector3] = []  # The body parts it wants to hit (world coordinates), number 0 is the head; the gun aims at their average position, and each shot then picks one body part from them
var fire := false  # Whether it wants to fire: when true the body fires in the three-round burst rhythm, starting a burst only once the gun is aimed; when false it stops firing and the rhythm is reset
