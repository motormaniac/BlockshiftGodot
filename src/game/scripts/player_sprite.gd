class_name PlayerSprite
extends Sprite2D

@export var unselected_image:Texture2D
@export var selected_image:Texture2D

var selected = false:
	get():
		return selected
	set(value):
		if (value):
			self.texture = selected_image
		else:
			self.texture = unselected_image

## Given the grid coordinates, set this player's viewport position to the matching grid cell.
func go_to_grid_pos(grid_pos:Vector2i) -> void:
	position = grid_pos * TileConstants.CELL_SIZE
