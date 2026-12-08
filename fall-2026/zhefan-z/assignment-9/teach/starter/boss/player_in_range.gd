class_name PlayerInRange
extends BTCondition
## Exercise 3: write in_range(). The attack branch's condition, "Player in range and visible?": BTCondition.tick()
## answers SUCCESS when in_range() returns true, FAILURE when it returns false.
## It reads the blackboard (distance and line of sight) without changing the game. The facts Boss._sense() writes for
## it: player_distance, eye, player_centre, space (the world's PhysicsDirectSpaceState2D); the numbers it needs are
## Boss.LUNGE_RANGE and Boss.SIGHT_MASK (the rock's layer). Check: tests/ex3_condition.gd.


func _init() -> void:
	super("Player in range and visible?")
	test = in_range


func in_range(_bb: Blackboard) -> bool:
	# Stub: never in range. Replace it.
	return false
