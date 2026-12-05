
extends Node

const SAVE_PATH = "user://one_piece_characters.json"
const MAX_SLOTS = 3

const FISHMAN_ISLAND = "Ilha dos Homens-Peixe"
const FISHMAN_REGION_CHANCE = 0.20

const RACES = [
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

const SURFACE_ISLANDS = [
    "Ilha Inicial A",
    "Ilha Inicial B",
    "Ilha Inicial C",
    "Ilha Inicial D"
]

var characters: Array = []
var active_slot: int = -1
var current_character: Dictionary = {}


func _ready() -> void:
    randomize()
    load_data()


func create_character(character_name: String) -> Dictionary:

    if characters.size() >= MAX_SLOTS:
        push_warning("Todos os slots estão ocupados.")
        return {}

    var clean_name = character_name.strip_edges()

    if clean_name.is_empty():
        return {}

    # A raça é sorteada automaticamente.
    var race = RACES.pick_random()

    # O nascimento respeita a raça sorteada.
    var birth = choose_birth(race)

    var character = {
        "id": str(Time.get_unix_time_from_system()) + "_" + str(randi()),
        "name": clean_name,
        "race": race,
        "birth_region": birth["region"],
        "spawn_location": birth["location"],
        
"level": 1,
"experience": 0,
"money": 0,
"stat_points": 0,
"stats": {
    "strength": 5,
    "defense": 5,
    "vitality": 5,
    "resistance": 5
},

        "abilities": [],
        "completed_quests": [],
        "created_at": Time.get_unix_time_from_system()
    }

    characters.append(character)

    active_slot = characters.size() - 1
    current_character = character

    save_data()

    return character


func choose_birth(race: String) -> Dictionary:

    # Homens-peixe nunca nascem na superfície.
    if race == "Homem-peixe":
        return {
            "region": "Subaquática",
            "location": FISHMAN_ISLAND
        }

    # As outras raças podem nascer nas duas regiões.
    if randf() < FISHMAN_REGION_CHANCE:
        return {
            "region": "Subaquática",
            "location": FISHMAN_ISLAND
        }

    # Nascimento aleatório na superfície.
    return {
        "region": "Superfície",
        "location": SURFACE_ISLANDS.pick_random()
    }


func select_slot(slot_index: int) -> bool:

    if slot_index < 0 or slot_index >= characters.size():
        return false

    active_slot = slot_index
    current_character = characters[slot_index]

    return true


func save_data() -> void:

    var data = {
        "characters": characters,
        "active_slot": active_slot
    }

    var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)

    if file == null:
        push_error("Não foi possível salvar os personagens.")
        return

    file.store_string(JSON.stringify(data, "\t"))
    file.close()


func load_data() -> void:

    if not FileAccess.file_exists(SAVE_PATH):
        return

    var file = FileAccess.open(SAVE_PATH, FileAccess.READ)

    if file == null:
        return

    var content = file.get_as_text()
    file.close()

    var data = JSON.parse_string(content)

    if typeof(data) != TYPE_DICTIONARY:
        push_error("Arquivo de personagens inválido.")
        return

    characters = data.get("characters", [])
    active_slot = int(data.get("active_slot", -1))

    if active_slot >= 0 and active_slot < characters.size():
        current_character = characters[active_slot]
    else:
        active_slot = -1
        current_character = {}


func update_active_character() -> void:

    if active_slot < 0 or active_slot >= characters.size():
        return

    characters[active_slot] = current_character
    save_data()
