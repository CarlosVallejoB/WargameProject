# Diseño técnico inicial

## Objetivo

Mantener una base pequeña para desarrollo individual. La lógica del juego residirá en scripts y recursos de datos; las escenas se ocuparán de presentar el estado y recibir interacción. Esta separación permitirá incorporar una capa de transporte online en el futuro sin vincular las reglas a la interfaz.

## Organización prevista

- `scenes/`: composición visual. `main/` contiene el punto de entrada; `battlefield/`, `ui/` y `units/` alojarán escenas de presentación cuando se definan.
- `scripts/core/`: coordinación y tipos compartidos, solo si aparecen necesidades concretas.
- `scripts/battlefield/`, `units/`, `combat/`, `turns/`, `missions/`, `armies/`: responsabilidades de lógica delimitadas por dominio. No implementadas todavía.
- `scripts/ui/`: interacción y presentación, sin autoridad sobre las reglas.
- `scripts/multiplayer/`: futura adaptación de la comunicación entre jugadores. El estado y las reglas deberán poder utilizarse localmente antes de añadir transporte.
- `resources/`: definiciones de datos de unidades, armas, facciones, habilidades y misiones cuando el GDD las establezca.
- `assets/`: contenido visual y sonoro.
- `data/`: datos auxiliares de proyecto, según necesidades futuras.
- `tests/`: verificaciones futuras.

## Límites iniciales

La escena principal es únicamente una pantalla de arranque. No existen tablero, entidades de juego, reglas, turnos, combate, facciones ni funciones de red.

## Pendiente del GDD

No se encontró un documento GDD en el repositorio. Deben confirmarse allí las reglas, el modelo de estado de partida, la autoridad de cada jugador, el formato de datos, el flujo de misiones, el contenido de facciones y unidades, y el protocolo o servicio de red. Este documento no les asigna valores ni comportamientos.
