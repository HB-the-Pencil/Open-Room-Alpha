extends Area3D


@export var next_scene: PackedScene


func _on_body_entered(body: Node3D) -> void:
    if body.name == "Player":
        if next_scene:
            get_tree().change_scene_to_packed(next_scene)
        else:
            await body.set_message("Game Complete", 10)
            get_tree().reload_current_scene()
