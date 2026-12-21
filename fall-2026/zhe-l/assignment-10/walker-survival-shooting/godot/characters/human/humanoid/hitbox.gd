# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name Hitbox  # Global class name: the hit box of one body part
extends Area3D  # An invisible area: a bullet's ray can touch it, but it does not block anyone or push anyone
## The hit box of one body part (decided by the user on 2026-12-17: which part is hit is worked out from where the bullet lands).
## It is passive: it detects nothing and sends no signals; it only answers two questions: "which part am I" and "whose health do I belong to".
## After a bullet's ray (ShotHit.cast()) touches it, the shooter reads these two answers and then calls the health component's apply_damage().
## It hangs under a BoneAttachment3D, so it moves with the skeleton; in the scene it sits on layer 3 "hitbox", looks at no layer, and monitors nothing.
## Hands and feet have no part of their own: the box on a hand is marked as forearm, the box on a foot is marked as calf (to be confirmed).


# ============================================================
# Exported variables (@export): set in the inspector
# ============================================================
@export var part: HumanHealth.Part = HumanHealth.Part.CHEST  # Which part this box is; when a bullet hits it, the damage is recorded on this part
@export var health: HumanHealth  # Which health component manages this box's health: every box on one person points to that person's Health node
