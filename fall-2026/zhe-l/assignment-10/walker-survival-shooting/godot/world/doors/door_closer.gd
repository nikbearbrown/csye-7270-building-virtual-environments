# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
extends Node3D  # Attached to the DoorCloser node of the door scene (right in front of the doorway); it has a position, and the body works out distance from it
## The door-closing point in front of the door (wanted by the user on 2026-12-18): when the door is open and a character walks up to it, the screen says "F: Close door", and pressing F closes the door and locks it again.
## Like the light switch, it joins the interactables group; when the body presses F it asks it can_interact(), then calls interact().
## While the door is locked it cannot be interacted with; then F belongs to the lock (looking at the lock panel). The two each do their own job, and the player brain only opens the panel when the thing being interacted with is the lock, so closing the door never opens the panel.
## Whether the door is open is remembered only by the lock (KeypadLock's is_open()); here we only ask the lock to close(), and keep no door state ourselves.

# ============================================================
# Constants: values defined once that never change
# ============================================================
const INTERACT_PROMPT := "UI_INTERACT_CLOSE_DOOR"  # The action written on the interaction prompt (a translation key, "Close door" in English, see localization/ui_text.csv)

# ============================================================
# Exported variables (@export): things wired up in the inspector
# ============================================================
@export var lock: KeypadLock  # The lock on this door; we ask it whether the door is open, and ask it to close the door

# ============================================================
# Node references (@onready): child nodes in the scene we will use
# ============================================================
@onready var _interact_area: Area3D = $InteractArea  # An area in front of the door: a character body inside it, with the door open, can press F to close

# ============================================================
# Engine callbacks: Godot calls these automatically at certain moments
# ============================================================
## Called once by Godot after the door-closing point enters the scene tree. We register it as "something we can interact with", so the body can find it when pressing F and the brain can find it when looking for an interaction prompt.
func _ready() -> void:
	add_to_group(Humanoid.INTERACTABLE_GROUP)  # Join the group the body uses to find interaction targets

# ============================================================
# Feature functions
# ============================================================
## Called when the body presses F, and every physics frame when the player brain looks for an interaction prompt, to ask "can I interact with you?" (a query point).
## Only if the door is open and the character's body is inside the area in front of the door. It only answers, and changes nothing.
func can_interact(actor: Node3D) -> bool:
	return lock.is_open() and _interact_area.overlaps_body(actor)  # While the door is locked we cannot close it (F then looks at the lock panel); if it is open, the body must be inside the area


## Called after the body has confirmed it can interact and this closing point is the nearest one: we ask the lock to close the door.
func interact(_actor: Node3D) -> void:
	lock.close()  # Whether the door is open, and whether the lock locks after closing, are decided by the lock itself (the fixed entry for changing lock state)


## Called every physics frame by the player brain (when the closing point is the nearest interactable nearby): hands back the action written on the interaction prompt, and the brain builds "F: Close door".
func get_interact_prompt(_actor: Node3D) -> String:  # actor is the character walking up; unused here (things on the ground use it to check whether they fit)
	return INTERACT_PROMPT  # Hand back the translation key; the brain uses tr() to turn it into the player's current language
