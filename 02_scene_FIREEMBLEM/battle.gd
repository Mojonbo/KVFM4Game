extends Node2D

"""
Responsible for rolling numbers on a battle and animating them.
Actually, since this is a fake scene for Microgames, it only has a few pretermined outcomes.
Thus stats aren't strictly calcualated and are just for show.
Attacks are animations that run a function that checks for a hit, and emits a hit or miss signal.
These signals trigger dodge or hit animations and adjust the HP bars.
"""

@export var ally_wep : Itemtres
@export var enemy_wep : Itemtres

var ally_info : unit_map
var enemy_info : unit_map

var battleground_index : int
var ally_class : BattleSprite
var enemy_class : BattleSprite
var destined_to_miss : bool
var shake_magnitude : float
var shake_decay : float

signal finished

func _ready() -> void:
	ally_wep = ally_info.inventory[0]
	enemy_wep = enemy_info.inventory[0]
	set_ally( ally_info.max_HP, ally_info.HP, ally_info.unit_name, ally_info.FEclass, "grass" )
	ally_class.attack_land.connect(on_ally_attack_land)
	ally_class.finished_attacking.connect(emit_finish)
	set_enemy( enemy_info.max_HP, enemy_info.HP, enemy_info.unit_name, enemy_info.FEclass, "forest")
	calc_stats()
	await get_tree().create_timer(1.0).timeout
	ally_class.attack()

func on_ally_attack_land() -> void:
	if destined_to_miss:
		$miss.play("default")
		enemy_class.dodge()
	else:
		$hit.play("default")
		$hpbarleft.change_value(-int($rightstats/dmg.text))
		_shake(5.0)

func on_attack_result_finish() -> void:
	ally_class.finish_attack()

func emit_finish() -> void:
	finished.emit()

func calc_stats() -> void:
	var triangle = ally_wep.return_effectiveness( ally_wep.weptype, enemy_wep.weptype )
	if triangle == 1:
		destined_to_miss = false
		$rightweptri.play("effective")
		$leftweptri.play("ineffective")
	elif triangle == -1:
		destined_to_miss = true
		$rightweptri.play("ineffective")
		$leftweptri.play("effective")
	else:
		destined_to_miss = true
		$rightweptri.visible = false
		$leftweptri.visible = false
	$rightstats/hit.text = str(ally_wep.hit + (15*triangle) )
	$rightstats/dmg.text = str(ally_wep.mt + triangle )
	$rightstats/crt.text = str(enemy_wep.crit )
	$leftstats/hit.text = str(enemy_wep.hit - (15*triangle) )
	$leftstats/dmg.text = str(enemy_wep.mt - triangle )
	$leftstats/crt.text = str(enemy_wep.crit )

func set_ally( maxHP:int, HP:int, charname:String, feclass:String, terrain:="grass" ) -> void:
	## Hit stats are ignored for now, and set later with the weapon triangle icons
	$hpbarright.initialize( maxHP, HP )
	$hpbarright.position = Vector2(150,146)
	$wepright.region_rect = ally_wep.icon_rect
	$rightwep.text = ally_wep.wepname
	$rightname.text = charname
	match feclass:
		"cav":
			ally_class = load("res://02_scene_FIREEMBLEM/battle_cav.tscn").instantiate()
		_:
			ally_class = load("res://02_scene_FIREEMBLEM/battle_peg.tscn").instantiate()
	add_child(ally_class)
	ally_class.position = Vector2(120,80)
	ally_class.initialize(ally_wep.weptype)
	match terrain:
		"grass":
			$rightground.region_rect = Rect2(106,3,87,40)
		_:
			$rightground.region_rect = Rect2(106,734,87,40)
	
func set_enemy( maxHP:int, HP:int, charname:String, feclass:String, terrain:="grass") -> void:
	$hpbarleft.initialize( maxHP, HP )
	$hpbarleft.position = Vector2(29,146)
	$wepleft.region_rect = enemy_wep.icon_rect
	$leftwep.text = enemy_wep.wepname
	$leftname.text = charname
	match feclass:
		"cav":
			enemy_class = load("res://02_scene_FIREEMBLEM/battle_cav.tscn").instantiate()
		_:
			enemy_class = load("res://02_scene_FIREEMBLEM/battle_peg.tscn").instantiate()
	add_child(enemy_class)
	enemy_class.enemy = true
	enemy_class.position = Vector2(120,80)
	enemy_class.initialize(enemy_wep.weptype)
	match terrain:
		"grass":
			$leftground.region_rect = Rect2(106,3,87,40)
		_:
			$leftground.region_rect = Rect2(106,734,87,40)

func _process(delta: float) -> void:
	if shake_magnitude != 0:
		var m = randf_range( -shake_magnitude, shake_magnitude )
		self.position = Vector2( m, m )
		shake_magnitude = lerp( shake_magnitude, 0.0, shake_decay * delta )

func _shake( magnitude : float, decay : float = 5.0 ) -> void:
	shake_decay = decay
	shake_magnitude = min( magnitude, 6.0 )
