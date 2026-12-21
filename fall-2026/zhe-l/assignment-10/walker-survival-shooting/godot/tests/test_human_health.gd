# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
extends SceneTree  # Extends SceneTree: we run it directly with --script, no scene needed
## Headless test for health and hitboxes (rules decided by the user on 2026-12-17, see game-map/health.md).
## Part one tests only the rules: we make a health component on its own, call apply_damage() directly, and check the hp, signals, spilling damage over, wasted damage and death.
## Part two tests the real body: it loads humanoid.tscn (the player character's body, which player.tscn inherits), uses ShotHit to cast a ray at every hitbox,
##   and checks that the bullet passes through the walking capsule, lands on the right part, that a wall can stop it, and that the drone's sight rays do not touch the hitboxes.
## Run: ./scripts/run-test.sh test_human_health.gd 60
## What it cannot prove: whether the hitbox sizes fit the model well (that needs eyes); the drone's bullets are not connected to ShotHit yet (user, 2026-12-17: leave the drone alone for now).


# ============================================================
# Constants
# ============================================================
const HUMANOID_SCENE := "res://characters/human/humanoid/humanoid.tscn"  # The player character's body; the hitboxes and the health component are both inside it
const HEALTH_DATA := "res://characters/human/humanoid/human_health_data.tres"  # The maximum hp of each of the player character's parts
const HITBOX_COUNT := 15  # The boxes of the 11 parts, plus the left and right hands (counted as forearm) and the left and right feet (counted as calf)
const SHOOT_DISTANCE := 3.0  # How far from the hitbox the ray is cast from, in metres
const SETTLE_FRAMES := 10  # How many physics frames we wait after putting the body into the scene, so the animation pose and the hitbox positions are both up to date
const EPS := 0.0001  # How close two hp values must be to count as equal


# ============================================================
# Member variables
# ============================================================
var _failures := 0  # How many checks failed; at the end we turn it into the exit code
var _passes := 0  # How many checks passed; we print it in the summary
var _heard: Array = []  # The signals the health component sent, written down one by one in order


# ============================================================
# Engine callbacks: functions Godot calls automatically at set times (entry points)
# ============================================================
## Godot calls this once when the script starts as the SceneTree. We start the whole test from here.
func _initialize() -> void:
	_run()


# ============================================================
# Feature functions: the parts of the test
# ============================================================
## _initialize() calls this: first tests the rules, then the real body, and finally prints the summary and quits according to the result.
func _run() -> void:
	await process_frame  # First we wait one frame: during _initialize() the scene tree has not started running, so nodes put in at that moment do not call _ready() at once
	_test_rules()  # Part one: only the rules
	_test_bleeding()  # Part one, second half: bleeding and stopping the bleeding (user, 2026-12-18: drag a bandage onto a part to stop the bleeding)
	await _test_body()  # Part two: the real body and the rays
	print("test_human_health: %d PASS, %d FAIL" % [_passes, _failures])  # Print the summary; run-test.sh and people both read this line
	quit(1 if _failures > 0 else 0)  # If anything failed we quit with exit code 1


## _run() calls this: every rule is tested with a new health component, so they do not affect each other.
func _test_rules() -> void:
	var data := load(HEALTH_DATA) as HumanHealthData  # Load the player character's maximum hp
	var h := _new_health(data)  # A person at full hp
	var all_full := true  # We first assume every part is full
	for part: HumanHealth.Part in HumanHealth.Part.values():  # We look at the 11 parts one by one
		all_full = all_full and absf(h.get_hp(part) - data.get_max_hp(part)) < EPS  # If one is not full, we record it as not full
	_check("start: all 11 parts are at max hp", all_full)
	_check("data: head 35, chest 85, abdomen 70, upper arm 60, forearm 50, thigh 70, calf 60",
		data.head_max_hp == 35.0 and data.chest_max_hp == 85.0 and data.abdomen_max_hp == 70.0 and data.upper_arm_max_hp == 60.0
		and data.forearm_max_hp == 50.0 and data.thigh_max_hp == 70.0 and data.calf_max_hp == 60.0)

	_heard.clear()  # From here on we record signals
	h.apply_damage(HumanHealth.Part.FOREARM_L, 20.0)  # The left forearm takes 20
	_check("hit: left forearm 50 - 20 = 30 (got %.1f)" % h.get_hp(HumanHealth.Part.FOREARM_L), _near(h.get_hp(HumanHealth.Part.FOREARM_L), 30.0))
	_check("hit: one part_damaged(FOREARM_L, 20) (heard %s)" % [_heard], _heard == [["damaged", HumanHealth.Part.FOREARM_L, 20.0]])

	_heard.clear()
	h.apply_damage(HumanHealth.Part.FOREARM_L, 45.0)  # The left forearm has only 30 left and takes another 45: the extra 15 is wasted
	_check("overflow: left forearm goes to 0 (got %.1f)" % h.get_hp(HumanHealth.Part.FOREARM_L), _near(h.get_hp(HumanHealth.Part.FOREARM_L), 0.0))
	_check("overflow: the extra 15 is wasted, left upper arm still 60 (got %.1f)" % h.get_hp(HumanHealth.Part.UPPER_ARM_L), _near(h.get_hp(HumanHealth.Part.UPPER_ARM_L), 60.0))
	_check("overflow: part_damaged(FOREARM_L, 30) then part_emptied(FOREARM_L) (heard %s)" % [_heard],
		_heard == [["damaged", HumanHealth.Part.FOREARM_L, 30.0], ["emptied", HumanHealth.Part.FOREARM_L]])

	_heard.clear()
	h.apply_damage(HumanHealth.Part.FOREARM_L, 10.0)  # The left forearm is already 0, so this hit passes to the left upper arm
	_check("spill: hit on empty left forearm goes to left upper arm 60 - 10 = 50 (got %.1f)" % h.get_hp(HumanHealth.Part.UPPER_ARM_L), _near(h.get_hp(HumanHealth.Part.UPPER_ARM_L), 50.0))
	_check("spill: the signal names the part that really lost hp (heard %s)" % [_heard], _heard == [["damaged", HumanHealth.Part.UPPER_ARM_L, 10.0]])

	h.apply_damage(HumanHealth.Part.UPPER_ARM_L, 50.0)  # Empty the left upper arm too
	h.apply_damage(HumanHealth.Part.FOREARM_L, 10.0)  # Hit the left forearm again: forearm empty, upper arm empty, so it passes to the chest
	_check("spill chain: forearm -> upper arm -> chest, chest 85 - 10 = 75 (got %.1f)" % h.get_hp(HumanHealth.Part.CHEST), _near(h.get_hp(HumanHealth.Part.CHEST), 75.0))

	var legs := _new_health(data)  # A new person at full hp, to test the leg line
	legs.apply_damage(HumanHealth.Part.CALF_R, 5.0)  # The right calf still has hp, so the hit lands on the right calf
	_check("legs: right calf takes its own hit 60 - 5 = 55 (got %.1f)" % legs.get_hp(HumanHealth.Part.CALF_R), _near(legs.get_hp(HumanHealth.Part.CALF_R), 55.0))
	legs.apply_damage(HumanHealth.Part.CALF_R, 55.0)  # Empty the right calf
	legs.apply_damage(HumanHealth.Part.CALF_R, 7.0)  # Hit the right calf again: it passes to the right thigh
	_check("legs: empty right calf -> right thigh 70 - 7 = 63 (got %.1f)" % legs.get_hp(HumanHealth.Part.THIGH_R), _near(legs.get_hp(HumanHealth.Part.THIGH_R), 63.0))
	legs.apply_damage(HumanHealth.Part.THIGH_R, 63.0)  # Empty the right thigh
	legs.apply_damage(HumanHealth.Part.CALF_R, 9.0)  # Hit the right calf again: calf empty, thigh empty, so it passes to the abdomen
	_check("legs: calf -> thigh -> abdomen 70 - 9 = 61 (got %.1f)" % legs.get_hp(HumanHealth.Part.ABDOMEN), _near(legs.get_hp(HumanHealth.Part.ABDOMEN), 61.0))
	legs.apply_damage(HumanHealth.Part.ABDOMEN, 61.0)  # Empty the abdomen: the abdomen at 0 is not death
	_check("abdomen at 0 is not death", not legs.is_dead())
	legs.apply_damage(HumanHealth.Part.CALF_R, 4.0)  # Hit the right calf again: it passes all the way to the chest
	_check("legs: calf -> thigh -> abdomen -> chest 85 - 4 = 81 (got %.1f)" % legs.get_hp(HumanHealth.Part.CHEST), _near(legs.get_hp(HumanHealth.Part.CHEST), 81.0))
	_check("other side untouched: left calf still 60 (got %.1f)" % legs.get_hp(HumanHealth.Part.CALF_L), _near(legs.get_hp(HumanHealth.Part.CALF_L), 60.0))

	var head := _new_health(data)  # A new person at full hp, to test the head
	_heard.clear()
	head.apply_damage(HumanHealth.Part.HEAD, 50.0)  # The head has only 35, so this hit empties it
	_check("head at 0 is death", head.is_dead())
	_check("head: damaged(HEAD, 35), emptied(HEAD), died, in that order (heard %s)" % [_heard],
		_heard == [["damaged", HumanHealth.Part.HEAD, 35.0], ["emptied", HumanHealth.Part.HEAD], ["died"]])
	_heard.clear()
	head.apply_damage(HumanHealth.Part.CHEST, 10.0)  # Hit after he is dead
	_check("dead: later hits change nothing (chest %.1f, heard %s)" % [head.get_hp(HumanHealth.Part.CHEST), _heard], _near(head.get_hp(HumanHealth.Part.CHEST), 85.0) and _heard.is_empty())

	var chest := _new_health(data)  # A new person at full hp, to test the chest
	chest.apply_damage(HumanHealth.Part.CHEST, 84.0)  # The chest has 1 left
	_check("chest at 1 is not death", not chest.is_dead())
	chest.apply_damage(HumanHealth.Part.CHEST, 1.0)  # The chest goes to 0
	_check("chest at 0 is death", chest.is_dead())

	var zero := _new_health(data)  # A new person at full hp, to test a hit with no damage
	_heard.clear()
	zero.apply_damage(HumanHealth.Part.HEAD, 0.0)  # The damage is 0
	zero.apply_damage(HumanHealth.Part.HEAD, -5.0)  # The damage is negative
	_check("zero or negative damage does nothing (head %.1f, heard %s)" % [zero.get_hp(HumanHealth.Part.HEAD), _heard], _near(zero.get_hp(HumanHealth.Part.HEAD), 35.0) and _heard.is_empty())


## _run() calls this: bleeding is a state of each part; stopping the bleeding works only on a bleeding part, an item that does not stop bleeding does not work, and it does not work on a dead person.
func _test_bleeding() -> void:
	var data := load(HEALTH_DATA) as HumanHealthData  # The player character's maximum hp
	var h := _new_health(data)  # A new person at full hp
	var changes: Array = []  # Write down what bleeding_changed sent
	h.bleeding_changed.connect(func(part, bleeding): changes.append([part, bleeding]))
	_check("bleeding: nobody bleeds at start", not h.is_bleeding(HumanHealth.Part.FOREARM_L))
	h.start_bleeding(HumanHealth.Part.FOREARM_L)  # The left forearm starts bleeding
	h.start_bleeding(HumanHealth.Part.FOREARM_L)  # Once more does not count
	_check("bleeding: start_bleeding marks the part, once", h.is_bleeding(HumanHealth.Part.FOREARM_L) and changes == [[HumanHealth.Part.FOREARM_L, true]])
	_check("bleeding: hp does not drop yet (rate not decided)", _near(h.get_hp(HumanHealth.Part.FOREARM_L), 50.0))
	_check("treat: stop_bleeding on a part that is not bleeding -> not_bleeding", h.can_treat(ItemData.MEDICAL_STOP_BLEEDING, HumanHealth.Part.CHEST) == HumanHealth.NOT_BLEEDING)
	_check("treat: no medical effect -> not_medical", h.can_treat(&"", HumanHealth.Part.FOREARM_L) == HumanHealth.NOT_MEDICAL)
	_check("treat: stop_bleeding on the bleeding forearm -> ok", h.treat(ItemData.MEDICAL_STOP_BLEEDING, HumanHealth.Part.FOREARM_L) == HumanHealth.TREAT_OK)
	_check("treat: forearm no longer bleeds, signal said so", not h.is_bleeding(HumanHealth.Part.FOREARM_L) and changes.back() == [HumanHealth.Part.FOREARM_L, false])
	h.start_bleeding(HumanHealth.Part.CALF_R)  # The right calf bleeds
	h.apply_damage(HumanHealth.Part.HEAD, 35.0)  # Then the person dies
	_check("treat: dead -> already_dead", h.can_treat(ItemData.MEDICAL_STOP_BLEEDING, HumanHealth.Part.CALF_R) == HumanHealth.ALREADY_DEAD)
	h.start_bleeding(HumanHealth.Part.THIGH_L)  # After death, bleeding does not start any more
	_check("bleeding: a dead body does not start bleeding", not h.is_bleeding(HumanHealth.Part.THIGH_L))


## _run() calls this: puts the player character's body into a small scene with a floor, checks the hitboxes, and then shoots rays at it.
func _test_body() -> void:
	var world := Node3D.new()  # A small world for the test
	root.add_child(world)
	world.add_child(_make_box("Floor", Vector3(0, -0.5, 0), Vector3(10, 1, 10)))  # A floor, its top surface at y = 0
	var body := load(HUMANOID_SCENE).instantiate() as Humanoid  # The player character's body
	world.add_child(body)  # Put it into the small world; it stands at the origin, face toward -Z
	for i in SETTLE_FRAMES:  # Wait a few physics frames, so the animation and the hitbox positions are updated into the physics world
		await physics_frame
	var health := body.get_node("Health") as HumanHealth  # This body's health component
	_check("body: has a Health node with data", health != null and health.data != null)
	_check("body: walking capsule is on layer 2 only and touches world + character bodies (layer %d, mask %d)" % [body.collision_layer, body.collision_mask],
		body.collision_layer == PhysicsLayers.CHARACTER_BODY and body.collision_mask == PhysicsLayers.WORLD | PhysicsLayers.CHARACTER_BODY)

	var hitboxes: Array[Hitbox] = []  # All the hitboxes on the body
	for node in body.find_children("*", "Hitbox", true, false):  # Look for hitboxes in the whole body
		hitboxes.append(node as Hitbox)
	_check("body: %d hitboxes (got %d)" % [HITBOX_COUNT, hitboxes.size()], hitboxes.size() == HITBOX_COUNT)
	var parts_seen := {}  # Which parts the boxes cover altogether
	var setup_ok := true  # We first assume every box is set up right
	for hb in hitboxes:  # We look at them one by one
		parts_seen[hb.part] = true
		var ok := hb.collision_layer == PhysicsLayers.HITBOX and hb.collision_mask == 0 and not hb.monitoring and hb.health == health and hb.get_parent() is BoneAttachment3D
		if not ok:  # If one is set up wrong, we print it
			print("    bad setup: %s (layer %d, mask %d, monitoring %s)" % [hb.name, hb.collision_layer, hb.collision_mask, hb.monitoring])
		setup_ok = setup_ok and ok
	_check("body: every hitbox is on layer 3 only, watches nothing, follows a bone and points at this body's Health", setup_ok)
	_check("body: the hitboxes cover all 11 parts (got %d)" % parts_seen.size(), parts_seen.size() == HumanHealth.Part.size())

	var space := body.get_world_3d().direct_space_state  # The physics world the rays are cast in
	var center := body.global_position + Vector3.UP * 0.9  # The vertical line through the middle of the body passes through this point
	for hb in hitboxes:  # Fire one shot at every box
		var target := hb.global_position  # Where the box centre is now (it follows the animation pose)
		var away := Vector3(target.x - center.x, 0, target.z - center.z)  # The horizontal direction from the middle of the body to this box
		if not (hb.name.contains("Arm") or hb.name.contains("Hand")):  # Except the arms and hands, we shoot from straight ahead (shooting a leg from the side would hit the hanging hand first, which really does block it)
			away = Vector3.FORWARD
		var from := target + away.normalized() * SHOOT_DISTANCE  # The muzzle is 3 metres outside the box
		var hit := ShotHit.cast(space, from, target, [])  # Fire one shot, skipping nothing
		var got: Object = hit.get("collider")  # What the bullet touched first
		_check("shot at %s from %s: lands on that hitbox, not on the walking capsule (got %s)" % [hb.name, from.snapped(Vector3.ONE * 0.01), got.name if got else "nothing"], got == hb)

	var chest_box := body.find_child("Hitbox_Chest", true, false) as Hitbox  # The chest's box
	var chest_from := chest_box.global_position + Vector3.FORWARD * SHOOT_DISTANCE  # 3 metres in front of the chest
	var chest_hit := ShotHit.cast(space, chest_from, chest_box.global_position, [])  # Fire one shot at the chest
	var delivered := ShotHit.deliver(chest_hit, 10.0)  # Deal 10 points of damage
	_check("deliver: hit returns the chest hitbox and chest goes 85 - 10 = 75 (got %.1f)" % health.get_hp(HumanHealth.Part.CHEST), delivered == chest_box and _near(health.get_hp(HumanHealth.Part.CHEST), 75.0))
	_check("deliver: a miss does nothing and returns null", ShotHit.deliver({}, 10.0) == null)

	var sight := PhysicsRayQueryParameters3D.create(chest_from, chest_box.global_position)  # Imitating the sight ray with which the drone looks at the player character
	sight.collision_mask = PhysicsLayers.WORLD | PhysicsLayers.CHARACTER_BODY  # Like drone_sight.gd line 83, it touches only these two layers
	sight.collide_with_areas = false  # Like drone_sight.gd, it does not touch Area3D
	sight.exclude = [body.get_rid()]  # Like the drone, it skips the player character's capsule
	_check("drone sight ray passes the hitboxes (nothing between the eye and the chest)", space.intersect_ray(sight).is_empty())

	var wall := _make_box("Wall", chest_box.global_position + Vector3.FORWARD * 1.0, Vector3(1, 3, 0.1))  # Stand a wall 1 metre in front of the chest
	world.add_child(wall)
	await physics_frame  # Wait one frame, so the wall enters the physics world
	var blocked := ShotHit.cast(space, chest_from, chest_box.global_position, [])  # Shoot at the chest through the wall
	_check("wall: a wall in front stops the bullet before the chest (got %s)" % (blocked.get("collider").name if blocked.has("collider") else "nothing"), blocked.get("collider") == wall)
	world.queue_free()  # Clean up the small world


## _test_rules() calls this: builds a full-hp health component that uses data, connects the functions that record signals, and puts it into the scene tree so _ready() fills the hp.
func _new_health(data: HumanHealthData) -> HumanHealth:
	var h := HumanHealth.new()  # A new health component
	h.data = data  # Use the player character's maximum hp
	h.part_damaged.connect(func(part, amount): _heard.append(["damaged", part, amount]))  # When hp is lost, write one entry
	h.part_emptied.connect(func(part): _heard.append(["emptied", part]))  # When a part is empty, write one entry
	h.died.connect(func(): _heard.append(["died"]))  # When he dies, write one entry
	root.add_child(h)  # Put it into the scene tree, and Godot will call its _ready()
	return h


## _test_body() calls this: builds a block on layer 1 "world" (the floor, the wall).
func _make_box(node_name: String, pos: Vector3, size: Vector3) -> StaticBody3D:
	var box := StaticBody3D.new()  # A solid that does not move, on layer 1 by default
	box.name = node_name
	box.position = pos
	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = size
	shape.shape = box_shape
	box.add_child(shape)
	return box


## Compares whether two hp values are equal (within EPS).
func _near(a: float, b: float) -> bool:
	return absf(a - b) < EPS


## Every check calls this: prints PASS or FAIL, and counts.
func _check(what: String, ok: bool) -> bool:
	print(("  PASS  " if ok else "  FAIL  ") + what)
	if ok:
		_passes += 1
	else:
		_failures += 1
	return ok
