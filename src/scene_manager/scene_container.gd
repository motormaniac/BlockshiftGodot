extends Node

enum SceneName { LEVEL_SELECT, GAME }

@onready var _scene_map: Dictionary[SceneName, Node] = {
	SceneName.LEVEL_SELECT: $LevelSelect,
	SceneName.GAME: $GameUI
}

var _current_scene: SceneName = SceneName.LEVEL_SELECT


func _ready() -> void:
	print("Calling ready")
	_enable_scene(SceneName.LEVEL_SELECT)
	_disable_scene(SceneName.GAME)
	
	LevelLoader.load_level.connect(func (_level_data: LevelData) -> void:
		switch_scene(SceneName.GAME)
	)

	EventBus.back_to_level_select.connect(func () -> void:
		switch_scene(SceneName.LEVEL_SELECT)
	)


func _enable_scene(scene_name: SceneName) -> void:
	print("Enabling scene: %s" % scene_name)
	var scene = _scene_map[scene_name]
	scene.visible = true
	scene.process_mode = Node.ProcessMode.PROCESS_MODE_INHERIT


func _disable_scene(scene_name: SceneName) -> void:
	print("Disabling scene: %s" % scene_name)
	var scene = _scene_map[scene_name]
	scene.visible = false
	scene.process_mode = Node.ProcessMode.PROCESS_MODE_DISABLED


func switch_scene(new_scene: SceneName) -> void:
	if new_scene == _current_scene:
		return
	_disable_scene(_current_scene)
	_enable_scene(new_scene)
	_current_scene = new_scene
