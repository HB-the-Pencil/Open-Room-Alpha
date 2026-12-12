extends Node3D


signal door_open
signal door_close

@export_range(0, 3, 1) var color = 0
@onready var door = $DoorPos/Door

var tween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    $Button/PairLight.frame = color
    $DoorPos/Door/PairLightBack.frame = color
    $DoorPos/Door/PairLightFront.frame = color


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
    pass


func _on_button_body_entered(body: Node3D) -> void:
    # Players can no longer activate buttons; it was causing an issue where the
    # door would close if the player and box both touched and then one exited.
    if body.name == "Box":
        door_open.emit()
        
        if tween:
            tween.kill()
        
        tween = $DoorPos.create_tween()
        tween.tween_property(
            door, "position:y", 8, door.position.distance_to(Vector3(0, 8, 0)) / 8
        ).set_trans(Tween.TRANS_SINE)
        
        if tween.finished:
            $DoorPos/StaticBody3D.position = Vector3(0, 8, 0)


func _on_button_body_exited(body: Node3D) -> void:
    if body.name == "Box":
        door_close.emit()
        
        $DoorPos/StaticBody3D.position = Vector3(0, 0, 0)
        
        if tween:
            tween.kill()
        
        tween = $DoorPos.create_tween()
        tween.tween_property(
            door, "position:y", 0, door.position.distance_to(Vector3(0, 0, 0)) / 8
        ).set_trans(Tween.TRANS_SINE)
