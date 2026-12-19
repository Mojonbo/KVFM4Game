extends Control

var pattern_int : int
var start_pos : int # Left to right cup to start under: 1,2,3

signal input_enable

func _ready() -> void:
	## Randomize initial head position.x at 500, 1000, 1500
	## Randomly choose shuffle pattern
	## Report variable for where the destination rect2 is
	## Signal that input is enabled after animations
	pattern_int = randi_range(0,1)
	start_pos = randi_range(1,3)
	$head.position.x = 500 * start_pos
	if pattern_int == 0:
		match start_pos:
			1:
				get_parent().destination_rect = Rect2(Vector2(1300,500), Vector2(300,300))
			2:
				get_parent().destination_rect = Rect2(Vector2(300,500), Vector2(300,300))
			_:
				get_parent().destination_rect = Rect2(Vector2(800,500), Vector2(300,300))
	else:
		match start_pos:
			1:
				get_parent().destination_rect = Rect2(Vector2(800,500), Vector2(300,300))
			2:
				get_parent().destination_rect = Rect2(Vector2(1300,500), Vector2(300,300))
			_:
				get_parent().destination_rect = Rect2(Vector2(300,500), Vector2(300,300))

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "cupdown":
		$AnimationPlayer.play("shuffle" + str(pattern_int))
		$head.position.x = get_parent().destination_rect.position.x + 150
	elif anim_name != "reveal":
		input_enable.emit(0)

func play_reveal() -> void:
	$AnimationPlayer.play("reveal")
