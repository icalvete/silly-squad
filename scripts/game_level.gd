class_name GameLevel
extends Node2D

## Nivel de juego. Genera criaturas según configuración.

const CREATURE_SCENE := preload("res://scenes/creature.tscn")
const CREATURE_STATS := preload("res://resources/test_creature.tres")

@onready var game_controller: GameController = $GameController


func _ready() -> void:
	_bake_navigation()
	var count := GameConfig.creature_count if GameConfig else 3
	_spawn_creatures(count)


func _bake_navigation() -> void:
	var nav_region := get_node_or_null("NavigationRegion2D") as NavigationRegion2D
	if nav_region and nav_region.navigation_polygon:
		print("[Level] Baking navigation...")
		# Usar nuevo API de Godot 4.5 para bakear navegación
		var source_geometry := NavigationMeshSourceGeometryData2D.new()
		NavigationServer2D.parse_source_geometry_data(
			nav_region.navigation_polygon,
			source_geometry,
			nav_region
		)
		NavigationServer2D.bake_from_source_geometry_data(
			nav_region.navigation_polygon,
			source_geometry
		)
		print("[Level] Navigation baked. Polygons: ", nav_region.navigation_polygon.get_polygon_count())
	else:
		print("[Level] WARNING: No NavigationRegion2D found!")


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")


func _spawn_creatures(count: int) -> void:
	var start_pos := Vector2(400, 350)
	var spacing := 60.0

	for i in count:
		var creature: Creature = CREATURE_SCENE.instantiate()
		creature.stats = CREATURE_STATS

		# Posicionar en formación
		var offset := Vector2(
			(i % 3) * spacing,
			(i / 3) * spacing
		)
		creature.position = start_pos + offset

		add_child(creature)
