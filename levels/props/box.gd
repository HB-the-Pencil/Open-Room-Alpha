extends RigidBody3D


signal respawn_box

@onready var material = $MeshInstance3D.get_active_material(0)


func reset():
    # This function is necessary because the box is what needs to be reset, but
    # the spawnpoint itself is never reset.
    respawn_box.emit()


func change_gravity(grav_dir):
    match grav_dir:
        0:
            $GravArea.gravity_direction = Vector3(0, 1, 0)
            material.albedo_color = Color("#bbffbb")
        1:
            $GravArea.gravity_direction = Vector3(0, -1, 0)
            material.albedo_color = Color("#ffffff")
        2:
            $GravArea.gravity_direction = Vector3(-1, 0, 0)
            material.albedo_color = Color("#ffffbb")
        3:
            $GravArea.gravity_direction = Vector3(1, 0, 0)
            material.albedo_color = Color("#ffbbbb")
        4:
            $GravArea.gravity_direction = Vector3(0, 0,-1)
            material.albedo_color = Color("#bbbbff")
        5:
            $GravArea.gravity_direction = Vector3(0, 0, 1)
            material.albedo_color = Color("#ffbbff")
