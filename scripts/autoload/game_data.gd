extends Node

const RACES: Array[String] = [
    "Humano",
    "Homem-peixe",
    "Sereia",
    "Mink",
    "Gigante",
    "Tontatta",
    "Lunarian",
    "Povo do céu",
    "Tribo dos braços longos",
    "Tribo das pernas longas",
    "Tribo dos pescoços longos"
]

const SURFACE_ISLANDS: Array[String] = [
    "Ilha Inicial A",
    "Ilha Inicial B",
    "Ilha Inicial C"
]

var characters: Array[Dictionary] = []
var active_slot: int = -1
var current_character: Dictionary = {}

func create_character(character_name: String) -> Dictionary:
    if characters.size() >= 3:
        push_warning("Limite de slots atingido.")
        return {}

    var race: String = RACES.pick_random()
    var spawn_location: String

    if race == "Homem-peixe" or race == "Sereia":
        spawn_location = "Ilha dos Homens-Peixe"
    else:
        spawn_location = SURFACE_ISLANDS.pick_random()

    var character := {
        "name": character_name,
        "race": race,
        "level": 1,
        "experience": 0,
        "money": 0,
        "spawn_location": spawn_location,
        "inventory": [],
        "completed_quests": []
    }

    characters.append(character)
    active_slot = characters.size() - 1
    current_character = character

    return character

func select_slot(slot_index: int) -> bool:
    if slot_index < 0 or slot_index >= characters.size():
        return false

    active_slot = slot_index
    current_character = characters[slot_index]
    return true
