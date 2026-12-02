extends Control

const SETTINGS_SCENE := "res://ScenesAndScripts/settings.tscn"
const LEADERBOARD_SCENE := "res://ScenesAndScripts/leaderboard.tscn"

@onready var leaderboard_button: TextureButton = $bottom/HSplitContainer/MarginContainer3/MarginContainer2/VBoxContainer/leaderboard
@onready var settings_button: TextureButton = $bottom/HSplitContainer/MarginContainer3/MarginContainer2/VBoxContainer/settings

func _ready() -> void:
	leaderboard_button.pressed.connect(_on_leaderboard_pressed)
	settings_button.pressed.connect(_on_settings_pressed)

func _on_leaderboard_pressed() -> void:
	get_tree().change_scene_to_file(LEADERBOARD_SCENE)

func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file(SETTINGS_SCENE)
