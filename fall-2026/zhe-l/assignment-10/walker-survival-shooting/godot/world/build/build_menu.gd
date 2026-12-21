# ============================================================
# Class declaration: class name, what it extends, what the whole script does
# ============================================================
class_name BuildMenu  # Global class name: the build menu
extends CanvasLayer  # Drawn on a layer above the game picture (the host's picture, not inside the tablet)
## The menu that pops up when we press B in the base: one button per kind of furniture, showing its name and the materials it costs (how many we have in total on the body and in the base crates / how many are needed); a button whose materials are not enough cannot be pressed; then comes "Dismantle", and the last one is "Cancel".
## It can be used with the keyboard alone: when opened, the first pressable button holds the focus, the up and down keys move, Enter chooses, and Esc or B cancels.
## It only announces "which one was chosen" (signals); whether to place it and whether to deduct materials is decided by BuildController.


# ============================================================
# Signals
# ============================================================
signal recipe_chosen(recipe: BuildRecipeData)  # The player chose a kind of furniture; after BuildController hears this, it shows a ghost for the player to place
signal dismantle_chosen  # The player chose "Dismantle"; after BuildController hears this, it enters the dismantling mode
signal cancelled  # The player cancelled


# ============================================================
# Member variables
# ============================================================
var _materials: Dictionary[StringName, int] = {}  # How many of each material we have on the body; handed in by BuildController through setup() before the menu opens


# ============================================================
# Node references
# ============================================================
@onready var _list: VBoxContainer = $Panel/Margin/List  # The column that holds the buttons


# ============================================================
# Engine callbacks
# ============================================================
## Godot calls this once when it is ready: we make one button per kind of furniture, put "Cancel" last, and give the focus to the first pressable button.
func _ready() -> void:
	for recipe: BuildRecipeData in BuildRecipeData.list_all():  # Each kind of furniture
		var button := _add_button(_describe(recipe))  # Make a button showing the name and the materials
		button.disabled = not _has_enough(recipe)  # If the materials are not enough, it cannot be pressed (this is only display; when materials are really deducted BuildController asks again)
		button.pressed.connect(recipe_chosen.emit.bind(recipe))  # Pressing it says "this kind was chosen"
	var dismantle := _add_button(tr("UI_BUILD_DISMANTLE"))  # The second to last is "Dismantle" (decided by the user on 2026-12-20: dismantling refunds all the materials)
	dismantle.pressed.connect(dismantle_chosen.emit)  # Pressing it says "we want to dismantle"
	var cancel := _add_button(tr("UI_CANCEL"))  # The last one is "Cancel"
	cancel.pressed.connect(cancelled.emit)  # Pressing it says "cancelled"
	get_first_enabled_button().grab_focus()  # The focus goes to the first pressable one (if none is enough, it is "Cancel")


## Godot calls this when the input was not caught by the interface: pressing Esc or B cancels.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(BuildController.BUILD_ACTION):  # If Esc or B was pressed,
		get_viewport().set_input_as_handled()  # we have used up this press
		cancelled.emit()  # we say "cancelled"


# ============================================================
# Feature functions
# ============================================================
## BuildController calls this before it puts the menu into the picture: it hands in how many of each material we have on the body.
func setup(materials: Dictionary[StringName, int]) -> void:
	_materials = materials  # We note them down, to be used when _ready() makes the buttons


## Called by _ready() and the tests: hands back the first pressable button.
func get_first_enabled_button() -> Button:
	for child: Node in _list.get_children():  # We look from top to bottom
		if child is Button and not child.disabled:  # The first button that can be pressed
			return child  # is the one
	return null  # There is none


## Called by _ready(): are the materials on the body enough for this kind (used only for display).
func _has_enough(recipe: BuildRecipeData) -> bool:
	for id: StringName in recipe.costs:  # Each kind needed
		if _materials.get(id, 0) < recipe.costs[id]:  # If there is not enough,
			return false  # it is not enough
	return true  # Every kind is enough


## Called by _ready(): the text on the button, for example "Computer desk  Iron plate 1/2  Screw 4/4".
func _describe(recipe: BuildRecipeData) -> String:
	var parts: Array[String] = [tr(recipe.display_name)]  # First the name
	for id: StringName in recipe.costs:  # Then each kind of material
		var data := ItemCatalog.get_data(id)  # The material's definition (we need its name)
		var label := tr(data.display_name) if data != null else String(id)  # The material's name
		parts.append("%s %d/%d" % [label, _materials.get(id, 0), recipe.costs[id]])  # Name, how many we have / how many are needed
	return "  ".join(parts)  # Separated by two spaces


## Called by _ready(): add one button to that column and hand it back.
func _add_button(text: String) -> Button:
	var button := Button.new()  # Create a new button
	button.text = text  # Write the text on it
	button.custom_minimum_size = Vector2(520, 56)  # The button is big enough
	_list.add_child(button)  # Put it into that column
	return button  # Hand back this button
