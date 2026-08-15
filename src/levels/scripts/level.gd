# The TileMapLayer is used as a level editor.
# When this scene is loaded, it saves its data to a Resource.

# Tile ideas
# Unpaintable - both colors pass through this tile without leaving a paint trail on the tile
# Breakable wall - player collides into wall and stops. Wall breaks after collision.
# Direction changer - passing over this tile instantly redirects the player in the direction of the arrow
# Portal - pairs of portals are linked, where a player exits a portal in the same direciton it enters the other

extends TileMapLayer

@export var resource_path: String = "res://resources/levels/"
# Example: level_1
@export var level_name: String = ""

@onready var _auto_grid_size: Vector2i = get_used_rect().size
## The size of this level in cells. The player can edit this property to make a map bigger than the detected size.
@export var grid_size: Vector2i = Vector2i.ZERO

var data: Array[Array] = []
var blue_start_pos: Vector2i = Vector2i.ZERO
var red_start_pos: Vector2i = Vector2i.ZERO


func _ready():
	if grid_size < _auto_grid_size:
		grid_size = _auto_grid_size
	print("init")
	get_tile_data()
	call_deferred("save_resource")


## On ready, scan the tile data information and populate the properties of this level.
func get_tile_data() -> void:
	# populate the data array with the cells of this level
	data = []
	for i in grid_size.x:
		var row: Array[GridCell] = []
		for j in grid_size.y:
			var grid_pos := Vector2i(i, j)

			var atlas_coord := get_cell_atlas_coords(grid_pos)
			var cell: GridCell = null
			var source_id := get_cell_source_id(grid_pos)

			# populate empty cells with blank color
			if source_id == -1 and atlas_coord == Vector2i(-1, -1):
				cell = GridCell.new(grid_pos, TileConstants.TileColor.BLANK)
			else:
				assert(get_cell_source_id(grid_pos) == TileConstants.SOURCE_ID, "Invalid source ID %s at %s" % [get_cell_source_id(grid_pos), grid_pos])

				# check for player starting position
				if atlas_coord == TileConstants.BLUE_PLAYER_ATLAS_COORD:
					blue_start_pos = grid_pos
					cell = GridCell.new(grid_pos, TileConstants.TileColor.BLUE)
				elif atlas_coord == TileConstants.RED_PLAYER_ATLAS_COORD:
					red_start_pos = grid_pos
					cell = GridCell.new(grid_pos, TileConstants.TileColor.RED)
				else:
					cell = TileConstants.atlas_to_cell(atlas_coord, grid_pos)
			row.append(cell)
		data.append(row)
	print("\n".join(data))


func save_resource() -> void:
	assert(level_name != "", "Level name must be set before saving.")

	var level_data: LevelData = LevelData.new()
	level_data.level_name = level_name
	level_data.grid_size = grid_size
	level_data.blue_start_pos = blue_start_pos
	level_data.red_start_pos = red_start_pos
	level_data.data = data

	var resource_path := "%s%s.tres" % [resource_path, level_name]
	ResourceSaver.save(level_data, resource_path)
