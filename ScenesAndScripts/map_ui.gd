extends Control
@onready var button: Button = $bottom/HSplitContainer/MarginContainer/Button



func _on_button_pressed() -> void:
	print("I have been pressed")
