extends Node

@onready var aspect_ratio_container: AspectRatioContainer = $AspectRatioContainer
@onready var sub_viewport: SubViewport = $AspectRatioContainer/SubViewportContainer/SubViewport
@onready var game: Logic = $AspectRatioContainer/SubViewportContainer/SubViewport/Game

# Sizing Notes:
# sub_viewport has size, and size_2d_override. Size is not manually set since it is controlled by the stretch from sub_viewport_container.
# size_2d_override is the logical size of the grid in pixels, which is scaled up to fit size (bc size_2d_override_stretch = true)
# aspect_ratio_container (ARC) parents sub_viewport_container (SVC). ARC automatically scales and centers SVC up to max.
# every time the level changes, it updates sub_viewport.size and aspect_ratio_container.ratio to match the new level size.
# This is done in game.gd, which emits update_viewport_size(size_pixels: Vector2) when the level changes.

func _ready() -> void:
	game.update_viewport_size.connect(func (size: Vector2) -> void:
		sub_viewport.size_2d_override = size
		aspect_ratio_container.ratio = float(size.x) / float(size.y)
)
