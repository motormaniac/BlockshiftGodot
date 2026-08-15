class_name Logic
extends Node2D

@export var level_name: String = "example_level"
## The x and y margins around the grid in pixels
@export var margin: Vector2i = Vector2i(100, 100)
## if false, movements are instant
@export var animation_enabled: bool = true
## How long each animation takes
@export var animation_speed_sec: float = 0.2
@export var input_mode := InputMode.SEPARATE

@onready var tile_map: TileMapLayer = $TileMapLayer
var grid_size := Vector2i(5, 5)
#@onready var grid_size := tile_map.get_used_rect().size
@onready var blue_player_sprite := $BluePlayer
@onready var red_player_sprite := $RedPlayer

const TileColor = TileConstants.TileColor
enum InputMode { SWITCH, SEPARATE }

signal win_signal

## The level data template. This is not modified during gameplay, but is used to reset the level when restarting.
var current_level: LevelData = null
## 2d array containing GridCells
var _data: Array[Array] = []
var blue_player: Player = null
var red_player: Player = null
var selected_player: Player = null
## whether to register inputs. Used while animation is in cooldown.
var input_active: bool = true


class Player:
	var color: TileColor:
		set(value):
			_validate_color(value)
			color = value
	var grid_pos: Vector2i = Vector2i.ZERO:
		set(value):
			assert(player_sprite != null, "Player sprite must be assigned before setting grid_pos")
			player_sprite.go_to_grid_pos(value)
			grid_pos = value
	## assumes that a player_sprite has already been assigned
	var player_sprite: PlayerSprite = null
	var selected: bool = false:
		set(value):
			assert(player_sprite != null, "Player sprite must be assigned before setting selected")
			player_sprite.selected = value
			selected = value
	

	## [param color] = must be either TileConstants.GridCellColor.BLUE or RED
	## [param grid_pos] = must be either 
	func _init(player_sprite, color: TileColor, grid_pos: Vector2i, selected: bool = false):
		# player sprite has to be assigned before select and grid_pos
		self.player_sprite = player_sprite
		_validate_color(color)
		self.color = color
		self.grid_pos = grid_pos
		self.selected = selected
	

	## asserts that the color is either blue or red
	func _validate_color(color: TileColor):
		assert(color in [TileColor.BLUE, TileColor.RED], "Player color '%s' must be either BLUE or RED" % color)


# --------------
# Initialization
# --------------

func _ready() -> void:
	current_level = get_level_data_from_resource("res://resources/levels/%s.tres" % level_name)
	load_level(current_level)


## Loads a level from a LevelData resource and initializes the game state.
func load_level(level_data: LevelData) -> void:
	grid_size = level_data.grid_size
	blue_player = Player.new(blue_player_sprite, TileColor.BLUE, level_data.blue_start_pos)
	red_player = Player.new(red_player_sprite, TileColor.RED, level_data.red_start_pos)
	update_player_select()

	_data = []
	# update all cells in the tile map
	var update_list: Array[GridCell] = []
	for i in level_data.grid_size.x:
		var row: Array[GridCell] = []
		for j in level_data.grid_size.y:
			var cell: GridCell = level_data.data[i][j].copy()
			row.append(cell)
			update_list.append(cell)
		_data.append(row)
	tile_map.update_cells(update_list)
	center_grid(margin)


func update_player_select() -> void:
	if input_mode == InputMode.SWITCH:
		blue_player.selected = true
		red_player.selected = false
		selected_player = blue_player
	elif input_mode == InputMode.SEPARATE:
		blue_player.selected = false
		red_player.selected = false


func create_grid(grid_size: Vector2i) -> void:
	print("creating grid")
	_data = []
	var update_list: Array[GridCell] = []
	for i in grid_size.x:
		var row: Array[GridCell] = []
		for j in grid_size.y:
			var cell := GridCell.new(Vector2i(i, j), TileColor.BLANK)
			row.append(cell)
			update_list.append(cell)
		_data.append(row)
	tile_map.update_cells(update_list)


## Moves the transform of Game so that all elements are centered on screen.
## Scales the grid so that it fits within the viewport size (including margins)
## [param margin] the horizontal and vertical margin. The margin value includes the distance on one side of the grid.
func center_grid(margin: Vector2) -> void:
	# consider a 1d example:
	# grid_size * scale + 2 * margin = viewport
	# scale = (viewport - 2 * margin) / grid_size
	var viewport_size: Vector2 = get_viewport_rect().size
	var grid_pixel_size: Vector2 = grid_size * TileConstants.CELL_SIZE
	# find the scale factor required for grid_size_with_margins to equal viewport_size
	var scale_x: float = (viewport_size.x - 2 * margin.x) / grid_pixel_size.x
	var scale_y: float = (viewport_size.y - 2 * margin.y) / grid_pixel_size.y
	var new_scale: float = min(scale_x, scale_y)
	var offset: Vector2 = (viewport_size - grid_pixel_size * new_scale) / 2
	
	scale = Vector2i.ONE * new_scale
	global_position = offset


## returns the LevelData resource at the given path
## [param path] = the path to the LevelData resource
func get_level_data_from_resource(path: String) -> LevelData:
	var level_resource: Resource = ResourceLoader.load(path, "LevelData")
	assert(level_resource is LevelData, "Resource at path '%s' is not a LevelData resource" % path)

	var test_data: Array[Array] = level_resource.data
	for i in test_data.size():
		test_data[i] = test_data[i] as Array[GridCell]
		assert(test_data[i] is Array[GridCell], "Row %d of level data is not an Array[GridCell]" % i)
	print("\n".join(test_data))

	return level_resource as LevelData


# -----------
# Game Loop
# ----------

func _process(delta: float) -> void:
	poll_input()


## Get the grid contents of just one cell
func get_cell(grid_pos: Vector2i) -> GridCell:
	return _data[grid_pos.x][grid_pos.y]


## [param dir] = normalized direction vector
func move_player(player: Player, dir: Vector2i) -> void:
	var current_pos := player.grid_pos
	var updated_cells: Array[GridCell] = []
	## keep increasing current_pos until it hits a wall
	while true:
		var next_pos: Vector2i = current_pos + dir
		## If player collides with the size bounds of the world
		if (next_pos.x < 0 or next_pos.x >= grid_size.x
			or next_pos.y < 0 or next_pos.y >= grid_size.y):
			break

		var next_cell := get_cell(next_pos)
		if next_cell.color == TileColor.WALL:
			break
		## If player collides with the opposite color
		if ((player.color == TileColor.BLUE and next_cell.color == TileColor.RED)
			or (player.color == TileColor.RED and next_cell.color == TileColor.BLUE)):
			break
		
		## fill current cell with color
		current_pos = next_pos
		var current_cell := get_cell(current_pos)
		current_cell.color = player.color
		updated_cells.append(current_cell)
	player.grid_pos = current_pos
	tile_map.update_cells(updated_cells)
	detect_win()


func detect_win():
	var check_blue_flag := get_cell(blue_player.grid_pos)
	var check_red_flag := get_cell(red_player.grid_pos)
	if (check_blue_flag.is_flag and check_blue_flag.color == TileColor.BLUE and
		check_red_flag.is_flag and check_red_flag.color == TileColor.RED):
		print("win")
		win_signal.emit()


## Switching players does not trigger a disabled input, but you cannot switch while animation is happening
func poll_input() -> void:
	if Input.is_action_just_pressed("restart"):
		load_level(current_level)
	
	if not input_active:
		return

	var input_func: Callable = func() -> void: pass
	if animation_enabled:
		input_func = Input.is_action_pressed
	else:
		input_func = Input.is_action_just_pressed
	
	if input_mode == InputMode.SWITCH:
		if Input.is_action_just_pressed("switch_player"):
			switch_player()
		if input_func.call("right1") or input_func.call("right2"):
			move_player(selected_player, Vector2i.RIGHT)
			disable_input()
		elif input_func.call("left1") or input_func.call("left2"):
			move_player(selected_player, Vector2i.LEFT)
			disable_input()
		elif input_func.call("up1") or input_func.call("up2"):
			move_player(selected_player, Vector2i.UP)
			disable_input()
		elif input_func.call("down1") or input_func.call("down2"):
			move_player(selected_player, Vector2i.DOWN)
			disable_input()
	elif input_mode == InputMode.SEPARATE:
		if input_func.call("right1"):
			move_player(blue_player, Vector2i.RIGHT)
			disable_input()
		elif input_func.call("left1"):
			move_player(blue_player, Vector2i.LEFT)
			disable_input()
		elif input_func.call("up1"):
			move_player(blue_player, Vector2i.UP)
			disable_input()
		elif input_func.call("down1"):
			move_player(blue_player, Vector2i.DOWN)
			disable_input()
		elif input_func.call("right2"):
			move_player(red_player, Vector2i.RIGHT)
			disable_input()
		elif input_func.call("left2"):
			move_player(red_player, Vector2i.LEFT)
			disable_input()
		elif input_func.call("up2"):
			move_player(red_player, Vector2i.UP)
			disable_input()
		elif input_func.call("down2"):
			move_player(red_player, Vector2i.DOWN)
			disable_input()


## simulates an animation happening (ex: the player sliding)
## This function does nothing if animation_enabled is false.
func disable_input() -> void:
	if not animation_enabled:
		return
	input_active = false
	# wait half a second
	await get_tree().create_timer(animation_speed_sec).timeout
	input_active = true


func switch_player() -> void:
	blue_player.selected = not blue_player.selected
	red_player.selected = not red_player.selected
	if blue_player.selected:
		selected_player = blue_player
	else:
		selected_player = red_player
