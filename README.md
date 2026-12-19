# Project Wargame

Base inicial de un videojuego táctico de estrategia por turnos para PC. El proyecto está preparado para Godot 4.6.3 y GDScript; esta etapa solo configura la estructura y una escena de inicio, sin mecánicas de juego.

## Requisitos

- Godot 4.6.3 (edición estándar, con soporte de GDScript).

## Abrir y ejecutar

1. Abra Godot 4.6.3 y seleccione **Importar**.
2. Elija este directorio o el archivo `project.godot`.
3. Abra el proyecto y pulse **F6** o **F5** para ejecutar la escena principal.

La escena inicial muestra un fondo neutro y el mensaje «Proyecto iniciado correctamente».

## Estructura

- `assets/`: imágenes, fuentes y audio.
- `scenes/`: escenas de presentación.
- `scripts/`: lógica organizada por responsabilidades.
- `resources/`: recursos de datos de juego cuando se definan.
- `data/`: datos auxiliares.
- `tests/`: espacio para validaciones futuras.
- `docs/`: documentación técnica y planificación.

## Documentación principal

- [GDD](docs/GDD.md): decisiones de diseño aprobadas, propuestas y pendientes.
- [Diseño técnico](docs/TECHNICAL_DESIGN.md): arquitectura y decisiones técnicas pendientes.
- [Roadmap](docs/ROADMAP.md): fases y estado de los sprints.
- [Tareas técnicas](docs/TASKS.md): seguimiento detallado de Sprint 0 y Sprint 1.
- [Changelog](docs/CHANGELOG.md): registro de cambios documentales y de preparación.

## Validación

La verificación headless debe ejecutarse desde esta carpeta con `godot --headless --path . --editor --quit` y `godot --headless --path . --quit`. Ambos comandos requieren que Godot esté disponible en `PATH`. En esta preparación no se encontró un ejecutable `godot` en `PATH`, por lo que queda pendiente ejecutarlos en un entorno con Godot 4.6.3 instalado.
