# Diseño técnico inicial

## Propósito y fuente de diseño

Este documento describe límites y responsabilidades técnicas iniciales para el proyecto individual en Godot 4.6.3 con GDScript. Las reglas y el contenido de juego se rigen por [GDD.md](GDD.md); este diseño no los redefine. La secuencia de trabajo está en [ROADMAP.md](ROADMAP.md) y el seguimiento técnico inicial en [TASKS.md](TASKS.md).

## Principios

- **Separación entre lógica y presentación:** las escenas muestran el estado y recogen interacción; las reglas pueden resolverse sin depender de nodos visuales, animaciones o interfaz.
- **Arquitectura modular:** agrupar responsabilidades por dominio con dependencias sencillas, evitando capas o abstracciones innecesarias para una persona.
- **Datos independientes de lo visual:** las definiciones configurables de unidades y armas no deben depender de sus escenas, fichas o ilustraciones.
- **Reglas independientes de la interfaz:** la interfaz solicita acciones y presenta resultados; la lógica valida y resuelve las reglas del GDD.
- **Preparación para multijugador futuro:** procurar que el estado y las reglas no dependan del transporte, para permitir una futura capa de comunicación y sincronización.
- **Sin networking en esta fase:** no se implementan conexiones, sincronización ni servicios online hasta la fase correspondiente del roadmap.

## Responsabilidades previstas

- `scenes/`: composición y presentación visual; las escenas de tablero, unidades e interfaz se incorporarán cuando corresponda.
- `scripts/core/`: coordinación o tipos compartidos solo si una necesidad concreta lo justifica.
- `scripts/battlefield/`: consultas y estado espacial del tablero según las reglas aprobadas.
- `scripts/units/` y `resources/`: estado de partida y definiciones de contenido; los datos de unidad y arma permanecen separados de su representación.
- `scripts/combat/`, `turns/`, `missions/`, `armies/`: responsabilidades de reglas delimitadas por sus dominios del GDD.
- `scripts/ui/`: interacción y presentación, sin autoridad propia para decidir resultados de reglas.
- `scripts/multiplayer/`: futura frontera de comunicación entre jugadores; permanece sin implementación.
- `assets/`: contenido de presentación, como imágenes, fuentes y audio.
- `data/` y `tests/`: datos auxiliares y verificaciones cuando se concreten necesidades.

Las carpetas son una organización inicial, no una obligación de crear módulos vacíos ni sistemas anticipados.

## Prototipo de despliegue y selección (Sprint 2)

`UnitData` y `ModelData` representan, respectivamente, unidades y miniaturas individuales con coordenadas propias. `DeploymentManager` calcula planes completos de despliegue y no muta estado; `UnitManager` valida el plan y aplica la creación de modelos y ocupación de casillas de forma atómica. `SelectionManager` conserva la unidad seleccionada. `HexBoardView` dibuja el tablero, las previsualizaciones y las fichas, y detecta clics; `BattleHUD` recoge la selección de despliegue y presenta el estado. `Main` conecta las señales y conduce la fase de prototipo.

Las dos imágenes proporcionadas se cargan como recursos temporales para probar el flujo solicitado. Este prototipo admite un modelo o tres modelos, con posiciones vecinas libres para la escuadra. No define el despliegue final del juego ni resuelve las decisiones que siguen pendientes en el GDD. No se implementó networking.

## Prototipo de movimiento (Sprint 3)

`UnitDefinition` contiene los datos estáticos configurables de una unidad; `UnitData` mantiene su estado de partida y referencias a miniaturas. `HexPathfinder` implementa BFS determinista de anclas de formación, aceptando una lista de offsets rígidos y casillas bloqueadas. Cada paso solo se admite si todas las miniaturas permanecen dentro del tablero y libres de bloqueos u otras unidades. `MovementManager` conserva el presupuesto acumulado, el camino confirmado y una previsualización independiente de las posiciones reales. Los clics aplican un tramo completo a todas las miniaturas; el botón del HUD finaliza el movimiento de la unidad. `HexBoardView` dibuja y desplaza visualmente la formación provisional, y `BattleHUD` presenta MOV restante y estado. MOV = 4 es un valor de prueba para estas unidades, no una regla definitiva.

La formación rígida, la ausencia de rotación y la forma de limitar un cursor más allá del alcance son decisiones provisionales de este prototipo de Sprint 3. No cambian la decisión aún pendiente del GDD sobre el movimiento conjunto final. Los bloqueos se inyectan como coordenadas para poder probar obstáculos futuros sin implementar todavía el sistema de terreno.

## Tablero hexagonal del prototipo

La primera implementación utiliza `HexGrid` para generar y almacenar una distribución rectangular configurable en filas y columnas, `HexGridLogic` para cálculos axiales puros, `HexBoardView` para dibujo e interacción, y `Main` para componer la vista y la interfaz temporal de depuración.

La geometría provisional usa coordenadas axiales `(q, r)` con orientación pointy-top. Las filas rectangulares se convierten con el esquema odd-r (filas impares desplazadas media celda hacia la derecha). La separación visual se aplica al dibujo sin alterar coordenadas ni distancias. El tamaño de tablero, el radio de hexágono y la separación son parámetros editables del prototipo. Estas elecciones sirven para validar el tablero y se pueden cambiar; no fijan el tamaño definitivo del campo de batalla descrito como pendiente en GDD 8.1.

La escena usa una `Camera2D` para navegar por la vista del tablero. Al iniciar, calcula el zoom que cabe dentro del área útil a partir del tamaño renderizado de las casillas y del tamaño actual del control, con margen configurable. Una capa de color neutro queda detrás del mundo, la textura del campo comparte el canvas y la transformación de cámara del tablero, y la interfaz se coloca en un `CanvasLayer` superior fijo al viewport. La textura cubre los límites del tablero conservando su proporción y no recibe entradas. El zoom se suaviza y se centra en el punto bajo el cursor; el botón derecho arrastrado desplaza la cámara.

## Límites actuales

El proyecto contiene un prototipo de tablero con despliegue, selección y movimiento provisional de dos unidades de prueba. No se implementan combate, turnos completos, misiones ni multijugador. Las características y fases de juego descritas por el GDD son objetivos de diseño, no capacidades ya construidas.

## Decisiones técnicas pendientes

El GDD deja abierto el uso de Godot Resources u otras estructuras para los datos. También quedan pendientes el modelo y propiedad del estado de partida, la representación final de escuadras, formato de persistencia, estrategia general de pruebas, autoridad y validación de acciones online, protocolo/transporte, servicios de conexión y recuperación ante desconexiones. La geometría odd-r y la conversión pointy-top implementadas son provisionales para el prototipo, no una decisión definitiva del diseño. Se decidirán los demás aspectos al llegar a las tareas pertinentes, respetando el GDD y sin añadir dependencias externas sin necesidad.
