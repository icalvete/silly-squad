# Silly Squad

Juego táctico de escuadra estilo Commandos / Door Kickers, desarrollado en Godot 4.x.

## Concepto

- **Perspectiva:** Top-down 2D
- **Control:** Selección con ratón + órdenes con click derecho
- **Mecánica core:** Escuadra de 3-5 miembros navegando niveles con obstáculos
- **Objetivo:** Prototipo para explorar mecánicas de juegos tácticos

## Estado actual

| Feature | Estado |
|---------|--------|
| Selección individual y múltiple | ✅ |
| Movimiento con pathfinding | ✅ |
| Navegación por laberintos | ✅ |
| Debug HUD (F1/F2) | ✅ |
| 2 niveles de prueba | ✅ |
| Sistema de disparo | Pendiente |
| Enemigos con IA | Pendiente |

## Controles

| Acción | Input |
|--------|-------|
| Seleccionar | Click izquierdo |
| Selección múltiple | Arrastrar rectángulo |
| Mover | Click derecho |
| Debug panel | F1 |
| Ver nav mesh | F2 |
| Volver al menú | ESC |

## Requisitos

- Godot 4.5+

## Ejecutar

1. Clonar el repositorio
2. Abrir con Godot 4.5+
3. Ejecutar (F5)

## Desarrollo asistido por IA

Este proyecto está siendo desarrollado con la asistencia de [Claude Code](https://claude.com/claude-code), utilizando la configuración de [vscode-init](https://github.com/icalvete/vscode-init/blob/master/docs/claude-code.md).

La documentación del proyecto (ARQUITECTURA.md, BITACORA.md) se mantiene actualizada para permitir continuidad entre sesiones de desarrollo.

## Estructura del proyecto

```
silly-squad/
├── scripts/           # Código GDScript
├── scenes/
│   ├── levels/        # Niveles del juego
│   └── ui/            # Interfaces de usuario
├── resources/         # Resources (.tres)
├── ARQUITECTURA.md    # Documentación técnica
└── BITACORA.md        # Historial de desarrollo
```

## Licencia

MIT
