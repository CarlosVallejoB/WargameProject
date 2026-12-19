# Validaciones

Pruebas automatizadas sencillas del proyecto.

## Tablero hexagonal

Ejecutar desde la raíz del proyecto con Godot 4.6.3:

```powershell
godot --headless --path . --editor --quit
godot --headless --path . --script res://tests/hex_grid_test.gd
```

La primera orden importa el proyecto y registra las clases globales; la segunda prueba generación de 660 casillas, unicidad, pertenencia, vecinos, distancias, conversión de coordenadas, selección/hover simulados, zoom con rueda, desplazamiento con botón derecho, relación de capas del fondo y el tablero, y zoom de encuadre para 1920 × 1080 y 2560 × 1440.
