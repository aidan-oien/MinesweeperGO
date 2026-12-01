extends Control

const MAP_SCENE := "res://ScenesAndScripts/map.tscn"

@onready var back_button: TextureButton = $"MarginContainer/Components/BackContainer/Back Button"

func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MAP_SCENE)
