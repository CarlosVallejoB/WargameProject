extends Control

## Ensambla la lógica del tablero, su vista y la interfaz temporal de depuración.

@export var grid_columns: int = 30
@export var grid_rows: int = 22
@export_range(12.0, 64.0, 1.0) var hex_radius: float = 32.0
@export_range(0.0, 8.0, 0.5) var visual_gap: float = 2.0
@export_range(0.1, 1.0, 0.01) var fit_padding: float = 0.94
@export_range(0.1, 1.0, 0.01) var min_zoom: float = 0.25
@export_range(1.0, 5.0, 0.1) var max_zoom: float = 3.0
@export_range(1.02, 1.5, 0.01) var zoom_step: float = 1.12
@export_range(1.0, 24.0, 0.5) var zoom_smoothing: float = 12.0

@onready var board_view: HexBoardView = $HexBoardView
@onready var camera: Camera2D = $Camera2D
@onready var battlefield_background: TextureRect = $BattlefieldBackground
@onready var selected_label: Label = $DebugLayer/DebugPanel/DebugMargin/DebugRows/SelectedLabel
@onready var hovered_label: Label = $DebugLayer/DebugPanel/DebugMargin/DebugRows/HoveredLabel
@onready var distance_label: Label = $DebugLayer/DebugPanel/DebugMargin/DebugRows/DistanceLabel
@onready var battle_hud: BattleHUD = $DebugLayer/BattleHUD

var grid: HexGrid
var _fit_zoom: float = 1.0
var _target_zoom: float = 1.0
var _zoom_ratio: float = 1.0
var _target_camera_position: Vector2 = Vector2.ZERO
var _is_panning: bool = false
var unit_manager: UnitManager
var selection_manager: SelectionManager
var deployment_phase: bool = true
var movement_manager: MovementManager
var active_model_id: String = ""


func _ready() -> void:
	grid = HexGrid.new()
	grid.generate(grid_columns, grid_rows)
	board_view.setup(grid, hex_radius, visual_gap)
	board_view.cell_hover_changed.connect(_on_cell_hover_changed)
	board_view.cell_selected.connect(_on_cell_selected)
	board_view.model_selected.connect(_on_model_selected)
	var deployment_manager := DeploymentManager.new()
	unit_manager = UnitManager.new(deployment_manager)
	selection_manager = SelectionManager.new()
	unit_manager.register_unit(UnitData.new(UnitDefinition.new("character", "Marneus Calgar", load("res://assets/images/units/character/marneus_calgar.jpg"), 1, 4)))
	unit_manager.register_unit(UnitData.new(UnitDefinition.new("infantry_squad", "Intercesores", load("res://assets/images/units/infantry_squad/intercesores.png"), 3, 4)))
	battle_hud.configure(unit_manager)
	battle_hud.deploy_unit_requested.connect(_on_deploy_unit_requested)
	battle_hud.confirm_movement_requested.connect(_on_confirm_movement_requested)
	board_view.refresh_models(unit_manager)
	_fit_camera_to_board()
	_update_distance_label()
	set_process(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and is_node_ready():
		call_deferred("_fit_camera_to_board")


func _process(delta: float) -> void:
	var current_zoom := camera.zoom.x
	var smoothing_weight := 1.0 - exp(-zoom_smoothing * delta)
	var smoothed_zoom := lerpf(current_zoom, _target_zoom, smoothing_weight)
	camera.zoom = Vector2.ONE * smoothed_zoom
	camera.position = camera.position.lerp(_target_camera_position, smoothing_weight)


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE and not deployment_phase:
		selection_manager.clear()
		active_model_id = ""
		board_view.active_model_id = ""
		board_view.set_deployment_preview([], false)
		board_view.set_path_preview([], false)
		board_view.refresh_models(unit_manager)
		battle_hud.set_phase("movement")
		battle_hud.set_active_model("")
		battle_hud.set_message("")
		get_viewport().set_input_as_handled()
		return
	if battle_hud.is_pointer_over_hud(get_viewport().get_mouse_position()):
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
			_is_panning = false
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_zoom_toward_mouse(_target_zoom * zoom_step)
			get_viewport().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_zoom_toward_mouse(_target_zoom / zoom_step)
			get_viewport().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_is_panning = event.pressed
			_target_camera_position = camera.position
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and _is_panning:
		var zoom_value := maxf(camera.zoom.x, 0.001)
		var pan_delta: Vector2 = event.relative / zoom_value
		camera.position -= pan_delta
		_target_camera_position -= pan_delta


func _fit_camera_to_board() -> void:
	if board_view == null or camera == null or board_view.grid == null:
		return
	var board_size := board_view.get_board_pixel_size()
	var available_size := board_view.size * fit_padding
	if board_size.x <= 0.0 or board_size.y <= 0.0:
		return
	_fit_zoom = minf(available_size.x / board_size.x, available_size.y / board_size.y)
	_fit_zoom = maxf(_fit_zoom, 0.001)
	_update_battlefield_background(board_size)
	var lower_limit := minf(min_zoom, _fit_zoom)
	_target_zoom = clampf(_fit_zoom * _zoom_ratio, lower_limit, max_zoom)
	camera.position = board_view.get_board_center()
	_target_camera_position = camera.position
	camera.zoom = Vector2.ONE * _target_zoom


func _update_battlefield_background(board_size: Vector2) -> void:
	battlefield_background.size = board_size
	battlefield_background.position = board_view.get_board_center() - board_size * 0.5


func _set_target_zoom(value: float) -> void:
	var lower_limit := minf(min_zoom, _fit_zoom)
	_target_zoom = clampf(value, lower_limit, max_zoom)
	_zoom_ratio = _target_zoom / maxf(_fit_zoom, 0.001)


func _zoom_toward_mouse(value: float) -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var pointer_offset := get_viewport().get_mouse_position() - viewport_size * 0.5
	var current_zoom := maxf(camera.zoom.x, 0.001)
	var world_point_under_mouse := camera.position + pointer_offset / current_zoom
	_set_target_zoom(value)
	_target_camera_position = world_point_under_mouse - pointer_offset / _target_zoom


func get_fit_zoom_for_size(viewport_size: Vector2) -> float:
	var board_size := board_view.get_board_pixel_size()
	if board_size.x <= 0.0 or board_size.y <= 0.0:
		return 1.0
	return minf(viewport_size.x * fit_padding / board_size.x, viewport_size.y * fit_padding / board_size.y)


func _on_cell_hover_changed(coordinates: Vector2i, is_over_cell: bool) -> void:
	if is_over_cell:
		hovered_label.text = "Cursor: (q: %d, r: %d)" % [coordinates.x, coordinates.y]
	else:
		hovered_label.text = "Cursor: —"
	if deployment_phase and not battle_hud.selected_deploy_unit_id.is_empty() and is_over_cell:
		var unit := unit_manager.get_unit(battle_hud.selected_deploy_unit_id)
		var preview := unit_manager.deployment_manager.plan_deployment(unit, coordinates, grid, unit_manager.occupied_cells)
		var preview_cells: Array[Vector2i] = preview if preview.size() == unit.model_count else _single_cell_array(coordinates)
		board_view.set_deployment_preview(preview_cells, preview.size() == unit.model_count)
	elif not deployment_phase and not active_model_id.is_empty() and is_over_cell and movement_manager != null:
		var path := movement_manager.preview_path(active_model_id, coordinates)
		var path_valid := not path.is_empty()
		var preview_cells: Array[Vector2i] = path if path_valid else _single_cell_array(coordinates)
		board_view.set_deployment_preview(preview_cells, path_valid)
		board_view.set_path_preview(path, path_valid)
		battle_hud.set_active_model(active_model_id, maxi(path.size() - 1, 0))
	else:
		board_view.set_deployment_preview([], false)
		board_view.set_path_preview([], false)
	_update_distance_label()


func _on_cell_selected(coordinates: Vector2i) -> void:
	selected_label.text = "Seleccionada: (q: %d, r: %d)" % [coordinates.x, coordinates.y]
	if deployment_phase:
		if battle_hud.selected_deploy_unit_id.is_empty():
			battle_hud.set_message("Selecciona una unidad del HUD antes de elegir una casilla.")
			return
		if unit_manager.deploy(battle_hud.selected_deploy_unit_id, coordinates, grid):
			battle_hud.set_message("")
			board_view.set_deployment_preview([], false)
			board_view.refresh_models(unit_manager)
			battle_hud.selected_deploy_unit_id = ""
			if unit_manager.get_available_units().is_empty():
				deployment_phase = false
				movement_manager = MovementManager.new(grid, unit_manager)
				battle_hud.set_phase("movement")
			else:
				battle_hud.refresh()
		else:
			battle_hud.set_message(unit_manager.last_error)
	elif not active_model_id.is_empty() and movement_manager != null:
		if movement_manager.plan_move(active_model_id, coordinates):
			var path := movement_manager.preview_path(active_model_id, coordinates)
			board_view.set_deployment_preview(path, true)
			board_view.set_path_preview(path, true)
			battle_hud.set_active_model(active_model_id, path.size() - 1)
			battle_hud.set_message("")
		else:
			board_view.set_deployment_preview(_single_cell_array(coordinates), false)
			board_view.set_path_preview([], false)
			battle_hud.set_message(movement_manager.last_error)
		board_view.refresh_models(unit_manager, selection_manager.selected_unit_id)
	else:
		selection_manager.clear()
		active_model_id = ""
		board_view.active_model_id = ""
		board_view.set_deployment_preview([], false)
		board_view.set_path_preview([], false)
		board_view.refresh_models(unit_manager)
		battle_hud.set_phase("movement")
		battle_hud.set_active_model("")
		battle_hud.set_message("")
	_update_distance_label()


func _on_deploy_unit_requested(_unit_id: String) -> void:
	if not deployment_phase:
		return
	board_view.set_deployment_preview([], false)


func _on_model_selected(model_id: String) -> void:
	if deployment_phase:
		battle_hud.set_message("La casilla ya está ocupada.")
		return
	var model := unit_manager.get_model(model_id)
	if model == null:
		return
	if active_model_id == model_id and movement_manager != null and model.movement_status == "planned":
		if movement_manager.plan_move(model_id, model.movement_original):
			board_view.set_deployment_preview([], false)
			board_view.set_path_preview([], false)
			board_view.refresh_models(unit_manager, selection_manager.selected_unit_id)
			battle_hud.set_active_model(model_id, 0)
		return
	var was_same_unit := selection_manager.selected_unit_id == model.owner_unit_id
	if not selection_manager.select_unit(model.owner_unit_id, unit_manager):
		return
	active_model_id = model_id if was_same_unit and not unit_manager.get_unit(model.owner_unit_id).movement_confirmed else ""
	board_view.set_deployment_preview([], false)
	board_view.set_path_preview([], false)
	board_view.active_model_id = active_model_id
	board_view.refresh_models(unit_manager, selection_manager.selected_unit_id)
	battle_hud.set_phase("movement", selection_manager.selected_unit_id)
	battle_hud.set_active_model(active_model_id)
	battle_hud.set_message("Selecciona una miniatura de esta unidad." if active_model_id.is_empty() else "")


func _on_confirm_movement_requested(unit_id: String) -> void:
	if movement_manager == null:
		return
	if movement_manager.confirm_unit(unit_id):
		active_model_id = ""
		board_view.active_model_id = ""
		board_view.set_deployment_preview([], false)
		board_view.set_path_preview([], false)
		board_view.refresh_models(unit_manager, unit_id)
		battle_hud.set_phase("movement", unit_id)
		battle_hud.set_active_model("")
		battle_hud.set_message("Movimiento confirmado para esta unidad.")
	else:
		battle_hud.set_message(movement_manager.last_error)


func _update_distance_label() -> void:
	if board_view.has_selected_cell and board_view.has_hovered_cell:
		var distance := HexGridLogic.distance(board_view.selected_cell, board_view.hovered_cell)
		distance_label.text = "Distancia: %d" % distance
	else:
		distance_label.text = "Distancia: —"


func _single_cell_array(coordinates: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = [coordinates]
	return cells
