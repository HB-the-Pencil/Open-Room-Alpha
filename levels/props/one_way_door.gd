extends Node3D


@onready var door = $DoorPos/Door

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
    pass


func _on_door_trigger_body_entered(body: Node3D) -> void:
    if body.name == "Player":
        $DoorPos/StaticBody3D.position = Vector3(0, 0, 0)
        
        var tween = $DoorPos.create_tween()
        tween.tween_property(
            door, "position:y", 0, door.position.distance_to(Vector3(0, 0, 0)) / 8
        ).set_trans(Tween.TRANS_SINE)


func reset():
    door.position.y = 8
    $DoorPos/StaticBody3D.position = Vector3(0, 8, 0)
