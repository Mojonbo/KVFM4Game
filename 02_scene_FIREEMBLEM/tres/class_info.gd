@tool
class_name ClassInfo extends Resource

## Loaded into a unit_map object to fill out FE class-specific variables
## These don't fill out unit-specific info like name/faction/current HP etc
## Since this game is only intended for 1 move at a time, most persistent data is just for show anyways

# Defaults are set for Cavalier
@export_enum("Cavalier", "Pegasus", "Pirate") var FEclass := 0:
	set(new_class_index):
		FEclass = new_class_index
		_on_resource_set()
@export var move_range := 6 #TODO this will be loaded from unit_info tres later
@export var map_sprite_tres : SpriteFrames
@export var battle_sprite_tres : SpriteFrames
@export var battle_z := 0
@export var battle_sprite_FRONT_tres : SpriteFrames
@export_flags("SWORD", "LANCE", "AXE", "ANIMA", "DARK", "LIGHT") var usable_weapons = 0 #TYPE { SWORD, LANCE, AXE, ANIMA, DARK, LIGHT }
	#set(new_flag):
	#	usable_weapons = new_flag
	#	print("NEW FLAG IS ", new_flag)

func _init() -> void:
	if Engine.is_editor_hint():
		return
	pass

func _on_resource_set() -> void:
	match FEclass:
		1: #PegKnight
			move_range = 6
			map_sprite_tres = load("res://02_scene_FIREEMBLEM/tres/map_peg.tres")
			battle_sprite_tres = load(("res://02_scene_FIREEMBLEM/tres/battle_peg_sprites.tres"))
			battle_sprite_FRONT_tres = load("res://02_scene_FIREEMBLEM/tres/battle_peg_FRONT_sprites.tres")
			usable_weapons = 2
			battle_z = 0
		2: #Pirate
			move_range = 5
			map_sprite_tres = load("res://02_scene_FIREEMBLEM/tres/map_pir.tres")
			battle_sprite_tres = load(("res://02_scene_FIREEMBLEM/tres/battle_pir_sprites.tres"))
			usable_weapons = 4
			battle_z = 1
		_: #Cavalier by default
			move_range = 6
			map_sprite_tres = load("res://02_scene_FIREEMBLEM/tres/map_cav.tres")
			battle_sprite_tres = load(("res://02_scene_FIREEMBLEM/tres/battle_cav_sprites.tres"))
			usable_weapons = 3
			battle_z = 1
