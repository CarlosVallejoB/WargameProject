# Registro de cambios

## Sprint 2 — En validación

- Añadidos datos mínimos de unidad y miniatura, planificación de despliegue atómico y selección de unidad.
- Añadido HUD inferior fijo, previsualización y fichas circulares usando las imágenes proporcionadas.
- Añadida una prueba automatizada inicial de la lógica de despliegue.
- Sin cambios en GDD ni implementación de movimiento, combate o networking.

## Corrección de fichas — Sprint 2

- Se crea el nodo `Sprite2D` de cada ficha antes de asignar su textura, evitando el error de nodo inexistente al completar un despliegue.
- Se añadió una comprobación automatizada para verificar la existencia del sprite y la asignación de textura.

## Sprint 2 y Sprint 3 — En validación

- Se añadieron fondos circulares blancos a las fichas, selección por coordenada ocupada y un fondo opaco para el HUD.
- Se organizaron las imágenes en `assets/images/backgrounds/` y `assets/images/units/` con nombres legibles en el HUD.
- Se incorporaron `UnitDefinition`, búsqueda BFS, planificación provisional por miniatura, visualización discontinua de rutas y confirmación atómica por unidad.
- Se añadieron pruebas automatizadas para rutas, MOV, bloqueos, retargeting y confirmación. No se modificó el GDD ni se avanzó al Sprint 4.

## Revisión de movimiento conjunto — Sprint 3

- El movimiento provisional ahora selecciona y desplaza unidades completas como una formación rígida vinculada al cursor.
- Los clics confirman tramos parciales con MOV acumulado; el botón del HUD finaliza la unidad.
- BFS valida cada casilla de cada miniatura y limita la previsualización a formaciones alcanzables sin solapamiento.
- Se actualizaron las pruebas para cubrir formación, acumulación de MOV, alcance y bloqueos.

## Preparación inicial del proyecto

- Se configuró la escena principal y una resolución base de 1920 × 1080.
- Se creó la estructura inicial de carpetas.
- Se añadió documentación técnica, hoja de ruta e instrucciones de apertura.
- Se añadió `.gitignore` para caché y archivos locales generados.
- No se implementaron mecánicas de juego.

## Normalización documental

- Se organizó el GDD con índice y encabezados Markdown, conservando el contenido de diseño y la distinción textual entre decisiones, propuestas y pendientes.
- Se amplió el roadmap con Sprint 0–10, resultados esperados y estados.
- Se creó la plantilla de seguimiento TASKS con tareas de Sprint 0 y Sprint 1.
- Se revisó el diseño técnico para alinearlo con el GDD y registrar decisiones técnicas pendientes.
- Se documentó la secuencia de desarrollo en la sección 15 del GDD.
- No se modificó código, escenas ni configuración del proyecto.

## Sprint 1 — Tablero hexagonal

- Se añadieron clases separadas para lógica axial, almacenamiento/generación del tablero y dibujo/interacción.
- Se sustituyó la escena provisional de inicio por un tablero configurable con panel temporal de depuración.
- Se añadieron pruebas automatizadas para coordenadas, vecindad, distancias, conversión de pantalla e interacción simulada.
- Se documentó la orientación pointy-top y la conversión rectangular odd-r como decisiones técnicas provisionales.
- El proyecto y las pruebas quedan en validación hasta ejecutarlos con Godot 4.6.3; no se marcó Sprint 1 como completado.

## Revisión visual del Sprint 1

- Se configuró el tablero inicial a 30 columnas × 22 filas (660 casillas), manteniendo las dimensiones editables.
- Se añadió una Camera2D con ajuste inicial al tablero, zoom suave centrado en el cursor y desplazamiento con botón central.
- Se añadió `fondo.jpg` como fondo adaptable al viewport, conservando proporción y sin interceptar entradas.
- La interfaz de depuración permanece en una capa de pantalla fija por encima del tablero.
- Se ampliaron las pruebas automatizadas para cubrir las 660 casillas, selección, zoom, desplazamiento y ajuste de encuadre a 1920 × 1080 y 2560 × 1440.
- La ejecución headless de las pruebas de lógica completó correctamente; queda pendiente la revisión visual en ventana a ambas resoluciones.

## Corrección de análisis GDScript

- Se tipó explícitamente como `Vector2` el desplazamiento del arrastre de cámara para corregir el error de análisis de `main.gd`.
- Godot 4.6.3 confirmó el análisis y la carga headless de la escena, y las pruebas automatizadas del tablero terminaron correctamente.

## Ajuste de fondo y navegación

- Se movió la textura del campo al canvas del tablero para que acompañe su desplazamiento y zoom, manteniendo el fondo neutro fijo detrás.
- Se cambió el arrastre de cámara al botón derecho; la rueda de zoom y la selección con botón izquierdo se mantienen.
- Se actualizaron las pruebas para comprobar la capa del fondo y el nuevo control de desplazamiento.

## Integración visual del terreno

- Se hizo transparente el relleno normal de las casillas para mostrar `fondo.jpg` a través de la cuadrícula.
- Los estados de hover y selección usan tintes semitransparentes; los contornos permanecen visibles sobre la textura.
- Se ampliaron las comprobaciones para verificar transparencia, resaltados y que la textura cubra los límites del tablero.
- Se confirmó mediante pruebas de Godot que la textura y la cuadrícula comparten el canvas del mundo, mientras la interfaz permanece en su capa independiente.

## Alineación entre terreno y cuadrícula

- Se corrigió el centro de encuadre para usar el centro de los límites rectangulares generados, no el origen axial `(0, 0)`.
- Cámara y textura de terreno quedan centradas sobre la distribución visible de hexágonos.
- Se añadieron comprobaciones para asegurar que la cámara, el fondo y los límites del tablero comparten centro.
