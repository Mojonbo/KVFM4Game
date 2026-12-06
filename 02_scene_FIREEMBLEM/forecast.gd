class_name ForecastMenu extends TextureRect

var ally_name : String = "Top fill"
var enemy_name : String = "Bot fill"
var ally_HP : int = 99
var enemy_HP : int = 99
var triangle : int
@export var ally_wep : Itemtres
@export var enemy_wep : Itemtres

signal begin_battle ( advantage : int )
signal exit

func _update_enemy( new_target : unit_map ) -> void:
	## Placeholder
	pass

func _ready() -> void:
	$icon.texture.region = ally_wep.icon_rect
	$allyname.text = ally_name
	$enemyname.text = enemy_name
	$enemywepname.text = enemy_wep.wepname
	$enemyicon.texture.region = enemy_wep.icon_rect
	
	triangle = ally_wep.return_effectiveness( ally_wep.weptype, enemy_wep.weptype )
	if triangle == 1:
		$topweptri.play("effective")
		$botweptri.play("ineffective")
	elif triangle == -1:
		$topweptri.play("ineffective")
		$botweptri.play("effective")
	else:
		$topweptri.visible = false
		$botweptri.visible = false

	$allystats/hp.text = str(ally_HP)
	$allystats/mt.text = str(ally_wep.mt + triangle)
	$allystats/hit.text = str(ally_wep.hit + (15*triangle) )
	$allystats/crit.text = str(ally_wep.crit)

	$enemystats/hp.text = str(enemy_HP)
	$enemystats/mt.text = str(enemy_wep.mt - triangle)
	$enemystats/hit.text = str(enemy_wep.hit - (15*triangle) )
	$enemystats/crit.text = str(enemy_wep.crit)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("button_select"):
		begin_battle.emit( triangle )
		get_viewport().set_input_as_handled()
		self.queue_free()
