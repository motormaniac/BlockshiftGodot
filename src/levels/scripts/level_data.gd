class_name LevelData
extends Resource

@export var level_name: String = ""
## The size of this level in cells.
@export var grid_size: Vector2i = Vector2i.ZERO
## Starting position of the blue player in grid coords
@export var blue_start_pos: Vector2i = Vector2i.ZERO
## Starting position of the red player in grid coords
@export var red_start_pos: Vector2i = Vector2i.ZERO
## 2d array of GridCells representing the level.
@export_storage var data: Array[Array] = []
