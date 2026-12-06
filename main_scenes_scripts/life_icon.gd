class_name LifeIcon extends CenterContainer

func initialize( new_texture : Texture ) -> void:
	$Control/Sprite2D.texture = new_texture

func play_animation( mode : String ) -> void:
	match mode:
		"win":
			$AnimationPlayer.play("win")
		"lose":
			$AnimationPlayer.play("lose")
		"explode":
			$AnimationPlayer.play("explode")
		_:
			$AnimationPlayer.play("neutral")

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name != "neutral":
		$AnimationPlayer.play("neutral")
