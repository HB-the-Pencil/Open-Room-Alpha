extends RigidBody3D


signal gravity_changed
signal color_change

@onready var head = $Head
@onready var cam = $Head/Cam
@onready var box_ray = $Head/Cam/Camera3D/BoxRay
@onready var box_hold = $Head/Cam/Camera3D/BoxHold
@onready var compass = $PlayerUI/Compass/SubViewport/Compass
@onready var crosshair_player = $PlayerUI/Crosshair/AnimationPlayer

const m_cap = Input.MOUSE_MODE_CAPTURED
const m_vis = Input.MOUSE_MODE_VISIBLE

const SPEED = 24
const MAX_SPEED = 12
const JUMP_POWER = 8
var GRAVITY = ProjectSettings.get_setting("physics/3d/default_gravity")
var on_floor = false

enum {UP, DOWN, LEFT, RIGHT, FORWARD, BACKWARD}
var grav_dir = DOWN
var up_dir = Vector3(0, 1, 0)

var grab_target = null
var holding = false

# This is to fix a clipping bug in the first level.
var can_move = true

# Sound arrays. Change to dicts once you have audio files (key = caption, 
# value = file)
var jump_sounds = {
    "^ Whoosh ^": preload("res://assets/world/audio/sfx/jump_1.mp3"),
    "^ Swish ^": preload("res://assets/world/audio/sfx/jump_2.mp3"),
    "^ Fwoosh ^": preload("res://assets/world/audio/sfx/jump_3.mp3"),
    "^ Swoosh ^": preload("res://assets/world/audio/sfx/jump_4.mp3"),
}
var land_sounds = {
    "v Clank v": preload("res://assets/world/audio/sfx/land_1.mp3"),
    "v Thump v": preload("res://assets/world/audio/sfx/land_2.mp3"),
    "v Thunk v": preload("res://assets/world/audio/sfx/land_3.mp3"),
    "v Clunk v": preload("res://assets/world/audio/sfx/land_4.mp3"),
}
var gravity_sounds = {
    "@ Gravity changes @": preload("res://assets/world/audio/sfx/gravity_1.mp3"),
    "@ Gravity spins @": preload("res://assets/world/audio/sfx/gravity_2.mp3"),
    "@ Gravity flips @": preload("res://assets/world/audio/sfx/gravity_3.mp3"),
    "@ Gravity rotates @": preload("res://assets/world/audio/sfx/gravity_4.mp3"),
}
var pickup_sounds = {
    "# Box grabbed #": preload("res://assets/world/audio/sfx/grab_1.mp3"),
    "# Box picked up #": preload("res://assets/world/audio/sfx/grab_2.mp3"),
    "# Box lifted #": preload("res://assets/world/audio/sfx/grab_3.mp3"),
    "# Box taken #": preload("res://assets/world/audio/sfx/grab_4.mp3"),
}


func change_gravity(new_grav):
    var gravity_sound = gravity_sounds.keys().pick_random()
    $GravPlayer.stream = gravity_sounds[gravity_sound]
    $PlayerUI.set_sound_caption(gravity_sound, 0.75)
    $GravPlayer.play()
    
    # This is to fix an issue with multi-axis rotation. Keep the front wall
    # in the front.
    if grav_dir in [LEFT, RIGHT, DOWN] and new_grav == UP:
        head.rotation.y += PI
    if new_grav in [LEFT, RIGHT, DOWN] and grav_dir == UP:
        head.rotation.y -= PI
    
    # Changing to the right.
    if grav_dir == FORWARD and new_grav == RIGHT:
        head.rotation.y -= PI/2
    if grav_dir == BACKWARD and new_grav == RIGHT:
        head.rotation.y += PI/2
    if new_grav == BACKWARD and grav_dir == RIGHT:
        head.rotation.y -= PI/2
    if new_grav == FORWARD and grav_dir == RIGHT:
        head.rotation.y += PI/2
    
    # Changing to the left. This isn't very DRY, but it prevents a bunch of 
    # multi-line conditionals.
    if grav_dir == FORWARD and new_grav == LEFT:
        head.rotation.y += PI/2
    if grav_dir == BACKWARD and new_grav == LEFT:
        head.rotation.y -= PI/2
    if new_grav == BACKWARD and grav_dir == LEFT:
        head.rotation.y += PI/2
    if new_grav == FORWARD and grav_dir == LEFT:
        head.rotation.y -= PI/2
    
    grav_dir = new_grav
    match grav_dir:
        UP:
            $PlayerGrav.gravity_direction = Vector3(0, 1, 0)
            rotation = Vector3(PI, 0, 0)
        DOWN:
            $PlayerGrav.gravity_direction = Vector3(0, -1, 0)
            rotation = Vector3(0, 0, 0)
        LEFT:
            $PlayerGrav.gravity_direction = Vector3(-1, 0, 0)
            rotation = Vector3(0, 0, -PI/2)
        RIGHT:
            $PlayerGrav.gravity_direction = Vector3(1, 0, 0)
            rotation = Vector3(0, 0, PI/2)
        FORWARD:
            $PlayerGrav.gravity_direction = Vector3(0, 0,-1)
            rotation = Vector3(PI/2, 0, 0)
        BACKWARD:
            $PlayerGrav.gravity_direction = Vector3(0, 0, 1)
            rotation = Vector3(-PI/2, 0, 0)
    
    compass.rotation = rotation
    compass.rotation.y = -head.rotation.y
    
    gravity_changed.emit(grav_dir)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    Input.mouse_mode = m_cap
    change_gravity(grav_dir)


func _input(event: InputEvent) -> void:
    # Handle pausing first and foremost.
    if Input.is_action_just_pressed("pause"):
        Input.mouse_mode = m_vis
        $PlayerUI.pause()
    
    # Look around.
    if event is InputEventMouseMotion and Input.mouse_mode == m_cap:
        head.rotation.y -= event.relative.x / UIGlobal.sensitivity
        cam.rotation.x -= event.relative.y / UIGlobal.sensitivity
        cam.rotation.x = clampf(cam.rotation.x, -PI/2, PI/2)
        
        # This unexpectedly fixed my issue. Go figure.
        # Technically, the compass is backwards; the color in the center of the
        # sphere is the direction you're facing (and therefore the direction that
        # is about to be "down").
        compass.rotation.y = -head.rotation.y
        
    # Temporary, zoom camera for debug @@
    if Input.is_action_pressed("zoom_out"):
        $Head/Cam/Camera3D.position.z += 1
    if Input.is_action_pressed("zoom_in"):
        $Head/Cam/Camera3D.position.z -= 1


func _physics_process(delta: float) -> void:    
    var input = Vector3.ZERO
    
    # Divide the player's look direction into the four quadrants.
    var look_dir = int(floor((head.rotation.y - PI / 4) / (PI / 2))) % 4
    
    # Handle movement for each direction.
    var can_change = cam.rotation.x > 0.475 * PI and on_floor and not holding and can_move
    var changing_gravity = Input.is_action_just_pressed("change_gravity") and can_change
    
    if can_change:
        color_change.emit(grav_dir, look_dir)
        crosshair_player.play("can_change")
    else:
        crosshair_player.play("default")
    
    # Change gravity and handle jumps.
    var jump_sound = jump_sounds.keys().pick_random()
    
    match grav_dir:
        UP:
            if changing_gravity:
                handle_look(look_dir, BACKWARD, RIGHT, FORWARD, LEFT)
            
            if Input.is_action_just_pressed("jump") and on_floor and can_move:
                $JumpPlayer.stream = jump_sounds[jump_sound]
                $PlayerUI.set_sound_caption(jump_sound, 0.75)
                $JumpPlayer.play()
                
                apply_central_impulse(Vector3(0.0, -JUMP_POWER, 0.0))
        
        DOWN:
            if changing_gravity:
                handle_look(look_dir, FORWARD, RIGHT, BACKWARD, LEFT)
            
            if Input.is_action_just_pressed("jump") and on_floor and can_move:
                $JumpPlayer.stream = jump_sounds[jump_sound]
                $PlayerUI.set_sound_caption(jump_sound, 0.75)
                $JumpPlayer.play()
                
                apply_central_impulse(Vector3(0.0, JUMP_POWER, 0.0))
        
        LEFT:
            if changing_gravity:
                handle_look(look_dir, FORWARD, DOWN, BACKWARD, UP)
            
            if Input.is_action_just_pressed("jump") and on_floor and can_move:
                $JumpPlayer.stream = jump_sounds[jump_sound]
                $PlayerUI.set_sound_caption(jump_sound, 0.75)
                $JumpPlayer.play()
                
                apply_central_impulse(Vector3(JUMP_POWER, 0.0, 0.0))
        
        RIGHT:
            if changing_gravity:
                handle_look(look_dir, FORWARD, UP, BACKWARD, DOWN)
            
            if Input.is_action_just_pressed("jump") and on_floor and can_move:
                $JumpPlayer.stream = jump_sounds[jump_sound]
                $PlayerUI.set_sound_caption(jump_sound, 0.75)
                $JumpPlayer.play()
                
                apply_central_impulse(Vector3(-JUMP_POWER, 0.0, 0.0))
        
        FORWARD:
            if changing_gravity:
                handle_look(look_dir, UP, RIGHT, DOWN, LEFT)
            
            if Input.is_action_just_pressed("jump") and on_floor and can_move:
                $JumpPlayer.stream = jump_sounds[jump_sound]
                $PlayerUI.set_sound_caption(jump_sound, 0.75)
                $JumpPlayer.play()
                
                apply_central_impulse(Vector3(0.0, 0.0, JUMP_POWER))
        
        BACKWARD:
            if changing_gravity:
                handle_look(look_dir, DOWN, RIGHT, UP, LEFT)
            
            if Input.is_action_just_pressed("jump") and on_floor and can_move:
                $JumpPlayer.stream = jump_sounds[jump_sound]
                $PlayerUI.set_sound_caption(jump_sound, 0.75)
                $JumpPlayer.play()
                
                apply_central_impulse(Vector3(0.0, 0.0, -JUMP_POWER))
    
    # Update velocity.
    if not can_move:
        # The orbit makes it look like the player is being held in space.
        $Orbit.show()
        input = Vector3.ZERO
    else:
        $Orbit.hide()
        input.x = Input.get_axis("left", "right")
        input.z = Input.get_axis("forward", "backward")
    
    var force = $Head.global_basis * input * SPEED * delta
    
    if on_floor:
        if linear_velocity.length() < MAX_SPEED:
            apply_central_impulse(force)
    else:
        if linear_velocity.length() < GRAVITY:
            apply_central_impulse(force * 0.25)
    
    # Handle box-grabbing things.
    handle_grab()


func handle_look(look_dir, f_dir, r_dir, b_dir, l_dir):
    if -1 == look_dir or 3 == look_dir:
        change_gravity(f_dir)
    elif -2 == look_dir or 2 == look_dir:
        change_gravity(r_dir)
    elif -3 == look_dir or 1 == look_dir:
        change_gravity(b_dir)
    elif 0 == look_dir:
        change_gravity(l_dir)
    
    cam.rotation.x = 0


func handle_grab():
    if box_ray.is_colliding() and box_ray.get_collider().name == "Box":
        grab_target = box_ray.get_collider()
        if not holding:
            crosshair_player.play("can_grab")
            if Input.is_action_just_pressed("click"):
                var pickup_sound = pickup_sounds.keys().pick_random()
                
                $GrabPlayer.stream = pickup_sounds[pickup_sound]
                $PlayerUI.set_sound_caption(pickup_sound, 0.75)
                $GrabPlayer.play()
                
                grab_target.freeze = true
                grab_target.global_position = box_hold.global_position
                grab_target.change_gravity(grav_dir)
                await get_tree().create_timer(0.1).timeout
                holding = true
    
    if holding:
        grab_target.global_position = box_hold.global_position
        crosshair_player.play("default")
        
        if Input.is_action_just_pressed("click"):
            grab_target.freeze = false
            grab_target.apply_central_impulse(linear_velocity)
            await get_tree().create_timer(0.1).timeout
            holding = false
        
        if Input.is_action_just_pressed("right_click"):
            grab_target.freeze = false
            grab_target.apply_central_impulse(
                $Head.global_basis * Vector3(0, 0, -5) + linear_velocity
            )
            await get_tree().create_timer(0.1).timeout
            holding = false


func reset(reset_position):
    head.rotation.y = 0
    cam.rotation.x = 0
    if grab_target:
        grab_target.reset()
    holding = false
    change_gravity(1)
    linear_velocity = Vector3.ZERO
    global_position = reset_position


func set_message(message, time):
    $PlayerUI/Message.show()
    $PlayerUI/Message.text = message
    await get_tree().create_timer(time).timeout
    $PlayerUI/Message.text = ""
    $PlayerUI/Message.hide()
    return true


func _on_floor_collide_body_entered(body: Node3D) -> void:
    var land_sound = land_sounds.keys().pick_random()
    
    $LandPlayer.stream = land_sounds[land_sound]
    $PlayerUI.set_sound_caption(land_sound, 0.75)
    $LandPlayer.play()
    on_floor = true


func _on_floor_collide_body_exited(body: Node3D) -> void:
    on_floor = false


func _on_player_ui_unpausing() -> void:
    Input.mouse_mode = m_cap
