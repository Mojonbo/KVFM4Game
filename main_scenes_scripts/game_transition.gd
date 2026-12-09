class_name GameTransition extends CanvasLayer

"""
Class of scene that handles animations between microgames.
GameMode loads and unloads this between microgames.
"""

@export var life_icon := preload("res://main_scenes_scripts/life_icon.tscn")
@export var life_icon_texture : Texture
enum STATE { ENTER, NEUTRAL , WIN , LOSE , GAMEOVER , VICTORY }
var current_state : STATE
signal begin_microgame
signal stop_microgame

func initialize( lives : int, score : int, state : String ) -> void:
	## Called by game_mode to display statistics on screen and begin animating
	## state depends on result of previous microgame (win/lose, or neutral if this is the first game)
	for i in range(lives):
		var new_icon = life_icon.instantiate()
		new_icon.initialize( life_icon_texture )
		%Lives.add_child(new_icon)
	%Score.text = str(score)
	match state:
		"WIN":
			$AnimationPlayer.play("win")
			for i in $Lives.get_children():
				i.play_animation( "win")
			get_parent().score += 1
			## NOTE if score update should be animated in the future, that will replace these tweens
			var tween = get_tree().create_tween()
			tween.tween_property(%Score, "text", str(score+1), 0.5)
		"LOSE":
			$AnimationPlayer.play("lose")
			for i in $Lives.get_children():
				if i.get_index(true) == $Lives.get_child_count()-1:
					i.play_animation("explode")
				else:
					i.play_animation( "lose")
			get_parent().lives -= 1
		_:
			$AnimationPlayer.play("neutral")
			for i in $Lives.get_children():
				i.play_animation( "neutral")
	## NOTE time between games is dependent on this timer here, and is independent of animation lengths
	## Length of win/lose/neutral anims are set in AnimationPlayer, and neutral won't begin until win/lose are finished
	enter_transition()
	await get_tree().create_timer(2.0).timeout
	leave_transition()

func enter_transition() -> void:
	## When transitions are instantiated, they start zoomed in then quickly zoom out
	$Control.set_modulate(Color.TRANSPARENT)
	$Control.scale = Vector2(3,3)
	var tween = get_tree().create_tween()
	tween.tween_property($Control, "scale", Vector2(1,1), 0.2)
	var tween2 = get_tree().create_tween()
	tween2.tween_property($Control, "modulate", Color.WHITE, 0.2)
	await tween2.finished
	stop_microgame.emit()

func leave_transition() -> void:
	## When the microgame is ready to begin, the transition zooms in then frees itself
	begin_microgame.emit()
	await get_tree().create_timer(1.0).timeout
	var tween = get_tree().create_tween()
	tween.tween_property($Control, "scale", Vector2(3,3), 0.2)
	var tween2 = get_tree().create_tween()
	tween2.tween_property($Control, "modulate", Color.TRANSPARENT, 0.2)
	await tween2.finished
	self.queue_free()

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name != "neutral":
		$AnimationPlayer.play("neutral")
		for i in $Lives.get_children():
			i.play_animation( "neutral")
