
extends AnimationPlayer

var player: CharacterBody3D
var body_mesh: Node3D
var current_animation := ""


func _ready() -> void:
    player = get_parent() as CharacterBody3D
    body_mesh = player.get_node_or_null("Body")

    root_node = NodePath("..")

    create_animation_library()


func create_animation_library() -> void:
    var library := AnimationLibrary.new()

    library.add_animation("idle", make_animation(
        1.6,
        [0.0, 0.8, 1.6],
        [Vector3(0, 0.9, 0),
         Vector3(0, 0.92, 0),
         Vector3(0, 0.9, 0)],
        true
    ))

    library.add_animation("walk", make_animation(
        0.7,
        [0.0, 0.35, 0.7],
        [Vector3(0, 0.9, 0),
         Vector3(0, 0.98, 0),
         Vector3(0, 0.9, 0)],
        true
    ))

    library.add_animation("run", make_animation(
        0.42,
        [0.0, 0.21, 0.42],
        [Vector3(0, 0.9, 0),
         Vector3(0, 1.03, 0),
         Vector3(0, 0.9, 0)],
        true
    ))

    library.add_animation("jump", make_animation(
        0.35,
        [0.0, 0.35],
        [Vector3(0, 0.9, 0),
         Vector3(0, 1.0, 0)],
        false
    ))

    library.add_animation("fall", make_animation(
        0.5,
        [0.0, 0.5],
        [Vector3(0, 1.0, 0),
         Vector3(0, 0.9, 0)],
        true
    ))

    add_animation_library("", library)


func make_animation(
    duration: float,
    times: Array,
    positions: Array,
    looping: bool
) -> Animation:

    var animation := Animation.new()
    animation.length = duration

    animation.loop_mode = (
        Animation.LOOP_LINEAR if looping
        else Animation.LOOP_NONE
    )

    var track := animation.add_track(
        Animation.TYPE_VALUE
    )

    animation.track_set_path(
        track,
        NodePath("Body:position")
    )

    for i in range(times.size()):
        animation.track_insert_key(
            track,
            times[i],
            positions[i]
        )

    return animation


func _physics_process(_delta: float) -> void:

    if player == null or body_mesh == null:
        return

    var next_animation := "idle"

    if not player.is_on_floor():

        if player.velocity.y > 0.1:
            next_animation = "jump"
        else:
            next_animation = "fall"

    else:
        var horizontal_speed := Vector2(
            player.velocity.x,
            player.velocity.z
        ).length()

        if horizontal_speed > 0.2:
            if player.get("is_running"):
                next_animation = "run"
            else:
                next_animation = "walk"

    if next_animation != current_animation:
        current_animation = next_animation
        play(current_animation, 0.15)
