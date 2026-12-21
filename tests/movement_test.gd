extends SceneTree

## Pruebas de movimiento acumulado y traslación rígida de formaciones.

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
	var character_start: Vector2i = grid.cells[0]
	var squad_start: Vector2i = grid.cells[112]
	assert(units.deploy("character", character_start, grid))
	assert(units.deploy("squad", squad_start, grid))
	var movement := MovementManager.new(grid, units)

	var first_anchor := character_start + Vector2i(2, 0)
	assert(movement.preview_move("character", first_anchor))
	assert(movement.preview_steps == 2)
	assert(movement.preview_positions[0] == first_anchor)
	assert(movement.apply_partial_move("character", first_anchor))
	assert(movement.get_movement_spent("character") == 2)
	var second_anchor := character.models[0].coordinates + Vector2i(4, 0)
	assert(movement.preview_move("character", second_anchor))
	assert(movement.preview_steps == 2)
	assert(not movement.preview_reaches_cursor)
	assert(movement.apply_partial_move("character", second_anchor))
	assert(movement.get_movement_spent("character") == 4)
	assert(movement.get_movement_remaining("character") == 0)
	assert(movement.get_confirmed_path("character").size() == 5)
	assert(movement.confirm_unit("character"))
	assert(not movement.apply_partial_move("character", character.models[0].coordinates + Vector2i(1, 0)))

	var original_anchor: Vector2i = squad.models[0].coordinates
	var offsets: Array[Vector2i] = []
	for model in squad.models:
		offsets.append(model.coordinates - original_anchor)
	var far_cursor := original_anchor + Vector2i(8, 0)
	assert(movement.preview_move("squad", far_cursor))
	assert(movement.preview_steps <= squad.movement)
	assert(not movement.preview_reaches_cursor)
	for index in range(squad.models.size()):
		assert(movement.preview_positions[index] - movement.preview_positions[0] == offsets[index])
	assert(movement.apply_partial_move("squad", far_cursor))
	assert(movement.get_movement_spent("squad") <= squad.movement)
	var destinations: Dictionary = {}
	for model in squad.models:
		assert(not destinations.has(model.coordinates))
		destinations[model.coordinates] = true
	assert(movement.confirm_unit("squad"))
	assert(not movement.apply_partial_move("squad", squad.models[0].coordinates))

	var blocked_units := UnitManager.new(DeploymentManager.new())
	var blocked_squad := UnitData.new(UnitDefinition.new("blocked_squad", "Escuadra", null, 3, 4))
	assert(blocked_units.register_unit(blocked_squad))
	assert(blocked_units.deploy("blocked_squad", squad_start, grid))
	var blocked_movement := MovementManager.new(grid, blocked_units)
	var block_cells: Dictionary = {}
	var starting_cells: Dictionary = {}
	for model in blocked_squad.models:
		starting_cells[model.coordinates] = true
	var block_relative: Array[Vector2i] = []
	var block_anchor: Vector2i = blocked_squad.models[0].coordinates
	for model in blocked_squad.models:
		block_relative.append(model.coordinates - block_anchor)
	for neighbor in HexGridLogic.neighbors(block_anchor):
		for offset in block_relative:
			var candidate_cell: Vector2i = neighbor + offset
			if grid.contains(candidate_cell) and not starting_cells.has(candidate_cell):
				block_cells[candidate_cell] = true
				break
	blocked_movement.set_blocked_cells(block_cells)
	assert(blocked_movement.preview_move("blocked_squad", block_anchor + Vector2i(2, 0)))
	assert(blocked_movement.preview_steps == 0)
	assert(blocked_movement.preview_positions == [blocked_squad.models[0].coordinates, blocked_squad.models[1].coordinates, blocked_squad.models[2].coordinates])
	var idle_units := UnitManager.new(DeploymentManager.new())
	var idle_character := UnitData.new(UnitDefinition.new("idle", "Personaje", null, 1, 4))
	assert(idle_units.register_unit(idle_character))
	assert(idle_units.deploy("idle", character_start, grid))
	var idle_movement := MovementManager.new(grid, idle_units)
	assert(idle_movement.confirm_unit("idle"))
	assert(idle_character.movement_confirmed)
	print("Formation movement tests passed")
	quit()
