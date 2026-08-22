extends Node

@onready var _aspect_ratio_container: AspectRatioContainer = $AspectRatioContainer
@onready var _sub_viewport: SubViewport = $AspectRatioContainer/SubViewportContainer/SubViewport
@onready var _game: Logic = $AspectRatioContainer/SubViewportContainer/SubViewport/Game
@onready var _back_button: Button = $TopLeft/Button

# Sizing Notes:
# _sub_viewport has size, and size_2d_override. Size is not manually set since it is controlled by the stretch from sub_viewport_container.
# size_2d_override is the logical size of the grid in pixels, which is scaled up to fit size (bc size_2d_override_stretch = true)
# _aspect_ratio_container (ARC) parents sub_viewport_container (SVC). ARC automatically scales and centers SVC up to max.
# every time the level changes, it updates _sub_viewport.size and _aspect_ratio_container.ratio to match the new level size.
# This is done in _game.gd, which emits update_viewport_size(size_pixels: Vector2) when the level changes.

func _ready() -> void:
	_game.update_viewport_size.connect(func (size: Vector2) -> void:
		_sub_viewport.size_2d_override = size
		_aspect_ratio_container.ratio = float(size.x) / float(size.y)
	)
	
	_back_button.pressed.connect(func () -> void:
		EventBus.back_to_level_select.emit()
	)
