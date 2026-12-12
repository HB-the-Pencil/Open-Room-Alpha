extends Node

@export var first_level: PackedScene


func _on_new_game_pressed() -> void:
    get_tree().change_scene_to_packed(first_level)
