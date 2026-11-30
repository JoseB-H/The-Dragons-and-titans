# Movimiento 360° — 30 de noviembre de 2026

Base bdda561; rama feat/animacion-360-camara. Godot 4.6.3 estable, Compatibility, Linux, Xorg dummy y Mesa llvmpipe.

| Verificación | Resultado |
| --- | --- |
| Suite completa | 28/28 pruebas pasan |
| Movimiento, cámara, órbita y reaparición | 190 comprobaciones, 0 fallos |
| Galería con entrada real y dos resoluciones | 72 comprobaciones, 0 fallos |
| Equipamiento y 32 finales reales | 1955 comprobaciones, 0 fallos |
| Navegación V0.2 en ventana | 922 comprobaciones, 0 fallos |
| Presentación de modelos | 49 comprobaciones, 0 fallos |

Se recorrieron giro de más de 360° por el arco corto, separación de colisión, recoil, daño, muerte gradual, reinicio/reaparición, V y su eco, tres presets de combate, cinco vistas del visor, arrastre vertical y límites de zoom.

La primera ejecución detectó desbordamiento del selector a 960×540 y una prueba de galería que iteraba botones liberados tras Volver. Se corrigió el selector con destinos 2×2 y diseño compacto; las pruebas usan sus nuevas rutas. Se añadió break tras navegar. La ejecución final completa volvió a pasar todas las pruebas.

Comando: GODOT_BIN=/ruta/Godot_v4.6.3-stable_linux.x86_64 DISPLAY=127.0.0.1:98 tools/run_all_tests.sh

Demostración automática exportada mediante --write-movie y --fixed-fps 30: 601 fotogramas, 1280×720, unos 20 segundos. Se inspeccionaron vuelo, ataque y muerte. Es evidencia del visor, no una partida humana.

Pendientes Windows nativo, GPU física y aceptación humana del tacto de cámara/animación. Los resultados no son medidas de rendimiento; LAN se probó en loopback, no entre dos equipos.
