
extends Node3D

const SPAWN_SERVICE_SCRIPT = preload(
    "res://scripts/world/spawn_service.gd"
)

var ui_layer: CanvasLayer
var status_label: Label
var name_input: LineEdit
var enter_button: Button
var player: Node3D
var spawn_service: Node


func _ready() -> void:
    spawn_service = SPAWN_SERVICE_SCRIPT.new()
    add_child(spawn_service)

    player = get_node_or_null("Player")

    if player:
        player.hide()

    build_character_menu()
    refresh_slots()


func build_character_menu() -> void:
    ui_layer = CanvasLayer.new()
    add_child(ui_layer)

    var background = ColorRect.new()
    background.color = Color(0.025, 0.04, 0.09, 1.0)
    background.set_anchors_and_offsets_preset(
        Control.PRESET_FULL_RECT
    )
    ui_layer.add_child(background)

    var center = CenterContainer.new()
    center.set_anchors_and_offsets_preset(
        Control.PRESET_FULL_RECT
    )
    background.add_child(center)

    var panel = VBoxContainer.new()
    panel.custom_minimum_size = Vector2(420, 0)
    panel.add_theme_constant_override("separation", 16)
    center.add_child(panel)

    var title = Label.new()
    title.text = "ONE PIECE RPG"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 30)
    panel.add_child(title)

    var subtitle = Label.new()
    subtitle.text = "SELECIONE SEU PERSONAGEM"
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    panel.add_child(subtitle)

    status_label = Label.new()
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    panel.add_child(status_label)

    for i in range(GameData.MAX_SLOTS):
        var slot_button = Button.new()
        slot_button.custom_minimum_size = Vector2(0, 55)
        slot_button.pressed.connect(
            _on_slot_pressed.bind(i)
        )
        panel.add_child(slot_button)

    name_input = LineEdit.new()
    name_input.placeholder_text = "Nome do personagem"
    panel.add_child(name_input)

    var create_button = Button.new()
    create_button.text = "CRIAR PERSONAGEM"
    create_button.custom_minimum_size = Vector2(0, 50)
    create_button.pressed.connect(_on_create_pressed)
    panel.add_child(create_button)

    enter_button = Button.new()
    enter_button.text = "ENTRAR NO MUNDO"
    enter_button.custom_minimum_size = Vector2(0, 55)
    enter_button.disabled = GameData.active_slot < 0
    enter_button.pressed.connect(_on_enter_pressed)
    panel.add_child(enter_button)


func refresh_slots() -> void:
    var panel = ui_layer.get_child(0).get_child(0).get_child(0)

    for i in range(GameData.MAX_SLOTS):
        var button = panel.get_child(i + 3) as Button

        if i < GameData.characters.size():
            var character = GameData.characters[i]

            button.text = "SLOT %d — %s | %s | %s" % [
                i + 1,
                character.get("name", ""),
                character.get("race", ""),
                character.get("spawn_location", "")
            ]
        else:
            button.text = "SLOT %d — VAZIO" % (i + 1)

    enter_button.disabled = GameData.active_slot < 0


func _on_slot_pressed(index: int) -> void:
    if not GameData.select_slot(index):
        status_label.text = "Este slot está vazio."
        return

    status_label.text = "Personagem selecionado!"
    refresh_slots()


func _on_create_pressed() -> void:
    var character = GameData.create_character(
        name_input.text
    )

    if character.is_empty():
        status_label.text = "Não foi possível criar o personagem."
        return

    name_input.clear()

    status_label.text = "Raça: %s | Nascimento: %s" % [
        character["race"],
        character["spawn_location"]
    ]

    refresh_slots()


func _on_enter_pressed() -> void:
    var character = GameData.current_character

    if character.is_empty():
        status_label.text = "Selecione um personagem."
        return

    if not spawn_service.is_birth_valid(character):
        status_label.text = "Nascimento inválido!"
        return

    if player == null:
        status_label.text = "Personagem 3D não encontrado!"
        return

    var spawn_position: Vector3 = (
        spawn_service.get_spawn_position(character)
    )

    if player is CharacterBody3D:
        player.velocity = Vector3.ZERO

    player.global_position = spawn_position
    player.show()

    ui_layer.hide()

    print("PERSONAGEM: ", character["name"])
    print("RAÇA: ", character["race"])
    print("ILHA: ", character["spawn_location"])
    print("POSIÇÃO: ", spawn_position)
