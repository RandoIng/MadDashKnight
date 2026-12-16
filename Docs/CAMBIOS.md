# Cambios de integración

Base: último archivo MadDashKnight.zip entregado por el usuario.

- Se conservaron los tres TileMapLayer, sus datos de celdas, las imágenes y las selecciones de fotogramas originales. Se desactivaron colisiones y navegación de las capas decorativas.
- WaveManager: se conectaron jugador, cinco escenas, tres contenedores de marcadores, HeartSpawn y los dos contenedores activos. Se conectaron HUD y PauseMenu. Los cuatro puntos terrestres, dos aéreos y ocho de monedas mantienen su distribución; tres marcadores terrestres y el respawn se elevaron cuatro píxeles para evitar intersecciones iniciales.
- Heart: se conservó AnimatedSprite2D, el fotograma designado y la colisión circular; se añadió el script de curación y se vinculó el sonido de power-up existente.
- Se incorporaron HUD, MainMenu, PauseMenu, Options, Result, UIFactory y GameTheme. UI a 640 × 360, ventana inicial 1280 × 720, tema oscuro/dorado y fuente del paquete original.
- Se corrigió AudioManager, se asignaron buses y se agregó el Tap faltante de Bee. Música distinta de menú y de juego, con transición. No se agregó Attack al jugador; se conserva el ataque de Bee.
- El salto cambia de -300 a -370 px/s para cubrir desniveles de 48–64 px; se conserva velocidad horizontal 150, rodada 200, 5 vidas y 2 s de invulnerabilidad. Se separó Player en capa 2 y escenario en capa 1. Las áreas ya sincronizan su máscara con la capa del jugador.
- Se activó filter_clip en los AtlasTexture como medida contra el sangrado de píxeles. No se confirma que resuelva la línea negra: requiere observación en ejecución.
- Se configuraron ruta de escena principal, Autoloads por ruta, preset de Windows y documentación. Se eliminó el caché .godot y el tema binario vacío no referenciado.

La revisión fue estática: no se ejecutó Godot, no se exportó un .exe y no se validaron dificultad ni estabilidad visual durante una partida real. Los créditos de los recursos externos requieren confirmar la licencia antes de difusión pública. No se añadieron commits ni se simularon pruebas o evidencias.
