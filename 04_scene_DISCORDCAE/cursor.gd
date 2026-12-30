extends Area2D

enum {STICKER_BUTTON_NON_HOVER, STICKER_BUTTON_HOVER, STICKER_NON_HOVER, STICKER_HOVER}
var sticker_button_state = STICKER_BUTTON_NON_HOVER

var cursor_hover_sticker = false;
var active_sticker = null;

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)
	
# Attached to the Cursor's Area2D
func _on_area_entered(a: Node2D) -> void:
	if a.name == "StickerButtonNode":
		a.visible = true
		sticker_button_state = STICKER_BUTTON_HOVER
	#if a.name == 'StickerArea2D':
		#sticker_individual_state = STICKER_HOVER
		#active_sticker = a.get_parent()

func _on_area_exited(a: Node2D) -> void:
	if a.name == "StickerButtonNode":
		a.visible = false
		sticker_button_state = STICKER_BUTTON_NON_HOVER
	#if a.name == 'StickerArea2D':
		#sticker_individual_state = STICKER_NON_HOVER
		#active_sticker = null
