# ============================================================
# Class declaration: what it extends, what the whole script does
# ============================================================
extends SkeletonModifier3D  # Skeleton modifier: every frame Godot first lets the AnimationTree pose the bones, then calls it, and it changes the animation result a little more
## In first person it shrinks its own head away: the first-person camera sits right by the head, and without shrinking, the hair and face would block the whole frame.
## It only works while active is true; set_visual_visible() in humanoid.gd switches it on and off (on when the camera moves into the head).
## It only changes what is drawn on this machine: in co-op, another machine draws you over there, and there the head is whole (presentation is not synced, rule 5).

# ============================================================
# Exported variables (@export): which bone to shrink, and how small
# ============================================================
@export var head_bone: StringName = &"head.x"  # The bone to shrink: the head bone, which the hair and face vertices are bound to
@export var hidden_scale: float = 0.001  # How small to shrink it: not 0, because at scale 0 the bone's matrix cannot be inverted and the calculation goes wrong

# ============================================================
# Engine callbacks: functions Godot calls automatically at set times (GDScript has no main; these act as the entry points)
# ============================================================
## Godot calls this automatically every frame after the animation has posed the bones (only while active is true): we shrink the head bone on top of the animation result.
## Next frame the AnimationTree puts the head back to how it is in the animation, so we have to shrink it again every frame.
func _process_modification_with_delta(_delta: float) -> void:
	var skeleton := get_skeleton()  # First we find the skeleton we belong to
	if skeleton == null:  # If there is no skeleton,
		return  # we do nothing
	var bone := skeleton.find_bone(head_bone)  # Then we find the head bone's index by its name
	if bone < 0:  # If this model has no such bone,
		return  # we do nothing either
	skeleton.set_bone_pose_scale(bone, Vector3.ONE * hidden_scale)  # Finally we shrink the head bone to hidden_scale; the hair and face bound to it shrink with it into a tiny invisible point
