extends Control

const BUTTON_MIN_SIZE := Vector2(100,100)
# The reference to the hbox container that holds the buttons
@onready var _button_container: HFlowContainer = $HFlowContainer
@onready var num_children: int = LevelLoader.level_paths.size()


func _ready():
	for child in _button_container.get_children():
		child.queue_free()
	# Create buttons for each level
	for i in range(num_children):
		var button := Button.new()
		button.text = str(i + 1)
		button.custom_minimum_size = Vector2(100,100)
		button.theme_type_variation = "LevelSelectButton"
		button.pressed.connect(LevelLoader.select_level.bind(i))
		_button_container.add_child(button)
