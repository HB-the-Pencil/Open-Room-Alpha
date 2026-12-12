extends Area3D


signal fourth_wall_break
signal remove
signal current

@export var debug: bool = false
@export var captions: Array[String]
@export var timers: Array[float]
@export var voice_line: AudioStreamMP3
@export var exit_captions: Array[String]
@export var exit_timers: Array[float]
@export var exit_voice_line: AudioStreamMP3
@export var size: Vector3
@export var remove_cue = ""
var has_left = false
var final_say = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    if captions.size() != timers.size():
        print("Error: number of captions and number of timers are unequal")
        captions = []
        timers = []
    if exit_captions.size() != exit_timers.size():
        print("Error: number of exit captions and number of exit timers are unequal")
        exit_captions = []
        exit_timers = []
    $Caption.hide()
    var shape = BoxShape3D.new()
    shape.size = size
    $CollisionShape3D.shape = shape
    if debug:
        $DebugMesh.mesh.size = size
        $DebugMesh.show()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
    pass


func set_caption(caption, time):
    if UIGlobal.captions:
        # Totally didn't steal this from UI, what are you talking about?
        $Caption.show()
    
    $Caption.text = caption
    $Caption/Timer.start(time)
    await $Caption/Timer.timeout
    $Caption.hide()
    return true


func hide_caption():
    $Caption.hide()


func _on_body_entered(body: Node3D) -> void:
    if body.name == "Player":
        if has_left:
            return
        current.emit(self.name)
        
        $VoicePlayer.stream = voice_line
        $VoicePlayer.play()
        
        for i in captions.size():
            if has_left:
                $VoicePlayer.stop()
                break
            await set_caption(captions[i], timers[i])
            
            # Cue for the fourth wall to break in the first level.
            if captions[i].ends_with(". "):
                fourth_wall_break.emit()
        
        final_say = true
        
        if remove_cue:
            remove.emit(remove_cue)


func _on_body_exited(body: Node3D) -> void:
    if body.name == "Player":
        $Caption.hide()
        has_left = true
        
        if exit_voice_line:
            $VoicePlayer.stream = exit_voice_line
            $VoicePlayer.play()
        
        if final_say:
            $VoicePlayer.stop()
            return
        for i in exit_captions.size():
            await set_caption(exit_captions[i], exit_timers[i])
        final_say = true
