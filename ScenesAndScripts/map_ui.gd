class_name mapUI
extends Control
@onready var button: Button = $bottom/HSplitContainer/MarginContainer/Button

@onready var buttonSprite: NinePatchRect = $bottom/HSplitContainer/MarginContainer/NinePatchRect2
@onready var buttonLabel: Label = $bottom/HSplitContainer/MarginContainer/Label


signal isUISelected( isSelected : bool )
signal playBoard

func _ready() -> void:
	%leaderboard.pressed.connect(leaderboard_pressed)
	%settings.pressed.connect(settings_pressed)

	disable_button()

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
