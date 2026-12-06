class_name HPbar extends TextureProgressBar

signal hp_change_done

func initialize( maxhp : int, currenthp : int ) -> void:
	texture_under.region = Rect2(0,0,(maxhp * 2) + 1, 6)
	texture_progress.region = Rect2(0,0,(maxhp * 2), 6)
	max_value = maxhp
	value = currenthp
	$HPleft.text = str(currenthp)

func set_int_as_text( new_int : int ) -> void:
	$HPleft.text = str(new_int)

func change_value( delta : int ) -> void: 
	if delta < 0:
		var current_val = self.value
		var tween = get_tree().create_tween()
		tween.tween_property( self, "value", current_val+delta, abs(delta/30.0) )
		$HPleft.scale.y = 2
		var tween2 = get_tree().create_tween()
		tween2.tween_method( self.set_int_as_text, current_val, current_val+delta, abs(delta/30.0) )
		await tween2.finished
		await get_tree().create_timer(0.3).timeout
		$HPleft.scale.y = 1
		hp_change_done.emit()
