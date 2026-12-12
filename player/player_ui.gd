extends CanvasLayer


var pause_color = Color("#ffffff32")

signal unpausing
var paused = false


func _ready() -> void:
    $Pause.hide()
    $SoundCaption.hide()
    $Message.hide()


func pause():
    $Pause.show()
    pause_color = $ColorRect.color
    $ColorRect.color = Color("#10101032")
    $Message.text = "Paused"
    $Message.show()
    get_tree().paused = true
    paused = true


func unpause():
    $Pause.hide()
    $ColorRect.color = pause_color
    $Message.text = ""
    $Message.hide()
    
    if UIGlobal.compass:
        $Compass.show()
    else:
        $Compass.hide()
    get_tree().paused = false
    paused = false
    unpausing.emit()


func set_sound_caption(caption: String, time: float):
    if UIGlobal.sound_captions:
        $SoundCaption.show()
    
    $SoundCaption.text = caption
    $SoundCaption/Timer.start(time)
    await $SoundCaption/Timer.timeout
    $SoundCaption.hide()
    return true


func _on_gravity_changed(grav_dir):
    match grav_dir:
        0:
            $ColorRect.color = Color("#00bf0032")
        1:
            $ColorRect.color = Color("#ffffff32")
        2:
            $ColorRect.color = Color("#d0a00032")
        3:
            $ColorRect.color = Color("#bf000032")
        4:
            $ColorRect.color = Color("#0000bf32")
        5:
            $ColorRect.color = Color("#a000d032")


func _on_player_color_change(grav_dir, look_dir) -> void:
    match grav_dir:
        0:
            if look_dir in [3, -1]:
                $Crosshair/Crosshair.modulate = Color("#a000d0cc")
            if look_dir in [2, -2]:
                $Crosshair/Crosshair.modulate = Color("#bf0000cc")
            if look_dir in [1, -3]:
                $Crosshair/Crosshair.modulate = Color("#0000bfcc")
            if look_dir == 0:
                $Crosshair/Crosshair.modulate = Color("#d0a000cc")
        1:
            if look_dir in [3, -1]:
                $Crosshair/Crosshair.modulate = Color("#0000bfcc")
            if look_dir in [2, -2]:
                $Crosshair/Crosshair.modulate = Color("#bf0000cc")
            if look_dir in [1, -3]:
                $Crosshair/Crosshair.modulate = Color("#a000d0cc")
            if look_dir == 0:
                $Crosshair/Crosshair.modulate = Color("#d0a000cc")
        2:
            if look_dir in [3, -1]:
                $Crosshair/Crosshair.modulate = Color("#0000bfcc")
            if look_dir in [2, -2]:
                $Crosshair/Crosshair.modulate = Color("#ffffffcc")
            if look_dir in [1, -3]:
                $Crosshair/Crosshair.modulate = Color("#a000d0cc")
            if look_dir == 0:
                $Crosshair/Crosshair.modulate = Color("#00bf00cc")
        3:
            if look_dir in [3, -1]:
                $Crosshair/Crosshair.modulate = Color("#0000bfcc")
            if look_dir in [2, -2]:
                $Crosshair/Crosshair.modulate = Color("#00bf00cc")
            if look_dir in [1, -3]:
                $Crosshair/Crosshair.modulate = Color("#a000d0cc")
            if look_dir == 0:
                $Crosshair/Crosshair.modulate = Color("#ffffffcc")
        4:
            if look_dir in [3, -1]:
                $Crosshair/Crosshair.modulate = Color("#00bf00cc")
            if look_dir in [2, -2]:
                $Crosshair/Crosshair.modulate = Color("#bf0000cc")
            if look_dir in [1, -3]:
                $Crosshair/Crosshair.modulate = Color("#ffffffcc")
            if look_dir == 0:
                $Crosshair/Crosshair.modulate = Color("#d0a000cc")
        5:
            if look_dir in [3, -1]:
                $Crosshair/Crosshair.modulate = Color("#ffffffcc")
            if look_dir in [2, -2]:
                $Crosshair/Crosshair.modulate = Color("#bf0000cc")
            if look_dir in [1, -3]:
                $Crosshair/Crosshair.modulate = Color("#00bf00cc")
            if look_dir == 0:
                $Crosshair/Crosshair.modulate = Color("#d0a000cc")


func _on_captions_toggled(toggled_on: bool) -> void:
    UIGlobal.captions = $Pause/PauseMenu/Captions.button_pressed


func _on_sound_captions_toggled(toggled_on: bool) -> void:
    UIGlobal.sound_captions = $Pause/PauseMenu/SoundCaptions.button_pressed


func _on_compass_toggled(toggled_on: bool) -> void:
    UIGlobal.compass = $Pause/PauseMenu/Compass.button_pressed


func _on_sensitivity_value_changed(value: float) -> void:
    UIGlobal.sensitivity = 500 - $Pause/PauseMenu/Sensitivity.value
