class_name mapUI
extends Control

@onready var button: Button = $bottom/HSplitContainer/MarginContainer/Button

@onready var buttonSprite: NinePatchRect = $bottom/HSplitContainer/MarginContainer/NinePatchRect2
@onready var buttonLabel: Label = $bottom/HSplitContainer/MarginContainer/Label

@onready var leaderboard_button: TextureButton = $bottom/HSplitContainer/MarginContainer3/MarginContainer2/VBoxContainer/leaderboard
@onready var settings_button: TextureButton = $bottom/HSplitContainer/MarginContainer3/MarginContainer2/VBoxContainer/settings

@onready var label: Label = $top/HBoxContainer/MarginContainer2/MarginContainer/VBoxContainer/HBoxContainer/MarginContainer2/MarginContainer2/VBoxContainer/MarginContainer/Label
@onready var label_2: Label = $top/HBoxContainer/MarginContainer2/MarginContainer/VBoxContainer/HBoxContainer/MarginContainer2/MarginContainer2/VBoxContainer/MarginContainer2/Label2

const SETTINGS_SCENE := "res://ScenesAndScripts/settings.tscn"
const LEADERBOARD_SCENE := "res://ScenesAndScripts/leaderboard.tscn"

signal isUISelected( isSelected : bool )
signal playBoard

func _ready() -> void:
	label.add_theme_color_override("font_color","#ff0000")
	label_2.add_theme_color_override("font_color","#ff0000")
	%leaderboard.pressed.connect(leaderboard_pressed)
	%settings.pressed.connect(settings_pressed)

	disable_button()
	#leaderboard_button.pressed.connect(_on_leaderboard_pressed)
	#settings_button.pressed.connect(_on_settings_pressed)

func disable_button():
	buttonSprite.texture = load("res://Assets/bevel_unavailable_pressed.png")
	buttonLabel.add_theme_color_override("font_color", "000000")
	button.disabled = true
	
func enable_button():
	buttonSprite.texture = load("res://Assets/bevel_play_button.png")
	buttonLabel.add_theme_color_override("font_color", "ffffff")
	button.disabled = false

func _on_button_pressed() -> void:
	playBoard.emit()

func _on_button_button_up() -> void:
	buttonSprite.texture = load("res://Assets/bevel_play_button.png")

func _on_button_button_down() -> void:
	buttonSprite.texture = load("res://Assets/bevel_play_button_pressed.png")

func _on_leaderboard_pressed() -> void:
	get_tree().change_scene_to_file(LEADERBOARD_SCENE)

func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file(SETTINGS_SCENE)

#=======================================

func _on_button_mouse_entered() -> void:
	isUISelected.emit( true )

func _on_button_mouse_exited() -> void:
	isUISelected.emit( false )

func _on_margin_container_3_mouse_entered() -> void:
	isUISelected.emit( true )

func _on_margin_container_3_mouse_exited() -> void:
	isUISelected.emit( false )

func _on_h_box_container_mouse_entered() -> void:
	isUISelected.emit( true )

func _on_h_box_container_mouse_exited() -> void:
	isUISelected.emit( false )
	
func leaderboard_pressed() -> void:
	get_tree().change_scene_to_file("res://ScenesAndScripts/leaderboard.tscn")

func settings_pressed() -> void:
	get_tree().change_scene_to_file("res://ScenesAndScripts/settings.tscn")
