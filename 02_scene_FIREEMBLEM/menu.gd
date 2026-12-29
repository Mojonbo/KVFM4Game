class_name itemmenu extends PanelContainer

"""
All-purpose text box that will be used in weapon selection, item selection, etc
"""

@export var itemrow_scene := preload("res://02_scene_FIREEMBLEM/item_select_row.tscn")
@export var FElabel := preload("res://02_scene_FIREEMBLEM/felabel.tscn")

var current_index : int = 0

signal attack_choose
signal attack_item( wep : Itemtres )
signal cancel
signal wait

enum MODE { ACTIONS , ITEMS }
var mode : MODE

func _process(_delta: float) -> void:
	if $MarginContainer/VBoxContainer.get_child_count(true) > 0:
		$cursor.global_position = $MarginContainer/VBoxContainer.get_child(current_index).global_position + Vector2(-8, 8)
		$Highlight.global_position = $MarginContainer/VBoxContainer.get_child(current_index).global_position + Vector2(0, 5)
		$Highlight.size.x = $MarginContainer/VBoxContainer.size.x

func initialize( newmode : MODE , attack_avail : bool = false, inv : Array[Itemtres] = [], usable_wep_bit : int = 0 ) -> void:
	## In this case, actions are either "attack+wait" or just "wait".
	## Items pulls from all items available and filters by class usage.
	mode = newmode
	if mode == MODE.ACTIONS:
		if attack_avail:
			var atk_label = FElabel.instantiate()
			atk_label.text = "Attack"
			$MarginContainer/VBoxContainer.add_child(atk_label)
		var wait_label = FElabel.instantiate()
		wait_label.text = "Wait"
		$MarginContainer/VBoxContainer.add_child(wait_label)
	else:
		for i in inv:
			if !bool( (usable_wep_bit<<1) & (1 << i.weptype) ): #bit flags don't align
				continue
			var new_label = itemrow_scene.instantiate()
			new_label.item_to_use = i
			$MarginContainer/VBoxContainer.add_child(new_label)

func _unhandled_input(event: InputEvent) -> void:
	get_viewport().set_input_as_handled()
	if event.is_action_pressed("dir_up"):
		current_index = max(current_index-1, 0)
	elif event.is_action_pressed("dir_down"):
		current_index = min(current_index+1, $MarginContainer/VBoxContainer.get_child_count(true)-1)
	elif event.is_action_pressed("button_select"):
		if mode == MODE.ACTIONS:
			if $MarginContainer/VBoxContainer.get_child(current_index).text == "Attack":
				attack_choose.emit()
				self.queue_free()
			else:
				wait.emit()
				self.queue_free()
		else:
			attack_item.emit( $MarginContainer/VBoxContainer.get_child(current_index).item_to_use )
			self.queue_free()
	elif event.is_action_pressed("button_back"):
		cancel.emit()
		self.queue_free()
