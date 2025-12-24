class_name Creature
extends CharacterBody2D

## Clase base para todas las criaturas vivas.
## Recibe órdenes desde controladores externos.
## Jugadores, enemigos, NPCs heredan de aquí.

signal health_changed(current: int, maximum: int)
signal energy_changed(current: int, maximum: int)
signal died(creature: Creature)
signal order_completed

enum State { IDLE, MOVING, DEAD }

@export var stats: CreatureStats

var current_health: int
var current_energy: int
var current_state: State = State.IDLE

var is_selected: bool = false

@onready var _selection_border: Line2D = $SelectionBorder
@onready var _nav_agent: NavigationAgent2D = $NavigationAgent2D


func _ready() -> void:
	_initialize_stats()
	_update_selection_visual()
	_setup_navigation()
	print("[Creature] Ready at position: ", global_position)


func _initialize_stats() -> void:
	if stats:
		current_health = stats.max_health
		current_energy = stats.max_energy
	else:
		current_health = 100
		current_energy = 100
		push_warning("Creature: No stats assigned")


func _setup_navigation() -> void:
	_nav_agent.velocity_computed.connect(_on_velocity_computed)
	_nav_agent.navigation_finished.connect(_on_navigation_finished)


func _physics_process(_delta: float) -> void:
	match current_state:
		State.IDLE:
			velocity = Vector2.ZERO
		State.MOVING:
			_process_movement()
		State.DEAD:
			velocity = Vector2.ZERO

	move_and_slide()


func _process_movement() -> void:
	if _nav_agent.is_navigation_finished():
		_arrive()
		return

	var next_pos := _nav_agent.get_next_path_position()
	var direction := global_position.direction_to(next_pos)
	velocity = direction * _get_move_speed()
	rotation = direction.angle()


func _arrive() -> void:
	current_state = State.IDLE
	velocity = Vector2.ZERO
	order_completed.emit()


# ========== ÓRDENES ==========

func order_move_to(target_pos: Vector2) -> void:
	if current_state == State.DEAD:
		return

	print("[Creature] Moving to: ", target_pos, " from: ", global_position)
	_nav_agent.target_position = target_pos
	current_state = State.MOVING

	# Debug: verificar si hay path válido
	await get_tree().physics_frame
	if _nav_agent.is_target_reachable():
		print("[Creature] Target is reachable, path points: ", _nav_agent.get_current_navigation_path().size())
	else:
		print("[Creature] WARNING: Target NOT reachable!")


func order_stop() -> void:
	if current_state == State.DEAD:
		return

	current_state = State.IDLE
	velocity = Vector2.ZERO


# ========== DAÑO Y MUERTE ==========

func take_damage(amount: int) -> void:
	if current_state == State.DEAD:
		return

	var actual_damage: int = max(1, amount - _get_defense())
	current_health = max(0, current_health - actual_damage)
	health_changed.emit(current_health, _get_max_health())

	if current_health <= 0:
		_die()


func _die() -> void:
	current_state = State.DEAD
	velocity = Vector2.ZERO
	died.emit(self)
	# No queue_free(): el cadáver permanece


func is_alive() -> bool:
	return current_state != State.DEAD


# ========== SELECCIÓN ==========

func select() -> void:
	is_selected = true
	_update_selection_visual()


func deselect() -> void:
	is_selected = false
	_update_selection_visual()


func _update_selection_visual() -> void:
	if _selection_border:
		_selection_border.visible = is_selected


# ========== GETTERS ==========

func _get_max_health() -> int:
	return stats.max_health if stats else 100

func _get_max_energy() -> int:
	return stats.max_energy if stats else 100

func _get_move_speed() -> float:
	return stats.move_speed if stats else 150.0

func _get_attack() -> int:
	return stats.attack if stats else 10

func _get_defense() -> int:
	return stats.defense if stats else 0


# ========== NAVIGATION CALLBACKS ==========

func _on_velocity_computed(safe_velocity: Vector2) -> void:
	velocity = safe_velocity


func _on_navigation_finished() -> void:
	if current_state == State.MOVING:
		_arrive()
