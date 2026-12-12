extends Node3D


signal bonk  # box noises :D

@onready var respawn = $SpawnPoint/RespawnArea
@onready var funnel = $SpawnPoint/RespawnArea/Funnel

var box_sounds = {
    "# Box thunks #": preload("res://assets/world/audio/sfx/box_1.mp3"),
    "# Box bangs #": preload("res://assets/world/audio/sfx/box_2.mp3"),
    "# Box clangs #": preload("res://assets/world/audio/sfx/box_3.mp3"),
    "# Box clunks #": preload("res://assets/world/audio/sfx/box_4.mp3"),
}

func reset():
    # Reset box position and gravity. (Add box gravity setting?)
    $Box.global_position = $SpawnPoint.global_position
    $Box.linear_velocity = Vector3.ZERO
    $Box/GravArea.gravity_direction = Vector3(0, -1, 0)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    reset()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
    if funnel.global_position.distance_to($Box.global_position) > 5:
        if respawn.is_colliding() and respawn.get_collider(0).name == "Player":
            if Input.is_action_just_pressed("change_gravity"):
                reset()
        funnel.show()
    else:
        funnel.hide()


func _on_box_noise_collider_body_entered(body: Node3D) -> void:
    var sound = box_sounds.keys().pick_random()
    bonk.emit(sound, 0.75)
    $Box/BangNoisePlayer.stream = box_sounds[sound]
    $Box/BangNoisePlayer.play()
