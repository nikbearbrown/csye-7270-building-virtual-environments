class_name PlayerInRange
extends BTCondition
## Exercise 3: the attack branch's condition, "Player in range and visible?". BTCondition.tick() answers SUCCESS when
## in_range() returns true, FAILURE when it returns false.
## True when the player is within Boss.LUNGE_RANGE (160 px) of the boss AND the boss can see them: a ray from the
## boss's eye to the player's centre that hits nothing on Boss.SIGHT_MASK (the rock).
## It only reads: the blackboard's facts (Boss._sense(): player_distance, eye, player_centre, space) and a ray query.
## It never changes the boss, the player or the level.


func _init() -> void:
	super("Player in range and visible?")
	test = in_range


func in_range(bb: Blackboard) -> bool:
	if bb.facts[&"player_distance"] > Boss.LUNGE_RANGE:
		return false
	var space: PhysicsDirectSpaceState2D = bb.facts[&"space"]
	var ray := PhysicsRayQueryParameters2D.create(bb.facts[&"eye"], bb.facts[&"player_centre"], Boss.SIGHT_MASK)
	return space.intersect_ray(ray).is_empty()
