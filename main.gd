extends Spatial

var world
var player
var ui

func _ready():
    world = preload("res://world.gd").new()
    add_child(world)
    world.generate(4)
    player = preload("res://player.gd").new()
    add_child(player)
    player.set_world(world)
    ui = preload("res://ui.gd").new()
    add_child(ui)
    ui.set_player(player)
    ui.set_world(world)
