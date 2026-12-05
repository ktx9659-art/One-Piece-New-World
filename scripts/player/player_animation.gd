
extends AnimationPlayer

var player: CharacterBody3D
var body_root: Node3D
var active_animation_name := ""

const SKIN := Color(0.91, 0.66, 0.48)
const VEST := Color(0.72, 0.12, 0.10)
const SHIRT := Color(0.94, 0.88, 0.72)
const PANTS := Color(0.12, 0.25, 0.48)
const BOOT := Color(0.16, 0.10, 0.08)
const STRAW := Color(0.78, 0.57, 0.28)
const DARK := Color(0.12, 0.07, 0.06)


func _ready() -> void:
    player = get_parent() as CharacterBody3D

    if player == null:
        push_error("Personagem não encontrado.")
        return

    body_root = player.get_node_or_null("Body") as Node3D

    if body_root == null:
        push_error("Nó Body não encontrado.")
        return

    root_node = NodePath("..")

    build_character_model()
    create_animation_library()

    active_animation_name = "idle"
    play("idle")


func make_material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.82
    return material


func add_capsule(parent: Node3D, node_name: String,
        radius: float, height: float, color: Color,
        local_position: Vector3) -> MeshInstance3D:

    var instance := MeshInstance3D.new()
    instance.name = node_name

    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height

    instance.mesh = mesh
    instance.material_override = make_material(color)
    instance.position = local_position

    parent.add_child(instance)
    return instance


func add_sphere(parent: Node3D, node_name: String,
        radius: float, color: Color,
        local_position: Vector3) -> MeshInstance3D:

    var instance := MeshInstance3D.new()
    instance.name = node_name

    var mesh := SphereMesh.new()
    mesh.radius = radius
    mesh.height = radius * 2.0

    instance.mesh = mesh
    instance.material_override = make_material(color)
    instance.position = local_position

    parent.add_child(instance)
    return instance


func add_cylinder(parent: Node3D, node_name: String,
        radius: float, height: float, color: Color,
        local_position: Vector3) -> MeshInstance3D:

    var instance := MeshInstance3D.new()
    instance.name = node_name

    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height

    instance.mesh = mesh
    instance.material_override = make_material(color)
    instance.position = local_position

    parent.add_child(instance)
    return instance


func build_character_model() -> void:
    for child in body_root.get_children():
        body_root.remove_child(child)
        child.free()

    add_capsule(body_root, "Torso", 0.29, 0.82,
        VEST, Vector3(0, 0, 0))

    add_capsule(body_root, "Shirt", 0.19, 0.58,
        SHIRT, Vector3(0, 0.02, -0.045))

    add_sphere(body_root, "Head", 0.27,
        SKIN, Vector3(0, 0.66, 0))

    add_sphere(body_root, "Hair", 0.275,
        DARK, Vector3(0, 0.82, 0.025))

    add_cylinder(body_root, "HatBrim", 0.39, 0.055,
        STRAW, Vector3(0, 0.96, 0))

    add_cylinder(body_root, "HatTop", 0.235, 0.23,
        STRAW, Vector3(0, 1.09, 0.015))

    add_cylinder(body_root, "HatBand", 0.239, 0.045,
        VEST, Vector3(0, 1.035, 0.015))

    add_sphere(body_root, "EyeLeft", 0.035,
        DARK, Vector3(-0.095, 0.69, -0.238))

    add_sphere(body_root, "EyeRight", 0.035,
        DARK, Vector3(0.095, 0.69, -0.238))

    var left_arm := Node3D.new()
    left_arm.name = "LeftArm"
    left_arm.position = Vector3(-0.34, 0.27, 0)
    body_root.add_child(left_arm)

    add_capsule(left_arm, "ArmMesh", 0.105, 0.58,
        SKIN, Vector3(0, -0.25, 0))

    var right_arm := Node3D.new()
    right_arm.name = "RightArm"
    right_arm.position = Vector3(0.34, 0.27, 0)
    body_root.add_child(right_arm)

    add_capsule(right_arm, "ArmMesh", 0.105, 0.58,
        SKIN, Vector3(0, -0.25, 0))

    var left_leg := Node3D.new()
    left_leg.name = "LeftLeg"
    left_leg.position = Vector3(-0.16, -0.36, 0)
    body_root.add_child(left_leg)

    add_capsule(left_leg, "LegMesh", 0.13, 0.62,
        PANTS, Vector3(0, -0.25, 0))

    add_sphere(left_leg, "Boot", 0.14,
        BOOT, Vector3(0, -0.52, -0.045))

    var right_leg := Node3D.new()
    right_leg.name = "RightLeg"
    right_leg.position = Vector3(0.16, -0.36, 0)
    body_root.add_child(right_leg)

    add_capsule(right_leg, "LegMesh", 0.13, 0.62,
        PANTS, Vector3(0, -0.25, 0))

    add_sphere(right_leg, "Boot", 0.14,
        BOOT, Vector3(0, -0.52, -0.045))

    add_cylinder(body_root, "Belt", 0.30, 0.09,
        STRAW, Vector3(0, -0.28, 0))


func add_track(animation: Animation, path: String,
        times: Array, values: Array) -> void:

    var track := animation.add_track(Animation.TYPE_VALUE)

    animation.track_set_path(track, NodePath(path))
    animation.track_set_interpolation_type(
        track, Animation.INTERPOLATION_CUBIC
    )

    for i in range(times.size()):
        animation.track_insert_key(
            track, times[i], values[i]
        )


func create_animation_library() -> void:
    var library := AnimationLibrary.new()

    var idle := Animation.new()
    idle.length = 1.6
    idle.loop_mode = Animation.LOOP_LINEAR

    add_track(idle, "Body:position",
        [0.0, 0.8, 1.6],
        [
            Vector3(0, 0.9, 0),
            Vector3(0, 0.925, 0),
            Vector3(0, 0.9, 0)
        ])

    library.add_animation("idle", idle)

    var walk := Animation.new()
    walk.length = 0.72
    walk.loop_mode = Animation.LOOP_LINEAR

    add_track(walk, "Body/LeftArm:rotation",
        [0.0, 0.36, 0.72],
        [
            Vector3(-0.48, 0, 0),
            Vector3(0.48, 0, 0),
            Vector3(-0.48, 0, 0)
        ])

    add_track(walk, "Body/RightArm:rotation",
        [0.0, 0.36, 0.72],
        [
            Vector3(0.48, 0, 0),
            Vector3(-0.48, 0, 0),
            Vector3(0.48, 0, 0)
        ])

    add_track(walk, "Body/LeftLeg:rotation",
        [0.0, 0.36, 0.72],
        [
            Vector3(0.42, 0, 0),
            Vector3(-0.42, 0, 0),
            Vector3(0.42, 0, 0)
        ])

    add_track(walk, "Body/RightLeg:rotation",
        [0.0, 0.36, 0.72],
        [
            Vector3(-0.42, 0, 0),
            Vector3(0.42, 0, 0),
            Vector3(-0.42, 0, 0)
        ])

    library.add_animation("walk", walk)

    var run := Animation.new()
    run.length = 0.42
    run.loop_mode = Animation.LOOP_LINEAR

    add_track(run, "Body:position",
        [0.0, 0.21, 0.42],
        [
            Vector3(0, 0.9, 0),
            Vector3(0, 0.97, 0),
            Vector3(0, 0.9, 0)
        ])

    add_track(run, "Body/LeftArm:rotation",
        [0.0, 0.21, 0.42],
        [
            Vector3(-0.9, 0, 0),
            Vector3(0.9, 0, 0),
            Vector3(-0.9, 0, 0)
        ])

    add_track(run, "Body/RightArm:rotation",
        [0.0, 0.21, 0.42],
        [
            Vector3(0.9, 0, 0),
            Vector3(-0.9, 0, 0),
            Vector3(0.9, 0, 0)
        ])

    add_track(run, "Body/LeftLeg:rotation",
        [0.0, 0.21, 0.42],
        [
            Vector3(0.75, 0, 0),
            Vector3(-0.75, 0, 0),
            Vector3(0.75, 0, 0)
        ])

    add_track(run, "Body/RightLeg:rotation",
        [0.0, 0.21, 0.42],
        [
            Vector3(-0.75, 0, 0),
            Vector3(0.75, 0, 0),
            Vector3(-0.75, 0, 0)
        ])

    library.add_animation("run", run)

    var jump := Animation.new()
    jump.length = 0.28

    add_track(jump, "Body/LeftArm:rotation",
        [0.0, 0.28],
        [
            Vector3(-2.2, 0, 0),
            Vector3(-2.2, 0, 0)
        ])

    add_track(jump, "Body/RightArm:rotation",
        [0.0, 0.28],
        [
            Vector3(-2.2, 0, 0),
            Vector3(-2.2, 0, 0)
        ])

    library.add_animation("jump", jump)

    var fall := Animation.new()
    fall.length = 0.5
    fall.loop_mode = Animation.LOOP_LINEAR

    add_track(fall, "Body/LeftArm:rotation",
        [0.0, 0.5],
        [
            Vector3(-1.15, 0, -0.25),
            Vector3(-1.15, 0, -0.25)
        ])

    add_track(fall, "Body/RightArm:rotation",
        [0.0, 0.5],
        [
            Vector3(-1.15, 0, 0.25),
            Vector3(-1.15, 0, 0.25)
        ])

    library.add_animation("fall", fall)

    add_animation_library("", library)


func _physics_process(_delta: float) -> void:
    if player == null or body_root == null:
        return

    var next_animation := "idle"

    if not player.is_on_floor():
        if player.velocity.y > 0.1:
            next_animation = "jump"
        else:
            next_animation = "fall"
    else:
        var speed := Vector2(
            player.velocity.x,
            player.velocity.z
        ).length()

        if speed > 0.2:
            if bool(player.get("is_running")):
                next_animation = "run"
            else:
                next_animation = "walk"

    if next_animation != active_animation_name:
        active_animation_name = next_animation
        play(active_animation_name, 0.12)
