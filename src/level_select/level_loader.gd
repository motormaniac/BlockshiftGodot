## Autoloaded LevelLoader
extends Node

@onready var level_paths: Array[String] = _scan_directory()

signal load_level(level_data: LevelData)


## returns the LevelData resource at the given path
## [param path] = the path to the LevelData resource
func _load_level_data_resource(path: String) -> LevelData:
	var level_resource: Resource = ResourceLoader.load(path, "LevelData")
	assert(level_resource is LevelData, "Resource at path '%s' is not a LevelData resource" % path)
	return level_resource as LevelData


## DEV ONLY (will be replaced with a resource containing array of path names)
## Returns an array of path strings to all levels
func _scan_directory() -> Array[String]:
	var dir := DirAccess.open("res://resources/levels")
	var path_names: Array[String] = []
	assert(dir != null, "Failed to open directory 'res://resources/levels'")
	dir.list_dir_begin()

	while true:
		var file_name: String = dir.get_next()
		# Stop when there's no more files to read
		if file_name == "":
			break
		if file_name.ends_with(".tres"):
			path_names.append("res://resources/levels/%s" % file_name)

	path_names.sort()
	print(path_names)
	return path_names


# When a level is selected, the LevelData object is loaded from the path and emitted.
func select_level(level_index: int) -> void:
	print("Level selected: %d" % level_index)
	if (level_index < 0 or level_index >= level_paths.size()):
		push_error("Level index %d is out of bounds. Valid range is 0 to %d" % [level_index, level_paths.size() - 1])
		return
	var level_data: LevelData = _load_level_data_resource(level_paths[level_index])
	load_level.emit(level_data)
