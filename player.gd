extends Spatial

var world
var velocity = Vector3.ZERO
var on_ground = false
var camera
var yaw = 0.0
var pitch = 0.0
var move_input = Vector2.ZERO
var jump_pressed = false
var gravity = 20.0
var speed = 4.0
var jump_speed = 7.0

func _ready():
    camera = Camera.new()
    camera.translation = Vector3(0, 1.6, 0)
    add_child(camera)
    camera.current = true
    translation = Vector3(0, 20, 0)

func set_world(w):
    world = w

func _physics_process(delta):
    if world == null:
        return
    velocity.y -= gravity * delta
    var dir = Vector3()
    var basis_yaw = Basis(Vector3.UP, yaw)
    dir += basis_yaw.x * move_input.x
    dir += basis_yaw.z * -move_input.y
    dir = dir.normalized() * speed
    velocity.x = dir.x
    velocity.z = dir.z
    if jump_pressed and on_ground:
        velocity.y = jump_speed
        jump_pressed = false
    _move_with_collision(delta)
    var cam_rot = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch)
    camera.global_transform.basis = cam_rot
    on_ground = false
    var below = translation + Vector3(0, -0.1, 0)
    if world.is_solid(Vector3(floor(below.x), floor(below.y), floor(below.z))):
        on_ground = true

func _move_with_collision(delta):
    var pos = translation
    var new_pos = pos + velocity * delta
    var feet = Vector3(floor(new_pos.x), floor(new_pos.y), floor(new_pos.z))
    var head = Vector3(floor(new_pos.x), floor(new_pos.y + 1), floor(new_pos.z))
    if world.is_solid(feet) or world.is_solid(head):
        new_pos.y = pos.y
        velocity.y = 0
        var feet2 = Vector3(floor(new_pos.x), floor(new_pos.y), floor(new_pos.z))
        if world.is_solid(feet2):
            new_pos = pos
    translation = new_pos
