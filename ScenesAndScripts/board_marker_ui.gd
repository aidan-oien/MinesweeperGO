class_name BoardMarkerUI
extends VBoxContainer

#selection elements
@onready var markerLabel: Label = $MarginContainer3/Label
@onready var markerSelection: ColorRect = $MarginContainer/ColorRect
@onready var leaderboardButtonContainer: MarginContainer = $MarginContainer2/MarginContainer

@onready var difficulty_indicator: ColorRect = $MarginContainer/MarginContainer/DifficultyIndicator

signal markerPressed;
signal leaderboardButtonPressed;

func _ready() -> void:
	markerLabel.visible = false
	markerSelection.visible = false
	leaderboardButtonContainer.visible = false

func _on_button_pressed() -> void:
	print("marker selected")
	markerLabel.visible = true
	markerSelection.visible = true
	leaderboardButtonContainer.visible = true
	markerPressed.emit()

func _on_leaderboard_button_pressed() -> void:
	print("leaderboard button pressed")
	leaderboardButtonPressed.emit()

func deselect():
	markerLabel.visible = false
	markerSelection.visible = false
	leaderboardButtonContainer.visible = false

func set_difficulty_indicator( difficulty : int ):
	difficulty_indicator.color = Globals.DIFFICULTY_COLOR.get( difficulty )
