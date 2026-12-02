extends Node

#@export var image: Texture2D
var volume := 67.0
var theme_sounds := false
var sound_override := "None"
var theme := "Classic"
var theme_color := Color(1, 1, 1)
var text_color := Color.BLACK
var pfp: Texture2D
var player_name := "Player"
var solved := {"Easy": 0, "Medium": 0, "Hard": 0, "Expert": 0}
var total_time:= {"Easy": 0.0, "Medium": 0.0, "Hard": 0.0, "Expert": 0.0}
var xp := 0
var level:= 1
var leader_boards := {}#get it? leaderBOARDS XD XD XD
var xp_gained := {"Easy": 10, "Medium": 25, "Hard": 50, "Expert": 100} 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#save_image(image)
	load_setts()
	save_setts() #if youre reading this AIDAN let a man name his functions in a FUN(C)ky way.
	actual_volume()
	#theme_pick()
	get_tree().node_added.connect(themes)
	load_image()
	load_stats()

#dude if i have two change this image pfp thing one more time im going to cry
func save_image(image: Image) -> void:
	while image.get_width() > 256 and image.get_height() > 256:
		image.shrink_x2()
	image.save_png("user://pfp.png")
	pfp = ImageTexture.create_from_image(image)

func save_setts() -> void:
	var config_file := ConfigFile.new()
	config_file.set_value("settings", "volume", volume)
	config_file.set_value("settings", "theme_sounds", theme_sounds)
	config_file.set_value("settings", "sound_override", sound_override)
	config_file.set_value("settings", "theme", theme)
	config_file.save("user://settings.cfg")

func load_setts() -> void:
	var config_file := ConfigFile.new()
	config_file.load("user://settings.cfg")
	volume = config_file.get_value("settings", "volume", volume)
	theme_sounds = config_file.get_value("settings", "theme_sounds", theme_sounds)
	sound_override = config_file.get_value("settings", "sound_override", sound_override)
	theme = config_file.get_value("settings", "theme", theme)

func actual_volume() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(volume/100))#so that it actually goes down and doesnt blow your ear drums

func theme_pick() -> void:
	if theme == "Classic":
		theme_color=Color(1, 1, 1)
		text_color = Color.BLACK
	elif theme == "Light":
		theme_color=Color(1.5, 1.5, 1.5)
		text_color = Color.BLACK
	if theme == "Dark":
		theme_color=Color(0.5, 0.5, 0.5)
		text_color = Color.WHITE
	elif theme == "OLED_Black":
		theme_color=Color(0.1, 0.1, 0.1)
		text_color = Color.WHITE
#i cannot hard code all of that i will always find the lazy way
	for node in get_tree().root.find_children("*", "", true, false):
		themes(node)

func themes(node: Node) -> void:
	if node.is_in_group("no_theme"):
		return
	if node is NinePatchRect or node is ColorRect:
		node.self_modulate = theme_color
	if node is Label and node.get_theme_color("font_color") != Color.RED: #so it skips over the level
		node.add_theme_color_override("font_color", text_color)
		

#dont mind me putting this here cause the only order i care about is when i worked on it
func load_image() -> void:
	if FileAccess.file_exists("user://pfp.png"):
		pfp = ImageTexture.create_from_image(Image.load_from_file("user://pfp.png"))

func save_stats() -> void:
	var config_file := ConfigFile.new()
	config_file.set_value("player", "player_name", player_name)
	config_file.set_value("player", "solved", solved)
	config_file.set_value("player", "total_time", total_time)
	#xp stuff
	config_file.set_value("player", "xp", xp)
	config_file.set_value("player", "level", level)
	config_file.set_value("player", "leader_boards", leader_boards)

	config_file.save("user://player.cfg")

func load_stats() -> void:
	var config_file := ConfigFile.new()
	config_file.load("user://player.cfg")
	player_name = config_file.get_value("player", "player_name", player_name)
	solved = config_file.get_value("player", "solved", solved)
	total_time = config_file.get_value("player", "total_time", total_time)
	#xp stuff
	xp = config_file.get_value("player", "xp", xp)
	level = config_file.get_value("player", "level", level)
	leader_boards = config_file.get_value("player", "leader_boards", leader_boards)

func change_name(text: String) -> void:
	player_name = text.strip_edges()
	save_stats()

#highkey wont know if this will work so uhhh :D
#to track it'll just be PlayerData.board_solved(difficulty(string), time(float)) time should be seconds btw
# difficulties btw: var solved := {"Easy": 0, "Medium": 0, "Hard": 0, "Expert": 0}
func board_solved (boards: String, difficulty: String, time:float) -> void:
	solved[difficulty] += 1
	total_time[difficulty] += time
	if not leader_boards.has(boards) or time < leader_boards[boards]["best"]:
		leader_boards[boards] = {"difficulty": difficulty, "best": time}
	xp_added(xp_gained[difficulty])
	save_stats()
func xp_added(amount: int) -> void:
	xp += amount
	#keep while not if
	while xp >= 100: #yeah im not making an equation that grows expenantionally but not in a crazy way
		xp -= 100
		level += 1

func avg_time(difficulty: String) -> String:
	if solved[difficulty] == 0:
		return "0:00"
	var avg := int(total_time[difficulty]/solved[difficulty])
	@warning_ignore("integer_division")
	return "%d:%02d" % [avg / 60, avg%60]

func leaderboard() -> Dictionary:
	var total := 0
	for difficulty in solved:
		total += solved [difficulty]
	return {"name": player_name, "pfp": pfp, "level": level, "cleared": total, "boards": leader_boards}
	
func total_solved() -> int:
	var total := 0
	for difficulty in solved:
		total += solved[difficulty]
	return total

# 1 lvl per 5 boards
func get_level() -> int:
	return 1 + total_solved() / 5
