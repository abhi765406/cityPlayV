extends CharacterBody3D

@export var speed := 6.5
@export var gravity := 18.0
var move_touch := Vector2.ZERO

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0
    var input_dir := Vector2(
        Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    )
    if input_dir.length() > 1:
        input_dir = input_dir.normalized()
    var dir := Vector3(input_dir.x,0,input_dir.y)
    velocity.x = dir.x * speed
    velocity.z = dir.z * speed
    if dir.length() > 0.1:
        rotation.y = atan2(-dir.x,-dir.z)
    move_and_slide()
