class_name MicrogameLoader extends Resource

"""
This resource contains information necessary to load a microgame by pointing to its scenes according to the setting parameters.
Game_Mode is responsible for choosing this resource based on its parameters
"""
## Name of the microgame
@export var microgame_name : String
## TODO Game mode may filter microgames depending on if they include a certain tag
@export var category_tags : Array[ MicrogameCategories.CATEGORY ]
## Game mode instantiates the scene at this path and expects it to be of class type Microgame
@export_file_path() var microgame_dir_path : String = "res://01_scene/"
##Plays on the screen while the microgame may still be loading
@export var instruction_text : String
## Only games that are unlocked are added to the mix at runtime. Quick setting to include/exclude games.
@export var unlocked : bool = true
