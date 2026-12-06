class_name Itemtres extends Resource

@export var wepname : String
@export var icon_rect : Rect2
@export var mt : int
@export var hit : int
@export var crit : int
@export var wrange : Array[int] = [1]
@export var uses : int = 30 ## Completely arbitrary for this microgame

enum TYPE { SWORD, LANCE, AXE, ANIMA, DARK, LIGHT }
@export var weptype : TYPE

func return_effectiveness( type1 : TYPE, type2 : TYPE ) -> int:
	## Returns 1 if type1 is effective, 2 if type2 is effective, 0 if neutral
	match type1:
		TYPE.SWORD:
			if type2 == TYPE.LANCE:
				return -1
			elif type2 == TYPE.AXE:
				return 1
		TYPE.LANCE:
			if type2 == TYPE.AXE:
				return -1
			elif type2 == TYPE.SWORD:
				return 1
		TYPE.AXE:
			if type2 == TYPE.SWORD:
				return -1
			elif type2 == TYPE.LANCE:
				return 1
		TYPE.ANIMA:
			if type2 == TYPE.DARK:
				return -1
			elif type2 == TYPE.LIGHT:
				return 1
		TYPE.DARK:
			if type2 == TYPE.LIGHT:
				return -1
			elif type2 == TYPE.ANIMA:
				return 1
		_:
			if type2 == TYPE.ANIMA:
				return -1
			elif type2 == TYPE.LIGHT:
				return 1
	return 0
