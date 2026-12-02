extends Control

const MAP_SCENE := "res://ScenesAndScripts/map.tscn"
const ENTRY_SCENE := preload("res://ScenesAndScripts/leaderboard_entry.tscn")

@onready var back_button: TextureButton = $"MarginContainer/Components/BackContainer/Back Button"
@onready var entry_list: VBoxContainer = $MarginContainer/Components/ListContainer/MarginContainer/ItemList/VBoxContainer

func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)
	load_leaderboard()

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MAP_SCENE)

func load_leaderboard() -> void:
	var entries := fetch_entries()
	entries.sort_custom(_ranks_higher)
	show_entries(entries)

# this returns every player who should appear on the leaderboard
# right now it just returns the local player data and the fake players for testing
# u can replace the function code with the code that loads the saved leaderboard data
# just once ur done, make sure to comment or delete _mock_entries()
func fetch_entries() -> Array:
	var entries: Array = []
	entries.append({
		"name": PlayerData.player_name,
		"boards": PlayerData.total_solved(),
		"level": PlayerData.get_level(),
		"pfp": PlayerData.pfp,
	})
	entries.append_array(_mock_entries())
	return entries

# Fake players for testing, delete later
func _mock_entries() -> Array:
	return [
		{"name": "xXx_SealLover_xXx", "boards": 117, "level": 67, "pfp": null},
		{"name": "puppylover", "boards": 84, "level": 41, "pfp": null},
		{"name": "kittylover", "boards": 63, "level": 33, "pfp": null},
		{"name": "possumlover", "boards": 63, "level": 30, "pfp": null},
		{"name": "ratlover", "boards": 12, "level": 8, "pfp": null},
	]

func _ranks_higher(a: Dictionary, b: Dictionary) -> bool:
	if a["boards"] != b["boards"]:
		return a["boards"] > b["boards"]
	if a["level"] != b["level"]:
		return a["level"] > b["level"]
	return a["name"] < b["name"]

func show_entries(entries: Array) -> void:
	for child in entry_list.get_children():
		child.queue_free()

	for data in entries:
		var entry := ENTRY_SCENE.instantiate()
		entry_list.add_child(entry)
		entry.setup(data["name"], data["boards"], data["level"], data["pfp"])
