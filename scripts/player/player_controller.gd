
extends CharacterBody3D

@export var walk_speed: float = 5.0
@export var run_speed: float = 8.0
@export var jump_velocity: float = 5.0
@export var mouse_sensitivity: float = 0.003

var gravity: float = ProjectSettings.get_setting(
    "physics/3d/default_gravity"
)

var mobile_input: Vector2 = Vector2.ZERO
var is_running: bool = false

@onready var camera_pivot: Node3D = $CameraPivot

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

    elif event is InputEventKey and event.pressed:
        if event.keycode == KEY_ESCAPE:
            Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

    elif event is InputEventMouseMotion:
        if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
            camera_pivot.rotation.y -= event.relative.x * mouse_sensitivity

            camera_pivot.rotation.x = clamp(
                camera_pivot.rotation.x - event.relative.y * mouse_sensitivity,
                deg_to_rad(-45),
                deg_to_rad(35)
            )

func set_mobile_input(value: Vector2) -> void:
    mobile_input = value.limit_length(1.0)

func set_running(value: bool) -> void:
    is_running = value

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("ui_accept"):
        velocity.y = jump_velocity

    var input_dir := Input.get_vector(
        "ui_left",
        "ui_right",
        "ui_up",
        "ui_down"
    )

    if mobile_input.length() > 0.01:
        input_dir = mobile_input

    var direction := (
        camera_pivot.global_transform.basis *
        Vector3(input_dir.x, 0, input_dir.y)
    )

    direction.y = 0
    direction = direction.normalized()

    var speed := run_speed if is_running else walk_speed

    if direction.length() > 0.01:
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
        look_at(global_position + direction, Vector3.UP)
    else:
        velocity.x = move_toward(velocity.x, 0, walk_speed)
        velocity.z = move_toward(velocity.z, 0, walk_speed)

    move_and_slide()
