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
	$miss.visible = false
	$enemymiss.visible = false
	ally_wep = ally_info.inventory[0]
	enemy_wep = enemy_info.inventory[0]
	set_ally( "grass" ) #TODO recognize this from unit info
	ally_class.attack_land.connect(on_ally_attack_land, CONNECT_ONE_SHOT)
	ally_class.finished_attacking.connect(emit_finish, CONNECT_ONE_SHOT)
	set_enemy( "forest")
	enemy_class.attack_land.connect(on_enemy_attack_land, CONNECT_ONE_SHOT)
	calc_stats()
	await get_tree().create_timer(1.0).timeout
	ally_class.attack()

func on_ally_attack_land() -> void:
	if destined_to_miss:
		$miss.visible = true
		$miss.play("default")
		enemy_class.dodge()
	else:
		$hit.play("default")
		$hpbarleft.change_value(-int($rightstats/dmg.text))
		_shake(5.0)

func on_enemy_attack_land() -> void:
	if destined_to_miss:
		$hit.flip_h = true
		$hit.play("default")
		$hpbarright.change_value(-int($leftstats/dmg.text))
		_shake(5.0)
	else:
		$enemymiss.visible = true
		$enemymiss.play("default")
		ally_class.dodge()

func on_attack_result_finish() -> void:
	ally_class.finish_attack()

func on_enemy_attack_result_finish() -> void:
	enemy_class.finish_attack()

func emit_finish() -> void:
	enemy_class.attack()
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

func set_ally( terrain:="grass" ) -> void:
	## Hit stats are ignored for now, and set later with the weapon triangle icons
	$hpbarright.initialize( ally_info.max_HP, ally_info.HP )
	$hpbarright.position = Vector2(150,146)
	$wepright.region_rect = ally_wep.icon_rect
	$rightwep.text = ally_wep.wepname
	$rightname.text = ally_info.unit_name
	ally_class = load("res://02_scene_FIREEMBLEM/battle_sprite_template.tscn").instantiate()
	ally_class.set_sprites( ally_info.class_tres.battle_sprite_tres, ally_info.class_tres.battle_sprite_FRONT_tres )
	ally_class.battle_z = ally_info.class_tres.battle_z
	add_child(ally_class)
	ally_class.position = Vector2(120,80)
	ally_class.initialize(ally_wep.weptype)
	match terrain:
		"grass":
			$rightground.region_rect = Rect2(106,3,87,40)
		_:
			$rightground.region_rect = Rect2(106,734,87,40)
	
func set_enemy( terrain:="grass") -> void:
	$hpbarleft.initialize( enemy_info.max_HP, enemy_info.HP )
	$hpbarleft.position = Vector2(29,146)
	$wepleft.region_rect = enemy_wep.icon_rect
	$leftwep.text = enemy_wep.wepname
	$leftname.text = enemy_info.unit_name
	enemy_class = load("res://02_scene_FIREEMBLEM/battle_sprite_template.tscn").instantiate()
	enemy_class.set_sprites( enemy_info.class_tres.battle_sprite_tres, enemy_info.class_tres.battle_sprite_FRONT_tres )
	enemy_class.battle_z = enemy_info.class_tres.battle_z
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
