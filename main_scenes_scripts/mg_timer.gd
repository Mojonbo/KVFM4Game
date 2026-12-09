class_name MicrogameTimer extends Control

"""
Given a starting amount of time, this scene visualizes time left. NOTE that it does not actually count time left in the game.
Set as a child of the Microgame scenes.
The increment of time between ticks is always the same, and the number of ticks increases with longer times.
Emits a signal when it reaches zero, and loops animation until ready to explode.
Explosion signal is sent by microgame.
"""

#@export var awaiting_anim : bool = false

var initial_time : float = 4.0
var initial_size : float ##  By default, 1 second = 2 ticks
var running_delta : float
var time_elapsed : float
var signal_emitted : bool = false

signal outoftime

func _ready() -> void:
	initial_size = 124 * (initial_time/4.0) ## Default 4 second games = default length
	$HBoxContainer/boof.custom_minimum_size.x = initial_size

func _process(delta: float) -> void:
	running_delta += delta
	time_elapsed += delta
	if running_delta >= 0.5:
		shorten()
		running_delta = 0

#func set_awaiting( await_bool : bool ) -> void:
	#awaiting_anim = await_bool

func skip_to_end() -> void:
	time_elapsed = initial_time
	$HBoxContainer/boof.custom_minimum_size.x = 0
	$AnimationPlayer.play("splode")

func shorten() -> void:
	if initial_time > time_elapsed:
		$HBoxContainer/boof.custom_minimum_size.x -= int( 124.0 / 7.0 ) ## E.g. default fuse goes to zero in 8 ticks
		$smoke.position.x = $HBoxContainer.position.x + $HBoxContainer.size.x
		$AnimationPlayer.play("smoke")
		if (initial_time-time_elapsed) <= 1.5: ## Three ticks left
			var tween = get_tree().create_tween()
			tween.tween_property($HBoxContainer, "scale:y", 1.1, 0.05)
			tween.tween_property($HBoxContainer, "scale:y", 1.0, 0.05)
			if (initial_time-time_elapsed) <= 1.0: ## Two ticks left
				if (initial_time-time_elapsed) <= 0.5: ## One tick left
					$HBoxContainer.set_modulate(Color.RED)
				else:
					$HBoxContainer.set_modulate(Color.ORANGE)
			else:
				$HBoxContainer.set_modulate(Color.YELLOW)
	else:
		if !get_parent().rdy_to_exit: #awaiting_anim: ## If game shouldn't close immediately, then it loops
			var tween = get_tree().create_tween()
			tween.tween_property($HBoxContainer, "scale:y", 1.1, 0.05)
			tween.tween_property($HBoxContainer, "scale:y", 1.0, 0.05)
			$AnimationPlayer.play("smoke")
		else:
			$AnimationPlayer.play("splode")
			if !signal_emitted: ## Oneshot emits timeout signal on beat
				outoftime.emit()
				signal_emitted = true
			return
