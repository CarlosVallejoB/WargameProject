# Seguimiento de tareas técnicas

## Plantilla

Copiar este bloque por tarea. Los criterios deben ser comprobables y derivarse del GDD o de decisiones técnicas aprobadas.

```markdown
### Sprint N — Nombre

- Sprint asociado: Sprint N
- Identificador: S<N>-<NNN>
- Descripción: Qué trabajo técnico se realizará.
- Prioridad: Alta / Media / Baja
- Estado: Pendiente / En progreso / En validación / Completado
- Criterios de aceptación:
  - [ ] Criterio observable y verificable.
- Observaciones: Dependencias, decisiones pendientes o notas.
```

## Sprint 0 — Preparación del proyecto

### S0-001 — Preparar la base del proyecto

- Sprint asociado: Sprint 0
- Identificador de tarea: S0-001
- Descripción: Configurar la base del proyecto Godot para PC y la escena principal provisional.
- Prioridad: Alta
- Estado: En validación
- Criterios de aceptación:
  - [ ] El proyecto abre en Godot 4.6.3.
  - [ ] La escena principal ejecuta y presenta el mensaje provisional.
  - [x] Resolución de referencia 1920 × 1080 y ventana redimensionable configuradas.
- Observaciones: No se pudo comprobar apertura/ejecución porque Godot no está disponible en `PATH` ni en ubicaciones habituales.

### S0-002 — Crear estructura de carpetas

- Sprint asociado: Sprint 0
- Identificador de tarea: S0-002
- Descripción: Organizar las carpetas iniciales para assets, escenas, scripts, recursos, datos, documentación y validaciones.
- Prioridad: Alta
- Estado: En validación
- Criterios de aceptación:
  - [x] Las carpetas iniciales previstas están presentes.
  - [x] Las carpetas que necesitan conservarse incluyen README descriptivos en español.
- Observaciones: Estructura creada durante la preparación inicial; comprobada en el árbol de archivos.

### S0-003 — Preparar Git

- Sprint asociado: Sprint 0
- Identificador de tarea: S0-003
- Descripción: Preparar reglas de exclusión de archivos generados y establecer el repositorio/versionado sin sobrescribir trabajo existente.
- Prioridad: Alta
- Estado: Pendiente
- Criterios de aceptación:
  - [x] `.gitignore` excluye caché de Godot 4 y artefactos locales comunes.
  - [ ] El directorio está inicializado como repositorio Git y su estado de trabajo ha sido comprobado.
- Observaciones: El directorio no parece ser un repositorio Git. No se inicializó ni se ejecutaron operaciones Git.

### S0-004 — Normalizar la documentación

- Sprint asociado: Sprint 0
- Identificador de tarea: S0-004
- Descripción: Organizar GDD, diseño técnico, roadmap, tareas, changelog y README con referencias coherentes.
- Prioridad: Alta
- Estado: En validación
- Criterios de aceptación:
  - [x] GDD conserva las quince secciones y contiene índice.
  - [x] Roadmap presenta la secuencia Sprint 0–10 y estados permitidos.
  - [x] TASKS contiene el detalle inicial de Sprint 0 y Sprint 1.
  - [x] Diseño técnico declara principios, límites y decisiones pendientes.
  - [x] Changelog registra preparación inicial y normalización documental.
  - [x] Contradicciones y enlaces internos se revisan y registran.
- Observaciones: La contradicción sobre el hito de primera versión y el recuento Sprint 0–10 están documentados en ROADMAP.md.

## Sprint 1 — Tablero hexagonal

### S1-001 — Definir representación de coordenadas hexagonales

- Sprint asociado: Sprint 1
- Identificador de tarea: S1-001
- Descripción: Elegir una representación de coordenadas para consultar hexágonos y vecindad.
- Prioridad: Alta
- Estado: En validación
- Criterios de aceptación:
  - [x] Se utiliza axial `(q, r)` y la conversión odd-r de filas rectangulares queda documentada como provisional.
  - [x] La prueba automatizada de vecinos y distancias se ejecuta correctamente en Godot.
- Observaciones: Orientación pointy-top y conversión de pantalla incluidas; pruebas automatizadas ejecutadas correctamente con Godot 4.6.3.

### S1-002 — Generar el tablero

- Sprint asociado: Sprint 1
- Identificador de tarea: S1-002
- Descripción: Crear los hexágonos del tablero de prototipo usando las coordenadas acordadas.
- Prioridad: Alta
- Estado: En validación
- Criterios de aceptación:
  - [x] Columnas y filas son parámetros exportados y generan coordenadas axiales únicas.
  - [x] La prueba automatizada de dimensiones y pertenencia se ejecuta correctamente en Godot.
- Observaciones: Valores iniciales editables; no fijan las dimensiones definitivas pendientes en GDD 8.1.

### S1-003 — Representar visualmente el tablero

- Sprint asociado: Sprint 1
- Identificador de tarea: S1-003
- Descripción: Presentar visualmente las casillas generadas en la escena de campo de batalla.
- Prioridad: Alta
- Estado: En validación
- Criterios de aceptación:
  - [x] Se dibuja cada hexágono con relleno y contorno, y estados diferenciados para cursor y selección.
  - [ ] Comprobar la representación visual ejecutando el proyecto en Godot.
- Observaciones: Colores provisionales; no se añadieron recursos gráficos.

### S1-004 — Seleccionar casillas

- Sprint asociado: Sprint 1
- Identificador de tarea: S1-004
- Descripción: Permitir seleccionar una casilla del tablero mediante interacción del usuario.
- Prioridad: Media
- Estado: En validación
- Criterios de aceptación:
  - [x] La vista convierte la posición del ratón a la casilla axial y selecciona con clic izquierdo.
  - [x] La escena presenta coordenadas seleccionadas, coordenadas bajo el cursor y distancia cuando ambas existen.
  - [ ] Confirmar el clic y el hover en Godot en distintas zonas del tablero.
- Observaciones: Interacción de prototipo; no implementa movimiento.

### S1-005 — Calcular distancias hexagonales

- Sprint asociado: Sprint 1
- Identificador de tarea: S1-005
- Descripción: Calcular la distancia entre dos hexágonos usando la representación elegida.
- Prioridad: Alta
- Estado: En validación
- Criterios de aceptación:
  - [x] Se implementó la distancia axial, con cobertura automatizada de identidad, vecinos y simetría.
  - [x] Se incluyeron comprobaciones automatizadas de conversión axial/pantalla en los centros de casilla.
  - [x] Las comprobaciones automatizadas se ejecutaron correctamente en Godot 4.6.3.
- Observaciones: La búsqueda de rutas, costes de terreno y reglas de movimiento quedan fuera de esta tarea.

### S1-006 — Ajustar dimensiones y navegación visual del tablero

- Sprint asociado: Sprint 1
- Identificador de tarea: S1-006
- Descripción: Configurar un tablero inicial de 30 × 22 casillas, ajustar la cámara al tablero e incorporar zoom, desplazamiento y fondo de campo.
- Prioridad: Alta
- Estado: En validación
- Criterios de aceptación:
  - [x] Columnas y filas iniciales son 30 y 22 y continúan configurables.
  - [x] El zoom de inicio se calcula para encajar el tablero en el área visible.
  - [x] Rueda acerca/aleja progresivamente y el botón derecho arrastrado desplaza la cámara.
  - [x] La imagen conserva proporción, cubre el tablero y se desplaza/escala con la cuadrícula sin recibir entradas.
  - [x] El panel de depuración queda en un CanvasLayer independiente de la cámara.
  - [ ] Validar 660 casillas, navegación y selección en Godot a 1920 × 1080 y 2560 × 1440.
- Observaciones: La vista se mantiene en validación hasta completar la prueba visual a ambas resoluciones.

## Sprint 2 — Primera fase de despliegue y selección

### S2-001 — Modelar unidades y miniaturas

- Sprint asociado: Sprint 2
- Identificador de tarea: S2-001
- Descripción: Añadir datos mínimos separados para unidad y miniatura individual.
- Prioridad: Alta
- Estado: En validación
- Criterios de aceptación:
  - [x] Unidad y miniatura tienen identificadores y datos independientes.
  - [x] Cada miniatura conserva su propietaria y coordenada axial.
- Observaciones: Datos temporales; no incluyen atributos, heridas ni reglas definitivas.

### S2-002 — Implementar despliegue atómico

- Sprint asociado: Sprint 2
- Identificador de tarea: S2-002
- Descripción: Planificar y desplegar personaje individual y escuadra de tres miniaturas.
- Prioridad: Alta
- Estado: En validación
- Criterios de aceptación:
  - [x] Rechaza casillas fuera del tablero, ocupadas y unidades ya desplegadas.
  - [x] La escuadra usa posiciones vecinas libres y el plan es determinista.
  - [x] Los fallos no crean miniaturas parciales.
- Observaciones: Flujo de prototipo especificado para Sprint 2; las reglas definitivas de despliegue siguen pendientes en GDD.

### S2-003 — Crear HUD y vista de miniaturas

- Sprint asociado: Sprint 2
- Identificador de tarea: S2-003
- Descripción: Mostrar unidades disponibles y fichas visuales sobre el tablero.
- Prioridad: Alta
- Estado: En validación
- Criterios de aceptación:
  - [x] HUD está en CanvasLayer y no comparte el zoom/desplazamiento de la cámara.
  - [x] Fichas usan los recursos proporcionados y tienen contorno/estado seleccionado.
  - [x] Fichas y retratos muestran base circular blanca; el HUD usa un panel opaco.
  - [x] Los recursos se organizan por fondo y tipo de unidad en `assets/images/`.
  - [ ] Verificar visualmente presentación y legibilidad en Godot.
- Observaciones: Presentación provisional para las imágenes existentes.

### S2-004 — Seleccionar unidad desplegada

- Sprint asociado: Sprint 2
- Identificador de tarea: S2-004
- Descripción: Cambiar a fase de selección tras desplegar ambas unidades y seleccionar por miniatura.
- Prioridad: Media
- Estado: En validación
- Criterios de aceptación:
  - [x] El clic en una miniatura selecciona toda su unidad.
  - [x] El clic en una casilla vacía elimina la selección.
  - [ ] Verificar selección y actualización del HUD en Godot.
- Observaciones: No incluye movimiento ni combate.

### S2-005 — Probar lógica de despliegue

- Sprint asociado: Sprint 2
- Identificador de tarea: S2-005
- Descripción: Añadir pruebas automatizadas de las validaciones de despliegue.
- Prioridad: Alta
- Estado: En validación
- Criterios de aceptación:
  - [x] Prueba dimensiones, determinismo, ocupación, límites y despliegue único.
  - [ ] Ejecutar pruebas en Godot 4.6.3 y registrar resultado.
- Observaciones: La validación visual queda pendiente de disponer de una sesión interactiva de Godot.

## Sprint 3 — Sistema de movimiento

### S3-001 — Separar datos estáticos y estado de unidad

- Sprint asociado: Sprint 3
- Identificador de tarea: S3-001
- Descripción: Mantener ficha configurable de unidad separada del estado desplegado de partida.
- Prioridad: Alta
- Estado: En validación
- Criterios de aceptación:
  - [x] `UnitDefinition` contiene ID, nombre, imagen, número de modelos y MOV.
  - [x] El valor MOV inicial de ambas unidades de prueba es 4 y no se fija en los algoritmos.
- Observaciones: MOV = 4 es temporal para pruebas; no modifica el GDD.

### S3-002 — Calcular rutas y límites de movimiento

- Sprint asociado: Sprint 3
- Identificador de tarea: S3-002
- Descripción: Buscar rutas de coste uniforme y validar ocupación y MOV.
- Prioridad: Alta
- Estado: En validación
- Criterios de aceptación:
  - [x] BFS devuelve ruta desde origen hasta destino evitando casillas bloqueadas.
  - [x] El coste equivale a pasos entre centros; origen no consume MOV.
  - [x] Rechaza destinos sin ruta o que superan MOV.
- Observaciones: El buscador acepta un diccionario de casillas bloqueadas para admitir obstáculos transitables/no transitables en una fase futura.

### S3-003 — Planificar movimiento conjunto de unidad

- Sprint asociado: Sprint 3
- Identificador de tarea: S3-003
- Descripción: Permitir la previsualización y el movimiento acumulativo de una unidad completa como formación rígida.
- Prioridad: Alta
- Estado: En validación
- Criterios de aceptación:
  - [x] Toda la formación sigue al cursor con offsets relativos constantes.
  - [x] Las traslaciones parciales consumen un único presupuesto MOV acumulado.
  - [x] El cursor más allá del alcance se limita a la posición válida más cercana alcanzable.
  - [x] Se presenta el camino acumulado con una línea discontinua.
- Observaciones: Revisión aprobada de Sprint 3: sustituye el movimiento individual por miniatura por movimiento conjunto sin rotación.

### S3-004 — Confirmar movimiento por unidad

- Sprint asociado: Sprint 3
- Identificador de tarea: S3-004
- Descripción: Aplicar tramos provisionales al conjunto y permitir confirmación final de la unidad.
- Prioridad: Alta
- Estado: En validación
- Criterios de aceptación:
  - [x] Cada clic aplica coordenadas y ocupación real a todas las miniaturas de la formación.
  - [x] El MOV se acumula entre desplazamientos parciales y el HUD conserva el botón de finalización.
  - [x] Confirmar sin desplazarse es posible y bloquea movimiento posterior.
- Observaciones: No se inicia otra fase automáticamente; el movimiento es conjunto y sin rotación.

### S3-005 — Probar búsqueda y confirmación

- Sprint asociado: Sprint 3
- Identificador de tarea: S3-005
- Descripción: Comprobar rutas, límite, ocupación, retargeting y confirmación con pruebas automatizadas.
- Prioridad: Alta
- Estado: En validación
- Criterios de aceptación:
  - [x] Las pruebas automatizadas de movimiento pasan en Godot 4.6.3.
  - [ ] Comprobar interacciones visuales en ventana.
- Observaciones: No se considera completado Sprint 3 hasta validar la presentación interactiva.
