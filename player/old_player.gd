extends CharacterBody3D

# Thanks to LegionGames for the tutorial on a first-person camera.


signal gravity_changed

const SPEED = 6.0
const JUMP_VELOCITY = 6.0
const GRAVITY = 15.0

var on_floor = false

enum {UP, DOWN, LEFT, RIGHT, FORWARD, BACKWARD}
var grav_dir = DOWN

@export var sensitivity = 200
@onready var head = $Head
@onready var cam = $Head/Camera3D


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and \
			Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		head.rotation.y -= event.relative.x / sensitivity
		cam.rotation.x -= event.relative.y / sensitivity
		cam.rotation.x = clampf(cam.rotation.x, -PI/2, PI/2)
	
	if Input.is_action_just_pressed("pause"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if Input.is_action_just_pressed("click") and \
			Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	if $GroundCast.is_colliding():
		on_floor = true
	else:
		on_floor = false
	
	var input_dir = Input.get_vector("left", "right", "forward", "backward")
	var direction = (head.global_basis * Vector3(input_dir.x, 0, input_dir.y))
	
	# It shouldn't be this hard to modulate a float.
	var look_dir = int(floor((head.rotation.y - PI / 4) / (PI / 2))) % 4
	
	print(grav_dir)
	
	if grav_dir == UP:
		if not on_floor:
			velocity.y += GRAVITY * delta
		if Input.is_action_just_pressed("jump") and on_floor:
			velocity.y = -JUMP_VELOCITY
		
		if Input.is_action_just_pressed("change_gravity") and \
			cam.rotation.x > 0.475 * PI and on_floor:
			if -1 == look_dir or 3 == look_dir:
				grav_dir = BACKWARD
			elif -2 == look_dir or 2 == look_dir:
				grav_dir = RIGHT
			elif -3 == look_dir or 1 == look_dir:
				grav_dir = FORWARD
			elif 0 == look_dir:
				grav_dir = LEFT
			
			rotation.x += PI / 2
			cam.rotation.x = 0
			gravity_changed.emit(grav_dir)
			
	elif grav_dir == DOWN:
		if not on_floor:
			velocity.y -= GRAVITY * delta
		if Input.is_action_just_pressed("jump") and on_floor:
			velocity.y = JUMP_VELOCITY
		
		if Input.is_action_just_pressed("change_gravity") and \
			cam.rotation.x > 0.475 * PI and on_floor:
			if -1 == look_dir or 3 == look_dir:
				grav_dir = FORWARD
			elif -2 == look_dir or 2 == look_dir:
				grav_dir = RIGHT
			elif -3 == look_dir or 1 == look_dir:
				grav_dir = BACKWARD
			elif 0 == look_dir:
				grav_dir = LEFT
			
			rotation.x += PI / 2
			cam.rotation.x = 0
			gravity_changed.emit(grav_dir)
	
	elif grav_dir == LEFT:
		if not on_floor:
			velocity.z += GRAVITY * delta
		if Input.is_action_just_pressed("jump") and on_floor:
			velocity.z = -JUMP_VELOCITY
		
		if Input.is_action_just_pressed("change_gravity") and \
			cam.rotation.x > 0.475 * PI and on_floor:
			if -1 == look_dir or 3 == look_dir:
				grav_dir = FORWARD
			elif -2 == look_dir or 2 == look_dir:
				grav_dir = DOWN
			elif -3 == look_dir or 1 == look_dir:
				grav_dir = BACKWARD
			elif 0 == look_dir:
				grav_dir = UP
			
			rotation.x += PI / 2
			cam.rotation.x = 0
			gravity_changed.emit(grav_dir)
	
	elif grav_dir == RIGHT:
		if not on_floor:
			velocity.z -= GRAVITY * delta
		if Input.is_action_just_pressed("jump") and on_floor:
			velocity.z = JUMP_VELOCITY
		
		if Input.is_action_just_pressed("change_gravity") and \
			cam.rotation.x > 0.475 * PI and on_floor:
			if -1 == look_dir or 3 == look_dir:
				grav_dir = FORWARD
			elif -2 == look_dir or 2 == look_dir:
				grav_dir = UP
			elif -3 == look_dir or 1 == look_dir:
				grav_dir = BACKWARD
			elif 0 == look_dir:
				grav_dir = DOWN
			
			rotation.x += PI / 2
			cam.rotation.x = 0
			gravity_changed.emit(grav_dir)
	
	elif grav_dir == FORWARD:
		if not on_floor:
			velocity.z -= GRAVITY * delta
		if Input.is_action_just_pressed("jump") and on_floor:
			velocity.z = JUMP_VELOCITY
		
		if Input.is_action_just_pressed("change_gravity") and \
			cam.rotation.x > 0.475 * PI and on_floor:
			if -1 == look_dir or 3 == look_dir:
				grav_dir = UP
			elif -2 == look_dir or 2 == look_dir:
				grav_dir = RIGHT
			elif -3 == look_dir or 1 == look_dir:
				grav_dir = DOWN
			elif 0 == look_dir:
				grav_dir = LEFT
			
			rotation.x += PI / 2
			cam.rotation.x = 0
			gravity_changed.emit(grav_dir)
	
	elif grav_dir == BACKWARD:
		if not on_floor:
			velocity.z += GRAVITY * delta
		if Input.is_action_just_pressed("jump") and on_floor:
			velocity.z = -JUMP_VELOCITY
		
		if Input.is_action_just_pressed("change_gravity") and \
			cam.rotation.x > 0.475 * PI and on_floor:
			if -1 == look_dir or 3 == look_dir:
				grav_dir = DOWN
			elif -2 == look_dir or 2 == look_dir:
				grav_dir = RIGHT
			elif -3 == look_dir or 1 == look_dir:
				grav_dir = UP
			elif 0 == look_dir:
				grav_dir = LEFT
			
			rotation.x += PI / 2
			cam.rotation.x = 0
			gravity_changed.emit(grav_dir)
	
	else:
		print("...cheater")
	
	if on_floor:
		if direction.x:
			velocity.x = direction.x * SPEED
		else:
			velocity.x = lerp(velocity.x, 0.0, delta * 9.0)
		
		if direction.y:
			velocity.y = direction.y * SPEED
		else:
			velocity.y = lerp(velocity.y, 0.0, delta * 9.0)
		
		if direction.z:
			velocity.z = direction.z * SPEED
		else:
			velocity.z = lerp(velocity.z, 0.0, delta * 9.0)
	else:
		if direction.x:
			velocity.x = lerp(velocity.x, direction.x * SPEED, delta * 3.0)
		if direction.y:
			velocity.y = lerp(velocity.y, direction.y * SPEED, delta * 3.0)
		if direction.z:
			velocity.z = lerp(velocity.z, direction.z * SPEED, delta * 3.0)

	move_and_slide()
