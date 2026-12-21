# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name WorldMap  # Global class name: the root node of one map (the world of one run)
extends Node3D  # Extends Node3D: everything in the map hangs under it
## The root node of a map. After the world is generated (everything in the map has entered the scene tree and is ready), this is where we do the things that are computed "for the whole map together".
## For now it does two things: it gives a number to every lock that Locke can detect, counted separately by lock kind (door lock 01, door lock 02 ... safe 01 ...) (decided by the user on 2026-12-18); then it tells the host GameFlow that the map is ready (Assignment 10: when the map was switched, put the gear back on the main character).
## Later, with randomly generated maps, the numbers are handed out again once all the rooms are placed. Numbers are handed out only on the host; in co-op the clients show what the host shows.

# ============================================================
# Engine callbacks: Godot calls these automatically at specific moments
# ============================================================
## Godot calls this once after the map enters the scene tree. Godot always makes the children ready first and the parent last,
## so by the time it is the map root's turn, every lock in the map is ready: this moment is "the world is generated".
func _ready() -> void:
	_number_locks()  # The world is generated, so we give numbers to the locks in the map
	Autoloads.game_flow().map_ready(self)  # Then we tell the host GameFlow that the map is ready; if it was the one that switched here, it puts the gear stored in the backend onto the main character (Assignment 10)


# ============================================================
# Feature functions
# ============================================================
## _ready() calls this: it numbers every lock in the map that Locke can detect, separately by kind, counting from 1.
## Locks of the same kind are ordered by their order in the scene tree (the ones placed first get the number first), so the same map gets the same numbers every time it loads; in co-op the host and clients agree too.
func _number_locks() -> void:
	var counts: Dictionary[String, int] = {}  # First we prepare a table: how far each kind of lock has been numbered
	for lock: KeypadLock in get_tree().get_nodes_in_group(KeypadLock.LOCKE_GROUP):  # In scene tree order, we look one by one at the locks Locke can detect
		if not is_ancestor_of(lock):  # If this lock is not in this map (e.g. it is in another scene),
			continue  # we ignore it
		var kind := lock.get_lock_kind()  # Ask which kind of lock this is
		counts[kind] = counts.get(kind, 0) + 1  # The number of this kind goes up by one
		lock.set_lock_number(counts[kind])  # Give this number to this lock; on Locke it shows up as something like "door lock 01"
