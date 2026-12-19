extends SceneTree

const GRID_SCRIPT = preload("res://scripts/battlefield/hex_grid.gd")
const LOGIC_SCRIPT = preload("res://scripts/battlefield/hex_grid_logic.gd")
const VIEW_SCRIPT = preload("res://scripts/battlefield/hex_board_view.gd")
const MAIN_SCENE = preload("res://scenes/main/main.tscn")


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	_test_rectangular_grid()
	_test_axial_neighbors_and_distances()
	_test_screen_coordinate_round_trip()
	await _test_view_mouse_interaction()
	await _test_main_camera_and_large_grid()
	print("Hex grid tests passed.")
	quit(0)


func _test_rectangular_grid() -> void:
	var grid = GRID_SCRIPT.new()
	grid.generate(30, 22)
	assert(grid.get_cell_count() == 660, "The configured 30 by 22 board should generate 660 cells.")
	var unique_cells: Dictionary = {}
	for coordinates in grid.cells:
		assert(not unique_cells.has(coordinates), "Grid contains duplicate axial coordinates.")
		unique_cells[coordinates] = true
		assert(grid.contains(coordinates), "Generated coordinate should belong to the grid.")
	assert(not grid.contains(Vector2i(99, -99)), "An outside coordinate should not belong to the grid.")
	assert(LOGIC_SCRIPT.axial_to_offset(LOGIC_SCRIPT.offset_to_axial(4, 3)) == Vector2i(4, 3))


func _test_axial_neighbors_and_distances() -> void:
	var origin := Vector2i(0, 0)
	var adjacent := LOGIC_SCRIPT.neighbors(origin)
	assert(adjacent.size() == 6, "A hex must have six axial neighbors.")
	var expected := [Vector2i(1, 0), Vector2i(1, -1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(-1, 1), Vector2i(0, 1)]
	for index in range(6):
		assert(adjacent[index] == expected[index], "Hex neighbor direction is incorrect.")
		assert(LOGIC_SCRIPT.distance(origin, adjacent[index]) == 1, "Neighbor distance should be one.")
	assert(LOGIC_SCRIPT.distance(origin, origin) == 0, "Self distance should be zero.")
	assert(LOGIC_SCRIPT.distance(Vector2i(-3, 5), Vector2i(4, -2)) == LOGIC_SCRIPT.distance(Vector2i(4, -2), Vector2i(-3, 5)), "Distance should be symmetric.")


func _test_screen_coordinate_round_trip() -> void:
	var grid = GRID_SCRIPT.new()
	grid.generate(8, 6)
	for coordinates in grid.cells:
		var point: Vector2 = LOGIC_SCRIPT.axial_to_pixel(coordinates, 28.0)
		assert(LOGIC_SCRIPT.pixel_to_axial(point, 28.0) == coordinates, "Axial and pointy-top screen conversion should round-trip.")


func _test_view_mouse_interaction() -> void:
	var grid = GRID_SCRIPT.new()
	grid.generate(6, 4)
	var view = VIEW_SCRIPT.new()
	view.size = Vector2(1000, 700)
	root.add_child(view)
	view.setup(grid, 26.0, 2.0)
	await process_frame
	for target_index: int in [0, grid.cells.size() >> 1, grid.cells.size() - 1]:
		var target: Vector2i = grid.cells[target_index]
		var target_position: Vector2 = view._grid_origin + LOGIC_SCRIPT.axial_to_pixel(target, view.hex_radius)
		var motion := InputEventMouseMotion.new()
		motion.position = target_position
		view._gui_input(motion)
		assert(view.has_hovered_cell and view.hovered_cell == target, "Cursor should resolve cells in different board areas.")
	var target: Vector2i = grid.cells[grid.cells.size() - 1]
	var mouse_position: Vector2 = view._grid_origin + LOGIC_SCRIPT.axial_to_pixel(target, view.hex_radius)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = mouse_position
	view._gui_input(click)
	assert(view.has_selected_cell and view.selected_cell == target, "Left click should select the hex under the cursor.")
	var outside_motion := InputEventMouseMotion.new()
	outside_motion.position = Vector2(-100.0, -100.0)
	view._gui_input(outside_motion)
	assert(not view.has_hovered_cell, "Cursor outside the board should not resolve to a cell.")
	view.queue_free()
	await process_frame


func _test_main_camera_and_large_grid() -> void:
	var main = MAIN_SCENE.instantiate()
	root.add_child(main)
	await process_frame
	assert(main.grid.get_cell_count() == 660, "Main scene should create a 30 by 22 board.")
	var board_size: Vector2 = main.board_view.get_board_pixel_size()
	var zoom_1080: float = main.get_fit_zoom_for_size(Vector2(1920, 1080))
	var zoom_2k: float = main.get_fit_zoom_for_size(Vector2(2560, 1440))
	assert(zoom_1080 > 0.0 and zoom_2k > zoom_1080, "Fit zoom should adapt to viewport resolution.")
	assert(board_size.x * zoom_1080 <= 1920.0 * main.fit_padding + 0.1)
	assert(board_size.y * zoom_1080 <= 1080.0 * main.fit_padding + 0.1)
	assert(main.get_node("DebugLayer") is CanvasLayer, "Debug UI should be independent of the world camera.")
	assert(main.get_node("BackdropLayer").layer < 0, "Neutral backdrop should be drawn behind the world canvas.")
	assert(main.battlefield_background.get_parent() == main, "Battlefield texture should share the camera-transformed world layer.")
	assert(main.battlefield_background.get_canvas() == main.board_view.get_canvas(), "Battlefield texture should move and zoom with the hex grid.")
	var board_center: Vector2 = main.board_view.get_board_center()
	assert(board_center.distance_to(main.board_view.size * 0.5) < 0.1, "Board center should use the center of the generated grid bounds.")
	assert(main.camera.position.distance_to(board_center) < 0.1, "Camera should center on the grid bounds, not axial origin.")
	assert((main.battlefield_background.position + main.battlefield_background.size * 0.5).distance_to(board_center) < 0.1, "Terrain image should center on the grid bounds.")
	assert(main.battlefield_background.mouse_filter == Control.MOUSE_FILTER_IGNORE, "Background should not capture input.")
	assert(main.battlefield_background.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_COVERED, "Battlefield texture should preserve aspect ratio while covering the grid area.")
	assert(is_equal_approx(main.battlefield_background.size.x, board_size.x) and is_equal_approx(main.battlefield_background.size.y, board_size.y), "Battlefield texture should cover the board bounds.")
	assert(HexBoardView.CELL_FILL.a == 0.0, "Default hex fill should be transparent so the terrain remains visible.")
	assert(HexBoardView.CELL_HOVER.a > 0.0 and HexBoardView.CELL_HOVER.a < 1.0, "Hover state should tint the terrain without hiding it.")
	assert(HexBoardView.CELL_SELECTED.a > 0.0 and HexBoardView.CELL_SELECTED.a < 1.0, "Selection state should tint the terrain without hiding it.")

	var starting_zoom: float = main._target_zoom
	var wheel_up := InputEventMouseButton.new()
	wheel_up.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel_up.pressed = true
	main._input(wheel_up)
	assert(main._target_zoom > starting_zoom, "Wheel up should increase zoom.")
	var wheel_down := InputEventMouseButton.new()
	wheel_down.button_index = MOUSE_BUTTON_WHEEL_DOWN
	wheel_down.pressed = true
	main._input(wheel_down)
	assert(is_equal_approx(main._target_zoom, starting_zoom), "Wheel down should return toward the initial zoom.")

	var camera_position: Vector2 = main.camera.position
	var right_press := InputEventMouseButton.new()
	right_press.button_index = MOUSE_BUTTON_RIGHT
	right_press.pressed = true
	main._input(right_press)
	var drag := InputEventMouseMotion.new()
	drag.relative = Vector2(24.0, -12.0)
	main._input(drag)
	var right_release := InputEventMouseButton.new()
	right_release.button_index = MOUSE_BUTTON_RIGHT
	right_release.pressed = false
	main._input(right_release)
	assert(main.camera.position != camera_position, "Right-button drag should pan the camera.")

	var selected: Vector2i = main.grid.cells[659]
	var selected_position: Vector2 = main.board_view._grid_origin + LOGIC_SCRIPT.axial_to_pixel(selected, main.hex_radius)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = selected_position
	main.board_view._gui_input(click)
	assert(main.board_view.has_selected_cell and main.board_view.selected_cell == selected, "Cell selection should still work on the 660-cell grid.")
	main.queue_free()
	await process_frame
