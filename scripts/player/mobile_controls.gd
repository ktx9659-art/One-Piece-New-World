
extends Control

var target_player: CharacterBody3D

var joystick_finger := -1
var camera_finger := -1
var run_finger := -1

var joystick_center := Vector2.ZERO
var joystick_position := Vector2.ZERO
var joystick_radius := 75.0

var run_pressed := false


func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_STOP
    queue_redraw()


func setup(player: CharacterBody3D) -> void:
    target_player = player


func _process(_delta: float) -> void:
    if target_player == null:
        return

    if joystick_finger != -1:
        var direction = (
            joystick_position - joystick_center
        ) / joystick_radius

        target_player.set_mobile_input(
            direction.limit_length(1.0)
        )
    else:
        target_player.set_mobile_input(Vector2.ZERO)


func _draw() -> void:
    var screen = get_viewport_rect().size

    var base = Vector2(105, screen.y - 115)
    var run_button = Vector2(screen.x - 205, screen.y - 105)
    var jump_button = Vector2(screen.x - 90, screen.y - 105)

    draw_circle(base, joystick_radius, Color(0.1, 0.1, 0.1, 0.45))
    draw_circle(
        joystick_position if joystick_finger != -1 else base,
        32,
        Color(0.8, 0.8, 0.8, 0.75)
    )

    draw_circle(run_button, 48, Color(0.1, 0.45, 0.9, 0.7))
    draw_string(
        ThemeDB.fallback_font,
        run_button + Vector2(-22, 6),
        "CORRER",
        HORIZONTAL_ALIGNMENT_LEFT,
        -1,
        16,
        Color.WHITE
    )

    draw_circle(jump_button, 48, Color(0.1, 0.7, 0.3, 0.75))
    draw_string(
        ThemeDB.fallback_font,
        jump_button + Vector2(-17, 6),
        "PULAR",
        HORIZONTAL_ALIGNMENT_LEFT,
        -1,
        16,
        Color.WHITE
    )


func _gui_input(event: InputEvent) -> void:
    var screen = get_viewport_rect().size

    var base = Vector2(105, screen.y - 115)
    var run_button = Vector2(screen.x - 205, screen.y - 105)
    var jump_button = Vector2(screen.x - 90, screen.y - 105)

    if event is InputEventScreenTouch:

        if event.pressed:
            if event.position.distance_to(base) < 110:
                joystick_finger = event.index
                joystick_center = base
                joystick_position = event.position
                accept_event()
                queue_redraw()
                return

            if event.position.distance_to(run_button) < 55:
                run_finger = event.index
                run_pressed = true
                if target_player:
                    target_player.set_running(true)
                accept_event()
                return

            if event.position.distance_to(jump_button) < 55:
                if target_player:
                    target_player.request_mobile_jump()
                accept_event()
                return

            if event.position.x > screen.x * 0.48:
                camera_finger = event.index
                accept_event()
                return

        else:
            if event.index == joystick_finger:
                joystick_finger = -1
                joystick_position = base
                accept_event()
                queue_redraw()

            if event.index == run_finger:
                run_finger = -1
                run_pressed = false
                if target_player:
                    target_player.set_running(false)
                accept_event()

            if event.index == camera_finger:
                camera_finger = -1
                accept_event()


    elif event is InputEventScreenDrag:

        if event.index == joystick_finger:
            joystick_position = event.position

            var offset = joystick_position - base
            if offset.length() > joystick_radius:
                joystick_position = (
                    base + offset.normalized() * joystick_radius
                )

            accept_event()
            queue_redraw()

        elif event.index == camera_finger:
            if target_player:
                target_player.rotate_camera_touch(event.relative)

            accept_event()
