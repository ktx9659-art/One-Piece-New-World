
extends Node3D

func _ready() -> void:
    print("================================")
    print("ONE PIECE RPG - OPEN WORLD")
    print("Inicializando o mundo...")
    print("================================")

    if GameData.current_character.is_empty():
        GameData.create_character("Aventureiro")

    print("Personagem: ", GameData.current_character.get("name", ""))
    print("Raça: ", GameData.current_character.get("race", ""))
    print("Nascimento: ", GameData.current_character.get("spawn_location", ""))

func _process(_delta: float) -> void:
    pass
