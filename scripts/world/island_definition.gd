
extends Resource
class_name IslandDefinition

@export var island_id: StringName
@export var display_name: String

@export_multiline var description: String

@export var scene_path: String

@export var safe_spawn_markers: Array[StringName] = []

@export var exclusive_main_quest_ids: Array[StringName] = []

func validate_definition() -> bool:

    if exclusive_main_quest_ids.size() != 2:
        push_error(
            "A ilha deve possuir exatamente 2 missoes principais."
        )
        return false

    return true
