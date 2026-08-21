extends Node

var current_scene: Node = null
var level_select: PackedScene = preload("res://src/level_select/level_select.tscn")
var game: PackedScene = preload("res://src/game_ui/game_ui.tscn")


func _ready() -> void:
	call_deferred("_deferred_goto_scene", game)


func _deferred_goto_scene(scene: PackedScene) -> void:
	if current_scene:
		current_scene.free()
	current_scene = scene.instantiate()
	add_child(current_scene)
