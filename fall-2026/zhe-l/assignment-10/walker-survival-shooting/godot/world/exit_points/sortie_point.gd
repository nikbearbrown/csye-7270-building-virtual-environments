# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name SortiePoint  # Global class name: the sortie point in the base
extends ZonePoint  # Standing inside that spot in the tunnel lets us press F
## The SouthLeft tunnel mouth of the base (decided by the user on 2026-12-20): we walk into the tunnel, the prompt says "F: Deploy", and pressing F opens the sortie selection screen.
## Opening that screen is a matter for this machine's display, done by the player brain (_on_body_interacted()); this script does not change game state.


# ============================================================
# Constants
# ============================================================
const PROMPT := "UI_INTERACT_DEPLOY"  # The prompt: "Deploy" (a translation key)


# ============================================================
# Feature functions
# ============================================================
## Called after the body has confirmed it can interact: pressing F does not change game state by itself, the body goes on to emit interacted, and the player brain opens the sortie selection screen.
func interact(_actor: Node3D) -> void:
	pass  # Opening the screen is a matter for this machine's display


## Called when the player brain shows the prompt: hands back "Deploy".
func get_interact_prompt(_actor: Node3D) -> String:
	return PROMPT
