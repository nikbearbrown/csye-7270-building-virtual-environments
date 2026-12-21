# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
extends Node3D  # Attached under the KeypadLock node of the lock model (the same parent as the four digit slots); it only handles the picture and decides no state of the lock
## The digits on the code lock's display (presentation, rule 5): when the lock emits entered_changed, we draw the typed digits one by one onto the display's four digit slots;
## a position that has a digit no longer shows a dash, and a position not yet typed still shows a dash.
## When the lock emits entry_rejected (the code was wrong when the door handle was turned), we make the string just typed wrongly flash a few times, then go back to the digits the lock remembers now (empty, four dashes).

# ============================================================
# Constants: values defined once that never change
# ============================================================
const SLOT_NODE_NAME := "LED_Slot_%02d"  # The names of the digit slots in the model: LED_Slot_01 to LED_Slot_04, from left to right
const FIRST_SLOT := 1  # The digit slots are numbered starting at 01

# ============================================================
# Exported variables (@export): things wired up and tuned in the inspector
# ============================================================
@export var lock: KeypadLock  # Which lock this display belongs to; we listen to its entered_changed
@export var digit_color: Color = Color(0.35, 1.0, 0.75)  # The colour of the digits: a cyan-green close to the slot dashes, like a lit LED
@export var digit_pixel_size: float = 0.0005  # How big one pixel of the digit font is in the world (metres); together with digit_font_size it decides how tall the digits are
@export var digit_font_size: int = 40  # The font size of the digits; 40 x 0.0005 is about 2 cm tall, which fits right inside the display
@export var digit_forward_offset: float = 0.0015  # Move the digits a little out of the display (metres), so they do not overlap the slots and the screen surface and flicker
@export var flash_count: int = 3  # How many times the string flashes when it is wrong
@export var flash_seconds: float = 0.15  # How long it stays on and how long it stays off when flashing (seconds); one on plus one off is one flash

# ============================================================
# Member variables: things used inside the script
# ============================================================
var _slots: Array[MeshInstance3D] = []  # The digit slots (dashes) on the display, from left to right
var _digits: Array[Label3D] = []  # One label for writing a digit in front of each slot, matching _slots one to one
var _flash_tween: Tween = null  # The animation that is making the wrong digits flash; null when nothing is flashing. Built by _flash_wrong_entry(), stopped by _show_entered()

# ============================================================
# Engine callbacks: Godot calls these automatically at certain moments
# ============================================================
## Called once by Godot after the display enters the scene tree. We find the four digit slots, put a label for writing a digit in front of each, and then start listening to the lock.
func _ready() -> void:
	var slot_number := FIRST_SLOT  # First we start looking from slot 01
	while get_parent().has_node(SLOT_NODE_NAME % slot_number):  # As long as the model still has this numbered slot
		var slot := get_parent().get_node(SLOT_NODE_NAME % slot_number) as MeshInstance3D  # We get this slot
		_slots.append(slot)  # Note it into the list of slots
		_digits.append(_make_digit_label(slot))  # Then put a label for writing a digit in front of it, and note it into the list of labels
		slot_number += 1  # Then we look for the next number
	lock.entered_changed.connect(_show_entered)  # Finally we start listening to the lock: whenever the typed digits change, we redraw
	lock.entry_rejected.connect(_flash_wrong_entry)  # When a wrong code is typed, we make the wrong digits flash a few times
	_show_entered(lock.get_entered())  # First we draw once with the digits the lock remembers now (empty at the start, all dashes)

# ============================================================
# Feature functions
# ============================================================
## Called once per digit slot by _ready(): put a label for writing a digit in front of the slot (empty at first), and hand this label back.
func _make_digit_label(slot: MeshInstance3D) -> Label3D:
	var label := Label3D.new()  # Create a new label that writes text in the 3D world
	label.position = slot.position + Vector3(0.0, 0.0, digit_forward_offset)  # Put it at the slot's position, then move it a little out of the display; the front of the lock faces its own +Z
	label.pixel_size = digit_pixel_size  # How big one pixel of the font is in the world
	label.font_size = digit_font_size  # The font size
	label.modulate = digit_color  # The colour of the text
	label.shaded = false  # It is not affected by lighting, so we can still see it with the lights off, like a self-lit LED
	label.text = ""  # At the start we write nothing
	add_sibling.call_deferred(label)  # Put it next to the slot (under the same parent); the parent is still preparing its children at this moment, so we wait until this frame has finished preparing and then add it
	return label  # Hand back the label, to be noted into the list


## Called when the lock emits entered_changed (also called once in _ready()): if wrong digits are still flashing we stop that first, then we write the typed digits onto the slots from left to right.
func _show_entered(entered: String) -> void:
	if _flash_tween != null:  # If the wrong digits are still flashing (the player kept typing before the flashing ended),
		_flash_tween.kill()  # we stop the flashing,
		_flash_tween = null  # and note that nothing is flashing
	_draw_digits(entered, true)  # Then we draw by the digits the lock remembers now, and positions not yet typed show dashes


## Called when the lock emits entry_rejected: make the string just typed wrongly turn on and off flash_count times, and finally go back to the digits the lock remembers now.
## It is only picture (rule 5); the lock had already cleared itself before sending the signal, and while it flashes the player can still keep typing.
func _flash_wrong_entry(wrong_entry: String) -> void:
	_flash_tween = create_tween()  # First we build an animation that moves forward over time (the lock has just emitted entered_changed, so the old flashing has already stopped)
	for i in flash_count:  # However many flashes there are, that many times we queue "on, off"
		_flash_tween.tween_callback(_draw_digits.bind(wrong_entry, false))  # On: write out the wrong digits, and positions not yet typed show nothing
		_flash_tween.tween_interval(flash_seconds)  # Stay on this long
		_flash_tween.tween_callback(_draw_digits.bind("", false))  # Off: the whole display shows nothing
		_flash_tween.tween_interval(flash_seconds)  # Stay off this long
	_flash_tween.tween_callback(_show_entered.bind(lock.get_entered()))  # When the flashing is done, go back to the digits the lock remembers now (usually empty, four dashes)


## Called by _show_entered() and _flash_wrong_entry(): write a string of digits onto the slots from left to right.
## If slot i has a digit: the label writes the digit and the dash is hidden; if it has none: the label is empty, and the dash shows when show_dashes is true, and nothing shows when it is false (flashing).
func _draw_digits(text: String, show_dashes: bool) -> void:
	for i in _slots.size():  # We look at the slots one by one
		var has_digit := i < text.length()  # Does this position have a digit
		_digits[i].text = text[i] if has_digit else ""  # If so, we write this digit; if not, we leave it empty
		_slots[i].visible = show_dashes and not has_digit  # The dash shows only when there is no digit and dashes are to be shown
