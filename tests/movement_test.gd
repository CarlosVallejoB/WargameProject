extends SceneTree

## Pruebas de rutas, límites, reservas y confirmación de movimiento.

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var grid := HexGrid.new()
	grid.generate(15, 15)
	var units := UnitManager.new(DeploymentManager.new())
	var character := UnitData.new(UnitDefinition.new("character", "Personaje", null, 1, 4))
	var squad := UnitData.new(UnitDefinition.new("squad", "Escuadra", null, 3, 4))
	assert(units.register_unit(character))
	assert(units.register_unit(squad))
	var start: Vector2i = grid.cells[112]
	var occupied_anchor: Vector2i = grid.cells[0]
	assert(units.deploy("character", start, grid))
	assert(units.deploy("squad", occupied_anchor, grid))
	var model: ModelData = character.models[0]
	var manager := MovementManager.new(grid, units)
	var first_destination: Vector2i = HexGridLogic.neighbors(start)[0]
	var second_destination: Vector2i = HexGridLogic.neighbors(start)[1]
	var first_path := manager.preview_path(model.model_id, first_destination)
	assert(first_path.size() == 2)
	assert(manager.plan_move(model.model_id, first_destination))
	assert(manager.plan_move(model.model_id, second_destination))
	var retargeted_path := manager.preview_path(model.model_id, second_destination)
	assert(retargeted_path[0] == start)
	assert(retargeted_path[-1] == second_destination)
	assert(manager.preview_path(model.model_id, occupied_anchor).is_empty())
	var long_destination := Vector2i(start.x + 5, start.y)
	assert(manager.preview_path(model.model_id, long_destination).is_empty())
	assert(HexPathfinder.find_path(grid, start, long_destination, {}).size() == 6)
	assert(manager.confirm_unit("character"))
	assert(model.coordinates == second_destination)
	assert(units.get_model_at(second_destination) == model)
	assert(units.get_model_at(start) == null)
	assert(not manager.plan_move(model.model_id, first_destination))
	assert(not manager.confirm_unit("character"))
	print("Movement tests passed")
	quit()
