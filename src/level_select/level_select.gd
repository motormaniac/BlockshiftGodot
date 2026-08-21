extends Control

const BUTTON_MIN_SIZE := Vector2(100,100)
# The reference to the hbox container that holds the buttons
@onready var button_container: HFlowContainer = $HFlowContainer
@export var num_children: int = 10

func _ready():
	for child in button_container.get_children():
		print("Removing child: " + str(child))
		child.queue_free()
	# Create buttons for each level
	for i in range(num_children):
		print("Creating button for level " + str(i + 1))
		var button = Button.new()
		button.text = str(i + 1)
		button.custom_minimum_size = Vector2(100,100)
		button.theme_type_variation = "LevelSelectButton"
		button_container.add_child(button)
