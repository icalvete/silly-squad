# Arquitectura del Proyecto: Tactical Squad

> Documento de referencia técnica para desarrolladores y modders.

---

## Estructura de Archivos

```
mi-juego/
├── project.godot              # Configuración del proyecto Godot
├── BITACORA.md                # Seguimiento del desarrollo
├── ARQUITECTURA.md            # Este archivo
├── CLAUDE.md                  # Instrucciones para asistente IA
│
├── scripts/                   # Código GDScript
│   ├── creature.gd            # Clase base para criaturas
│   ├── creature_stats.gd      # Resource de estadísticas
│   ├── game_controller.gd     # Control de input y selección
│   ├── game_config.gd         # Autoload de configuración global
│   ├── game_level.gd          # Control del nivel de juego
│   ├── main_menu.gd           # Menú de configuración
│   └── debug_hud.gd           # HUD de debug (F1/F2)
│
├── scenes/                    # Escenas de Godot (.tscn)
│   ├── main_menu.tscn         # Menú principal
│   ├── levels/
│   │   ├── level_pathfinding.tscn  # Nivel 1: 3 muros simples
│   │   └── level_maze.tscn         # Nivel 2: Laberinto complejo
│   ├── ui/
│   │   └── debug_hud.tscn     # HUD de debug
│   ├── game_level.tscn        # Nivel de juego legacy
│   ├── main.tscn              # Escena de prueba legacy
│   └── creature.tscn          # Escena base de criatura
│
├── resources/                 # Resources de datos (.tres)
│   └── test_creature.tres     # Stats de prueba
│
└── assets/                    # Arte, sonido, fuentes (futuro)
    ├── sprites/
    ├── audio/
    └── fonts/
```

---

## Diagrama de Clases

```
┌─────────────────────────────────────────────────────────────┐
│                        RESOURCES                             │
├─────────────────────────────────────────────────────────────┤
│  CreatureStats (Resource)                                    │
│  ├── max_health: int                                         │
│  ├── max_energy: int                                         │
│  ├── attack: int                                             │
│  ├── defense: int                                            │
│  └── move_speed: float                                       │
└─────────────────────────────────────────────────────────────┘
                              │
                              │ @export var stats
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                     Creature (CharacterBody2D)               │
├─────────────────────────────────────────────────────────────┤
│  Estados: IDLE, MOVING, DEAD                                 │
│                                                              │
│  Propiedades:                                                │
│  ├── stats: CreatureStats                                    │
│  ├── current_health: int                                     │
│  ├── current_energy: int                                     │
│  ├── current_state: State                                    │
│  └── is_selected: bool                                       │
│                                                              │
│  Órdenes (entrada):                                          │
│  ├── order_move_to(target_pos: Vector2)                      │
│  ├── order_stop()                                            │
│  ├── select()                                                │
│  └── deselect()                                              │
│                                                              │
│  Signals (salida):                                           │
│  ├── health_changed(current, maximum)                        │
│  ├── energy_changed(current, maximum)                        │
│  ├── died(creature)                                          │
│  └── order_completed                                         │
└─────────────────────────────────────────────────────────────┘
                              ▲
                              │ envía órdenes
                              │
┌─────────────────────────────────────────────────────────────┐
│                   GameController (Node2D)                    │
├─────────────────────────────────────────────────────────────┤
│  Responsabilidades:                                          │
│  ├── Detectar clicks del ratón                               │
│  ├── Selección individual (click)                            │
│  ├── Selección múltiple (rectángulo)                         │
│  ├── Enviar órdenes a criaturas seleccionadas                │
│  └── Dibujar rectángulo de selección                         │
│                                                              │
│  Propiedades:                                                │
│  ├── selected_creatures: Array[Creature]                     │
│  ├── _is_dragging: bool                                      │
│  ├── _drag_start: Vector2                                    │
│  └── _drag_end: Vector2                                      │
└─────────────────────────────────────────────────────────────┘
```

---

## Flujo de Datos

### Selección de Criaturas

```
Usuario                GameController              Creature
   │                        │                          │
   │──Click izquierdo──────▶│                          │
   │                        │──_get_creature_at()─────▶│
   │                        │◀─────────────────────────│
   │                        │                          │
   │                        │──select()───────────────▶│
   │                        │                          │──_update_selection_visual()
   │                        │                          │
```

### Orden de Movimiento

```
Usuario                GameController              Creature
   │                        │                          │
   │──Click derecho────────▶│                          │
   │                        │                          │
   │                        │──order_move_to(pos)─────▶│
   │                        │                          │──current_state = MOVING
   │                        │                          │
   │                        │                          │──_physics_process()
   │                        │                          │   └── _process_movement()
   │                        │                          │
   │                        │◀───order_completed───────│
   │                        │                          │──current_state = IDLE
```

---

## Escena: creature.tscn

```
Creature (CharacterBody2D)
├── Sprite2D                    # Visual de la criatura
├── SelectionBorder (Line2D)    # Borde de selección (visible=false por defecto)
├── CollisionShape2D            # Colisión física (CircleShape2D, radio=16)
├── DirectionIndicator (Line2D) # Indica dirección de movimiento
└── NavigationAgent2D           # Pathfinding y evasión entre criaturas
```

### Grupos
- `creatures` - Para búsqueda en selección por rectángulo

### Collision Layers
- Layer 1: `player` - Criaturas del jugador

---

## Escena: game_level.tscn

```
GameLevel (Node2D)
├── NavigationRegion2D          # Región navegable para pathfinding
├── Floor (ColorRect)           # Fondo visual (mouse_filter=IGNORE)
├── GameController (Node2D)     # Controlador de input
├── Camera2D                    # Cámara del juego
├── UI (CanvasLayer)
│   ├── Instructions (Label)    # Texto de ayuda
│   └── BackLabel (Label)       # Indicador ESC
└── [Creatures]                 # Spawneadas dinámicamente según GameConfig
```

## Escena: main_menu.tscn

```
MainMenu (Control)
├── VBox (VBoxContainer)
│   ├── Title (Label)
│   ├── SliderContainer (HBoxContainer)
│   │   ├── SliderLabel (Label)
│   │   ├── CreatureSlider (HSlider) # 1-5 criaturas
│   │   └── ValueLabel (Label)
│   └── StartButton (Button)
```

---

## Máquina de Estados: Creature

```
         ┌──────────────────────────────────────┐
         │                                      │
         ▼                                      │
    ┌─────────┐    order_move_to()    ┌─────────────┐
    │  IDLE   │──────────────────────▶│   MOVING    │
    └─────────┘                       └─────────────┘
         │                                   │
         │                                   │ llega a destino
         │                                   │
         │ take_damage()                     ▼
         │ (health <= 0)              ┌─────────────┐
         │                            │   (vuelve   │
         │                            │   a IDLE)   │
         │                            └─────────────┘
         │
         ▼
    ┌─────────┐
    │  DEAD   │◀──── take_damage() desde cualquier estado
    └─────────┘      (cuando health <= 0)
         │
         │ No se elimina (queue_free)
         │ El cadáver permanece como obstáculo
         ▼
```

---

## Sistema de Stats (Resources)

### CreatureStats

```gdscript
class_name CreatureStats
extends Resource

# Vitalidad
@export var max_health: int = 100
@export var max_energy: int = 100

# Combate
@export var attack: int = 10
@export var defense: int = 5

# Movimiento
@export var move_speed: float = 150.0
```

### Uso

1. Crear archivo `.tres` en `/resources/`
2. En Godot: Click derecho → New Resource → CreatureStats
3. Configurar valores en el Inspector
4. Asignar a propiedad `stats` de la criatura

### Para Modders

Los modders pueden crear nuevos archivos `.tres` sin modificar código:

```
resources/
├── player_soldier.tres
├── player_sniper.tres
├── enemy_grunt.tres
└── enemy_boss.tres
```

---

## Layers de Colisión

| Layer | Nombre | Uso |
|-------|--------|-----|
| 1 | player | Criaturas del jugador |
| 2 | enemy | Enemigos (futuro) |
| 3 | projectile | Proyectiles (futuro) |
| 4 | obstacle | Obstáculos/paredes (futuro) |

---

## Signals

### Creature

| Signal | Parámetros | Cuándo se emite |
|--------|------------|-----------------|
| `health_changed` | current: int, maximum: int | Al recibir daño |
| `energy_changed` | current: int, maximum: int | Al gastar energía |
| `died` | creature: Creature | Cuando health llega a 0 |
| `order_completed` | - | Al completar una orden |

---

## Patrones de Diseño

### 1. Command Pattern (Órdenes)
Las criaturas reciben órdenes como métodos (`order_move_to`, `order_stop`), no procesan input directamente. Esto permite:
- Misma criatura controlada por jugador o IA
- Cola de órdenes (futuro)
- Replay/undo (futuro)

### 2. Component Pattern (Stats)
Los stats están en un Resource separado, no hardcodeados:
- Fácil balanceo sin tocar código
- Soporte para mods
- Reutilización entre criaturas

### 3. State Machine
La criatura usa estados explícitos (IDLE, MOVING, DEAD):
- Comportamiento predecible
- Fácil depuración
- Extensible (añadir ATTACKING, COVERING, etc.)

---

## Extensibilidad

### Añadir nuevo tipo de criatura

1. Crear nuevo `.tres` con stats personalizados
2. (Opcional) Crear clase hija de Creature para comportamiento especial
3. Instanciar `creature.tscn` y asignar stats

### Añadir nuevo stat

1. Añadir `@export var` en `creature_stats.gd`
2. Añadir getter en `creature.gd`
3. Usar el getter donde se necesite

### Añadir nuevo estado

1. Añadir valor al `enum State` en `creature.gd`
2. Añadir case en `match current_state` de `_physics_process`
3. Crear función `_process_nuevo_estado()`

---

## Sistema de Navegación (Pathfinding)

### Componentes

1. **NavigationRegion2D** (en game_level.tscn)
   - Define el área navegable del nivel
   - Polígono que cubre el área de juego (con margen de 20px)

2. **NavigationAgent2D** (en creature.tscn)
   - Calcula rutas hacia el destino
   - Evasión automática entre criaturas (avoidance_enabled=true)
   - Radio de evasión: 20px

### Flujo de Navegación

```
order_move_to(pos)
       │
       ▼
NavigationAgent2D.target_position = pos
       │
       ▼
_physics_process() → _process_movement()
       │
       ▼
NavigationAgent2D.get_next_path_position()
       │
       ▼
Calcular dirección y velocidad
       │
       ▼
NavigationAgent2D.set_velocity() [si avoidance activo]
       │
       ▼
_on_velocity_computed() → velocity = safe_velocity
       │
       ▼
move_and_slide()
```

### Configuración del NavigationAgent2D

```
path_desired_distance = 8.0   # Distancia para cambiar de waypoint
target_desired_distance = 8.0 # Distancia para considerar llegada
avoidance_enabled = false     # Desactivado (causaba órbitas extrañas)
```

### Baking de Navegación (Godot 4.5)

El método `make_polygons_from_outlines()` está deprecado en Godot 4.5.
Usamos el nuevo API:

```gdscript
func _bake_navigation() -> void:
    var nav_region := get_node_or_null("NavigationRegion2D") as NavigationRegion2D
    if nav_region and nav_region.navigation_polygon:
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
```

---

## Sistema de Debug (DebugHUD)

### Controles

| Tecla | Acción |
|-------|--------|
| F1 | Mostrar/ocultar panel de debug |
| F2 | Visualizar malla de navegación |

### Visualización de Nav Mesh

`NavigationServer2D.set_debug_enabled()` solo funciona en el editor.
Para runtime, dibujamos un overlay personalizado:

- **Azul semi-transparente:** Polígonos navegables
- **Líneas azules:** Contornos de polígonos
- **Líneas rojas:** Outlines (obstáculos)

---

## Niveles

### Nivel 1: Pathfinding (level_pathfinding.tscn)
- 3 muros verticales simples
- Patrón zig-zag básico
- 7 polígonos de navegación

### Nivel 2: Laberinto (level_maze.tscn)
- 17 segmentos de muro
- 7 columnas con huecos alternados
- 52 polígonos de navegación
- Requiere navegación compleja

---

## Próximas Extensiones Planeadas

| Sistema | Archivos a crear/modificar |
|---------|---------------------------|
| Obstáculos | Añadir StaticBody2D con NavigationObstacle2D |
| Disparo | bullet.gd, bullet.tscn |
| Enemigos | ai_controller.gd |
| Daño visual | Modificar creature.gd |
| UI de salud | health_bar.tscn |
