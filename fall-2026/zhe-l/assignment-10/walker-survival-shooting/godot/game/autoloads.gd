# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name Autoloads  # Global class name: used to find the autoloaded modules
extends RefCounted  # We only use its static functions
## Scripts that have a global class name (WorldMap, BaseMap, PlayerController, ...) must not write the autoload names GameFlow and GearService directly:
## when a test is run with --script, Godot first compiles the test script and the classes it uses, the autoload names are not registered yet at that point, and the compile fails (met while writing the Assignment 10 tests).
## So these scripts all get them from here: once the game is running, the autoloaded modules hang under the root of the scene tree, with the same names as registered in project.godot.


# ============================================================
# Feature functions
# ============================================================
## WorldMap, ExtractionPoint and PlayerController call this: it hands back the host, GameFlow.
static func game_flow() -> Node:
	return _root().get_node(^"GameFlow")  # The node under the root that is called GameFlow


## BaseMap and BuildController call this: it hands back the backend, GearService.
static func gear_service() -> Node:
	return _root().get_node(^"GearService")  # The node under the root that is called GearService


## The two functions above call this: the root of the scene tree.
static func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root  # The root of the scene tree the game is running
