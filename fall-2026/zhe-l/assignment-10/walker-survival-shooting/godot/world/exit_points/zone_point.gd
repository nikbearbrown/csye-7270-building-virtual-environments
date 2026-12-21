# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name ZonePoint  # Global class name: a point where standing inside an area lets us press F
extends Node3D  # It has a position: the body uses this position to check "are we facing it", so it must sit at the innermost part of the area (the far end of the tunnel)
## The half shared by the sortie point (the base tunnel mouth) and the extraction point (behind the exit door of the raid map): the area box and "are we standing inside it". At the sortie point, standing inside and facing the point lets us press F; at the extraction point, staying inside for 10 seconds extracts automatically, with no key press.
## The box is written in local coordinates (zone_center, zone_size) and is placed together with the node; it is not a physics collision, only the check "are we standing inside".
## Subclasses decide what the prompt says and what happens after the press (the extraction point does not register as something we can press F on).


# ============================================================
# Exported variables (@export)
# ============================================================
@export var zone_center: Vector3 = Vector3.ZERO  # The centre of the area box (relative to this node, in metres)
@export var zone_size: Vector3 = Vector3(4.0, 4.0, 4.0)  # The size of the area box (in metres)


# ============================================================
# Engine callbacks
# ============================================================
## Godot calls this once when it is ready: we register as something we can press F on.
func _ready() -> void:
	add_to_group(Humanoid.INTERACTABLE_GROUP)  # When the body presses F it looks in this group


# ============================================================
# Feature functions
# ============================================================
## Called when the body presses F, and every frame when the player brain shows the prompt (a query point): "can this character interact with me?" Only if standing inside the area. Subclasses can add more conditions.
func can_interact(actor: Node3D) -> bool:
	return is_inside(actor.global_position)  # The soles of the feet are inside the area box


## can_interact() and the tests call this function: is a position in the world inside the area box?
func is_inside(world_position: Vector3) -> bool:
	var local := to_local(world_position) - zone_center  # Turn it into a position relative to the box centre
	var half := zone_size * 0.5  # Half the size of the box
	return absf(local.x) <= half.x and absf(local.y) <= half.y and absf(local.z) <= half.z  # We are inside if all three directions are within half the size
