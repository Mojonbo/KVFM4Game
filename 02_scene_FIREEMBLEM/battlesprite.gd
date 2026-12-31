@tool
class_name BattleSprite extends Node2D

"""
Receives signal from Battle scene to animate attack.
Receives signal from opponent sprite to animate dodge.
Second sprite only drawn for default, and has higher z-index for weapons to look like they go through

For microgame, events propagate like this:
	> Game Scene commands this to attack with weapon/hit
	> This scene animates and emits signal when it's done
	> Game Scene receives signal and shakes screen/animates HP, or tells opponent to animate Dodge
	> Game Scene waits for shake/dodge to finish, then tells this scene to wrap up animation
	> After this scene wraps up animation, signals to Game Scene (propagates to Microgame)
Attacking sprites have z_index = 1, default sprites have z_index=0, mask z_index=2
"""

@export var enemy: bool = false:
	set(value):
		enemy = value
		if enemy:
			set_enemy()
		else:
			set_ally()
			
var weapon : int = 1 ## should match bitflag value in Itemtres
var attacking : bool = false
var paused : bool = false
var battle_z := 1 ## some sprites are in front or behind of the other while attacking

signal attack_land( hit : bool )
signal finished_attacking

func set_sprites( tres_to_use : SpriteFrames, front_tres_to_use : SpriteFrames ) -> void:
	$AnimatedSprite2D.sprite_frames = tres_to_use
	$mask/AnimatedSprite2D2.sprite_frames = tres_to_use
	if front_tres_to_use != null:
		$frontsprite.sprite_frames = front_tres_to_use
	$frontsprite.visible = false

func initialize( wep_to_use : int ) -> void:
	if enemy:
		set_enemy()
	else:
		set_ally()
	weapon = wep_to_use
	return_to_default()

func set_ally() -> void:
	self.scale.x = 1
	$AnimatedSprite2D.material.set_shader_parameter("palette_row", 0)
	$mask/AnimatedSprite2D2.material.set_shader_parameter("palette_row", 0)
	$frontsprite.material.set_shader_parameter("palette_row", 0)

func set_enemy() -> void:
	self.scale.x = -1
	$AnimatedSprite2D.material.set_shader_parameter("palette_row", 1)
	$mask/AnimatedSprite2D2.material.set_shader_parameter("palette_row", 1)
	$frontsprite.material.set_shader_parameter("palette_row", 1)

func return_to_default() -> void:
	attacking = false
	$AnimatedSprite2D.play( "default_" + str(weapon) )
	$AnimatedSprite2D.z_index = 1
	$mask.visible = true
	$mask/AnimatedSprite2D2.play( "default_" + str(weapon) )
	$mask.z_index = 3
	$frontsprite.visible = false

func attack() -> void:
	$mask.visible = false
	$AnimatedSprite2D.z_index = battle_z
	$AnimatedSprite2D.play("atk_%s_begin" % str(weapon) )
	attacking = true
	#if $frontsprite.sprite_frames != null:
	if battle_z < 1:
		$frontsprite.visible = true
		$frontsprite.play("atk_%s_begin" % str(weapon) )

func finish_attack() -> void:
	$AnimatedSprite2D.play("atk_%s_end" % str(weapon) )
	paused = false
	#if $frontsprite.sprite_frames != null:
	if battle_z < 1:
		$frontsprite.play("atk_%s_end" % str(weapon) )

func dodge() -> void:
	$AnimatedSprite2D.z_index = 0
	$mask.visible = false
	$AnimatedSprite2D.play("dodge_%s" % str(weapon) )

func _on_animated_sprite_2d_animation_finished() -> void:
	if attacking:
		attacking = false
		attack_land.emit()
		$AnimatedSprite2D.play("atk_%s_pause" % str(weapon))
		paused = true
		#if $frontsprite.sprite_frames != null:
		if battle_z < 1:
			$frontsprite.play("atk_%s_pause" % str(weapon) )
	elif !paused:
		paused = false
		return_to_default()
		await get_tree().create_timer(0.5).timeout
		finished_attacking.emit()
