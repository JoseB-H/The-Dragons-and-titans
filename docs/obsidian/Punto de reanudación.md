# Punto de reanudación

[Wiki y cobertura jugable](Wiki%20y%20cobertura%20jugable.md) · [Bitácora de validación](Bit%C3%A1cora%20de%20validaci%C3%B3n.md) · [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md)

## Diciembre 2026 · Fidelidad al original y equipo por defecto (empieza aquí)

**Estado al 14 de diciembre de 2026:** `main` = v0.7.1 + Fase 0 (`cbe893c`). Encima hay ciento trece PR abiertos **apilados**, que se fusionan en este orden:

| Orden | PR | Rama | Contenido | Nota |
|---|---|---|---|---|
| 1 | #3 | `feat/fidelidad-proving-grounds` | Proving Grounds como el original | [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) |
| 2 | #4 | `feat/fidelidad-nethergate` | Nethergate como el original y arreglo del `WorldEnvironment` | [Fidelidad Nethergate](Fidelidad%20Nethergate.md) |
| 3 | #5 | `feat/controles-hud-original` | Esquema de controles original y HUD original | [Controles y HUD original](Controles%20y%20HUD%20original.md) |
| 4 | #6 | `feat/equipo-cobre-jinete` | Cobre v2, jinete, guitarra y aura que aturde | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 5 | #7 | `feat/jinete-toca-guitarra` | La jinete toca la guitarra durante el aura | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 6 | #8 | `feat/fidelidad-moba` | MOBA con las piezas del tutorial | [Fidelidad MOBA](Fidelidad%20MOBA.md) |
| 7 | #9 | `feat/fidelidad-capture-aram` | Capture Points y Halvalas | [Fidelidad Capture Points y ARAM](Fidelidad%20Capture%20Points%20y%20ARAM.md) |
| 8 | #10 | `feat/titan-modelo` | Titán de piedra con modelo propio | [Titán con modelo propio](Tit%C3%A1n%20con%20modelo%20propio.md) |
| 9 | #11 | `feat/titanes-jaula` | Titanes de las jaulas (demonio y serafín) | [Titán con modelo propio](Tit%C3%A1n%20con%20modelo%20propio.md) |
| 10 | #12 | `perf/optimizar-escenarios` | Escenarios más ligeros de dibujar | [Rendimiento de escenarios](Rendimiento%20de%20escenarios.md) |
| 11 | #13 | `feat/santuarios-halvalas` | Santuarios que alimentan la jaula en ARAM | [Fidelidad Capture Points y ARAM](Fidelidad%20Capture%20Points%20y%20ARAM.md) |
| 12 | #14 | `feat/sonido` | Primer sonido: efectos propios y viento | [Sonido propio](Sonido%20propio.md) |
| 13 | #15 | `feat/volumen` | Control de volumen en el atlas | [Sonido propio](Sonido%20propio.md) |
| 14 | #16 | `feat/musica` | Música original del atlas y de batalla | [Sonido propio](Sonido%20propio.md) |
| 15 | #17 | `qa/resistencia` | Prueba de resistencia de los modos | [Bitácora de validación](Bit%C3%A1cora%20de%20validaci%C3%B3n.md) |
| 16 | #18 | `feat/mejoras-moba` | Niveles (máximo 15) y puntos de mejora en el MOBA | [Niveles y mejoras del MOBA](Niveles%20y%20mejoras%20del%20MOBA.md) |
| 17 | #19 | `feat/mejoras-capture` | Lo mismo en Capture Points y panel compartido | [Niveles y mejoras del MOBA](Niveles%20y%20mejoras%20del%20MOBA.md) |
| 18 | #20 | `feat/hechizos` | Hechizos D y F: Blink y Rejuvenate | [Hechizos](Hechizos.md) |
| 19 | #21 | `feat/selector-hechizos` | Selector de hechizos, Iron Hide e Immunity | [Hechizos](Hechizos.md) |
| 20 | #22 | `feat/guardar-eleccion` | Recordar la elección y aislar los datos de cada prueba | [Bitácora de validación](Bit%C3%A1cora%20de%20validaci%C3%B3n.md) |
| 21 | #23 | `feat/guia-juego` | «Cómo jugar» en la guía y guía con desplazamiento | [Bitácora de validación](Bit%C3%A1cora%20de%20validaci%C3%B3n.md) |
| 22 | #24 | `feat/galeria-titanes` | Titanes en la galería 3D | [Titán con modelo propio](Tit%C3%A1n%20con%20modelo%20propio.md) |
| 23 | #25 | `feat/galeria-jinete` | La jinete en la galería 3D | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 24 | #26 | `feat/lan-jinete` | La jinete en el duelo LAN | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 25 | #27 | `feat/tesoro-halvalas` | Tesoro de Halvalas que limpia estados | [Fidelidad Capture Points y ARAM](Fidelidad%20Capture%20Points%20y%20ARAM.md) |
| 26 | #28 | `feat/escudo-jaula` | Escudo de la jaula del MOBA como medidor | [Fidelidad MOBA](Fidelidad%20MOBA.md) |
| 27 | #29 | `feat/saeta-balista` | Saeta de balista con modelo, retroceso y sonido | [Fidelidad Capture Points y ARAM](Fidelidad%20Capture%20Points%20y%20ARAM.md) |
| 28 | #30 | `feat/pociones-aram` | Pociones de ARAM con forma de matraz | [Fidelidad Capture Points y ARAM](Fidelidad%20Capture%20Points%20y%20ARAM.md) |
| 29 | #31 | `feat/portales-capture` | Teletransportadores de Capture Points con runa, haz y número | [Fidelidad Capture Points y ARAM](Fidelidad%20Capture%20Points%20y%20ARAM.md) |
| 30 | #32 | `feat/armas-jinete` | Martillo astral y Ascua con modelo, a la espalda de la jinete | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 31 | #33 | `feat/arena-isla` | Arena de vuelo y Santuario con el kit; balizas con runa | [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) |
| 32 | #34 | `feat/pantano-mire-bog` | Mire Bog como pantano con modelos propios | [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) |
| 33 | #35 | `feat/previa-carga-atlas` | Previa de dragón y arma, pantalla de carga y dragones en el atlas | [Menús y carga](Men%C3%BAs%20y%20carga.md) |
| 34 | #36 | `feat/pulido-menus` | Lobby de ARAM con previa 3D; duelo LAN sobre la plaza del kit | [Menús y carga](Men%C3%BAs%20y%20carga.md) |
| 35 | #37 | `feat/estilo-seleccion` | «Dragones y equipo» con la paleta del HUD | [Menús y carga](Men%C3%BAs%20y%20carga.md) |
| 36 | #38 | `feat/torres-caldera` | Torres de obsidiana en la Caldera y en Frontera | [Fidelidad MOBA](Fidelidad%20MOBA.md) |
| 37 | #39 | `feat/pilares-nethergate` | Cañón de Nethergate con pilares de roca modelados | [Fidelidad Nethergate](Fidelidad%20Nethergate.md) |
| 38 | #40 | `feat/base-proving-grounds` | Base de Proving Grounds con fachada y cúpulas modeladas | [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) |
| 39 | #41 | `feat/casas-halvalas` | Calles de Halvalas con casas modeladas | [Fidelidad Capture Points y ARAM](Fidelidad%20Capture%20Points%20y%20ARAM.md) |
| 40 | #42 | `feat/humo-proving-grounds` | Columnas de humo en Proving Grounds | [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) |
| 41 | #43 | `feat/obelisco-pg` | Obelisco sobre roca modelada con espiral de piedra | [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) |
| 42 | #44 | `feat/costra-lava` | Base enemiga con placas de costra y lava en las grietas | [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) |
| 43 | #45 | `feat/muros-runas-nethergate` | Muros con runas en las mesetas de Nethergate | [Fidelidad Nethergate](Fidelidad%20Nethergate.md) |
| 44 | #46 | `feat/bases-modeladas` | Bases del MOBA y de Capture Points con fachadas y torres modeladas | [Fidelidad MOBA](Fidelidad%20MOBA.md) |
| 45 | #47 | `feat/tejados-halvalas` | Casas bajas modeladas en el lado cercano de Halvalas | [Fidelidad Capture Points y ARAM](Fidelidad%20Capture%20Points%20y%20ARAM.md) |
| 46 | #48 | `feat/dragones-v3` | Dragones v3: 27 huesos y animación horneada | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 47 | #49 | `feat/titanes-movimiento` | Titanes con movimiento v2 y alas articuladas | [Titán con modelo propio](Tit%C3%A1n%20con%20modelo%20propio.md) |
| 48 | #50 | `feat/jinete-vivo` | Jinete que se inclina, rebota y da un respingo | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 49 | #51 | `feat/follaje-nethergate` | Matas colgantes, copas de árbol y matas redondas en Nethergate | [Fidelidad Nethergate](Fidelidad%20Nethergate.md) |
| 50 | #52 | `feat/agua-nethergate` | Agua con destellos y bruma clara en el cañón | [Fidelidad Nethergate](Fidelidad%20Nethergate.md) |
| 51 | #53 | `feat/pedestales-medallones` | Discos de cuatro medallones y aro de tachones en los pedestales | [Fidelidad Nethergate](Fidelidad%20Nethergate.md) |
| 52 | #54 | `feat/tesoro-modelado` | Tesoro con borde de bloques, colmillos de cristal, haces hacia fuera y monedas | [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) |
| 53 | #55 | `feat/adoquin-medallones` | Medallones de adoquín gris en anillos y agua azul con ondas | [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) |
| 54 | #56 | `feat/jaula-modelada` | Jaula del titán con barrotes curvos y rayos | [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) |
| 55 | #57 | `feat/meseta-nethergate` | Losas sueltas sobre tierra y portal en llamas en las mesetas | [Fidelidad Nethergate](Fidelidad%20Nethergate.md) |
| 56 | #58 | `feat/keep-gate-modelada` | Keep Gate de bloques facetados con puerta de tablones | [Fidelidad Nethergate](Fidelidad%20Nethergate.md) |
| 57 | #59 | `feat/cristales-nethergate` | Campos de cientos de púas de cristal en las mesetas | [Fidelidad Nethergate](Fidelidad%20Nethergate.md) |
| 58 | #60 | `feat/rocas-flotantes` | Peñascos flotantes facetados y oscuros | [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) |
| 59 | #61 | `feat/gargolas-plaza` | Gárgolas de dragón con chorro de bruma en el borde de la plaza | [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) |
| 60 | #62 | `feat/obelisco-losas` | Obelisco con corona de losas y roca cuarteada | [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) |
| 61 | #63 | `feat/rio-lava` | Río de lava entre explanadas de losas de basalto | [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) |
| 62 | #64 | `feat/base-nethergate-tesoro` | Tesoro y copas doradas en las bases de Nethergate | [Fidelidad Nethergate](Fidelidad%20Nethergate.md) |
| 63 | #65 | `feat/torre-nethergate` | Torres de dado con gemas y cristal en rombo | [Fidelidad Nethergate](Fidelidad%20Nethergate.md) |
| 64 | #66 | `feat/mantos-follaje` | Mantos de follaje sobre las paredes del cañón | [Fidelidad Nethergate](Fidelidad%20Nethergate.md) |
| 65 | #67 | `feat/anuncios-partida` | Banda de anuncios al tomar puntos e invocar al titán | [Controles y HUD original](Controles%20y%20HUD%20original.md) |
| 66 | #68 | `feat/vitrina-estrado` | Vitrina con estrado, menhires y bosque oscuro | [Menús y carga](Men%C3%BAs%20y%20carga.md) |
| 67 | #69 | `feat/emblema-victoria` | Emblema de victoria y derrota | [Controles y HUD original](Controles%20y%20HUD%20original.md) |
| 68 | #70 | `feat/bruma-vitrina` | Bruma y luz moradas en los menhires de la vitrina | [Menús y carga](Men%C3%BAs%20y%20carga.md) |
| 69 | #71 | `feat/acabado-escamas` | Escamas lustrosas, contorno iluminado y ojos que brillan | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 70 | #72 | `feat/islas-carril` | Islas de los carriles con peñascos oscuros cuarteados | [Fidelidad MOBA](Fidelidad%20MOBA.md) |
| 71 | #73 | `feat/bastiones-roca` | Bastiones de Capture Points sobre peñascos cuarteados | [Fidelidad Capture Points y ARAM](Fidelidad%20Capture%20Points%20y%20ARAM.md) |
| 72 | #74 | `feat/marcadores-atlas` | Marcadores del atlas con cinta y alfiler | [Menús y carga](Men%C3%BAs%20y%20carga.md) |
| 73 | #75 | `feat/controles-hud-v2` | HUD y controles como la captura del original: barra Q/W/retrato/E/R/D/F, árbol de mejoras 1–5, oro con tope, equipo con armas, Recall | [Controles y HUD original](Controles%20y%20HUD%20original.md) |
| 74 | #76 | `feat/alcances` | Alcance limitado de los ataques, torres con alcance de dragón y proyectiles buscadores | [Alcances y proyectiles](Alcances%20y%20proyectiles.md) |
| 75 | #77 | `feat/torres-elementales` | Torres elementales del MOBA: cañón, fuego buscador y rayos a tres objetivos | [Fidelidad MOBA](Fidelidad%20MOBA.md) |
| 76 | #78 | `feat/retratos-3d` | Retratos del HUD con la cabeza 3D de cada dragón | [Controles y HUD original](Controles%20y%20HUD%20original.md) |
| 77 | #79 | `feat/niveles-aram` | Niveles y árbol de mejoras en Halvalas (ARAM) | [Niveles y mejoras del MOBA](Niveles%20y%20mejoras%20del%20MOBA.md) |
| 78 | #80 | `feat/portal-recall` | Portal morado de Recall; una herida lo interrumpe | [Hechizos](Hechizos.md) |
| 79 | #81 | `feat/emblemas-torres` | Emblemas elementales sobre las torres y en el minimapa | [Fidelidad MOBA](Fidelidad%20MOBA.md) |
| 80 | #82 | `feat/sonido-rayo-portal` | Sonidos del rayo de las torres y del portal de Recall | [Sonido propio](Sonido%20propio.md) |
| 81 | #83 | `feat/niveles-nethergate` | Niveles en Nethergate y progresión por bajas compartida | [Niveles y mejoras del MOBA](Niveles%20y%20mejoras%20del%20MOBA.md) |
| 82 | #84 | `feat/mana-original` | Maná con las proporciones del original (regeneración y aliento) | [Controles y HUD original](Controles%20y%20HUD%20original.md) |
| 83 | #85 | `feat/subida-nivel` | Efecto, aviso y sonido de subida de nivel | [Niveles y mejoras del MOBA](Niveles%20y%20mejoras%20del%20MOBA.md) |
| 84 | #86 | `feat/aliento-dragon` | Aliento con el color del dragón, brillo y estela | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 85 | #87 | `feat/mana-por-nivel` | Maná máximo que sube con el nivel | [Controles y HUD original](Controles%20y%20HUD%20original.md) |
| 86 | #88 | `feat/nivel-aliados` | Nivel de los aliados en la lista del equipo y novedades en el README | [Controles y HUD original](Controles%20y%20HUD%20original.md) |
| 87 | #89 | `feat/efectos-hechizos` | Efectos visibles de Rejuvenate, Iron Hide, Immunity y Blink | [Hechizos](Hechizos.md) |
| 88 | #90 | `feat/estallido-r` | Estallido dorado de la R del arma | [Controles y HUD original](Controles%20y%20HUD%20original.md) |
| 89 | #91 | `docs/zip-v2.2` | Registro del ZIP v2.2 (solo documentación) | [Bitácora de validación](Bit%C3%A1cora%20de%20validaci%C3%B3n.md) |
| 90 | #92 | `feat/regeneracion-vida` | Regeneración de vida con la proporción de la wiki | [Controles y HUD original](Controles%20y%20HUD%20original.md) |
| 91 | #93 | `feat/runas` | Runas: 30 espacios, 2 por nivel, indicador en el HUD | [Runas](Runas.md) |
| 92 | #94 | `feat/paginas-runas` | Tres páginas de runas elegibles en la pantalla previa | [Runas](Runas.md) |
| 93 | #95 | `feat/anillo-alcance` | Anillo de alcance de las torres enemigas | [Alcances y proyectiles](Alcances%20y%20proyectiles.md) |
| 94 | #96 | `feat/clic-para-mover` | Esquema «Clic para mover» con objetivo automático | [Controles y HUD original](Controles%20y%20HUD%20original.md) |
| 95 | #97 | `feat/ataque-w-dragon` | Ataque W propio de cada dragón (explosión y enredo) | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 96 | #98 | `feat/icono-w` | Icono de la W según el dragón; la W conserva su color en los modos de asedio | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 97 | #99 | `feat/r-por-arma` | R propia de cada arma (llamarada, sismo, acorde) | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 98 | #100 | `feat/santuario-modelado` | Santuario y obelisco modelados en Blender | [Fidelidad MOBA](Fidelidad%20MOBA.md) |
| 99 | #101 | `feat/balista-modelada` | Ballesta de Halvalas y saeta modeladas | [Fidelidad Capture Points y ARAM](Fidelidad%20Capture%20Points%20y%20ARAM.md) |
| 100 | #102 | `feat/sentinela-jugable` | Sentinela jugable (montura y W de hielo en cadena) y pociones modeladas | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 101 | #103 | `feat/nucleo-modelado` | Núcleo de La Caldera y la Frontera modelado (garras, runas y gema) | [Fidelidad MOBA](Fidelidad%20MOBA.md) |
| 102 | #104 | `feat/torreta-modelada` | Torretas de Capture Points y Proving Grounds modeladas | [Fidelidad Capture Points y ARAM](Fidelidad%20Capture%20Points%20y%20ARAM.md) |
| 103 | #105 | `feat/dragon-onix` | Ónix, cuarto dragón (modelo, jugable, bots, W que roba vida) | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 104 | #106 | `feat/hud-duelo` | HUD del original en Santuario y Mire Bog | [Controles y HUD original](Controles%20y%20HUD%20original.md) |
| 105 | #107 | `feat/tridente` | Tridente, cuarta arma (modelo, R marea, icono) | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 106 | #108 | `feat/estelas-sonidos` | Estelas en las alas y sonidos de escarcha y drenaje | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 107 | #109 | `feat/pulido-aram` | ARAM con los cuatro dragones al azar, ayuda del atlas y rendimiento | [Rendimiento de escenarios](Rendimiento%20de%20escenarios.md) |
| 108 | #110 | `feat/dragon-tifon` | Tifón, dragón serpiente (modelo, esqueleto y animaciones propios) | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 109 | #111 | `feat/tifon-jugable` | Tifón jugable (W que atraviesa) y selección para cinco dragones | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 110 | #112 | `feat/tifon-sonido-retrato` | Sonido de la ráfaga y retrato de Tifón | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 111 | #113 | `feat/atlas-nitido` | Dragones del atlas nítidos; registro del ZIP v3.0 | [Menús y carga](Men%C3%BAs%20y%20carga.md) |
| 112 | #114 | `feat/dragon-carpa` | Carpa, dragón koi jugable (sexto dragón) | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 113 | #115 | `feat/sonido-burbujas` | Burbujas de Carpa (aspecto y sonido); registro del ZIP v3.1 | [Equipo por defecto](Equipo%20por%20defecto.md) |

Al fusionar uno, GitHub cambia la base del siguiente a `main`. El PR #1 (`integracion/v0.2-t02-a-t04`) está obsoleto: se recomienda cerrarlo sin fusionar.

**Para retomar:**
1. Trabaja sobre `feat/sonido-burbujas`, o sobre `main` si ya se fusionó todo.
2. Rama nueva y descriptiva; sin force push.
3. Pruebas: `GODOT_BIN=<godot 4.6.3> xvfb-run -a bash tools/run_all_tests.sh` (hoy **32/32**) y `tools/qa/resistencia.gd` en los modos tocados.
4. Antes de tocar nada, lee [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md) (sección «Lecciones para agentes»).

**Siguiente trabajo:**
- Último ZIP entregado y verificado: v1.0 (`bd79d27`, PR #3 a #21). Falta medir FPS reales en Windows.
- Escuchar el sonido y la música, y medir FPS en Windows.
- Hechizos: Blink, Rejuvenate, Iron Hide e Immunity (provisionales), con selector. Faltan los otros 9, cuando el usuario defina sus efectos.
- Prueba en Windows.

Referencia del original (fuentes, reglas, colores y HUD): `docs/referencia/REFERENCIA_ORIGINAL.md`. Nunca se suben capturas ni recursos del original: el repo es público.

## V0.6 — Códice y modos del atlas

Extrae el ZIP, importa `game/project.godot` en Godot 4.6.3 y pulsa F5. El Códice de los jinetes ofrece búsqueda por sección. El Pacto, Cinco bastiones, Halvalas y Mire Bog se seleccionan directamente en el mapa. Las cantidades de oro, tiempos y balance son provisionales.

Consulta `docs/obsidian/Wiki y cobertura jugable.md` para ver las fuentes, las diferencias y el alcance por modo.

Código local probado `edb41fe` en `feat/wiki-capture`. Godot 4.6.3 en Linux sin ventana. 23 comprobaciones del códice y los modos, 35 de Frontera, 13 de Nethergate, 51 del núcleo y 225 de equipamiento. En la simulación sin intervención, Captura y ARAM llegaron a derrota. El Pacto seguía en combate tras 179 segundos. Pendiente verificación gráfica y balance con jugadores en Windows.

Siguiente bloque pendiente: equipamiento funcional de hechizos y runas, fichas individuales verificadas y continuación de campaña.

La wiki sirve como guía interna del equipo. El códice del jugador presenta sus categorías y resultados sin direcciones externas.

## Proving Grounds · v0.7

Destino PvE del atlas. Selección de dragón y arma antes de entrar. La primera victoria otorga el logro Proven y 50 cristales para una estela turquesa local. La vitrina general sigue en Dragones y equipo. No hay pagos.

| Capturas del tutorial | Aplicación |
|---|---|
| 01_0m30 y 02_1m30 | Destino del atlas con objetivo, recompensa y preparación. |
| 03_2m00 a 06_4m15 | Vitrina existente y selector del equipo disponible. La compra de una estela usa cristales de la misión. El comercio de War Marks queda pendiente. |
| 07_4m30 y 08_5m00 | Acercamiento inicial a la base y reaparición junto a la jaula aliada. |
| 09_hud a 11_panel | Barras, recargas, posición y objetivo en minimapa. El marcador superior cambia del escudo a la jaula. |
| 12_5m30 y 13_6m45 | Flecha direccional, vuelo, regreso al tesoro y depósito. |
| 14_7m15 a 16_8m45 | Tres demonios atacan el obelisco. Clic, Q y E usan el combate compartido. Los impactos fuertes añaden una pausa de 45 ms, movimiento de cámara y cifras. Duelo contra un dragón controlado por IA. |
| 17_9m45 a 19_11m00 | Dos torres protegen el santuario. Destruirlo abre la jaula. La ruptura muestra la victoria y permite volver al atlas. |

Prueba automatizada: game/tests/test_proving_grounds.gd. Ejecutar con un directorio de datos de usuario temporal vacío. Los tiempos, la economía y los valores de daño son ajustes locales. Pendientes: contraste y ritmo en Windows, terreno y cinemáticas específicos del tutorial, y vitrina ampliada.

v0.7.1 · [Práctica de vuelo](Pr%C3%A1ctica%20de%20vuelo.md) documenta la escena aislada de movimiento y cámara, el árbol exacto y la prueba F5/F6. El laboratorio permite capturar con F12.
