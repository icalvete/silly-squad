# Bitácora del Proyecto: Tactical Squad

> Archivo de seguimiento para continuidad del desarrollo.
> **Última actualización:** 2025-12-24

---

## Resumen del Proyecto

**Tipo:** Juego táctico de escuadra (estilo Commandos/Door Kickers)
**Perspectiva:** Top-down 2D
**Control:** Órdenes con ratón (selección + click derecho)
**Motor:** Godot 4.x con GDScript
**Soporte mods:** Sí (stats en Resources externos)

### Concepto Core
- Escuadra de 3-5 miembros con especialidades
- Misiones tipo comando
- Composición de equipo personalizable por misión
- Pausa táctica configurable por dificultad

---

## Estado Actual

### Fase: PROTOTIPO - Navegación ✅

| Componente | Estado | Notas |
|------------|--------|-------|
| Clase base Creature | ✅ Funciona | Máquina de estados (IDLE, MOVING, DEAD) |
| CreatureStats Resource | ✅ Funciona | Stats externos para mods |
| GameController | ✅ Funciona | Selección y órdenes |
| Selección click | ✅ Funciona | Borde verde en criatura seleccionada |
| Selección rectángulo | ✅ Funciona | Arrastrar para selección múltiple |
| Movimiento | ✅ Funciona | Click derecho mueve todas las seleccionadas |
| Menú de prueba | ✅ Funciona | Slider 1-5 criaturas, ESC vuelve al menú |
| Pathfinding | ✅ Funciona | NavigationAgent2D (avoidance desactivado) |
| Niveles | ✅ Funciona | 2 niveles: simple y laberinto complejo |
| Debug HUD | ✅ Funciona | F1 panel, F2 visualiza nav mesh |

### Pendiente (decidir contigo)
- [ ] Sistema de disparo
- [ ] Enemigos con IA
- [ ] Sistema de daño
- [ ] Muerte y cadáveres visibles

---

## Arquitectura Actual

```
mi-juego/
├── project.godot
├── BITACORA.md              # Este archivo
├── CLAUDE.md
│
├── scripts/
│   ├── creature.gd          # Clase base para toda criatura viva
│   ├── creature_stats.gd    # Resource con stats (modeable)
│   ├── game_controller.gd   # Selección + órdenes
│   ├── game_config.gd       # Autoload de configuración
│   ├── game_level.gd        # Control del nivel
│   └── main_menu.gd         # Menú principal
│
├── scenes/
│   ├── main_menu.tscn       # Menú de configuración
│   ├── levels/
│   │   ├── level_pathfinding.tscn  # Nivel 1: 3 muros
│   │   └── level_maze.tscn         # Nivel 2: Laberinto
│   ├── ui/
│   │   └── debug_hud.tscn   # HUD de debug (F1/F2)
│   ├── game_level.tscn      # Nivel legacy
│   ├── main.tscn            # Escena legacy
│   └── creature.tscn        # Escena base (con NavigationAgent2D)
│
└── resources/
    └── test_creature.tres   # Stats de prueba
```

---

## Controles Actuales

| Acción | Input |
|--------|-------|
| Seleccionar una | Click izquierdo en criatura |
| Seleccionar varias | Arrastrar rectángulo con click izquierdo |
| Deseleccionar | Click izquierdo en vacío |
| Mover | Click derecho (todas las seleccionadas) |
| Volver al menú | ESC |
| Debug panel | F1 |
| Ver nav mesh | F2 |

---

## Decisiones de Diseño Tomadas

### 1. Clase base única: Creature
- **Por qué:** Jugadores y enemigos comparten comportamiento base
- **Beneficio:** Un solo lugar para mantener lógica común
- **Extensión:** Crear clases hijas para comportamientos específicos

### 2. Stats en Resources (.tres)
- **Por qué:** Soporte para mods
- **Beneficio:** Modders crean archivos .tres sin tocar código
- **Ubicación:** `/resources/`

### 3. Control por órdenes externas
- **Por qué:** Creature no sabe de dónde vienen las órdenes
- **Beneficio:** Mismo Creature sirve para jugador (clicks) y enemigos (IA)
- **Patrón:** GameController → order_move_to() → Creature

### 4. Cadáveres permanentes
- **Por qué:** Ocupan espacio, son obstáculo táctico
- **Implementación:** Estado DEAD, no queue_free()

### 5. Selección visual con borde
- **Por qué:** Más sutil que cambiar color del sprite
- **Implementación:** Line2D "SelectionBorder" en creature.tscn

### 6. Selección múltiple con rectángulo
- **Por qué:** Estándar en RTS
- **Implementación:** Arrastrar dibuja rectángulo verde semitransparente

---

## Stats de Creature (CreatureStats)

```gdscript
# Vitalidad
max_health: int = 100
max_energy: int = 100

# Combate
attack: int = 10
defense: int = 5

# Movimiento
move_speed: float = 150.0

# Futuro (comentado):
# perception_range, perception_quality
# dodge_chance, action_speed
```

---

## Signals de Creature

```gdscript
health_changed(current: int, maximum: int)
energy_changed(current: int, maximum: int)
died(creature: Creature)
order_completed
```

---

## Grupos

| Grupo | Uso |
|-------|-----|
| `creatures` | Todas las criaturas (para selección por rectángulo) |

---

## Historial de Sesiones

### 2025-12-23 - Sesión 1 (Reinicio)

**Contexto:** Se había creado código demasiado rápido sin participación del usuario. Reinicio desde cero.

**Decisiones tomadas con el usuario:**
1. Clase base única `Creature` para todas las criaturas
2. Stats en Resources para soporte de mods
3. Propiedades iniciales: salud, energía, ataque, defensa, velocidad
4. Control por órdenes (no WASD)
5. Controlador central para input
6. Cadáveres permanentes (no desaparecen)

**Problemas resueltos:**
- `_unhandled_input` no funcionaba → cambiado a `_input`
- ColorRect capturaba clicks → añadido `mouse_filter = 2`
- Warning de Variant en `max()` → tipo explícito `var actual_damage: int`
- Parámetro `position` ocultaba propiedad → renombrado a `target_pos`

**Funcionalidades implementadas:**
- ✅ Selección con click (borde verde)
- ✅ Selección múltiple con rectángulo
- ✅ Movimiento con click derecho
- ✅ 3 criaturas en escena de prueba

**Próximo paso:** Pathfinding, disparo, o enemigos (a decidir)

### 2025-12-23 - Sesión 2 (Menú, Pathfinding y Obstáculos)

**Funcionalidades implementadas:**
- ✅ Menú de configuración (main_menu.tscn)
  - Slider para elegir 1-5 criaturas
  - Botón Start inicia el juego
- ✅ GameConfig autoload para pasar datos entre escenas
- ✅ game_level.tscn con spawn dinámico de criaturas
- ✅ ESC vuelve al menú desde el juego
- ✅ Pathfinding con NavigationAgent2D
  - NavigationRegion2D en el nivel
  - Evasión automática entre criaturas
  - Rutas calculadas dinámicamente
- ✅ Obstáculos de prueba
  - 3 obstáculos (2 cuadrados, 1 muro horizontal)
  - NavigationObstacle2D para evasión dinámica
  - Huecos en NavigationPolygon para rutas

### 2025-12-24 - Sesión 3 (Debug HUD, Niveles, Fix Godot 4.5)

**Problemas resueltos:**
- Crash por `make_polygons_from_outlines()` deprecado en Godot 4.5
  - Solución: Usar nuevo API `NavigationServer2D.parse_source_geometry_data()` + `bake_from_source_geometry_data()`
- Movimiento orbital/vibrante cerca de obstáculos
  - Causa: `avoidance_enabled` con obstáculos rectangulares
  - Solución: Desactivar avoidance, simplificar `_process_movement()`
- `NavigationServer2D.set_debug_enabled()` no funciona en runtime
  - Solución: Overlay personalizado que dibuja los polígonos manualmente

**Funcionalidades implementadas:**
- ✅ Debug HUD (debug_hud.gd / debug_hud.tscn)
  - F1: Mostrar/ocultar panel con FPS, criaturas, seleccionadas
  - F2: Visualizar malla de navegación (overlay azul/rojo)
- ✅ Nivel 1: Pathfinding simple (level_pathfinding.tscn)
  - 3 muros verticales con patrón zig-zag
  - 7 polígonos de navegación
- ✅ Nivel 2: Laberinto complejo (level_maze.tscn)
  - 17 segmentos de muro en 7 columnas
  - 52 polígonos de navegación
  - Muros visibles con ColorRect
- ✅ Selector de niveles en menú principal

---

## Cómo Continuar

1. **Leer este archivo** para contexto
2. **Abrir Godot** e importar proyecto
3. **Ejecutar (F5)** para probar
4. **Decidir** siguiente funcionalidad a implementar
5. **Actualizar** este archivo al terminar
