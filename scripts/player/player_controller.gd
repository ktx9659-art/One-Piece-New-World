
extends CharacterBody3D

@export_group("Movimento")
@export var walk_speed: float = 5.0
@export var run_speed: float = 8.0
@export var jump_velocity: float = 5.0
@export var acceleration: float = 18.0

@export_group("Camera")
@export var mouse_sensitivity: float = 0.003
@export var camera_smoothing: float = 12.0
@export var min_camera_angle: float = -45.0
@export var max_camera_angle: float = 35.0

var gravity: float = float(
    ProjectSettings.get_setting("physics/3d/default_gravity")
)

var mobile_input: Vector2 = Vector2.ZERO
var mobile_running: bool = false
var mobile_jump_requested: bool = false

var is_running: bool = false
var target_camera_rotation := Vector2.ZERO

@onready var camera_pivot: Node3D = $CameraPivot


func _ready() -> void:
    target_camera_rotation = Vector2(
        camera_pivot.rotation.x,
        camera_pivot.rotation.y
    )


func _unhandled_input(event: InputEvent) -> void:

    if event is InputEventMouseButton and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

    elif event is InputEventKey and event.pressed:
        if event.keycode == KEY_ESCAPE:
            Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

    elif event is InputEventMouseMotion:
        if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:

            target_camera_rotation.y -= (
                event.relative.x * mouse_sensitivity
            )

            target_camera_rotation.x -= (
                event.relative.y * mouse_sensitivity
            )

            target_camera_rotation.x = clamp(
                target_camera_rotation.x,
                deg_to_rad(min_camera_angle),
                deg_to_rad(max_camera_angle)
            )


# CONTROLES MOBILE

func set_mobile_input(value: Vector2) -> void:
    mobile_input = value.limit_length(1.0)


func set_running(value: bool) -> void:
    mobile_running = value


func request_mobile_jump() -> void:
    mobile_jump_requested = true


# CAMERA POR TOQUE

func rotate_camera_touch(relative: Vector2) -> void:

    target_camera_rotation.y -= (
        relative.x * mouse_sensitivity
    )

    target_camera_rotation.x -= (
        relative.y * mouse_sensitivity
    )

    target_camera_rotation.x = clamp(
        target_camera_rotation.x,
        deg_to_rad(min_camera_angle),
        deg_to_rad(max_camera_angle)
    )


# MOVIMENTAÇÃO PRINCIPAL

func _physics_process(delta: float) -> void:

    # CAMERA SUAVE

    camera_pivot.rotation.x = lerp_angle(
        camera_pivot.rotation.x,
        target_camera_rotation.x,
        camera_smoothing * delta
    )

    camera_pivot.rotation.y = lerp_angle(
        camera_pivot.rotation.y,
        target_camera_rotation.y,
        camera_smoothing * delta
    )

    # CORRIDA

    is_running = (
        Input.is_key_pressed(KEY_SHIFT)
        or mobile_running
    )

    # GRAVIDADE

    if not is_on_floor():
        velocity.y -= gravity * delta

    # PULO

    var wants_jump := (
        Input.is_action_just_pressed("ui_accept")
        or mobile_jump_requested
    )

    mobile_jump_requested = false

    if is_on_floor() and wants_jump:
        velocity.y = jump_velocity

    # DIREÇÃO DO MOVIMENTO

    var input_dir := Input.get_vector(
        "ui_left",
        "ui_right",
        "ui_up",
        "ui_down"
    )

    if mobile_input.length() > 0.01:
        input_dir = mobile_input

    # MOVIMENTO RELATIVO À CÂMERA

    var basis := camera_pivot.global_transform.basis

    var direction := basis * Vector3(
        input_dir.x,
        0,
        input_dir.y
    )

    direction.y = 0
    direction = direction.normalized()

    var speed := run_speed if is_running else walk_speed

    # ACELERAÇÃO E ROTAÇÃO

    if direction.length() > 0.01:

        velocity.x = move_toward(
            velocity.x,
            direction.x * speed,
            acceleration * delta
        )

        velocity.z = move_toward(
            velocity.z,
            direction.z * speed,
            acceleration * delta
        )

        var target_rotation := atan2(
            -direction.x,
            -direction.z
        )

        rotation.y = lerp_angle(
            rotation.y,
            target_rotation,
            12.0 * delta
        )

    else:

        velocity.x = move_toward(
            velocity.x,
            0,
            acceleration * delta
        )

        velocity.z = move_toward(
            velocity.z,
            0,
            acceleration * delta
        )

    move_and_slide()
