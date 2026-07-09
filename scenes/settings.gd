extends Control

@onready var keybind_list: VBoxContainer = $TabContainer/Controls_Button/Keybind_List
const KEYBIND_ROW = preload("res://scenes/keybind_row.tscn")

var rebindable_actions = ["jump", "left_move", "right_move", "slow_walk", "dash"]

func _ready() -> void:
	print("keybind_list: ", keybind_list)
	for action in rebindable_actions:
		var row = KEYBIND_ROW.instantiate()
		print("row: ", row)
		keybind_list.add_child(row)
		row.setup(action)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

# Sound option scripts
func _on_music_slider_value_changed(value: float) -> void:
	var bus_index := AudioServer.get_bus_index("Music")  # or "Music", "SFX", etc.
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))

func _on_sound_slider_value_changed(value: float) -> void:
	var bus_index := AudioServer.get_bus_index("Sound")  # or "Music", "SFX", etc.
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))

func _on_master_slider_value_changed(value: float) -> void:
	var bus_index := AudioServer.get_bus_index("Master")  # or "Music", "SFX", etc.
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(value))

# Graphics option scripts
func _on_fullscreen_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func _on_fps_options_item_selected(index: int) -> void:
	match index:
		0:
			Engine.max_fps = 0
		1:
			Engine.max_fps = 30
		2:
			Engine.max_fps = 60
		3:
			Engine.max_fps = 120

func _on_resolution_options_item_selected(index: int) -> void:
	match index:
		0:
			DisplayServer.window_set_size(Vector2i(1920, 1080))
		1:
			DisplayServer.window_set_size(Vector2i(2560, 1440))
		2:
			DisplayServer.window_set_size(Vector2i(1280, 720))

func _on_vsync_button_toggled(toggled_on: bool) -> void:
	if toggled_on:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
		Engine.max_fps = 0
		

#Main Menu 
func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
