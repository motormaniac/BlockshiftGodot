class_name GridCell
extends Resource

const TileColor = TileConstants.TileColor

@export var grid_pos: Vector2i = Vector2i.ZERO
@export var color: TileColor = TileColor.BLANK
@export var is_flag: bool = false

func _init(grid_pos: Vector2i = Vector2i.ZERO, color: TileColor = TileColor.BLANK, is_flag: bool = false) -> void:
  self.grid_pos = grid_pos
  self.color = color
  self.is_flag = is_flag

func _to_string() -> String:
  return "(%d,%d)-%s" % [grid_pos.x, grid_pos.y, color]

func copy() -> GridCell:
  var new_cell: GridCell = GridCell.new(grid_pos, color, is_flag)
  return new_cell
