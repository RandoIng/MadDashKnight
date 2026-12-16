# Pruebas locales (pendientes de ejecución)

Extraer en una carpeta nueva. Importar project.godot con la versión original del editor. Ejecutar F5. No requiere asignaciones manuales.

| Nº | Acción | Resultado esperado |
|---|---|---|
| 1 | F5 | Menú principal sin errores de carga |
| 2 | Jugar | HUD, 2 verdes, 4 monedas, reloj de 30 s |
| 3 | Recoger moneda | +10, contador aumenta una vez |
| 4 | Saltar sobre slime | Muere, rebote, sonido Tap y puntaje |
| 5 | Tocar lateralmente | -1 vida, Hit y parpadeo 2 s |
| 6 | Contacto repetido | No pierde otra vida durante 2 s |
| 7 | Caer | -1 vida y retorno al SpawnPoint |
| 8 | Esc y Continuar | Tiempo y física se congelan y reanudan |
| 9 | Completar oleada 1 | Oleada 2: 25 s, 4 enemigos, 6 monedas y corazón |
| 10 | Corazón con vida reducida | +1 vida sin pasar de cinco |
| 11 | Completar oleada 2 | Oleada 3: 20 s, 6 enemigos, 8 monedas y corazón |
| 12 | Saltar sobre Bee | Muere y entrega 200 puntos |
| 13 | Completar oleada 3 | Victoria, puntaje, reintentar y menú |
| 14 | Agotar tiempo o vida | Game Over, reintentar y menú |
| 15 | Opciones y reiniciar aplicación | Volumen y récord persisten |
| 16 | Menú a juego y retorno | Música distinta y transición audible |
| 17 | Inspeccionar slimes | Verificar si sigue apareciendo la línea negra |
| 18 | Exportar y ejecutar fuera del editor | El ejecutable funciona en Windows |

Para una comprobación de carga desde terminal si Godot está en PATH: `godot --headless --path . --editor --import`, luego `godot --headless --path . --quit-after 180`. Estas órdenes son opcionales y no sustituyen una partida. No se han ejecutado aquí.
