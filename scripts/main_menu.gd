extends Control

func _on_pc_button_pressed() -> void:
	GameSettings.control_node = "pc"
	get_tree().change_scene_to_file("res://scenes/main.tscn")
func _on_mobile_button_pressed() -> void:
	GameSettings.control_node = "mobile"
	get_tree().change_scene_to_file("res://scenes/main.tscn")
