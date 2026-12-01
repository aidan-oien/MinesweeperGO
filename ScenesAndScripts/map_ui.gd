extends Control
@onready var button: Button = $bottom/HSplitContainer/MarginContainer/Button

signal isUISelected( isSelected : bool )

func _on_button_pressed() -> void:
	print("I have been pressed")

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
