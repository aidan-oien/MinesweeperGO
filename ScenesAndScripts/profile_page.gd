extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	%Name_Label.text = PlayerData.player_name
	if PlayerData.pfp:
		%pfp.texture = PlayerData.pfp
	for difficulty in ["Easy", "Medium", "Hard", "Expert"]:
		get_node("%"+difficulty+ "_Label").text = difficulty + " - " + str(PlayerData.solved[difficulty])
		get_node("%"+difficulty+ "_Avg").text = difficulty + " - " + PlayerData.avg_time(difficulty)
	%Level_Label.text = str(PlayerData.level)
	%XP_Bar.value = PlayerData.xp
	%Edit_Name_Button.pressed.connect(edit_name)
	%Name_Edit.text_submitted.connect(nickname) #idk i didnt know what to call it 
	%Edit_pfp_Button.pressed.connect(edit_pfp)
	%Back_Button.pressed.connect(back)
	%FileDialog.file_selected.connect(pfp_chosen)#idk
	get_viewport()
	landscape()
	
func edit_name() -> void:
	%Name_Edit.text = PlayerData.player_name
	%Name_Label.hide()
	%Name_Edit.show()
	%Name_Edit.grab_focus()


func nickname(text: String) -> void:
	var legalCharacters : PackedByteArray = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_-".to_utf16_buffer()
	var newName = %Name_Edit.text.to_utf16_buffer()
	var legalName : bool = true
	for letter in newName:
		if !legalCharacters.has(letter):
			legalName = false
	if legalName:
		if text.strip_edges() != "":
			PlayerData.change_name(text)
		%Name_Label.text = PlayerData.player_name
		%Name_Edit.hide()
		%Name_Label.show()
	else:
		if Engine.has_singleton("ToastPlugin"):
			var toast_plugin = Engine.get_singleton("ToastPlugin")
			toast_plugin.showToast("Illegal Name! a-z, A-Z, '-' and '_' only!", 0, 0, 0, 0)

func edit_pfp() -> void:
	%FileDialog.popup_centered()#idk

func pfp_chosen(path: String) -> void:
	var image_FUCKING_data := FileAccess.get_file_as_bytes(path)
	var image := Image.new()
	if image.load_png_from_buffer(image_FUCKING_data) != OK and image.load_jpg_from_buffer(image_FUCKING_data) != OK and image.load_webp_from_buffer(image_FUCKING_data) != OK:
		return
	PlayerData.save_image(image)
	%pfp.texture = PlayerData.pfp
	
func back () -> void: 
	get_tree().change_scene_to_file("res://ScenesAndScripts/settings.tscn")
	
func landscape() -> void:
	var screen := get_viewport().get_visible_rect().size
	if screen.x > screen.y and scene_file_path == "res://ScenesAndScripts/profile.tscn":
		get_tree().change_scene_to_file.call_deferred("res://ScenesAndScripts/profile_landscape.tscn")
	elif screen.x < screen.y and scene_file_path == "res://ScenesAndScripts/profile_landscape.tscn":
		get_tree().change_scene_to_file.call_deferred("res://ScenesAndScripts/profile.tscn")
