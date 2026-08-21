extends TileMapLayer

## Called from the parent logic node
func update_cells(cells:Array[GridCell]) -> void:
	print("changing %d cells" % len(cells))
	for cell in cells:
		var atlas_coord := TileConstants.cell_to_atlas(cell)
		set_cell(cell.grid_pos, TileConstants.SOURCE_ID, atlas_coord)
