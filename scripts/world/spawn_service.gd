
extends Node
class_name SpawnService

const FISHMAN_ISLAND := "Ilha dos Homens-Peixe"

# Coordenadas provisórias do mapa de teste.
const SPAWN_POINTS := {
    FISHMAN_ISLAND: Vector3(0, 1, 0),
    "Ilha Inicial A": Vector3(12, 1, 0),
    "Ilha Inicial B": Vector3(-12, 1, 0),
    "Ilha Inicial C": Vector3(0, 1, 12),
    "Ilha Inicial D": Vector3(0, 1, -12)
}


func is_birth_valid(character: Dictionary) -> bool:

    if character.is_empty():
        return false

    var race = str(character.get("race", ""))
    var location = str(character.get("spawn_location", ""))

    if race == "Homem-peixe":
        if location != FISHMAN_ISLAND:
            return false

    return SPAWN_POINTS.has(location)


func get_spawn_position(character: Dictionary) -> Vector3:

    if not is_birth_valid(character):
        push_error("Nascimento inválido.")
        return Vector3.ZERO

    var location = str(character.get("spawn_location", ""))

    return SPAWN_POINTS[location]


func get_spawn_location(character: Dictionary) -> String:

    if not is_birth_valid(character):
        return ""

    return str(character.get("spawn_location", ""))
