# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name ExtractionPoint  # Global class name: the extraction point in the raid map
extends ZonePoint  # We use ZonePoint's area box to check "are we standing inside"
## The exit of the raid map (the SouthLeft tunnel, decided by the user on 2026-12-20): the tunnel is blocked by a door with a code lock; we open the lock with Locke, walk into the extraction point behind the door,
## and **after staying inside for extract_seconds (10 seconds) we extract back to the base automatically**, with no key press (decided by the user on 2026-12-20). Walking out restarts the count.
## Standing inside does not count while the lock is not open (query point can_extract()): we can only get in when the door is open, and even if we were pushed in, it would not count.
## The "Extracting... N seconds left" text at the bottom of the screen, the green marker on the ground and the words "EXTRACTION" (the Visual child node) are only display (rule 5); whether we extract is decided by the timer here.


# ============================================================
# Constants
# ============================================================
const COUNTDOWN_TEXT := "UI_EXTRACTING"  # The countdown text: "Extracting... %d seconds left" (a translation key)


# ============================================================
# Exported variables (@export)
# ============================================================
@export var lock: KeypadLock  # The lock of the door that blocks the exit; we can extract only once it is open
@export var extract_seconds: float = 10.0  # A feel parameter: how many seconds we must stay in the extraction point to extract (decided by the user on 2026-12-20: 10 seconds)


# ============================================================
# Member variables
# ============================================================
var _inside_seconds := 0.0  # How many seconds in a row the player has been inside the extraction point; reset to zero when we walk out or the lock closes
var _extracting := false  # We have already asked GameFlow to extract: from this frame on we stop counting (changing the map must wait until this frame ends)
var _countdown: Label = null  # The countdown text at the bottom of the screen; created by _ready()


# ============================================================
# Engine callbacks
# ============================================================
## Godot calls this once when it is ready: the extraction point needs no F press, so it does not register as something we can interact with (we do not call ZonePoint's _ready()); we create the countdown text on the screen and keep it hidden for now.
func _ready() -> void:
	var layer := CanvasLayer.new()  # The countdown is drawn on a layer above the game picture
	_countdown = Label.new()  # One line of text
	_countdown.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)  # Stretch across the whole width of the bottom edge of the screen
	_countdown.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER  # Centre the text inside this strip, so it sits at the bottom middle of the screen
	_countdown.offset_top = -140.0  # The top edge of the strip is 140 pixels from the bottom, above the interaction prompt
	_countdown.offset_bottom = -90.0  # The bottom edge is 90 pixels from the bottom: the strip is 50 pixels tall, enough for one line of text
	_countdown.add_theme_font_size_override("font_size", 30)  # Make the text big enough
	_countdown.add_theme_constant_override("outline_size", 8)  # An outline, so it is readable in bright places too
	_countdown.add_theme_color_override("font_outline_color", Color.BLACK)  # The outline is black
	_countdown.visible = false  # Keep it hidden for now
	layer.add_child(_countdown)  # Put the text into this layer
	add_child(layer)  # This layer follows the extraction point, and is deleted together with it when the map is replaced


## Godot calls this every physics frame: we check whether the player is standing in the extraction point with the lock open; if so we count up, and once extract_seconds is reached we ask GameFlow to extract; if not we reset to zero.
func _physics_process(delta: float) -> void:
	if _extracting:  # If we are already extracting,
		return  # we stop counting
	var player := _player_inside()  # The player who is standing in the extraction point and may extract
	if player == null:  # If there is none,
		_inside_seconds = 0.0  # we start counting from the beginning
		_countdown.visible = false  # hide the countdown
		return
	_inside_seconds += delta  # Count up
	_countdown.text = tr(COUNTDOWN_TEXT) % ceili(get_seconds_left())  # Show how many seconds are left (rounded up: 9.2 seconds left shows 10)
	_countdown.visible = true  # Show it
	if _inside_seconds >= extract_seconds:  # If we have stayed long enough,
		_extracting = true  # we extract only once
		Autoloads.game_flow().extract()  # We ask GameFlow to extract: what we carry is handed to the backend, we go back to the base, and when we arrive the game is saved


# ============================================================
# Feature functions
# ============================================================
## When the body looks for things it can press F on, it never asks the extraction point (it is not in the interactables group), so this is always false: extracting needs no key press.
func can_interact(_actor: Node3D) -> bool:
	return false  # F cannot be pressed here


## Called by _physics_process() and the tests (a query point): can this character extract here right now: the lock is open and it is standing in the extraction point. It only answers.
func can_extract(actor: Node3D) -> bool:
	return lock != null and lock.is_open() and is_inside(actor.global_position)  # The lock is open and we are standing inside


## Called by _physics_process() and the tests: how many more seconds until extraction (with nobody inside, it is the whole extract_seconds).
func get_seconds_left() -> float:
	return maxf(extract_seconds - _inside_seconds, 0.0)  # The total time we must stay minus the time already stayed, never below 0


## Called by _physics_process(): find a player who may extract here (in the players group, standing in the extraction point, lock open); if there is none, hand back null.
func _player_inside() -> Node3D:
	for body: Node in get_tree().get_nodes_in_group(PlayerController.PLAYER_GROUP):  # Each one in the players group
		if body is Node3D and can_extract(body):  # If it can extract here,
			return body  # that is the one
	return null  # There is none
