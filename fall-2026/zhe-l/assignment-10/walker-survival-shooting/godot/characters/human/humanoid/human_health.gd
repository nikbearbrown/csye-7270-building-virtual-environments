# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name HumanHealth  # Global class name: the health component of a humanoid body
extends Node  # It only handles numbers and needs no position, so it is a plain node
## The health component of a humanoid body (architecture rule 7a: health is a small component attached to the body). The protagonist uses it, and later human enemies use the same body and the same component.
## The rules decided by the user on 2026-12-17:
##   1. 11 parts, each with its own health (the maximum health is in the HumanHealthData data file).
##   2. When the head's or chest's health reaches 0, the person dies.
##   3. When a part that is already 0 is hit again, the whole hit is passed to the neighbouring part: forearm -> upper arm -> chest, calf -> thigh -> abdomen -> chest.
##   4. When a hit's damage is more than the part has left, the extra is void and is not passed elsewhere.
##   5. There is no total health.
## Health can be changed only through apply_damage() (architecture rule 4); after the change a signal is sent, which the UI, sound and later injury effects listen to (rules 3, 5).
## Bleeding (the user, 2026-12-18: drag a bandage onto a part to stop the bleeding): whether each part bleeds is a state, changed only through start_bleeding() / treat().
## When bleeding starts and how much health bleeding takes per second are not decided yet (to be filled in, see game-map/health.md); for now only debug keys and tests make a part bleed, and bleeding does not take health yet.


# ============================================================
# Constants
# ============================================================
## The list of the 11 parts, defined only once in the whole game; hit boxes use it to say "which part am I".
enum Part {
	HEAD,  # Head
	CHEST,  # Chest
	ABDOMEN,  # Abdomen
	UPPER_ARM_L,  # Left upper arm
	UPPER_ARM_R,  # Right upper arm
	FOREARM_L,  # Left forearm
	FOREARM_R,  # Right forearm
	THIGH_L,  # Left thigh
	THIGH_R,  # Right thigh
	CALF_L,  # Left calf
	CALF_R,  # Right calf
}

## Who gets the damage when a part that is 0 is hit again (rule 3). The head and chest are not in the table: when they reach 0 the person is dead and cannot be hit again.
const SPILL_TO := {
	Part.FOREARM_L: Part.UPPER_ARM_L,  # The left forearm is empty, pass to the left upper arm
	Part.FOREARM_R: Part.UPPER_ARM_R,  # The right forearm is empty, pass to the right upper arm
	Part.UPPER_ARM_L: Part.CHEST,  # The left upper arm is empty, pass to the chest
	Part.UPPER_ARM_R: Part.CHEST,  # The right upper arm is empty, pass to the chest
	Part.CALF_L: Part.THIGH_L,  # The left calf is empty, pass to the left thigh
	Part.CALF_R: Part.THIGH_R,  # The right calf is empty, pass to the right thigh
	Part.THIGH_L: Part.ABDOMEN,  # The left thigh is empty, pass to the abdomen
	Part.THIGH_R: Part.ABDOMEN,  # The right thigh is empty, pass to the abdomen
	Part.ABDOMEN: Part.CHEST,  # The abdomen is empty, pass to the chest
}

const DEATH_PARTS := [Part.HEAD, Part.CHEST]  # When the health of these parts reaches 0, the person dies (rule 2)
## The reasons a medical item cannot be used. can_treat() and treat() return one of them; the backpack screen shows a hint by it
const TREAT_OK := &""  # It can be used
const NOT_MEDICAL := &"not_medical"  # This thing is not a medical item, or it is a medical effect we do not recognise yet
const NOT_BLEEDING := &"not_bleeding"  # A bleeding-stopping item used on a part that is not bleeding
const ALREADY_DEAD := &"already_dead"  # The person is already dead


# ============================================================
# Signals
# ============================================================
signal part_damaged(part: Part, amount: float)  # Sent after a part has really lost health: part is the part that really lost health (the one after passing on), amount is how much it really lost (the void extra is not counted)
signal part_emptied(part: Part)  # Sent once at the moment a part's health has just dropped to 0; later effects such as "an empty arm makes the gun shake, an empty leg cannot run" connect from here
signal died  # Sent once at the moment the head or chest reaches 0 and the person has just died
signal bleeding_changed(part: Part, bleeding: bool)  # Sent after a part starts bleeding or the bleeding stops; the backpack screen's health page re-reads through the data entry, so it is fine not to listen to it


# ============================================================
# Exported variables (@export): set in the inspector
# ============================================================
@export var data: HumanHealthData  # The maximum health of each part; at the start we fill every part's health up to the number here


# ============================================================
# Member variables
# ============================================================
var _hp: Dictionary[Part, float] = {}  # How much health each part has left now; this is this person's state, and only apply_damage() lowers it
var _dead := false  # Whether this person is dead; after death apply_damage() does nothing
var _bleeding: Dictionary[Part, bool] = {}  # Which parts are bleeding; if not in it, the part is not bleeding. Only start_bleeding() and treat() change it


# ============================================================
# Engine callbacks: functions Godot calls automatically at fixed moments (entry points)
# ============================================================
## Godot calls this once when this node has entered the scene tree and is ready. Here we fill every part's health up.
func _ready() -> void:
	for part: Part in Part.values():  # We look one by one at the 11 parts
		_hp[part] = data.get_max_hp(part)  # Set this part's health to the maximum health in the data file


# ============================================================
# Feature functions
# ============================================================
## After a bullet hits a hit box, the shooter calls this (ShotHit.deliver()): make the part hit_part take amount points of damage.
## This is the only entry that changes health; here, by the rules, we decide which part really loses health, how much, and whether the person died, and then send signals.
func apply_damage(hit_part: Part, amount: float) -> void:
	if _dead or amount <= 0.0:  # If the person is already dead, or this hit has no damage at all,
		return  # we do nothing
	var part := _find_part_to_hurt(hit_part)  # First we see which part this hit really lands on: if the part hit is empty, it passes to the neighbouring part
	var taken := minf(amount, _hp[part])  # Then we work out how much health is really lost: at most down to 0, and the extra is void (rule 4)
	_hp[part] -= taken  # Subtract it from this part's health; this is the only line in all of health that changes health
	part_damaged.emit(part, taken)  # Tell the listeners: this part lost this much health
	if _hp[part] > 0.0:  # If this part still has health,
		return  # it ends here
	part_emptied.emit(part)  # In all other cases, this part has just become empty, and we tell the listeners
	if part in DEATH_PARTS:  # If what became empty is the head or chest,
		_dead = true  # we record that this person is dead; later hits no longer count
		died.emit()  # Tell the listeners: the person is dead


## The UI, tests and later injury effects call this to ask how much health a part has left now. Read-only, it changes nothing.
func get_hp(part: Part) -> float:
	return _hp[part]  # Hand out this part's health now


## The UI and tests call this to ask how much health a part can have at most. Read-only.
func get_max_hp(part: Part) -> float:
	return data.get_max_hp(part)  # The maximum health is in the data file, so we look it up there


## Fixed function that changes state (rule 4): make part start bleeding. For now only the debug key (debug/health/bleed_debug_key.gd) and tests call it;
## later, once it is decided when a gunshot or a fall causes bleeding, the shooter or the injury rules will call it (to be filled in). If the person is dead, or it is already bleeding, it does nothing.
func start_bleeding(part: Part) -> void:
	if _dead or is_bleeding(part):  # If the person is already dead, or this part is already bleeding,
		return  # we do nothing
	_bleeding[part] = true  # In all other cases, we record that this part is bleeding; after that the health page writes "bleeding" on this part
	bleeding_changed.emit(part, true)  # Tell the listeners: this part has started bleeding


## The UI and tests call this to ask whether a part is bleeding. Read-only.
func is_bleeding(part: Part) -> bool:
	return _bleeding.has(part)  # If it is in the list, it is bleeding


## Query point (rule 3): when the backpack screen drags a medical item onto some part of the health page, the data entry first calls this to ask "is it OK to use the medical effect effect on part".
## It only answers and changes nothing. For now it only knows "stop bleeding": it can be used only if the part is bleeding.
func can_treat(effect: StringName, part: Part) -> StringName:
	if _dead:  # If the person is already dead,
		return ALREADY_DEAD  # it cannot be used
	if effect != ItemData.MEDICAL_STOP_BLEEDING:  # If it is not stopping bleeding (not a medical item, or an effect we do not recognise yet),
		return NOT_MEDICAL  # it cannot be used
	if not is_bleeding(part):  # If this part is not bleeding,
		return NOT_BLEEDING  # a bleeding-stopping item would do nothing, so we do not allow it (the item is not wasted)
	return TREAT_OK  # It can be used


## Fixed function that changes state (rule 4): the backpack screen's data entry calls this when the player has dragged a medical item onto a part and that medical item has already been used up.
## It first checks with can_treat(); if not allowed it changes nothing and hands the reason back; if allowed it changes the state by the effect: stop bleeding = this part no longer bleeds.
func treat(effect: StringName, part: Part) -> StringName:
	var reason := can_treat(effect, part)  # We first ask the query point whether it is allowed
	if reason != TREAT_OK:  # If not,
		return reason  # we change nothing and hand the reason back
	_bleeding.erase(part)  # In all other cases (for now only stopping bleeding), strike this part off the bleeding list
	bleeding_changed.emit(part, false)  # Tell the listeners: this part has stopped bleeding
	return TREAT_OK  # Tell the caller it was used


## Other systems call this to ask whether this person is dead. Read-only.
func is_dead() -> bool:
	return _dead  # Hand out "whether dead"


## Called by apply_damage(): starting from the part that was hit, if it is already 0, we walk toward the middle of the body along the neighbour table until we find a part that still has health. It only calculates and changes nothing.
func _find_part_to_hurt(hit_part: Part) -> Part:
	var part := hit_part  # We start by looking at the part that was hit
	while _hp[part] <= 0.0 and SPILL_TO.has(part):  # If this part is already empty and it has a neighbouring part to pass to,
		part = SPILL_TO[part]  # we switch to its neighbouring part and look again
	return part  # Hand back the part that really loses health; we always stop at the chest, and when the chest is empty the person is already dead
