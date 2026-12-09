class_name Instructions extends RichTextLabel

"""
Game_mode instantiates this label with text drawn from MicrogameLoader resources
It animates itself and then frees from memory independent of transition and microgame scenes.
"""

func _ready() -> void:
	pass
	#instruct("Hit Super Effectively!")

func instruct( instruct_text : String ) -> void:
	text = "[shake rate=20.0 level=10 connected=1]%s[/shake]" % instruct_text
	self.scale = Vector2(3.0,3.0)
	set_modulate(Color.TRANSPARENT)
	var tween1 = get_tree().create_tween()
	tween1.tween_property(self, "modulate", Color.WHITE, 0.2)
	var tween2 = get_tree().create_tween()
	tween2.tween_property(self, "scale", Vector2.ONE, 0.2)
	await get_tree().create_timer(1.5).timeout
	#set_modulate(Color.TRANSPARENT)
	self.queue_free()
