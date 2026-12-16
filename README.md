# Mad Dash Knight

Juego de plataformas 2D desarrollado en Godot con GDScript. El caballero debe eliminar a todos los enemigos y recoger todas las monedas de cada una de las tres oleadas antes de que se agote el tiempo. Conserva las vidas y el puntaje entre oleadas.

## Ejecutar

1. Extraer el ZIP completo en una carpeta nueva.
2. Abrir el administrador de proyectos de Godot, importar `project.godot` y utilizar la misma versión del editor que el proyecto original (declara Godot 4.7).
3. F5 abre el menú principal. F6 desde `Scenes/Map.tscn` permite probar directamente la partida.

No hay dependencias externas ni referencias del inspector que asignar manualmente. No copiar sobre otro proyecto ni reutilizar su carpeta `.godot/`.

## Controles

- A / D o flechas izquierda/derecha: movimiento.
- Espacio, W o flecha arriba: salto. Caer sobre un enemigo lo derrota y produce un rebote.
- Shift: rodar, protección defensiva durante un segundo.
- Esc: pausa / continuar.

Cinco vidas iniciales; tras un golpe, medio segundo de recuperación y dos segundos de invulnerabilidad total. Caer resta una vida y devuelve al punto inicial. El corazón recupera una vida hasta el máximo de cinco.

## Oleadas

| Oleada | Segundos | Verdes | Rosados | Abejas | Monedas | Corazón |
|---|---:|---:|---:|---:|---:|---:|
| 1 | 30 | 2 | 0 | 0 | 4 | 0 |
| 2 | 25 | 2 | 2 | 0 | 6 | 1 |
| 3 | 20 | 2 | 2 | 2 | 8 | 1 |

Moneda +10; verde +100; rosado +150; abeja +200; oleada completada +200 y +5 por segundo restante. El récord y los volúmenes se conservan en `user://settings.cfg`.

## Estructura

`Scenes/` contiene el mapa y los objetos; `Script/` los scripts de juego; `UI/` las escenas y el tema de interfaz; `Assets/` los recursos originales y la música de menú. `Docs/` contiene el GDD, los cambios y la lista de pruebas. `GameManager` y `AudioManager` son Autoloads. El HUD se actualiza mediante señales.

## Exportar

Instalar las plantillas de exportación de la versión utilizada y abrir Proyecto > Exportar > Windows Desktop. El preset apunta a `build/MadDashKnight.exe` con PCK integrado. Probar el ejecutable fuera del editor, idealmente en otro equipo. No se incluye un ejecutable compilado.

## Estado de verificación

Integración revisada estáticamente. No se dispone del motor Godot en el entorno donde se preparó este ZIP; se requiere la prueba de ejecución local indicada en `Docs/PRUEBAS.md`. No se añadió un sonido o nodo Attack independiente para el jugador por decisión del usuario. El requisito académico específico de sonido de ataque queda pendiente de confirmación docente. Consultar `CREDITOS.md` antes de distribuir públicamente.
