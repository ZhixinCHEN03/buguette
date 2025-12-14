extends Control

@export_file("*.tscn") var game_scene_path: String = "res://scenes/game.tscn"

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file('res://scenes/game.tscn')
	pass
	

func _on_quit_pressed() -> void:
	get_tree().quit()
	
func _back_to_meau() ->void:
	get_tree().change_scene_to_file("res://scenes/UI/meau.tscn")
	
