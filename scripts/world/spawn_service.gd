
extends Node
class_name SpawnService

const FISHMAN_ISLAND := "Ilha dos Homens-Peixe"

@export_range(0.0, 1.0)
var fishman_birth_chance: float = 0.20

func choose_spawn(surface_islands: Array[String]) -> String:

    if randf() < fishman_birth_chance:
        return FISHMAN_ISLAND

    if surface_islands.is_empty():
        push_error("Nenhuma ilha de superficie cadastrada.")
        return ""

    return surface_islands.pick_random()
