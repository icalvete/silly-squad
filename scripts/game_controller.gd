class_name GameController
extends Node2D

## Controlador central de input.
## Selección con click o arrastrando rectángulo.
## Órdenes con click derecho.

var selected_creatures: Array[Creature] = []

# Estado de selección por rectángulo
var _is_dragging: bool = false
var _drag_start: Vector2 = Vector2.ZERO
var _drag_end: Vector2 = Vector2.ZERO

# Colores
const SELECTION_RECT_FILL := Color(0.2, 0.8, 0.4, 0.15)
const SELECTION_RECT_BORDER := Color(0.2, 1.0, 0.4, 0.8)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		_handle_mouse_button(event)
	elif event is InputEventMouseMotion and _is_dragging:
		_handle_mouse_motion(event)


func _handle_mouse_button(event: InputEventMouseButton) -> void:
	var world_pos := get_global_mouse_position()

	if event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_start_selection(world_pos)
		else:
			_end_selection(world_pos)

	elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		_handle_right_click(world_pos)


func _handle_mouse_motion(_event: InputEventMouseMotion) -> void:
	_drag_end = get_global_mouse_position()
	queue_redraw()


func _start_selection(world_pos: Vector2) -> void:
	_is_dragging = true
	_drag_start = world_pos
	_drag_end = world_pos
	queue_redraw()


func _end_selection(world_pos: Vector2) -> void:
	_drag_end = world_pos

	var rect := _get_selection_rect()

	# Si el rectángulo es muy pequeño, es un click simple
	if rect.size.length() < 5:
		_handle_click_selection(world_pos)
	else:
		_handle_rect_selection(rect)

	_is_dragging = false
	queue_redraw()


func _handle_click_selection(world_pos: Vector2) -> void:
	var creature := _get_creature_at(world_pos)

	if creature:
		_clear_selection()
		_add_to_selection(creature)
	else:
		_clear_selection()


func _handle_rect_selection(rect: Rect2) -> void:
	_clear_selection()

	# Buscar todas las criaturas dentro del rectángulo
	var creatures := get_tree().get_nodes_in_group("creatures")
	for node in creatures:
		if node is Creature and rect.has_point(node.global_position):
			_add_to_selection(node)


func _handle_right_click(world_pos: Vector2) -> void:
	if selected_creatures.is_empty():
		return

	# Ordenar a todas las criaturas seleccionadas
	for creature in selected_creatures:
		if creature.is_alive():
			creature.order_move_to(world_pos)


func _add_to_selection(creature: Creature) -> void:
	if creature not in selected_creatures:
		selected_creatures.append(creature)
		creature.select()


func _clear_selection() -> void:
	for creature in selected_creatures:
		if is_instance_valid(creature):
			creature.deselect()
	selected_creatures.clear()


func _get_selection_rect() -> Rect2:
	var top_left := Vector2(
		min(_drag_start.x, _drag_end.x),
		min(_drag_start.y, _drag_end.y)
	)
	var size := Vector2(
		abs(_drag_end.x - _drag_start.x),
		abs(_drag_end.y - _drag_start.y)
	)
	return Rect2(top_left, size)


func _get_creature_at(world_pos: Vector2) -> Creature:
	var space := get_viewport().world_2d.direct_space_state
	var query := PhysicsPointQueryParameters2D.new()
	query.position = world_pos
	query.collide_with_bodies = true
	query.collision_mask = 0xFFFFFFFF

	var results := space.intersect_point(query, 10)

	for result in results:
		if result.collider is Creature:
			return result.collider

	return null


func _draw() -> void:
	if _is_dragging:
		var rect := _get_selection_rect()
		var local_rect := Rect2(rect.position - global_position, rect.size)

		# Fondo semitransparente
		draw_rect(local_rect, SELECTION_RECT_FILL)

		# Borde
		draw_rect(local_rect, SELECTION_RECT_BORDER, false, 2.0)
