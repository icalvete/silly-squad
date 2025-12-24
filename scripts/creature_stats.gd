class_name CreatureStats
extends Resource

## Estadísticas base de cualquier criatura.
## Modders: crea archivos .tres basados en este recurso.

@export_group("Vitalidad")
@export var max_health: int = 100
@export var max_energy: int = 100

@export_group("Combate")
@export var attack: int = 10
@export var defense: int = 5

@export_group("Movimiento")
@export var move_speed: float = 150.0

# Futuras expansiones (comentadas para referencia):
# @export_group("Percepción")
# @export var perception_range: float = 200.0
# @export var perception_quality: float = 1.0

# @export_group("Agilidad")
# @export var dodge_chance: float = 0.1
# @export var action_speed: float = 1.0
