# Roadmap general

## Objetivo general

Desarrollar progresivamente un videojuego táctico por turnos inspirado en wargames de miniaturas, validando primero una partida local completa y avanzando hacia partidas online entre dos jugadores. El contenido y las reglas deben seguir las decisiones registradas en [GDD.md](GDD.md).

## Fases de desarrollo

1. Preparar la base técnica y normalizar documentación.
2. Construir el tablero y validar la representación de hexágonos y miniaturas.
3. Implementar y validar movimiento, formaciones, terreno y visibilidad según el GDD.
4. Implementar combate, heridas, bajas, turnos y fases conforme al GDD.
5. Completar misiones, puntuación y una partida local de principio a fin.
6. Diseñar e implementar multijugador online tras validar los sistemas fundamentales.

La duración de los sprints no está definida en la documentación de diseño. No se asignan fechas ni estimaciones aquí.

## Sprints

Los estados indican el avance documental/técnico conocido en esta revisión; «En validación» no equivale a completado.

| Sprint | Objetivo | Principales resultados esperados | Estado actual |
|---|---|---|---|
| 0 — Preparación del proyecto | Establecer una base ordenada para el desarrollo. | Estructura inicial, proyecto Godot y escena de arranque, reglas de Git documentadas y documentación normalizada. | En validación |
| 1 — Tablero hexagonal | Prototipar el tablero hexagonal como base espacial. | Representación de coordenadas, generación del tablero, visualización, selección de casillas y cálculo de distancias. | En validación |
| 2 — Representación de unidades y miniaturas | Prototipar despliegue y selección de unidades con recursos temporales. | HUD de despliegue, validación de posiciones, fichas individuales y selección por unidad. | En validación |
| 3 — Movimiento | Prototipar movimiento individual con rutas y confirmación por unidad. | Fichas MOV provisionales, búsqueda BFS, destinos provisionales, visualización de rutas y confirmación atómica. | En validación |
| 4 — Formación, terreno y línea de visión | Probar las relaciones espaciales que condicionan despliegue y ataques. | Representación de formaciones y terreno; consultas de ocupación y línea de visión conforme al GDD. | Pendiente |
| 5 — Sistema de combate | Implementar la resolución lógica de ataques definida por el GDD. | Resolución separada de presentación para impacto, herida y salvación; resultados consultables. | Pendiente |
| 6 — Heridas y bajas | Gestionar el estado individual de miniaturas y bajas. | Aplicación de daño, actualización de heridas y retirada según reglas aprobadas. | Pendiente |
| 7 — Turnos y fases | Orquestar rondas, fases y acciones alternas. | Flujo de movimiento, disparo, carga y combate con mantenimiento automático conforme al GDD. | Pendiente |
| 8 — Misiones y puntuación | Implementar objetivos, evaluación y marcador. | Misiones y actualización de puntos de victoria conforme a las definiciones aprobadas. | Pendiente |
| 9 — Primera partida local completa | Integrar el flujo local jugable de principio a fin. | Inicio, despliegue, rondas, misiones, puntuación y finalización para dos jugadores locales. | Pendiente |
| 10 — Multijugador online | Añadir partidas online entre dos jugadores. | Comunicación y sincronización de partidas, validación de acciones y tratamiento de conexión según diseño técnico aún por decidir. | Pendiente |

## Contradicciones y aclaraciones pendientes

- **Alcance de la primera versión frente al Sprint 9:** GDD 15.1 y 15.5 incluyen conexión y sincronización online entre dos jugadores como parte de la primera versión; Sprint 9 se define como primera partida local completa y Sprint 10 como multijugador online. Falta aclarar si Sprint 9 es un hito intermedio de validación o si la primera versión debe incluir necesariamente Sprint 10.
- **Cantidad de sprints:** el encargo denomina «diez primeros sprints» a una lista que va de Sprint 0 a Sprint 10 inclusive (once identificadores). Se conserva esa lista sin renumerar.

## Criterio de estado

- **Pendiente:** el trabajo no ha comenzado.
- **En progreso:** el trabajo está en curso.
- **En validación:** los resultados esperan comprobarse contra criterios de aceptación.
- **Completado:** criterios de aceptación comprobados y registrados.

## Seguimiento

El detalle técnico de Sprint 0 y Sprint 1 se mantiene en [TASKS.md](TASKS.md). La secuencia y el alcance de diseño se mantienen en la sección 15 de [GDD.md](GDD.md). La lista recibida denomina «diez primeros sprints» a Sprint 0–10, lo cual enumera once identificadores; se conserva el orden y la numeración explícitos sin resolver esa diferencia.
