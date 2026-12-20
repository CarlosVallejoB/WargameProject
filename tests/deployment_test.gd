extends SceneTree

## Pruebas de validación de despliegue aisladas de la interfaz.

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var grid := HexGrid.new()
	var token_view := ModelTokenView.new()
	assert(token_view.get_node_or_null("Sprite2D") is Sprite2D)
	var token_data := ModelData.new("token_test", "character", Vector2i.ZERO)
	token_view.setup(token_data, load("res://assets/images/units/character/marneus_calgar.jpg"), 20.0, false)
	assert(token_view.sprite.texture != null)
	token_view.free()
	grid.generate(30, 22)
	assert(grid.get_cell_count() == 660)
	var deployer := DeploymentManager.new()
	var manager := UnitManager.new(deployer)
	var character := UnitData.new(UnitDefinition.new("character", "Personaje", null, 1, 4))
	var squad := UnitData.new(UnitDefinition.new("squad", "Escuadra", null, 3, 4))
	assert(manager.register_unit(character))
	assert(manager.register_unit(squad))
	var anchor: Vector2i = grid.cells[300]
	var plan := deployer.plan_deployment(squad, anchor, grid, manager.occupied_cells)
	assert(plan.size() == 3)
	assert(deployer.plan_deployment(squad, anchor, grid, manager.occupied_cells) == plan)
	assert(manager.deploy("squad", anchor, grid))
	assert(manager.get_all_models().size() == 3)
	assert(not manager.deploy("squad", anchor, grid))
	assert(not manager.deploy("character", anchor, grid))
	assert(manager.get_all_models().size() == 3)
	var edge: Vector2i = grid.cells[0]
	var blocked := {}
	blocked[edge] = manager.get_all_models()[0]
	for neighbor in HexGridLogic.neighbors(edge):
		if grid.contains(neighbor):
			blocked[neighbor] = manager.get_all_models()[0]
	var failed_plan := deployer.plan_deployment(UnitData.new(UnitDefinition.new("blocked", "Bloqueada", null, 3, 4)), edge, grid, blocked)
	assert(failed_plan.is_empty())
	assert(manager.get_all_models().size() == 3)
	var outside_plan := deployer.plan_deployment(character, Vector2i(999, 999), grid, manager.occupied_cells)
	assert(outside_plan.is_empty())
	var main_scene: Variant = load("res://scenes/main/main.tscn").instantiate()
	root.add_child(main_scene)
	await process_frame
	var hover_cells: Array[Vector2i] = main_scene._single_cell_array(Vector2i(1, 1))
	main_scene.board_view.set_deployment_preview(hover_cells, false)
	assert(main_scene.board_view.preview_cells == hover_cells)
	main_scene.queue_free()
	print("Deployment tests passed")
	quit()
