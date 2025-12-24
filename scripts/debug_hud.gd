class_name DebugHUD
extends CanvasLayer

## HUD de debug para desarrollo.
## Tecla F1 para mostrar/ocultar.
## Tecla F2 para toggle de malla de navegación.

@onready var panel: PanelContainer = $Panel
@onready var info_label: Label = $Panel/VBox/InfoLabel
@onready var nav_toggle: CheckButton = $Panel/VBox/NavToggle

var _show_nav_mesh: bool = false
var _nav_overlay: Node2D


func _ready() -> void:
	panel.visible = false
	nav_toggle.toggled.connect(_on_nav_toggle)
	_create_nav_overlay()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_F1:
			panel.visible = not panel.visible
		elif event.keycode == KEY_F2:
			_show_nav_mesh = not _show_nav_mesh
			nav_toggle.button_pressed = _show_nav_mesh
			_update_nav_debug()


func _process(_delta: float) -> void:
	if not panel.visible:
		return
	_update_info()


func _update_info() -> void:
	var fps := Engine.get_frames_per_second()
	var creatures := get_tree().get_nodes_in_group("creatures")
	var selected := creatures.filter(func(c: Creature) -> bool: return c.is_selected)

	var text := "=== DEBUG (F1 ocultar) ===\n"
	text += "FPS: %d\n" % fps
	text += "Criaturas: %d\n" % creatures.size()
	text += "Seleccionadas: %d\n" % selected.size()
	text += "\n[F2] Nav Mesh: %s" % ("ON" if _show_nav_mesh else "OFF")

	info_label.text = text


func _on_nav_toggle(pressed: bool) -> void:
	_show_nav_mesh = pressed
	_update_nav_debug()


func _update_nav_debug() -> void:
	if _nav_overlay:
		_nav_overlay.visible = _show_nav_mesh
		if _show_nav_mesh:
			_nav_overlay.queue_redraw()


func _create_nav_overlay() -> void:
	# Crear overlay como hijo del nivel (no del CanvasLayer)
	await get_tree().process_frame
	var level := get_parent()
	if not level:
		return

	_nav_overlay = Node2D.new()
	_nav_overlay.name = "NavMeshOverlay"
	_nav_overlay.z_index = 50
	_nav_overlay.visible = false
	level.add_child(_nav_overlay)

	# Conectar para dibujar
	_nav_overlay.draw.connect(_draw_nav_mesh.bind(_nav_overlay))


func _draw_nav_mesh(overlay: Node2D) -> void:
	var nav_region := get_tree().get_first_node_in_group("nav_regions") as NavigationRegion2D
	if not nav_region:
		# Buscar NavigationRegion2D manualmente
		nav_region = get_parent().get_node_or_null("NavigationRegion2D") as NavigationRegion2D

	if not nav_region or not nav_region.navigation_polygon:
		return

	var nav_poly := nav_region.navigation_polygon
	var polygon_count := nav_poly.get_polygon_count()

	# Dibujar cada polígono de navegación
	for i in polygon_count:
		var indices := nav_poly.get_polygon(i)
		if indices.size() < 3:
			continue

		var points: PackedVector2Array = []
		for idx in indices:
			points.append(nav_poly.get_vertices()[idx])

		# Rellenar polígono con color semi-transparente
		overlay.draw_colored_polygon(points, Color(0.2, 0.6, 1.0, 0.3))

		# Dibujar contorno
		points.append(points[0])  # Cerrar el polígono
		overlay.draw_polyline(points, Color(0.3, 0.8, 1.0, 0.8), 2.0)

	# Dibujar outlines (obstáculos)
	for i in nav_poly.get_outline_count():
		var outline := nav_poly.get_outline(i)
		if outline.size() < 3:
			continue
		var closed_outline := PackedVector2Array(outline)
		closed_outline.append(outline[0])
		overlay.draw_polyline(closed_outline, Color(1.0, 0.3, 0.3, 0.8), 2.0)
