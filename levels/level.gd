extends Node3D


var door_sounds = [
    "[ Door opens ]",
    "[ Door closes ]",
]

var invisible = preload("res://assets/world/materials/invisible.tres")
var arrow = preload("res://levels/props/arrow.tscn")
var fourth_wall = preload("res://assets/world/audio/sfx/fourth_wall.mp3")

var time:float = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    $Player.reset($SpawnPoint.position)
    get_tree().paused = false
    
    for child in $ButtonDoors.get_children():
        child.door_open.connect(_on_door_open)
        child.door_close.connect(_on_door_close)
    
    for child in $AudioCues.get_children():
        child.current.connect(_clear_captions)
        if child.name == "Introduction":
            child.fourth_wall_break.connect(_on_fourth_wall_break)
        elif child.name.ends_with("$R"):
            child.remove.connect(_on_audio_cue_remove)
        else:
            continue
    
    for child in $BoxSpawns.get_children():
        child.bonk.connect($Player/PlayerUI.set_sound_caption)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
    time += delta
    if Input.is_action_just_pressed("reset"):
        $Player.reset($SpawnPoint.global_position)
        
        for child in $OneWayDoors.get_children():
            child.reset()
        
        for child in $BoxSpawns.get_children():
            child.reset()
    
    for child in $Paths.get_children():
        for arrow_child in child.get_children():
            arrow_child.progress_ratio += delta * 4 / child.curve.get_baked_length()
            if arrow_child.progress_ratio >= 1:
                arrow_child.queue_free()
        if time >= 1:
            var new_arrow = arrow.instantiate()
            child.add_child(new_arrow)
            time = 0
            continue
        


func _on_killbox_body_exited(body: Node3D) -> void:
    # Respawn the player, reset gravity, etc.
    if body.name == "Player":
        body.reset($SpawnPoint.global_position)
        
        for child in $OneWayDoors.get_children():
            child.reset()
        
        for child in $BoxSpawns.get_children():
            child.reset()
    
    elif body.name == "Box":
        body.reset()


func _on_door_open():
    $Player/PlayerUI.set_sound_caption(door_sounds[0], 0.75)


func _on_door_close():
    $Player/PlayerUI.set_sound_caption(door_sounds[1], 0.75)


func _clear_captions(target_name):
    for child in $AudioCues.get_children():
        if child.name != target_name:
            child.hide_caption()
            child.get_node("VoicePlayer").stop()


func _on_fourth_wall_break():
    $FourthWall.set_surface_override_material(0, invisible)
    $FourthWall/StaticBody3D/CollisionShape3D.disabled = true
    $Player/PlayerUI.set_sound_caption("| Wall breaks |", 0.75)
    $Player/MiscPlayer.stream = fourth_wall
    $Player/MiscPlayer.play()
    $FourthWall/Particles.emitting = true


func _on_audio_cue_remove(cue):
    $AudioCues.get_node(cue).queue_free()
