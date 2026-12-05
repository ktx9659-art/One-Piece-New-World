
extends Resource
class_name QuestDefinition

@export var quest_id: StringName

@export var title: String

@export_multiline var story: String

@export var npc_id: StringName

@export var objective_id: StringName

@export var reward_experience: int = 0

@export var reward_money: int = 0

@export var island_id: StringName

@export var is_main_quest: bool = true
