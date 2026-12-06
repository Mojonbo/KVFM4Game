extends HBoxContainer

@export var item_to_use : Itemtres

func _ready() -> void:
	$icon.texture.region = item_to_use.icon_rect
	$name.text = item_to_use.wepname
	$uses.text = str(item_to_use.uses)
