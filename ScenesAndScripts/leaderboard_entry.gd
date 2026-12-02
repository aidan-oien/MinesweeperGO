extends MarginContainer

@onready var avatar: TextureRect = $HBoxContainer/MarginContainer3/MarginContainer/ColorRect
@onready var name_label: Label = $HBoxContainer/MarginContainer/VBoxContainer/Label
@onready var boards_label: Label = $HBoxContainer/MarginContainer/VBoxContainer/Label2
@onready var level_label: Label = $HBoxContainer/MarginContainer2/MarginContainer2/VBoxContainer/MarginContainer2/Label2

func setup(player_name: String, boards: int, level: int, pfp: Texture2D) -> void:
	name_label.text = player_name
	boards_label.text = "%d boards cleared" % boards
	level_label.text = str(level)
	if pfp != null:
		avatar.texture = pfp
