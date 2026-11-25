extends Node3D

@onready var player_controller_visual: PlayerControllerVisual = $PlayerControllerVisual

func _ready():
    player_controller_visual.walk_anim()
