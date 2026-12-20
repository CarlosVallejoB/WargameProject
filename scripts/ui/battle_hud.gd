class_name BattleHUD
extends Control

## Presentación del despliegue y selección; no contiene reglas de juego.

signal deploy_unit_requested(unit_id: String)
signal confirm_movement_requested(unit_id: String)

var panel: PanelContainer
var phase_label: Label
var info_label: Label
var message_label: Label
var cards: HBoxContainer
var confirm_button: Button
var unit_manager: UnitManager
var phase: String = "deployment"
var selected_deploy_unit_id: String = ""
var selected_unit_id: String = ""
var active_model_id: String = ""
var active_model_steps: int = 0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel = PanelContainer.new()
	panel.anchor_left = 0.0
	panel.anchor_right = 1.0
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_top = -166.0
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.055, 0.075, 0.10, 1.0)
	panel_style.border_color = Color(0.22, 0.28, 0.34, 1.0)
	panel_style.border_width_top = 2
	panel.add_theme_stylebox_override("panel", panel_style)
	add_child(panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	panel.add_child(margin)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	margin.add_child(row)
	var labels := VBoxContainer.new()
	labels.custom_minimum_size.x = 280
	row.add_child(labels)
	phase_label = Label.new()
	phase_label.add_theme_font_size_override("font_size", 22)
	labels.add_child(phase_label)
	info_label = Label.new()
	info_label.text = "Selecciona una unidad para desplegar."
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	labels.add_child(info_label)
	message_label = Label.new()
	message_label.modulate = Color(1.0, 0.72, 0.45)
	labels.add_child(message_label)
	cards = HBoxContainer.new()
	cards.add_theme_constant_override("separation", 12)
	row.add_child(cards)
	confirm_button = Button.new()
	confirm_button.text = "CONFIRMAR MOVIMIENTO"
	confirm_button.custom_minimum_size = Vector2(220, 64)
	confirm_button.visible = false
	confirm_button.disabled = true
	confirm_button.pressed.connect(_on_confirm_pressed)
	row.add_child(confirm_button)


func configure(manager: UnitManager) -> void:
	unit_manager = manager
	refresh()


func set_phase(new_phase: String, new_selected_unit_id: String = "") -> void:
	phase = new_phase
	selected_unit_id = new_selected_unit_id
	refresh()


func set_message(message: String) -> void:
	message_label.text = message


func is_pointer_over_hud(screen_point: Vector2) -> bool:
	return panel != null and panel.get_global_rect().has_point(screen_point)


func refresh() -> void:
	if phase_label == null:
		return
	phase_label.text = "FASE: DESPLIEGUE" if phase == "deployment" else ("FASE: MOVIMIENTO" if phase == "movement" else "FASE: SELECCIÓN")
	for child in cards.get_children():
		cards.remove_child(child)
		child.queue_free()
	if phase == "movement":
		confirm_button.visible = true
		var selected_unit := unit_manager.get_unit(selected_unit_id) if unit_manager != null and not selected_unit_id.is_empty() else null
		confirm_button.disabled = selected_unit == null or selected_unit.movement_confirmed
		if selected_unit == null:
			info_label.text = "Selecciona una unidad y una miniatura."
			return
		info_label.text = "%s · %d miniaturas · MOV %d" % [selected_unit.display_name, selected_unit.model_count, selected_unit.movement]
		if not active_model_id.is_empty():
			info_label.text += " · Miniatura activa: %d/%d pasos" % [active_model_steps, selected_unit.movement]
		for model in selected_unit.models:
			var status_text := "movimiento planificado" if model.movement_status == "planned" else ("sin movimiento" if model.movement_status == "unchanged" else "pendiente")
			info_label.text += "\n%s: %s" % [model.model_id.get_slice("_", model.model_id.get_slice_count("_") - 1), status_text]
		return
	confirm_button.visible = false
	if phase != "deployment" or unit_manager == null:
		info_label.text = "Selecciona una unidad desplegada." if phase == "selection" else ""
		return
	info_label.text = "Selecciona una unidad para desplegar."
	for unit in unit_manager.units:
		var card := VBoxContainer.new()
		card.custom_minimum_size = Vector2(160, 138)
		card.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_theme_constant_override("separation", 4)
		cards.add_child(card)
		var portrait := TextureRect.new()
		portrait.custom_minimum_size = Vector2(56, 56)
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.texture = unit.texture
		var circular_material := ShaderMaterial.new()
		circular_material.shader = load("res://shaders/circular_image.gdshader")
		portrait.material = circular_material
		portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var portrait_back := PanelContainer.new()
		portrait_back.custom_minimum_size = Vector2(64, 64)
		portrait_back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var white_circle := StyleBoxFlat.new()
		white_circle.bg_color = Color.WHITE
		white_circle.set_corner_radius_all(32)
		portrait_back.add_theme_stylebox_override("panel", white_circle)
		portrait_back.add_child(portrait)
		card.add_child(portrait_back)
		var button := Button.new()
		button.custom_minimum_size = Vector2(160, 68)
		button.text = "%s\n%d miniatura%s\n%s" % [unit.display_name, unit.model_count, "s" if unit.model_count != 1 else "", "Desplegada" if unit.is_deployed else ("Seleccionada" if selected_deploy_unit_id == unit.unit_id else "Disponible")]
		button.disabled = unit.is_deployed
		button.pressed.connect(_on_unit_pressed.bind(unit.unit_id))
		card.add_child(button)


func _on_unit_pressed(unit_id: String) -> void:
	selected_deploy_unit_id = unit_id
	set_message("")
	refresh()
	deploy_unit_requested.emit(unit_id)


func _on_confirm_pressed() -> void:
	if not selected_unit_id.is_empty():
		confirm_movement_requested.emit(selected_unit_id)


func set_active_model(model_id: String, steps: int = 0) -> void:
	active_model_id = model_id
	active_model_steps = steps
	refresh()
