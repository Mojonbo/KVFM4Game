class_name Itemtres extends Resource

@export var wepname : String
@export var icon_rect : Rect2
@export var mt : int
@export var hit : int
@export var crit : int
@export var wrange : Array[int] = [1]
@export var uses : int = 30 ## Completely arbitrary for this microgame

#enum TYPE { SWORD, LANCE, AXE, ANIMA, DARK, LIGHT }
@export_flags("SWORD", "LANCE", "AXE", "ANIMA", "DARK", "LIGHT") var weptype = 0

func return_effectiveness( type1 : int, type2 : int ) -> int:
	## Returns 1 if type1 is effective, 2 if type2 is effective, 0 if neutral
	match type1:
		1:
			if type2 == 2:
				return -1
			elif type2 == 3:
				return 1
		2:
			if type2 == 3:
				return -1
			elif type2 == 1:
				return 1
		3:
			if type2 == 1:
				return -1
			elif type2 == 2:
				return 1
		4:
			if type2 == 5:
				return -1
			elif type2 == 6:
				return 1
		5:
			if type2 == 6:
				return -1
			elif type2 == 4:
				return 1
		_:
			if type2 == 4:
				return -1
			elif type2 == 5:
				return 1
	return 0
