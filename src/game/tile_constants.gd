class_name TileConstants

enum TileColor { WALL, BLANK, BLUE, RED, NO_COLOR, BREAKABLE }

const SOURCE_ID:int = 0
const CELL_SIZE:int = 16

# player starting positions 
const BLUE_PLAYER_ATLAS_COORD:Vector2i = Vector2i(8, 0)
const RED_PLAYER_ATLAS_COORD:Vector2i = Vector2i(9, 0)

## Creates a new GridCell object based on the corresponding atlas tile at the given grid position.
## DOES NOT COVER player starting positions, which should be handled separately.
## [param atlas_coord] = the atlas coordinates of the tile to convert
## [param grid_pos] = Optional: the grid position of the created cell. Defaults to Vector2i.ZERO
static func atlas_to_cell(atlas_coord: Vector2i, grid_pos: Vector2i = Vector2i.ZERO) -> GridCell:
	# flag types
	if atlas_coord == Vector2i(6, 0): # blue flag
		return GridCell.new(grid_pos, TileConstants.TileColor.BLUE, true)
	elif atlas_coord == Vector2i(7, 0): # red flag
		return GridCell.new(grid_pos, TileConstants.TileColor.RED, true)
	
	# check colors
	else:
		match atlas_coord:
			Vector2i(0, 0):
				return GridCell.new(grid_pos, TileConstants.TileColor.WALL)
			Vector2i(1, 0):
				return GridCell.new(grid_pos, TileConstants.TileColor.BLANK)
			Vector2i(2, 0):
				return GridCell.new(grid_pos, TileConstants.TileColor.NO_COLOR)
			Vector2i(3, 0):
				return GridCell.new(grid_pos, TileConstants.TileColor.BREAKABLE)
			Vector2i(4, 0):
				return GridCell.new(grid_pos, TileConstants.TileColor.BLUE)
			Vector2i(5, 0):
				return GridCell.new(grid_pos, TileConstants.TileColor.RED)
			_:
				assert(false, "Unreachable: Invalid atlas coordinates: %s" % atlas_coord)
				return GridCell.new(grid_pos, TileConstants.TileColor.BLANK)


# converts a logic cell to the corresponding atlas coordinates for rendering
# [param cell] = the logic cell to convert
static func cell_to_atlas(cell:GridCell) -> Vector2i:
	if cell.is_flag:
		if cell.color == TileColor.BLUE:
			return Vector2i(6, 0)
		elif cell.color == TileColor.RED:
			return Vector2i(7, 0)
		assert(false, "Unreachable: Invalid flag color: %s" % cell.color)
	else:
		match cell.color:
			TileColor.WALL:
				return Vector2i(0, 0)
			TileColor.BLANK:
				return Vector2i(1, 0)
			TileColor.NO_COLOR:
				return Vector2i(2, 0)
			TileColor.BREAKABLE:
				return Vector2i(3, 0)
			TileColor.BLUE:
				return Vector2i(4, 0)
			TileColor.RED:
				return Vector2i(5, 0)
			_:
				assert(false, "Unreachable: Invalid cell color: %s" % cell.color)
				return Vector2i(-1,-1)
	assert(false, "Unreachable: Invalid cell color: %s" % cell.color)
	return Vector2i(-1,-1)
