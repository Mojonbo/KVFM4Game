class_name MicrogameLoader extends Resource

"""
This resource contains information necessary to load a microgame by pointing to its scenes according to the setting parameters.
Game_Mode is responsible for choosing this resource based on its parameters
"""

@export var microgame_name : String
@export var category_tags : Array[ MicrogameCategories.CATEGORY ]
@export_file_path() var microgame_dir_path : String = "res://01_scene/"
@export var instruction_text : String #Plays on the screen while the microgame may still be loading
@export var unlocked : bool = true
