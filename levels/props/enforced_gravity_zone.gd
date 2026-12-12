extends Node3D


enum GravityStates {UP, DOWN, LEFT, RIGHT, FORWARD, BACKWARD}

@export var direction: GravityStates = GravityStates.DOWN
@export var size: Vector3 = Vector3.ONE

var time = 0


var materials = [
    preload("res://assets/world/materials/up_zone.tres"),
    preload("res://assets/world/materials/down_zone.tres"),
    preload("res://assets/world/materials/left_zone.tres"),
    preload("res://assets/world/materials/right_zone.tres"),
    preload("res://assets/world/materials/forward_zone.tres"),
    preload("res://assets/world/materials/backward_zone.tres"),
]

var curve = preload("res://assets/ui/formats/smooth_curve_in_out.tres")


func _ready() -> void:
    $GravArea/Mesh.set_surface_override_material(0, materials[direction])
    $GravArea/Collider.shape.size = size
    $GravArea/Mesh.mesh.size = size
    
    $GravArea/Particles.set_visibility_aabb(AABB(Vector3.ZERO, size * 10))
    $GravArea/Particles.amount = size.x * size.y * size.z * 10
    
    # I ended up having to hardcode this because the size changes :(
    var process = ParticleProcessMaterial.new()
    process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
    process.emission_box_extents = size/2
    process.scale_min = 0
    process.scale_max = 1
    process.scale_curve = curve
    
    
    match direction:
        0:
            process.gravity = Vector3(0, 1, 0)
        1:
            process.gravity = Vector3(0, -1, 0)
        2:
            process.gravity = Vector3(-1, 0, 0)
        3:
            process.gravity = Vector3(1, 0, 0)
        4:
            process.gravity = Vector3(0, 0, -1)
        5:
            process.gravity = Vector3(0, 0, 1)
    
    $GravArea/Particles.process_material = process


func _process(delta: float) -> void:
    pass


func _on_grav_area_body_entered(body: Node3D) -> void:
    if body.name == "Player" or body.name == "Box":
        body.change_gravity(direction)
