---
tags: [validacion, godot]
---
# Bitácora de validación

[Inicio](Inicio.md) · [Punto de reanudación](Punto%20de%20reanudaci%C3%B3n.md)

## V0.3 T03 · Torres y vuelo

- Asedio en Linux: 27 comprobaciones headless y 30 en cada resolución,
  1280×720 y 960×540, sin fallos.
- Casos: disparo de torre, bloqueo del daño directo y del pulso por escudo,
  desbloqueo del núcleo correcto, daño por proyectil, victoria, empate,
  limpieza y reinicio. En ventana también se probó vuelo hacia el cursor,
  retroceso y zoom.
- Regresiones headless: movimiento 34, balizas 15, equipamiento 225 y
  estados de partida 51, sin fallos.
- Durante el desarrollo, Godot rechazó un array sin tipo enviado al método
  de defensa. El controlador ahora utiliza referencias tipadas a las torres.
- Pendiente: Windows nativo, rendimiento en GPU de laptop y balance humano.

## Verificar cada ZIP

Generar desde un commit con `git archive`. Ejecutar `unzip -t` y extraer a
una carpeta nueva. Importar el proyecto con `godot --headless --path game
--editor --import --quit` desde la raíz extraída y revisar el log. Ejecutar
la escena principal y la prueba del modo desde esa copia. Abrir la carpeta
de Obsidian y comprobar que conserva las notas y su índice.

## V0.3 T04 · Modelos y profundidad de la Caldera

- Tres GLB regenerados con Blender 4.3.2. Las membranas y pieles usan
  pigmentos procedurales de 512×512. Se conservan 16 huesos y cuatro clips.
- Cobre ganó cuernos curvos y coraza; Jade ganó alas de hoz y aletas; Sentinela
  ganó cristales en alas y pecho. Los recursos son originales y reproducibles.
- La Caldera agregó acantilados estratificados, islas, basalto agrietado
  y niebla concentrada bajo el carril. El borde es decorativo.
- Asedio: 27/0 headless y 30/0 a 1280×720 y 960×540 en Linux.
  Galería: 58/0 en ambas resoluciones dentro de la misma suite. Capturas en
  `docs/validacion/V03-T04` desde la raíz del proyecto.
- Pendiente: prueba Windows, rendimiento de laptop y otra pasada de
  materiales, modelado orgánico y efectos de combate.

## V0.3 T05 · Materiales e impactos

- Tres GLB regenerados con Blender 4.3.2. Cada GLB contiene dos mapas de
  normales, 16 huesos y cuatro clips. Revisar desde la galería 3D.
- Asedio Linux: 29/0 headless y 32/0 a 1280×720 y 960×540. La prueba observa
  la creación de un efecto por colisión, su captura y su eliminación.
- Galería: 58/0. Presentación de modelos, mapas de normales y animación: 46/0.
  Regresiones de combate, pulso, Q y balizas: 201/0.
- Evidencia: `docs/validacion/V03-T05`. El entorno gráfico usa llvmpipe.
  Quedan pendientes Windows nativo y rendimiento en GPU de laptop.

## V0.4 T01 · Frontera de Ceniza

- Nueva arena original de hielo y lava, con cámara oblicua cercana, minimapa
  y vista táctica en vivo con M. Capturas en `docs/validacion/V04-T01`.
- Diez dragones por partida, tres torres por equipo y dos núcleos.
  Daño a núcleo desbloqueado al caer la última torre de su facción.
- Vuelta a base a los seis segundos, marcador y reinicio comprobados.
- 16 verificaciones por resolución en Linux a 1280×720 y 960×540.
  Simulación de 35 s con IA: 12 bajas y pico de cuatro proyectiles.
- Regresiones headless: selector 64/0, asedio 29/0, balizas 15/0,
  equipamiento 225/0. Pendientes Windows y prueba de balance humano.

## V0.4 T02 · Oleadas y Jade

- Frontera: 22/0 sin interfaz y 22/0 por resolución en ventana, 1280×720
  y 960×540. Se probó aparición, avance y limpieza de oleadas, retirada y
  recuperación de bots, escudo, reaparición y reinicio.
- Galería 58/0. Regresiones: asedio 29/0, T03 52/0, núcleo 51/0 y balizas 15/0.
- Capturas reales de Jade en galería y combate en `docs/validacion/V04-T02`.
- Pendientes: balance con pruebas humanas y rendimiento en Windows.

## V0.5 T01 — Nethergate 5 contra 5

En el selector, elige Nethergate para volar entre islas sobre un barranco. En cada una de las tres runas, el equipo con más dragones vivos presentes avanza la captura. Las runas aceleran la carga del titán de su equipo. El titán marcha contra la puerta y su primer impacto desactiva el escudo. Escolta al aliado o intercepta al enemigo. Al romper la puerta aparece el resultado y emerge el titán liberado.

Inspiración visual y reglas generales: pantalla de carga y capturas de Nethergate aportadas por el jugador. Geometría, materiales, número y ubicación de las runas, tiempos, resistencia y daño son decisiones del prototipo. Juego local con nueve bots.

Código probado `4eae7b8`. Godot 4.6.3 Compatibility en Linux sin ventana. Nethergate 13/13 y Frontera 35/35. Una simulación con el jugador inactivo terminó en derrota a los 63,7 s. El servidor gráfico no pudo abrir la pantalla. Pendiente comprobar en Windows la legibilidad de las runas, el agua, el anuncio final y el ritmo de una partida humana.

## V0.5 T02 — Atlas y duelo LAN

F5 abre el atlas ilustrado. Elige un destino para leer el objetivo y entrar. Dragones y equipo abre el selector. Guía de modos resume los seis destinos jugables y explica los modos pendientes ARAM, Aventura y Capture Points de cinco puntos.

Para jugar entre dos PC, abre el mismo proyecto en ambos con Godot 4.6.3. En una misma red, elige Multijugador LAN → Abrir sala LAN. El anfitrión pulsa Crear sala y comparte la IP mostrada. El invitado introduce esa dirección y pulsa Unirme. La sala usa UDP 27940. Si Windows pide permiso al juego para la red local, permite redes privadas. WASD mueve al dragón, el cursor apunta y el clic izquierdo dispara. Cada dragón comienza con 100 PV. El primer derribo termina el duelo. Salir al atlas permite comenzar una sala nueva.

Las Agujas es un duelo entre Cobre y Jade con estadísticas iguales. El anfitrión resuelve movimiento, daño y resultado. Los mapas 5v5 mantienen sus nueve bots. Ilustración original generada para el atlas en esta entrega.

Código probado `ad7c032`, rama `feat/atlas-duelo`. Dos procesos Linux con ENet por 127.0.0.1 verificaron el selector, la conexión, movimiento, daño y resultados opuestos. Frontera 35/35 y Nethergate 13/13. Pendiente inspección gráfica y prueba entre dos PC Windows en una misma red.

## V0.6 — Códice y modos del atlas

Extrae el ZIP, importa `game/project.godot` en Godot 4.6.3 y pulsa F5. El Códice de los jinetes ofrece búsqueda por sección. El Pacto, Cinco bastiones, Halvalas y Mire Bog se seleccionan directamente en el mapa. Las cantidades de oro, tiempos y balance son provisionales.

Consulta `docs/obsidian/Wiki y cobertura jugable.md` para ver las fuentes, las diferencias y el alcance por modo.

Código local probado `edb41fe` en `feat/wiki-capture`. Godot 4.6.3 en Linux sin ventana. 23 comprobaciones del códice y los modos, 35 de Frontera, 13 de Nethergate, 51 del núcleo y 225 de equipamiento. En la simulación sin intervención, Captura y ARAM llegaron a derrota. El Pacto seguía en combate tras 179 segundos. Pendiente verificación gráfica y balance con jugadores en Windows.

## V0.8 · Fidelidad al original y equipo por defecto (PR #3 a #6)

Godot 4.6.3 Compatibility en Linux con xvfb (llvmpipe), `tools/run_all_tests.sh` completo y carpeta de datos temporal.

| PR | Commit | Suite | Pruebas nuevas | Evidencia visual |
|---|---|---|---|---|
| #3 Proving Grounds | `942876c` | 27/27 | — | Comparación con el original por zonas (privada) |
| #4 Nethergate | `d2f5db5` | 27/27 | — | Comparación con el original (privada) |
| #5 Controles y HUD | `629421b` | 28/28 | `test_control_scheme` 11/0 | HUD en PG, Nethergate, Capture Points y MOBA |
| #6 Equipo por defecto | `a5184de` | 29/29 | `test_guitar_aura` 18/0 | Jinete montada, guitarra y aura con aturdidos |
| #7 La jinete toca | ver PR #7 | 29/29 | `test_guitar_aura` 22/0 | Jinete con la guitarra al frente durante el aura |
| #8 MOBA | ver PR #8 | 29/29 | — (`test_codex_modes` cubre el MOBA) | Vista general, ambas bases y un carril |
| ZIP v0.8 | `ece740f` | `unzip -t` sin errores; importación limpia desde la extracción; `test_guitar_aura` 22/0, `test_codex_modes` y `test_proving_grounds` sin errores | — | — |
| #9 Capture Points y ARAM | ver PR #9 | 29/29 | — | Vista general, bases y carril de ambos mapas |
| #10 Titán | ver PR #10 | 30/30 | `test_titan` 11/0 | Titán aliado y rival de frente, en reposo y golpeando |
| #11 Titanes de las jaulas | ver PR #11 | 30/30 | `test_titan` 15/0 | Jaulas de demonio y serafín de perfil |
| #12 Rendimiento | ver PR #12 | 30/30 | — (`tools/perf/medir_escena.gd`) | Proving Grounds y Nethergate antes y después, iguales |
| ZIP v0.9 | `f67afe0` | `unzip -t` sin errores; importación limpia desde la extracción; `test_titan` 15/0, `test_guitar_aura` 22/0, `test_codex_modes` 23/0 y `test_nethergate` 13/0 | — | — |
| #13 Santuarios de Halvalas | ver PR #13 | 31/31 | `test_halvalas` 10/0 | Santuarios de obsidiana a ambos lados de la calle |
| #14 Sonido | ver PR #14 | 32/32 | `test_sfx` 15/0 | Envolventes de los WAV revisadas con script (sin escucha) |
| #15 Volumen | ver PR #15 | 32/32 | `test_sfx` 21/0 | Cabecera del atlas a 1280×720, sin desbordes |
| #16 Música | ver PR #16 | 32/32 | `test_sfx` 24/0 | Duración, volumen medio y empalme del bucle revisados con script |
| #17 Resistencia | ver PR #17 | — | `tools/qa/resistencia.gd` | 7 modos, 2 min solos y 6 min de MOBA: 0 errores de script; tabla en `docs/ESTADO.md` |
| #18 Mejoras del MOBA | ver PR #18 | 33/33 | `test_moba_mejoras` 10/0 | Panel de mejora sobre la barra |
| #19 Mejoras de Capture Points | ver PR #19 | 34/34 | `test_capture_mejoras` 6/0 | — |
| #20 Hechizos | ver PR #20 | 35/35 | `test_hechizos` 10/0 | Barra con D (Blink) y F (Rejuvenate) |
| #21 Selector de hechizos | ver PR #21 | 35/35 | `test_hechizos` 22/0 | Selector a 1280×720 y 960×540 dentro de la ventana |
| ZIP v1.0 | `bd79d27` | `unzip -t` sin errores; importación limpia desde la extracción; `test_hechizos` 22/0, `test_sfx` 24/0, `test_moba_mejoras` 10/0, `test_halvalas` 10/0 y `test_titan` 15/0 | — | — |
| #22 Guardar elección | ver PR #22 | 36/36 | `test_guardar_eleccion` 6/0 | — |
| #23 Guía del juego | ver PR #23 | 36/36 | — | Guía abierta a 1280×720: diálogo de 577 px, dentro de la ventana |
| #24 Titanes en la galería | ver PR #24 | 36/36 | `test_gallery` 84/0 | Serafín en la galería, encuadrado completo |
| #25 Jinete en la galería | ver PR #25 | 36/36 | — | Cobre con la jinete y la guitarra en la galería |
| #26 Jinete en LAN | ver PR #26 | 36/36 | `test_lan_duel` (anfitrión e invitado) | — |
| #27 Tesoro de Halvalas | ver PR #27 | 36/36 | `test_halvalas` 14/0 | Base rival con santuarios, tesoro y jaula |
| #115 Burbujas de Carpa | ver PR #115 | 89/89 pasan | `test_carpa` 18/0, `test_tifon` 17/0, `test_sfx` 31/0, `test_ataque_w` 10/0 | — |
| ZIP v3.1 | `9477cf3` | `unzip -t` sin errores; importación limpia desde la extracción (0 errores); `test_carpa` 16/0, `test_tifon` 17/0 y `test_dragon_selection` 126/0 pasan | — | — |
| #114 Carpa | ver PR #114 | 89/89 pasan | `test_carpa` 16/0, `test_dragon_profiles` 66/0, `test_dragon_selection` 126/0, `test_previa` 20/0, `test_aram_azar` 7/0, `test_tifon` 17/0, `test_onix` 10/0, `test_ataque_w` 10/0, `test_equipment` 225/0 | Selector con seis tarjetas (711 px) y previa con Carpa (capturas 1280×720) |
| #113 Atlas nítido | ver PR #113 | 88/88 pasan | `test_previa` 20/0 | Atlas con los dragones nítidos (captura 1280×720) |
| ZIP v3.0 | `403aa46` | `unzip -t` sin errores; importación limpia desde la extracción (0 errores); `test_tifon` 17/0, `test_estelas` 7/0, `test_dragon_selection` 111/0 y `test_hud_duelo_window` 17/0 pasan | — | — |
| #112 Sonido y retrato de Tifón | ver PR #112 | 88/88 pasan | `test_tifon` 17/0, `test_sfx` 30/0, `test_retratos_window` 12/0 | Retratos de Tifón y Ónix ampliados; barra de acciones con Tifón (capturas) |
| #111 Tifón jugable | ver PR #111 | 88/88 pasan | `test_tifon` 16/0, `test_dragon_profiles` 65/0, `test_dragon_selection` 111/0, `test_previa` 19/0, `test_ataque_w` 10/0, `test_frontier` 35/0, `test_beacon_arena` 15/0, `test_nethergate` 13/0, `test_siege_arena` 32/0 | Selector con cinco tarjetas y previa con Tifón (capturas 1280×720) |
| #110 Tifón | ver PR #110 | 88/88 pasan | `test_tifon` 10/0, `test_onix` 10/0, `test_aram_azar` 6/0, `test_previa` 19/0, `test_frontier` 35/0, `test_nethergate` 13/0, `test_gallery` 88/0, `test_retratos_window` 12/0 | Tifón con la jinete en dos fases del vuelo y visto desde arriba (capturas 1280×720) |
| #109 Pulido ARAM | ver PR #109 | 87/87 pasan | `test_aram_azar` 5/0, `test_aram_niveles` 8/0, `test_codex_modes` 24/0; `medir_escena` MOBA 1111 llamadas, ARAM 941, Capture Points 808 | — |
| #108 Estelas y sonidos | ver PR #108 | 86/86 pasan | `test_estelas` 7/0, `test_sfx` 29/0, `test_sentinela` 12/0, `test_onix` 10/0, `test_presentation` 49/0 | Estelas de un bot y del jugador en el MOBA (captura 1280×720) |
| ZIP v2.9 | `e7225ce` | `unzip -t` sin errores; importación limpia desde la extracción (0 errores); `test_onix` 10/0, `test_tridente` 6/0, `test_nucleo` 11/0 y `test_torreta` 13/0 pasan | — | — |
| #107 Tridente | ver PR #107 | 85/85 pasan | `test_tridente` 6/0, `test_armas_jinete` 13/0, `test_guitar_aura` 22/0, `test_r_arma` 8/0, `test_equipment` 225/0, `test_previa` 19/0, `test_dragon_selection` 96/0 | Jinete con el tridente; previa y selector con cuatro armas (capturas 1280×720) |
| #106 HUD de duelo | ver PR #106 | 84/84 pasan | `test_hud_duelo_window` 17/0, `test_mire_bog` 9/0, `test_arena_isla` 10/0, `test_codex_modes` 24/0 | Santuario y Mire Bog con el HUD del original (capturas 1280×720) |
| #105 Ónix | ver PR #105 | 83/83 pasan | `test_onix` 10/0, `test_sentinela` 12/0, `test_dragon_profiles` 64/0, `test_dragon_selection` 96/0, `test_ataque_w` 10/0, `test_previa` 19/0, `test_acabado_dragones` 13/0, `test_retratos_window` 10/0 | Ónix con la jinete, previa del MOBA con Ónix y «Elige tu dragón» con cuatro tarjetas (707 px de alto) |
| #104 Torretas modeladas | ver PR #104 | 82/82 pasan | `test_torreta` 13/0, `test_capture_mejoras` 6/0, `test_proving_grounds` sin fallos | Torretas de un punto ocupado en Capture Points (captura 1280×720) |
| #103 Núcleo modelado | ver PR #103 | 81/81 pasan (incluye los cambios de #102) | `test_nucleo` 11/0, `test_siege_arena` 29/0, `test_frontier` 35/0, `test_keep_gate` 7/0, `test_moba_escudo` 10/0 | Núcleos de La Caldera con y sin escudo (capturas 1280×720) |
| ZIP v2.8 | `9219a9d` | `unzip -t` sin errores; importación limpia desde la extracción (0 errores); `test_sentinela` 12/0, `test_pociones` 11/0, `test_balista` 9/0 y `test_dragon_selection` 81/0 pasan | — | — |
| #102 Sentinela jugable y pociones | ver PR #102 | 78/80 en la primera pasada; tras acortar la descripción de Sentinela, los dos que fallaban pasan por separado (`test_v02_window` 947/0, `test_equipment_window` 2004/0) | `test_sentinela` 12/0, `test_pociones` 11/0, `test_dragon_selection` 81/0, `test_dragon_profiles` 63/0, `test_previa` 19/0, `test_ataque_w` 10/0, `test_torres_elementales` 13/0 | Sentinela con jinete y martillo, pociones y arco de hielo (captura 1280×720); «Elige tu dragón» con tres tarjetas |
| ZIP v2.7 | `9a18be3` | `unzip -t` sin errores; importación limpia desde la extracción (0 errores); `test_obelisco` 6/0 y `test_r_arma` 8/0 pasan | — | — |
| #101 Ballesta modelada | ver PR #101 | 79/79 pasan | `test_balista` 9/0 | Ballesta con saeta cargada y saeta en vuelo (captura 1280×720) |
| #100 Santuario y obelisco modelados | ver PR #100 | 79/79 | `test_obelisco` 10/0 | Santuario y obelisco en un escenario limpio (captura 1280×720); MOBA: 1084 llamadas de dibujo |
| #99 R por arma | ver PR #99 | 79/79 | `test_r_arma` 8/0 | — |
| ZIP v2.6 | `e3be8f3` | `unzip -t` sin errores; importación limpia desde la extracción (0 errores); `test_ataque_w` 10/0, `test_runas` 19/0 y `test_hud_original` 16/0 pasan | — | — |
| #98 Icono de la W | ver PR #98 | 78/78 | `test_ataque_w` 10/0 | Barra de Jade en el MOBA (captura 1280×720) |
| #97 Ataque W propio | ver PR #97 | 78/78 | `test_ataque_w` 7/0 | Explosión de la W de Cobre sobre dos rivales (captura 1280×720) |
| ZIP v2.5 | `d656374` | `unzip -t` sin errores; importación limpia desde la extracción (0 errores); `test_runas` 19/0, `test_anillo_alcance` 5/0, `test_mana` 10/0 y `test_clic_para_mover` 6/0 pasan | — | — |
| #96 Clic para mover | ver PR #96 | 77/77 | `test_clic_para_mover` 6/0; `test_control_scheme` 16/0 | — |
| #95 Anillo de alcance | ver PR #95 | 76/76 | `test_anillo_alcance` 5/0 | Anillo de la torre de fuego rival con Cobre dentro (captura 1280×720) |
| #94 Páginas de runas | ver PR #94 | 75/75 | `test_runas` 19/0 | Pantalla previa del MOBA con las tres páginas (captura 1280×720) |
| #93 Runas | ver PR #93 | 74/75 en la pasada completa; `test_mana` esperaba 110 de maná máximo sin contar las runas, se corrigió y pasa sola (10/0) | `test_runas` 10/0 | Indicador «Runas 14/30» en el HUD del MOBA (captura 1280×720) |
| #92 Regeneración de vida | ver PR #92 | 74/74 | `test_mana` 10/0 | — |
| ZIP v2.3 | `081c811` | `unzip -t` sin errores; importación limpia desde la extracción (0 errores); `test_hud_original` 16/0, `test_alcances` 12/0, `test_torres_elementales` 13/0, `test_hechizos` 36/0, `test_mana` 8/0, `test_aliento_dragon` 9/0 y `test_retratos_window` 8/0 pasan | — | — |
| ZIP v2.2 | `1d12f72` | `unzip -t` sin errores; importación limpia desde la extracción (0 errores); `test_hechizos` 36/0, `test_hud_original` 16/0 y `test_mana` 8/0 pasan | — | — |
| #90 Estallido de la R | ver PR #90 | 74/74 | `test_hud_original` 16/0; `test_pulse` 78/0 | Estallido alrededor de Cobre (captura 1280×720) |
| #89 Efectos de los hechizos | ver PR #89 | 74/74 | `test_hechizos` 36/0 | Rejuvenate sobre Cobre en el MOBA (captura 1280×720) |
| #88 Nivel de los aliados | ver PR #88 | 74/74 | `test_hud_original` 15/0 | Lista del equipo con niveles 1, 3 y 5 (captura 1280×720) |
| #87 Maná por nivel | ver PR #87 | 74/74 | `test_mana` 8/0 | — |
| ZIP v2.1 | `0891db3` | `unzip -t` sin errores; importación limpia desde la extracción (0 errores); `test_aliento_dragon` 9/0, `test_subida_nivel` 5/0, `test_mana` 6/0 y `test_nethergate_niveles` 6/0 pasan | — | — |
| #86 Aliento del dragón | ver PR #86 | 74/74 | `test_aliento_dragon` 9/0; `test_equipment` 225/0; `test_siege_arena` 32/0 | Ráfaga de fuego de Cobre en el MOBA (captura 1280×720) |
| #85 Subida de nivel | ver PR #85 | 73/73 | `test_subida_nivel` 5/0 | Anillo y aviso sobre Cobre en el MOBA (captura 1280×720) |
| #84 Maná del original | ver PR #84 | 72/72 | `test_mana` 6/0 | — |
| #83 Niveles en Nethergate | ver PR #83 | 71/71 | `test_nethergate_niveles` 6/0; `test_aram_niveles` 8/0; `test_halvalas` 14/0; `test_nethergate` 13/0 | — |
| ZIP v2.0 | `a7601f8` | `unzip -t` sin errores; importación limpia desde la extracción (0 errores); `test_torres_elementales` 13/0, `test_aram_niveles` 8/0, `test_hechizos` 33/0, `test_sfx` 26/0 y `test_retratos_window` 8/0 pasan | — | — |
| #82 Sonidos de rayo y portal | ver PR #82 | 70/70 | `test_sfx` 26/0; `test_hechizos` 33/0; `test_torres_elementales` 13/0 | Envolventes revisadas con script; WAV anteriores idénticos (`cmp`) |
| #81 Emblemas de las torres | ver PR #81 | 70/70 | `test_torres_elementales` 12/0 | Base aliada del MOBA con los emblemas y el minimapa (captura 1280×720) |
| #80 Portal de Recall | ver PR #80 | 70/70 | `test_hechizos` 31/0 | Portal bajo Cobre en el MOBA (captura 1280×720) |
| #79 Niveles en Halvalas | ver PR #79 | 70/70 | `test_aram_niveles` 8/0 | HUD de Halvalas con nivel 2, banco 50/75 y árbol de mejoras (captura 1280×720) |
| #78 Retratos 3D | ver PR #78 | 69/69 | `test_retratos_window` 8/0 | Lista del equipo y barra del MOBA; retrato en escena vacía y en partida (capturas) |
| #77 Torres elementales | ver PR #77 | 68/68 | `test_torres_elementales` 11/0 | Rayos de la torre del carril inferior sobre tres dragones (captura 1280×720) |
| ZIP v1.9 | `24d1d5a` | `unzip -t` sin errores; importación limpia desde la extracción (0 errores); `test_hud_original` 14/0, `test_alcances` 12/0, `test_hechizos` 28/0 y `test_moba_mejoras` 10/0 pasan | — | — |
| #76 Alcances y proyectiles buscadores | ver PR #76 | 64/67 en la pasada completa; las 3 que fallaron (expectativas de prueba) se corrigieron y pasan solas: `test_dragon_profiles` 62/0, `test_siege_arena` 32/0, `test_t04_window` 49/0 | `test_alcances` 12/0 | — |
| #75 HUD y controles del original | ver PR #75 | 66/66 | `test_hud_original` 14/0; `test_hechizos` 28/0; `test_control_scheme` 15/0; `test_match_state` 51/0; `test_moba_mejoras` 10/0; `test_capture_mejoras` 6/0 | Barra, árbol de mejoras, oro y equipo en el MOBA y Proving Grounds (capturas 1280×720) |
| ZIP v1.8 | `a577967` | `unzip -t` sin errores; importación limpia desde la extracción (0 errores); `test_torre_nether`, `test_anuncios`, `test_vitrina`, `test_emblema`, `test_acabado_dragones` y `test_marcadores_atlas` pasan | — | — |
| #74 Marcadores del atlas | ver PR #74 | 65/65 | `test_marcadores_atlas` 5/0; `test_codex_modes` 24/0 | Atlas (captura 1280×720) |
| #73 Bastiones sobre peñascos | ver PR #73 | 64/64 | `test_rocas_flotantes` 9/0 | Vista general de Capture Points (captura 1280×720) |
| #72 Islas de los carriles | ver PR #72 | 64/64 | `test_rocas_flotantes` 9/0; `medir_escena` MOBA 266-269 ms (antes 262-269) | Vista general y centro del carril (capturas 1280×720) |
| #71 Acabado de las escamas | ver PR #71 | 64/64 | `test_acabado_dragones` 10/0 | Vista previa y carril del MOBA (capturas 1280×720) |
| #70 Bruma de la vitrina | ver PR #70 | 63/63 | `test_vitrina` 6/0 | Vista previa del MOBA (captura 1280×720) |
| #69 Emblema de victoria | ver PR #69 | 63/63 | `test_emblema` 5/0; `test_frontier` 35/0; `test_nethergate` 13/0 | Victoria y derrota dibujadas (captura 1280×720) |
| #68 Vitrina con estrado | ver PR #68 | 62/62 | `test_vitrina` 5/0 | Vista previa del MOBA (capturas 1280×720), vista previa en Blender |
| #67 Anuncios de partida | ver PR #67 | 61/61 | `test_anuncios` 5/0 | Banda verde y roja en Nethergate (capturas 1280×720) |
| #66 Mantos de follaje | ver PR #66 | 60/60 | `test_follaje` 6/0; `medir_escena` Nethergate 306-320 ms (antes 294-323) | Cuatro vistas del cañón (capturas 1280×720) |
| #65 Torres de Nethergate | ver PR #65 | 60/60 | `test_torre_nether` 5/0 | Torre aliada en el cañón (captura 1280×720) |
| ZIP v1.7 | `40fc236` | `unzip -t` sin errores; importación limpia desde la extracción (0 errores); `test_jaula`, `test_keep_gate`, `test_cristales`, `test_rocas_flotantes`, `test_gargolas`, `test_obelisco` y `test_rio_lava` pasan | — | — |
| #64 Tesoro en Nethergate | ver PR #64 | 59/59 | `test_meseta_nethergate` 5/0; `test_follaje` 5/0; `medir_escena` Nethergate sin empeorar (medición ruidosa: 290-358 ms) | Base aliada con tesoro, cristales y copa dorada (captura 1280×720) |
| #63 Río de lava | ver PR #63 | 59/59 | `test_rio_lava` 7/0; `medir_escena` PG 234-237 ms (antes 225-226) | Base enemiga de PG (captura 1280×720) |
| #62 Obelisco con losas | ver PR #62 | 58/58 | `test_obelisco` 6/0; `medir_escena` PG 237 ms (antes 231), MOBA 278 ms (antes 280) | Obelisco y peñascos cuarteados (captura 1280×720), vista previa en Blender |
| #61 Gárgolas de la plaza | ver PR #61 | 57/57 | `test_gargolas` 18/0; `medir_escena` PG 224-226 ms (antes 216-222) | Borde de la plaza con gárgola y chorro (capturas 1280×720), vista previa en Blender |
| #60 Rocas flotantes | ver PR #60 | 56/56 | `test_rocas_flotantes` 9/0; `medir_escena` PG 246 ms (antes 241), MOBA 266 ms (antes 270) | Ruta de PG entre peñascos (captura 1280×720) y estudio |
| #59 Cristales de Nethergate | ver PR #59 | 55/55 | `test_cristales` 4/0; `medir_escena` Nethergate 278-279 ms (antes 275-278), 827 llamadas (antes 870) | Meseta aliada con los dos campos (captura 1280×720) |
| #58 Keep Gate modelada | ver PR #58 | 54/54 | `test_keep_gate` 7/0; `medir_escena` Nethergate 276-294 ms (antes 281-291), 870 llamadas (antes 931) | Keep Gate aliada (capturas 1280×720) |
| #57 Meseta de Nethergate | ver PR #57 | 53/53 | `test_meseta_nethergate` 4/0; `medir_escena` Nethergate 282-292 ms (antes 292-297) | Meseta aliada con portal (capturas 1280×720) |
| #56 Jaula modelada | ver PR #56 | 52/52 | `test_jaula` 12/0; `medir_escena` PG 240-269 ms (antes 268-274) | Jaulas aliada y rival de PG (capturas 1280×720) |
| #55 Adoquín de medallones | ver PR #55 | 51/51 | `test_adoquin_medallones` 7/0; `medir_escena` PG 224-249 ms, MOBA 291-337 ms | Plaza de PG, bases del MOBA y cañón de Nethergate (capturas 1280×720) |
| ZIP v1.6 | `c475292` | `unzip -t` sin errores; importación limpia desde la extracción (0 errores); `test_follaje`, `test_tesoro`, `test_pedestales` y `test_agua_nethergate` pasan | — | — |
| #54 Tesoro modelado | ver PR #54 | 50/50 | `test_tesoro` 6/0; `medir_escena` PG 231 ms (antes 232), MOBA 272-283 ms (antes 277-280) | Tesoro de PG y base aliada del MOBA (capturas 1280×720) |
| #53 Pedestales con medallones | ver PR #53 | 49/49 | `test_pedestales` 4/0; `medir_escena` Nethergate: 289-292 ms | Pedestal neutral y capturado (capturas 1280×720) |
| #52 Agua de Nethergate | ver PR #52 | 48/48 | `test_agua_nethergate` 5/0; `medir_escena` Nethergate: mediana 302 ms (antes 291-298) | Vista del cañón con agua y bruma (captura 1280×720) |
| #51 Follaje de Nethergate | ver PR #51 | 47/47 | `test_follaje` 5/0; `medir_escena` Nethergate: 291-298 ms (antes 286-294) | Pedestales, centro y pared del cañón (capturas 1280×720) |
| #50 Jinete viva | ver PR #50 | 46/46 | `test_jinete_vivo` 4/0; `test_guitar_aura` 22/0 | — |
| #49 Titanes en movimiento | ver PR #49 | 45/45 | `test_titan` 15/0; hojas de contacto de Walk, Attack e Idle | — |
| ZIP v1.5 | `e8c4f37` | `unzip -t` sin errores; importación limpia desde la extracción (0 errores); `test_presentation`, `test_guitar_aura` y `test_armas_jinete` pasan (ventana) | — | — |
| #48 Dragones v3 | ver PR #48 | 45/45 | Hojas de contacto de Flight, Attack y Death; `test_guitar_aura` comprueba 27 huesos | Vuelo de los tres dragones y previa (capturas 1280×720) |
| #47 Tejados de Halvalas | ver PR #47 | 45/45 | — | Vista general de la calle (captura 1280×720) |
| #46 Bases modeladas | ver PR #46 | 45/45 | `medir_escena` MOBA: 254 ms (antes 243) | Bases aliada y rival del MOBA y de Capture Points (capturas 1280×720) |
| ZIP v1.4 | `36fcba8` | `unzip -t` sin errores; importación limpia desde la extracción (0 errores); `test_humo`, `test_nethergate`, `test_proving_grounds` y `test_halvalas` pasan | — | — |
| #45 Muros con runas | ver PR #45 | 45/45 | — | Meseta rival con portal (captura 1280×720) |
| #44 Costra de lava | ver PR #44 | 45/45 | — | Base enemiga y jaula (captura 1280×720) |
| #43 Obelisco con espiral | ver PR #43 | 45/45 | — | Obelisco (captura 1280×720) |
| #42 Humo de Proving Grounds | ver PR #42 | 45/45 | `test_humo` 7/0 | Columna junto al obelisco (captura 1280×720) |
| #41 Casas de Halvalas | ver PR #41 | 44/44 | `medir_escena` ARAM: 252 ms (antes 239) | Vista general de la calle (captura 1280×720) |
| #40 Base de Proving Grounds | ver PR #40 | 44/44 | `medir_escena` Proving Grounds: 213 ms (antes 208) | Base norte y sur (capturas 1280×720) |
| #39 Pilares de Nethergate | ver PR #39 | 44/44 | `medir_escena` Nethergate: 268 ms (antes 227) | Base, cañón y pedestales (capturas 1280×720) |
| #38 Torres de la Caldera | ver PR #38 | 44/44 | — | Caldera y Frontera (capturas 1280×720) |
| ZIP v1.3 | `112d2cf` | `unzip -t` sin errores; importación limpia desde la extracción (0 errores); `test_previa` 19/0 (ventana), `test_codex_modes` 24/0 | — | — |
| #37 Estilo de la selección | ver PR #37 | 44/44 | `test_equipment_window`, `test_t04_window` y `test_v02_window` sin cambios de disposición | Pantalla de selección (captura 1280×720) |
| #36 Lobby ARAM y LAN | ver PR #36 | 44/44 | `test_codex_modes` 24/0 (incluye la previa del sorteo) | Lobby de ARAM y duelo LAN (capturas 1280×720) |
| ZIP v1.2 | `f44f621` | `unzip -t` sin errores; importación limpia desde la extracción (0 errores); `test_previa` 19/0 (ventana), `test_mire_bog` 9/0, `test_arena_isla` 10/0 y `test_armas_jinete` 13/0 | — | — |
| #35 Previa, carga y atlas | ver PR #35 | 44/44 | `test_previa` 19/0 (ventana); `test_codex_modes` 23/0; `test_flight_lab` 7/0; `test_proving_grounds` 0 fallos | Carga, atlas con dragones y previa con Ascua (capturas 1280×720) |
| #34 Mire Bog pantano | ver PR #34 | 43/43 | `test_mire_bog` 9/0; `test_codex_modes` 23/0; `medir_escena` Mire Bog: 71 ms (antes 44) | Vista de la aldea y del anciano (capturas 1280×720) |
| #33 Arena isla | ver PR #33 | 42/42 | `test_arena_isla` 10/0; `test_equipment_window` 1971/0 en 377 s; `medir_escena` arena: 67 ms (antes 48) | Arena de vuelo y Santuario (capturas 1280×720) |
| #32 Armas de la jinete | ver PR #32 | 41/41 | `test_armas_jinete` 13/0; `test_guitar_aura` 22/0; `test_gallery` 84/0; `test_presentation` 49/0 | Jinete con martillo y con ascua (capturas 1280×720) |
| ZIP v1.1 | `8b1d7a4` | `unzip -t` sin errores; importación limpia desde la extracción (0 errores); `test_moba_escudo` 10/0, `test_balista` 8/0, `test_pociones` 8/0 y `test_portales` 8/0 | — | — |
| #31 Portales de Capture Points | ver PR #31 | 40/40 | `test_portales` 8/0; `test_codex_modes` 23/0; `test_capture_mejoras` 6/0 | Base aliada y portales de lado (capturas 1280×720) |
| #30 Pociones de ARAM | ver PR #30 | 39/39 | `test_pociones` 8/0; `test_codex_modes` 23/0 | Matraces verdes y azules (captura 1280×720) |
| #29 Saeta de la balista | ver PR #29 | 38/38 | `test_balista` 8/0; `test_halvalas` 14/0 | Saeta en vuelo con estela (captura 1280×720) |
| #28 Escudo de la jaula | ver PR #28 | 37/37 | `test_moba_escudo` 10/0; resistencia de 6 min sin errores | — |

- En el #6, la primera ejecución dio 21/29 por el cambio de arma por defecto, y la segunda 28/29 por `test_v02_window`. Las causas y soluciones están en [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md).
- `test_presentation` 49/0 con Cobre v2; `test_equipment` 225/0; `test_pulse` 78/0.
- Pendiente: Windows nativo, rendimiento en GPU de laptop y balance del aura con jugadores.

