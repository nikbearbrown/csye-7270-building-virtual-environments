# ============================================================
# Class declaration: class name, parent class, what the whole script is for
# ============================================================
class_name LockeLockSource  # Global class name: Locke's data entry point in the game
extends Node  # Extends Node: a node under the player brain, with no position and nothing displayed
## Locke's data entry point in the game (host layer, player side): it replaces the debug stand-in entry debug_locke_source.gd, is handed to the tablet system, and the tablet system hands it on to Locke when Locke is opened.
## Locke cannot see the game world (rules 7b, 7c); which locks are nearby, the recordings, and whether a lock is open are all asked from it; it asks the real locks in the world (keypad_lock.gd) on Locke's behalf.
## It looks the same as the stand-in entry: two functions get_nearby_locks() and capture(lock_id), two signals nearby_locks_changed and lock_opened(lock_id), so Locke cannot tell them apart.
## Only plain data goes back and forth: lock IDs, translation keys for lock names, recording dictionaries; Locke never holds a lock node and never gets the password.
## In co-op: which locks are nearby and capturing a recording must be computed on the host (the interference and noise in a recording are random, rule 6a); later this will turn into a request to the host, and Locke's side needs no change.

# ============================================================
# Constants: hard-coded structural values
# ============================================================
const KEY_LOCK_ID := "id"  # In the lock dictionary handed to Locke: the key for "lock ID" (same as LockeApp.KEY_LOCK_ID)
const KEY_LOCK_NAME := "name"  # The key for "lock name" (same as LockeApp.KEY_LOCK_NAME)

# ============================================================
# Signals: announce "what has already happened", Locke listens to them
# ============================================================
signal nearby_locks_changed  # The locks around the player changed (walked into or out of some lock's range); Locke listens, re-lists its buttons, and checks whether the lock being cracked has left the range
signal lock_opened(lock_id: String)  # A lock was opened (the player typed the right password on the lock panel and turned the door handle); Locke listens, and shows unlock success if it is cracking this lock

# ============================================================
# Exported variables (@export): things wired up in the inspector
# ============================================================
@export var actor: Node3D  # The body of the character holding the tablet (the Player in the player scene); whichever lock's range it stands in counts as a "nearby lock"

# ============================================================
# Member variables: state used inside the script
# ============================================================
var _nearby_ids: PackedStringArray = []  # The IDs of the locks around the player now, in group order; only _physics_process() changes it
var _locks: Dictionary[String, KeypadLock] = {}  # The locks we have seen: ID → lock; recorded and started listening for "opened" the first time we see it, and found by ID when capturing

# ============================================================
# Engine callbacks: functions Godot calls by itself at certain moments (these act as the entry points, GDScript has no main)
# ============================================================
## Godot calls this every physics frame (same rhythm as the body walking and the range checks): we look over which locks are around the player and which lock was just opened, and tell Locke if anything changed.
func _physics_process(_delta: float) -> void:
	if actor == null:  # If the character is not wired up yet (not filled in the inspector)
		return  # We look at nothing
	var nearby: PackedStringArray = []  # The locks around us this frame, starting empty
	for node in get_tree().get_nodes_in_group(KeypadLock.LOCKE_GROUP):  # We take the locks in the Locke lock group out one by one
		var lock := node as KeypadLock  # Use it as a keypad lock
		var lock_id := lock.get_lock_id()  # Ask for its ID
		if _locks.get(lock_id) != lock:  # If this is the first time we see this lock (or the old one was deleted and a new one replaced it in the same place)
			_locks[lock_id] = lock  # We record which lock this ID is; we need to find it by ID when capturing
			lock.opened.connect(_on_lock_opened.bind(lock_id))  # Then we listen to its "lock opened", with its ID attached
		if lock.is_open():  # If this lock is open (the door is open), Locke ignores it (decided by the user on 2026-12-20: only a closed lock can be cracked with Locke)
			continue  # We do not list it among the nearby locks and go on to the next; once the door is closed it is listed again by itself on the next frame
		if lock.is_in_signal_range(actor):  # Otherwise, if the player is inside its signal range
			nearby.append(lock_id)  # It counts as a nearby lock
	if nearby != _nearby_ids:  # If it is different from last frame (walked into or out of some lock's range, or some lock was opened or closed)
		_nearby_ids = nearby  # We switch to the new list
		nearby_locks_changed.emit()  # Then we tell Locke; it asks get_nearby_locks() again

# ============================================================
# Feature functions: the two functions Locke calls, plus internal ones
# ============================================================
## Locke calls this when listing its buttons and when checking whether we left the range: it returns the locks around the player, each as {"id": ID, "name": lock name}; when there is no lock nearby it returns an empty array.
## The lock name is text the lock has already assembled and translated (kind + the number handed out at world generation, for example "Door lock 01"); Locke running tr() on it again still gives the same thing.
func get_nearby_locks() -> Array[Dictionary]:
	var result: Array[Dictionary] = []  # Start from empty
	for lock_id in _nearby_ids:  # We take the nearby locks out one by one
		result.append({KEY_LOCK_ID: lock_id, KEY_LOCK_NAME: _locks[lock_id].get_lock_name()})  # Hand out the ID and the lock name, not the lock itself
	return result  # Hand it to Locke, which makes the "Find Door lock 01" buttons from it


## Called when Locke loads at a lock: ask this lock to record a signal and return {"samples", "sample_rate", "digit_count"}.
## When the lock is no longer near the player (walked away, unknown ID) or the lock says it cannot be cracked, it returns an empty dictionary and Locke shows capture failed.
func capture(lock_id: String) -> Dictionary:
	if not _nearby_ids.has(lock_id):  # If this lock is not near the player right now
		return {}  # We cannot capture, return an empty one
	return _locks[lock_id].capture()  # Otherwise, we ask the lock itself to compute the recording (there is no password in the recording) and hand it to Locke as it is


## Called when a lock we have seen was opened (the lock emitted opened): we pass its ID on to Locke.
## It only passes it on and decides nothing; whether the lock is open is decided by the lock's own try_open().
func _on_lock_opened(lock_id: String) -> void:
	lock_opened.emit(lock_id)  # Tell Locke this lock was opened; if it is cracking this lock it will show unlock success
