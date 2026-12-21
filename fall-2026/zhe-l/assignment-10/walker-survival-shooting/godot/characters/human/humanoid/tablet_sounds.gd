# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name TabletSounds  # Global class name: the tablet's three sounds
extends AudioStreamPlayer3D  # A 3D sound player attached to the tablet: the sound comes from the tablet in the character's hand
## The three tablet sounds made in Assignment 2 (decided by the user on 2026-12-20: connect them to the game after the resource loop is done and before the film is shot): power on, power off, button.
## The event mapping follows the 2026-10-09 revision of the Assignment 2 CHANGE-BRIEF: taking the tablet out from stowed (one hand or two hands) plays the power-on sound; putting the tablet down plays the power-off sound; a left click on the tablet screen plays the button sound.
## Switching between one hand and two hands plays nothing (the tablet stays on). The three sounds share this one player, and a new sound simply interrupts the previous one, with no stacking (decided in Assignment 2).
## Sound is presentation only (rule 5): it only listens to what already happened and decides nothing; with no sound or muted, everything that happens in the game is the same.


# ============================================================
# Signals
# ============================================================
## A sound has just started playing (sound is which one was played). Tests count it, to check "one action plays only once" (Assignment 2 predicted failure 3: the tablet sound plays twice).
signal sound_started(sound: AudioStream)


# ============================================================
# Exported variables (@export)
# ============================================================
@export var body: Humanoid  # The body holding this tablet: we listen to its tablet_hold_changed
@export var power_on_sound: AudioStream  # Power-on sound: assets/audio/sfx_tablet_power_on.ogg (SFX-TERMINAL-POWER-ON)
@export var power_off_sound: AudioStream  # Power-off sound: assets/audio/sfx_tablet_power_off.ogg (SFX-TERMINAL-POWER-OFF)
@export var button_sound: AudioStream  # Button sound: assets/audio/sfx_tablet_button.ogg (SFX-TERMINAL-CURSOR)


# ============================================================
# Engine callbacks
# ============================================================
## Godot calls this once when it is ready: listen to the body's tablet state; if this body has a player brain, also listen to its "clicked on the tablet screen".
## When an enemy holds a tablet later, it has no player brain, so only the power-on and power-off sounds are heard.
func _ready() -> void:
	if body == null or not body.has_signal(&"tablet_hold_changed"):  # If this body has no tablet state (for example the static protagonist reference in the base layout that is only there for size comparison in the editor, with no body script and deleted when the game starts),
		return  # we connect nothing, so nothing plays
	body.tablet_hold_changed.connect(_on_tablet_hold_changed)  # The body sends this signal when the tablet is picked up or put down
	for child in body.get_children():  # We look under the body for the player brain
		if child is PlayerController:  # If we find it,
			child.tablet_screen_clicked.connect(_on_tablet_screen_clicked)  # we listen to its clicks


# ============================================================
# Feature functions
# ============================================================
## Called by the body's tablet_hold_changed signal: from stowed to held plays the power-on sound, from held to stowed plays the power-off sound; switching between one hand and two hands plays nothing.
func _on_tablet_hold_changed(old_hold: Humanoid.TabletHold, new_hold: Humanoid.TabletHold) -> void:
	if old_hold == Humanoid.TabletHold.NONE and new_hold != Humanoid.TabletHold.NONE:  # If the tablet was just taken out,
		_play(power_on_sound)  # play the power-on sound
	elif old_hold != Humanoid.TabletHold.NONE and new_hold == Humanoid.TabletHold.NONE:  # In all other cases, if the tablet was just stowed,
		_play(power_off_sound)  # play the power-off sound


## Called by the player brain's tablet_screen_clicked signal (the left button clicked the tablet screen): play the button sound.
func _on_tablet_screen_clicked() -> void:
	_play(button_sound)  # Play the button sound


## Called by the two functions above: switch to this sound and play it from the start; if the previous sound is still playing it is simply interrupted (the "no stacking" decided in Assignment 2).
func _play(sound: AudioStream) -> void:
	stream = sound  # Switch to this sound; what is playing stops
	play()  # Play once from the start
	sound_started.emit(sound)  # Tell others which one just started
