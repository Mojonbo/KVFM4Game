# KVFM4
This KVFM4 Godot 4.7.2 Project is Mojonbo's proposal for organizing a group effort to make a game for the marathon in April 2027.

The baseline idea is that a handful of people with varying experience in coding and design can contribute to a single game to showcase on stream.

# Proposed Godot Project organization
Assuming the premise of the game is to play sets of microgames, main.tscn launches into a "game mode" scene class.
This "game mode" scene coordinates alternating between a microgames and "game transition" screens.
"Game transision" scenes are a custom class which display the score as well as animations accoridng to the result of the previous microgame. They are not interactive at runtime.
"Microgames" are a very broad custom class that display a timer over a short interactive game. When the timer runs out, the result of the game is reported back to "game mode" and the microgame scene unloads.

This project is meant to be set up so that contributors can create and add in their own microgames and transition scenes as desired.
Below is a description of the project folder organization.

This is a change to the README for a merging test (#1).

## Global asset folders
### main_scenes_scripts
This is where the main architecture for the scenes required to run the game are located. Scripts for custom classes and template scenes are stored here.
Individual scenes and scripts that extend from these classes should be stored in individual game folders (e.g. "02_scene_FIREEMBLEM" contains the microgame.tscn for this individual microgame).
#### microgame_tres_library
This folder contains "MicrogameLoader" resources filled out with parameters for each individual microgame. This entire folder is parsed by "Game mode" and filters out resources depending on game mode's paramteres to create the array of playable microgames at runtime.
### autoloads
Autoloads are scenes (.tscn) or scripts (.gd) that are always loaded at game launch and made children of Root. They are added in Project Settings/Globals. Since these will always be loaded and can be referenced by any object, they should be made visible in this folder.
### resource_scripts
Resources are data containers that can be defined with a .gd script. The scripts go here to differentiate from .tres objects.
### Other global assets
These are all folders where STATIC, non-object files can be saved and referenced by any object (meaning a scene.tscn, script.gd, or resource.tres may reference but not modify these files).
**This is essentially where anyone can add/modify assets without opening the project in the editor.**
- globalassets_graphics_2d
- globalassets_graphics_3d
- globalassets_music
- globalassets_shaders
- globalassets_sounds
- fonts
## Non-global asset folders
For every microgame, a new folder should be made to contain assets, scripts, and scenes that are specific to that game,

# How to add in custom microgames
1. Duplicate the folder 00_scene_TEMPLATE and give it a unique name. This will be where you create save your scenes and scripts.
2. Create a new scene (.tscn file) of type Microgame (extends CanvasLayer) in this folder.
3. Duplicate the "microgame.gd" script under `main_scenes_scripts` into this folder. Replace the top line to "extends Microgame" and remove the parameters that the editor tells you already exist in the parent class. (Optionally, give this a new class name).
4. Attach this script to your microgame scene. Now you can add nodes and modify the ready/input/process functions to let your game function.
5. Make sure your script has some way to change the "succeeded" variable to true when win conditions are met.
6. In the folder `main_scenes_scripts/microgame_tres_library`, create a new resource of type MicrogameLoader. Name it whatever you like.
7. Double click your new resource and fill in the fields in the editor window. "Microgame Dir Path" and "Instruction Text" are most important. When "Unlocked" is checked, it will automatically be included in the game rotation. Category Tags filtering has not been added yet.

If you would like to create a custom game transition scene, duplicate "game_transition.tscn" in `main_scenes_scripts`.
Creating a new script that extends game_transition.gd is not necessary: attaching that script to your new scene should still function.
The only requirement is that the Score/Lives/AnimationPlayer nodes are untouched, since they still receive/emit signals from the script that keep the game running.

# Useful Links
- [Godot 4.7.2 download page](https://godotengine.org/download/archive/4.7.2-stable/)
- [Godot Docs 4.7 - Project organization best practices ](https://docs.godotengine.org/en/stable/tutorials/best_practices/project_organization.html#style-guide)
- [Godot Dialogue Manager add-on](https://github.com/nathanhoad/godot_dialogue_manager)
- [Godot git documentation here](https://github.com/godotengine/godot-git-plugin/wiki/Git-plugin-v3)
- [Accessing Godot projects with GitDesktop video tutorial. Bit of a tough listen though](https://youtu.be/5H4A74FIEtg)


### Version Control
If you are reading this on the working branch, it is working!
This is a change to the README for a merging test (#2).
