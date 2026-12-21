# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name HumanHealthData  # Global class name: the most health each part of a humanoid body can have
extends Resource  # A data file: fill in the numbers in the inspector, save as .tres
## The maximum health of each part of a humanoid body (code rule 1: design numbers live in data files). The health component HumanHealth uses it to fill health at the start.
## The numbers are the protagonist values decided by the user on 2026-12-17 (filled in from examples for now, to be confirmed). The left and right sides use the same number.
## Later, when human enemies need different numbers, we make another .tres for them and do not change this script.


# ============================================================
# Exported variables (@export): set in the inspector
# ============================================================
@export var head_max_hp: float = 35.0  # Head (the user decided: 35)
@export var chest_max_hp: float = 85.0  # Chest (the user decided: 85)
@export var abdomen_max_hp: float = 70.0  # Abdomen (the user decided: 70)
@export var upper_arm_max_hp: float = 60.0  # One for each of the left and right upper arms (the user decided: 60)
@export var forearm_max_hp: float = 50.0  # One for each of the left and right forearms (the user decided: 50)
@export var thigh_max_hp: float = 70.0  # One for each of the left and right thighs (the user decided: 70)
@export var calf_max_hp: float = 60.0  # One for each of the left and right calves (the user decided: 60)


# ============================================================
# Feature functions
# ============================================================
## The health component (_ready() and get_max_hp() in human_health.gd) calls this: look up how much health a part can have at most.
func get_max_hp(part: HumanHealth.Part) -> float:
	match part:  # We look at which part is being asked about:
		HumanHealth.Part.HEAD:  # If it is the head,
			return head_max_hp  # we hand back the head's maximum health
		HumanHealth.Part.CHEST:  # If it is the chest,
			return chest_max_hp  # we hand back the chest's maximum health
		HumanHealth.Part.ABDOMEN:  # If it is the abdomen,
			return abdomen_max_hp  # we hand back the abdomen's maximum health
		HumanHealth.Part.UPPER_ARM_L, HumanHealth.Part.UPPER_ARM_R:  # If it is the left or right upper arm,
			return upper_arm_max_hp  # both sides get the upper arm's number
		HumanHealth.Part.FOREARM_L, HumanHealth.Part.FOREARM_R:  # If it is the left or right forearm,
			return forearm_max_hp  # both sides get the forearm's number
		HumanHealth.Part.THIGH_L, HumanHealth.Part.THIGH_R:  # If it is the left or right thigh,
			return thigh_max_hp  # both sides get the thigh's number
		_:  # In all other cases, only the left and right calves are left,
			return calf_max_hp  # we hand back the calf's number
