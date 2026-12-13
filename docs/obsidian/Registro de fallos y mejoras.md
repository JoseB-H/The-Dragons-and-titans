---
title: Registro de fallos y mejoras
date: 2026-12-09
tags: [fallos, mejoras, continuidad]
aliases: [Fallos y mejoras, Registro de errores]
---
# Registro de fallos y mejoras

Registro común para todos los agentes (Claude, ChatGPT, Codex u otros). Cada entrega añade sus fallos y sus mejoras **antes** de abrir el PR. Las fechas van en la hora de Bogotá.

Formato de cada fallo: qué pasó, por qué, cómo se resolvió y dónde. Si un fallo enseña algo que otro agente debería saber antes de empezar, va también a [Lecciones para agentes](#lecciones-para-agentes).

## Fallos

| Fecha | Área | Fallo | Causa | Solución | PR |
|---|---|---|---|---|---|
| 2026-12-08 | Escenarios | La iluminación nueva de Proving Grounds y Nethergate no se aplicaba | `arena.tscn` ya trae un `WorldEnvironment` y Godot solo usa uno por escena; el segundo se ignoraba sin aviso | `pg_props.apply_environment()` reutiliza el nodo existente; luego se reajustó la exposición de Proving Grounds, que quedó más clara | #4 |
| 2026-12-08 | Estructuras | Error de tipo al asignar la gema del núcleo | `gem_node` tipado como `MeshInstance3D` y los skins devuelven `Node3D` | Tipo cambiado a `Node3D` en `siege_core.gd` | #3 |
| 2026-12-08 | GDScript | `Cannot infer the type of fan` | Variable sin tipo leída de un array sin tipo | Tipado explícito: `var fan: float`, `for side: float in [...]` | #3 |
| 2026-12-08 | Arte | Las esferas de escudo de cristal no se parecían al original | Forma equivocada | Cúpula de energía aditiva en obelisco y santuario; sin cúpula en jaulas y Keep Gate | #3, #4 |
| 2026-12-08 | Arte | La Keep Gate se veía como una línea fina desde la cámara | Bloques demasiado pequeños | Bloques de 2,3 × 1,2 × 1,4 m, postes y runa | #4 |
| 2026-12-08 | Investigación | La wiki de Fandom no se puede leer con WebFetch | Bloqueo del sitio | Se usaron guías de Steam y fragmentos de búsqueda; fuentes en `docs/referencia/REFERENCIA_ORIGINAL.md` | #3 |
| 2026-12-08 | GitHub | `gh pr create` falla | GraphQL bloqueado en este entorno | `gh api repos/JoseB-H/The-Dragons-and-titans/pulls -f ... -F body=@archivo` | todos |
| 2026-12-08 | GitHub | No se pueden subir etiquetas ni crear releases | Bloqueo del entorno | La etiqueta y el release de v0.7.1 se crean a mano en la web de GitHub | — |
| 2026-12-08 | HUD | La ayuda de controles del panel de objetivo se superponía | Todas las líneas partidas se dibujaban en la misma altura | Se dibujan de abajo arriba y `panel_height()` las cuenta | #5 |
| 2026-12-08 | HUD | Errores `Triangulation failed` en la consola | Polígonos degenerados (barras casi vacías, orbe con poco líquido) | `hud_kit.poly()` comprueba `Geometry2D.triangulate_polygon` antes de dibujar; `gradient_rect` ignora tamaños nulos | #5 |
| 2026-12-08 | Pruebas | La prueba de vuelo al cursor fallaba sin ventana | Sin ventana, el ratón no tiene una posición válida (daba `(0, -280)`) | `test_control_scheme` corre con ventana (lista de `tools/run_all_tests.sh`) y usa `warp_mouse` | #5 |
| 2026-12-08 | Documentación | La referencia decía que v0.7.1 solo tenía WASD | El vuelo al cursor (clic derecho, Shift y espacio) ya existía y no se comprobó | Corregido en `REFERENCIA_ORIGINAL.md`; el cambio real fue liberar WASD en el esquema original | #5 |
| 2026-12-09 | Modelos | Cobre v2 no pasaba `test_presentation` | La prueba exige mapas de normales en piel y membrana, y el modelo no los tenía | `build_cobre_v2.py` genera mapas de normales a partir del relieve de las texturas | #6 |
| 2026-12-09 | Importación | Errores `Unrecognized UID` al reimportar | Quedaron en caché las texturas extraídas del Cobre anterior, ya borradas | Se borraron `cobre_Skin_*.png` y `cobre_Membrane_*.png`; la segunda importación sale limpia | #6 |
| 2026-12-09 | Modelos | La guitarra colgaba al revés, como un palo sobre la cabeza | Se supuso que el cuerpo estaba en −Z y está en +Z | Se midió el ancho del modelo a lo largo; ahora va con el cuerpo abajo y el mástil sobre el hombro, a escala 0,8 | #6 |
| 2026-12-09 | Modelos | Un prisma rosa (marcador de arma) aparecía sobre el ala | El marcador genérico se crea con cualquier arma | Oculto cuando el arma tiene el aura, porque ya se ve la guitarra | #6 |
| 2026-12-09 | Combate | Riesgo de que un aturdido dejara de ser objetivo | Los enemigos solo atacan a quien tiene `can_act()` | El aturdimiento va aparte: `is_stunned()` solo bloquea moverse y disparar | #6 |
| 2026-12-09 | Pruebas | 8 pruebas fallaron al poner la Guitarra como arma por defecto | Multiplicadores de 0,9 inventados y pruebas antiguas que esperan el pulso en la E | Guitarra a ×1,0 (no se inventan cifras); `test_match_state`, `test_t04`, `test_t04_window` y `test_v02_window` fijan Ascua al empezar | #6 |
| 2026-12-09 | Pruebas | Fallos falsos de movimiento en `test_v02_window` | Se lanzó a mano sin `--fixed-fps 60` | Usar siempre los argumentos de `tools/run_all_tests.sh` | #6 |
| 2026-12-09 | HUD | `Triangulation failed` en el MOBA | Las placas de vida de unidades muy fuera de pantalla daban coordenadas enormes con la cámara en perspectiva | `_draw_world_bars` solo dibuja las placas dentro de la pantalla (con 80 px de margen) | #8 |
| 2026-12-09 | Arte | La base rival del MOBA, toda de lava, se veía chillona | Se copió la meseta de lava del tutorial a toda la plaza | Agua oscura y una sola franja de lava detrás de la jaula | #8 |
| 2026-12-09 | Distribución | El tesoro central se encimaba con la jaula | Tesoro en x = ±36 (radio 3 m) y jaula en x = ±40 (radio 2,8 m) | Jaulas en x = ±45 (provisional) | #8 |
| 2026-12-09 | Arte | En Halvalas los adoquines salían enormes y la etiqueta «Ballista» se encimaba con «Titan Cage» | Densidad del adoquín demasiado baja (0,9 celdas/m) y etiquetas en el mismo lado | 2,2 celdas/m; «Ballista» al otro lado de la calle | #9 |
| 2026-12-09 | Modelos | El primer titán se veía de espaldas y con facetas muy duras | La cámara de prueba quedó detrás (el frente es −Z) y las rocas eran icosferas de subdivisión 2 con sombreado plano | Subdivisión 3 con sombreado suave en las rocas; capturas de frente para revisar las runas | #10 |
| 2026-12-09 | Modelos | Desde la cámara, los titanes de las jaulas solo enseñaban la espalda | Por defecto miran a −Z y la cámara mira desde +Z | Cada uno mira hacia el campo rival (±90°), así se ven de perfil con las alas | #11 |
| 2026-12-09 | Rendimiento | Hasta 1 563 llamadas de dibujo y 640 000 primitivas por fotograma en el MOBA | Malla y material únicos por pieza, sombras de decoración bajo el plano de vuelo y sombra del sol con 4 divisiones | Mallas y materiales compartidos, sin sombra bajo y = −2,5, sombra del sol a 60 m con 2 divisiones: 945 llamadas y 303 000 primitivas | #12 |
| 2026-12-09 | Rendimiento | Riesgo al compartir: las runas cambian de color una por una y `pillar()` modificaba la malla de `cylinder()` | Un recurso compartido cambia en todas las piezas | Runas con `unique = true`; `pillar()` duplica su malla; `glow()` no se comparte | #12 |
| 2026-12-10 | Pruebas | `test_halvalas` se colgaba sin mostrar nada | Se pasó `[]` sin tipo a un método que espera `Array[Node3D]`: el error de script detiene la prueba antes de `quit()`, y con la salida en tubería el mensaje se perdía | Arreglo tipado (`var nobody: Array[Node3D] = []`). Para depurar, redirige la salida a un archivo y usa `timeout -s KILL` | #13 |
| 2026-12-10 | Sonido | El riff de guitarra no marcaba los golpes (volumen plano entre 0,45 y 0,51) | Saturación `tanh` ×3,5 y cuerdas que casi no decaían (×0,996 por vuelta) | Saturación ×1,8, caída ×0,985 por vuelta y corchea apagada con la palma (×0,95): ahora un golpe cada 0,5 s | #14 |
| 2026-12-10 | Pruebas | `test_presentation` falló: «Cada perfil conserva exactamente sus conexiones» | Se conectó el sonido como un oyente más de `Weapon.fired` y la prueba cuenta los oyentes | El sonido sale dentro de `weapon.gd` (`sound`) y `pulse_ability.gd`, sin conexiones nuevas | #14 |
| 2026-12-10 | Pruebas | Error de análisis en `test_sfx`: «Cannot infer the type» | `:=` con `find_children()` sobre una variable sin tipo | Tipos explícitos (`var riffs: Array = ...`) | #14 |
| 2026-12-10 | Interfaz | La cabecera del atlas se salía de la pantalla y «Dragones y equipo» quedaba cortado | Desde el PR #5, el botón «Controles: WASD + ratón» no cabía junto a un título de 29 px; no se revisó con captura | Título de 23 px y etiquetas más cortas; revisado con captura a 1280×720 | #15 |
| 2026-12-10 | Música | Riesgo de clic en el empalme del tema del atlas (salto de 0,074) y tema de batalla bajo de volumen | La cola de la reverberación se sumaba sin fundido, y los bombos marcaban el pico al normalizar | Fundidos de 8 ms en los bordes (empalme 0) y compresión `tanh` ×2,2 en la batalla (0,21 de volumen medio) | #16 |
| 2026-12-10 | Hechizos | Rejuvenate curaba 39 en vez de 40 | Al sumar 40 pasos de 0,1 s quedaban 0,99999 sin convertir a vida entera | `floori(_heal_owed + 0.0001)` | #20 |
| 2026-12-10 | Interfaz | `test_equipment_window` falló 16 veces: «Menú muestra Margin dentro de ventana» | Una fila nueva para el selector de hechizos hizo crecer la pantalla de selección más allá de 720 px | Los desplegables van en la fila de las armas y solo con el esquema original | #21 |
| 2026-12-10 | Pruebas | Riesgo de que unas pruebas contaminen a otras al guardar la elección | Toda la suite compartía una carpeta de datos de usuario | `run_all_tests.sh` da una carpeta propia a cada prueba | #22 |
| 2026-12-10 | GDScript | «Invalid assignment… selected_spells» | Se asignaba un literal sin tipo a un `Array[StringName]` | `selected_spells.assign([...])` | #22 |
| 2026-12-10 | Interfaz | La «Guía de modos» se salía de la pantalla (834 px de alto en una ventana de 720) | El diálogo mostraba todo el texto sin desplazamiento y crecía con cada modo | Texto en un `ScrollContainer` de 900×520 (el diálogo mide 577 px) | #23 |
| 2026-12-10 | Galería | El titán salía cortado por arriba en la galería | El encuadre estaba pensado para dragones (centro en el origen); los titanes miden 3 m y tienen el origen en los pies | Foco a 1,5 m y distancia ×1,45 para los titanes | #24 |
| 2026-12-10 | Distribución | El tesoro de Halvalas se encimaba con la jaula | Tesoro de 3 m de radio en x = 37 y jaula de 2,8 m en x = 40 | Tesoro en x = 35 al 60 % (1,8 m de radio) | #27 |
| 2026-12-10 | Aspecto | La saeta de la balista de ARAM era un prisma plano de un solo color («cartón») | Se hizo como marcador en la v0.7 y nunca se revisó con captura | Saeta con astil, punta, plumas y estela (`pg_props.ballista_bolt`), revisada con captura | #29 |
| 2026-12-10 | Pruebas | `test_balista` no encontraba el sonido del disparo | La prueba lo buscaba dentro de la saeta, pero `Sfx.play_at` lo pone en la escena, en la posición de la fuente | La prueba busca el reproductor en la escena, junto a la saeta | #29 |
| 2026-12-10 | Aspecto | Las pociones de ARAM eran prismas planos de color | Marcador de la v0.7 nunca revisado con captura | Matraz de vidrio con líquido, cuello, corcho y luz (`pg_props.potion_flask`) | #30 |
| 2026-12-10 | Aspecto | En la primera versión del matraz no se distinguía vida de maná: el líquido salía blanco | Emisión ×1,6 que saturaba el color | Emisión ×0,35 y vidrio sin sombra; revisado con captura | #30 |
| 2026-12-10 | Juego | Riesgo: al subir las pociones a 0,6 m de altura cambiaba el radio de recogida | La distancia se medía en 3D entre el dragón (a 1,5 m) y la poción | Distancia horizontal en el plano del suelo (1,8 m, como antes) | #30 |
| 2026-12-10 | Aspecto | Los portales de Capture Points eran tambores con un aro gris y un número casi invisible | Marcador provisional del PR #9 | Runa tallada (`rune_disc`), haz de energía cuando el punto es del equipo y número de 56 px | #31 |
| 2026-12-10 | Distribución | La etiqueta «Teleporters» cruzaba la fila de portales y «Titan Cage» quedaba tapada por ella | La etiqueta estaba girada 90° sobre el eje de la fila, y la de la jaula, centrada demasiado cerca | «Teleporters» al pie de la fila, sin girar; «Titan Cage» 1,8 m más afuera. Revisado con captura | #31 |
| 2026-12-10 | GDScript | «Cannot infer the type» en `test_portales` | Otra vez `:=` con `all()` y `map()` sobre un valor sin tipo (lección ya registrada) | Tipos explícitos (`var dark: bool = ...`) | #31 |
| 2026-12-10 | Aspecto | Con Martillo o Ascua, la jinete no llevaba nada y flotaba un prisma de color junto al dragón | Solo la guitarra tenía modelo | Modelos propios (`tools/art/build_armas.py`) colgados con la misma postura que la guitarra; el prisma queda solo para dragones sin jinete | #32 |
| 2026-12-10 | Herramientas | Al capturar con otra arma, la jinete seguía con la guitarra | `select_weapon()` se llamó en `_initialize()`, cuando aún no hay escena actual, y falló | Elegir el arma en un fotograma posterior, desde el menú | #32 |
| 2026-12-10 | Aspecto | Arena de vuelo, Santuario y el panel de estado seguían con el aspecto del prototipo: suelo gris con cuadrícula, ruinas de cajas, balizas como discos marrones y panel azul | Esos modos no se revisaron al recrear el resto con el kit | Isla de adoquín con pretil, pilares, medallón y nubes; balizas con runa tallada y haz; panel con tinta oscura, filo de bronce y texto marfil. Revisado con captura | #33 |
| 2026-12-10 | Rendimiento | `test_equipment_window` superó el límite de 360 s (salida 124) | Con renderizado por software, la arena nueva costaba 314 ms por fotograma frente a 88: resplandor, mar de nubes, adoquín procedural a pantalla completa y medallón procedural. La prueba ya usaba 300 de 360 s antes del cambio | Adoquín horneado en textura (`tools/art/hornear_adoquin.py`, `pg_props.cobble_baked`) sobre un plano con UV propias, medallón de sillares, sin resplandor ni nubes, y rocas lejanas sin sombra: 67 ms frente a 48 de la arena antigua. La prueba tarda 377 s; el límite del ejecutor sube a 600 s, con el motivo en el script | #33 |
| 2026-12-10 | Aspecto | Mire Bog era un suelo gris con un anillo de árboles «piruleta» (cilindro y esfera) y un anciano hecho con un cilindro y una esfera | Misión del prototipo sin revisar | Pantano con modelos propios (`tools/art/build_pantano.py`) y barro horneado (`tools/art/hornear_lodo.py`) | #34 |
| 2026-12-10 | Distribución | Con los árboles a 12-13 m, sus copas tapaban al jugador en la aldea; al alejarlos, tapaban la choza | Cámara isométrica: las copas, de unos 4 m de alto, se proyectan hacia dentro del claro | Árboles en el agua a 15,5-17 m y ninguno a menos de 7 m de la choza. Revisado con captura y comprobado en `test_mire_bog` | #34 |
| 2026-12-12 | Aspecto | El agua del cañón era casi negra y sin brillo, y el fondo se hundía en negro; en el video B el agua es gris azulada con destellos y la profundidad se ve con bruma clara | Colores oscuros en el agua y bruma casi negra (0,07) | Agua más clara, destellos en `water.gdshader` (`glints`, apagados por defecto en los demás mapas) y bruma de altura gris azulada (0,15-0,19) | #52 |
| 2026-12-12 | Pruebas | `test_agua_nethergate` no podía leer el valor por defecto de `glints` | Sin GPU (`--headless`), `shader_get_parameter_default` no devuelve nada | La prueba busca la declaración `uniform float glints = 0.0;` en el código del sombreador | #52 |
| 2026-12-12 | Aspecto | En Nethergate faltaba el follaje del original: las matas que cubren un costado de cada pedestal y caen por el pilar, y las copas que asoman sobre el cañón; solo había rocas con musgo | No se había modelado vegetación | Tres matas de Blender (`build_follaje.py`) con hojas en proyección triplanar, tarjetas de hojas en el contorno y oclusión en el color de vértice; se mecen con el viento | #51 |
| 2026-12-12 | Herramientas | En las matas solo se veía la última bola de hojas; las demás desaparecían y el tronco perdía su material | Para hallar los vértices nuevos de cada icosfera se comparaba con un conjunto previo de `BMVert`, pero bmesh recoloca sus datos y la comparación fallaba: cada bola nueva movía todas las anteriores a su centro | Se usan los vértices que devuelve `bmesh.ops.create_icosphere` | #51 |
| 2026-12-12 | Aspecto | Las primeras matas se veían verde neón y la cascada de la mata colgante eran bolas sueltas | Ganancia de luz ×1,2 con tinte lima, y una sola bola por fila de la cascada | Ganancia ×0,95, hojas más grandes en la textura y filas solapadas de 1 a 3 bolas | #51 |
| 2026-12-12 | Animación | Los titanes se movían a saltos: claves cada 4-6 fotogramas, ataque de 4 poses y alas rígidas pegadas al pecho | Primera versión mínima de `build_titan.py` | Idle de 2 s, paso de 1,2 s y golpe de 1 s horneados en cada fotograma; huesos `WingL` y `WingR` en el demonio y el serafín | #49 |
| 2026-12-12 | Animación | El aleteo era una senoide simétrica con claves cada 3 fotogramas y el ala tenía dos huesos: se movía como una tabla | Esqueleto mínimo de 16 huesos | Dragones v3: ala de 6 huesos (húmero, antebrazo, dedo guía y 3 dedos), cuello de 2, cola de 5, y aleteo asimétrico horneado a 30 fps | #48 |
| 2026-12-12 | Animación | En la primera versión del aleteo v3, al empezar la subida las alas colgaban arrugadas bajo el cuerpo | Húmero con 46° de bajada más el antebrazo doblado hacia abajo | Arco del húmero de +36 a -32° y antebrazo que en la subida se dobla hacia arriba y atrás; revisado con hojas de contacto de 6 fotogramas | #48 |
| 2026-12-12 | Aspecto | Con escamas de 26 filas repetidas 3 veces, el cuerpo parecía un tejido de punto | Patrón demasiado fino y regular | 20 filas y 2 repeticiones | #48 |
| 2026-12-12 | Aspecto | El lado cercano de la calle de Halvalas eran cajas con una losa inclinada por tejado | Primitivas de la primera versión del mapa | Dos casas bajas de Blender (`tejado_a.glb`, `tejado_b.glb`) con el detalle en el tejado, que es lo que ve la cámara | #47 |
| 2026-12-11 | Aspecto | En el MOBA y en Capture Points, las bases seguían con fachadas en caja, torres de primitivas y, en la rival, cilindros con un pincho | No se cambiaron al modelar la base de Proving Grounds (#40) | Mismos modelos de `build_base_pg.py`, más variantes de basalto: `fachada_basalto.glb` y `torre_puas.glb`. MOBA: 254 ms por fotograma frente a 243 con renderizado por software | #46 |
| 2026-12-11 | Fidelidad | La lava de la base enemiga estaba al revés que en el original: casi todo lava con una red fina de costra, y el video muestra costra negra en celdas con la lava en las grietas | El sombreado de lava solo tenía el modo «red de costra» | Modo `plates` en `lava.gdshader`: placas de costra y grietas al rojo. En la primera prueba las placas salían rojizas porque se escapaba un 8 % de emisión; ahora la máscara es completa | #44 |
| 2026-12-11 | Aspecto | La roca del obelisco era un cilindro liso, y faltaba la espiral de piedra del video A | Primitiva `pillar()` | Pilar modelado (`rock_pillar`) y 20 peldaños en espiral; la primera versión parecía una rueda dentada vista desde arriba, así que la espiral se hizo más abierta, con los peldaños tangentes y empezando bajo la corona | #43 |
| 2026-12-11 | Aspecto | Faltaban las columnas de humo blanco que se ven junto al borde de la plaza en el video A | No se habían hecho | Tres emisores `CPUParticles3D` con bocanadas radiales y sin sombra; suben como mucho 13,5 m, por debajo del plano de vuelo | #42 |
| 2026-12-11 | Pruebas | `test_humo` solo encontraba una columna | Al añadir hijos con el mismo nombre, Godot los renombra con «@», y el patrón «Humo*» no los encontraba | Nombres únicos (`Humo0`, `Humo1`, `Humo2`) | #42 |
| 2026-12-10 | Aspecto | Las casas de Halvalas eran cajas con rectángulos oscuros por ventanas | Primitivas de `pg_props` | Tres casas de Blender (`tools/art/build_halvalas.py`), escaladas al hueco de cada parcela; 252 ms por fotograma frente a 239 con renderizado por software | #41 |
| 2026-12-10 | Aspecto | La fachada de la base de Proving Grounds era una caja con rectángulos oscuros por ventanas, y las torres, un cilindro con media esfera | Primitivas de `pg_props` | Modelos de `tools/art/build_base_pg.py`, con el mismo coste: 213 ms frente a 208 con renderizado por software | #40 |
| 2026-12-10 | Aspecto | Las paredes del cañón de Nethergate parecían troncos: cilindros lisos | `P.pillar()` era un `CylinderMesh` | Pilares modelados en Blender (`tools/art/build_pilares.py`) con cornisas donde el sombreado de roca pone el musgo | #39 |
| 2026-12-10 | Aspecto | Con los pilares nuevos, cuñas de roca musgosa asomaban por encima del empedrado de la meseta | El relieve del sombreado de roca se mueve en el espacio del objeto, y el pilar se escala ×4 en altura: los bultos de la tapa subían hasta 1,4 m | Tapa plana en el modelo y roca casi sin relieve (`cliff_flat`, relieve 0,04) bajo la meseta y los pedestales | #39 |
| 2026-12-10 | Rendimiento | Nethergate pasó de 227 a 320 ms por fotograma con renderizado por software | 2632 triángulos por pilar y sombras en los pilares hondos | Modelo de 1080 triángulos y sin sombra en los pilares sueltos del fondo: 268 ms | #39 |
| 2026-12-10 | Aspecto | En la Caldera y en Frontera de Ceniza las torres seguían siendo un cono con una esfera | Esos modos no pedían forma (`skin` vacío) y usaban la torre genérica del prototipo | `skin = "elemental"` en `siege_arena.tscn` y en `frontier._tower_skin()` | #38 |
| 2026-12-10 | Aspecto | El lobby de ARAM era un formulario gris centrado, y el duelo LAN tapaba la plaza nueva con una caja azul de 33 × 22 m | Pantallas del prototipo sin revisar; la caja del LAN se dibujaba encima de `arena_presentation` | El lobby hereda de la previa (`aram_lobby.gd` extiende `prematch.gd`). La plaza acepta otro tamaño (`half`, `play_half`) y el LAN la usa a 34 × 24 m, sin la caja | #36 |
| 2026-12-10 | Previa | «Condition !is_inside_tree()» al cambiar de escena enseguida | `grab_focus` diferido sobre un botón que ya había salido del árbol | El foco se pide solo si el botón sigue en el árbol | #36 |
| 2026-12-10 | Previa | La cámara de la previa miraba al horizonte y el dragón salía cortado abajo | `look_at()` se llamó antes de que la vista estuviera en el árbol, y no hizo nada | `Transform3D(...).looking_at(...)`, que no necesita el árbol | #35 |
| 2026-12-10 | Atlas | Los dragones del atlas no se veían | Cámara ortográfica de 9 m para dragones de ~5 m de envergadura: solo se veía un trozo de ala | Cámara de 22 m inclinada 60°, escala 1,1 y opacidad 0,6. Revisado con la textura del SubViewport y con captura | #35 |
| 2026-12-10 | Pruebas | Cinco pruebas que entraban desde el atlas fallaron (`bots`, `camera`, `address`, `confirmed`) | Daban por hecho que `enter.pressed` abría la modalidad directamente; ahora pasa por la previa y la carga | Nueva espera `arrive()` con plazo en tiempo real (la carga va en otro hilo y no depende de los fotogramas) | #35 |
| 2026-12-10 | GDScript | «Cannot infer the type of "middle"» en `arena_presentation.gd` | `:=` con una variable de bucle sin tipo (`for along in [-1.0, 1.0]`) | `var middle: float = ...` | #33 |
| 2026-12-10 | GDScript | «There is already a variable named hp» en `test_halvalas` | Se redeclaró una variable en el mismo ámbito al ampliar la prueba | Nombre propio (`hurt`) | #27 |
| 2026-12-09 | Proceso | Los PR #3 a #6 se subieron sin actualizar esta bóveda | Solo se actualizaron `docs/ESTADO.md` y el README | Notas creadas a posteriori; ahora la bóveda forma parte del cierre de cada entrega | #6 |

## Mejoras

| Fecha | Mejora | Nota |
|---|---|---|
| 2026-12-08 | Proving Grounds recreado según el original: plaza, nubes, obelisco dorado, santuario de obsidiana, torres elementales con rayos, lava con costra y titanes en jaulas de rayos | [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) |
| 2026-12-08 | Nethergate recreado: cañón oscuro, pilares con musgo, pedestales con runas de nudos, mesetas de losas, Keep Gate de bloques, cristales y portales | [Fidelidad Nethergate](Fidelidad%20Nethergate.md) |
| 2026-12-08 | Cámara en perspectiva y fuente Cinzel (OFL) en los mapas recreados | [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) |
| 2026-12-08 | Esquema de controles «Original» elegible en el atlas | [Controles y HUD original](Controles%20y%20HUD%20original.md) |
| 2026-12-08 | HUD con la distribución original en todos los modos de asedio y en Proving Grounds | [Controles y HUD original](Controles%20y%20HUD%20original.md) |
| 2026-12-09 | Cobre v2, jinete y guitarra integrados como equipo por defecto | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 2026-12-09 | Aura de la guitarra y aturdimiento en el combate | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 2026-12-09 | La jinete toca la guitarra durante el aura (animación procedimental) y la vuelve a colgar al terminar | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 2026-12-09 | MOBA vestido con las piezas del tutorial: bases, santuarios, obeliscos, torres con rayos, velos de energía y cámara en perspectiva | [Fidelidad MOBA](Fidelidad%20MOBA.md) |
| 2026-12-09 | Capture Points con islas-bastión, runas, torretas de tambor y teletransportadores; Halvalas como calle de ciudad con ballestas | [Fidelidad Capture Points y ARAM](Fidelidad%20Capture%20Points%20y%20ARAM.md) |
| 2026-12-09 | ZIP v0.8 (`ece740f`) verificado desde una extracción limpia: importación sin errores y pruebas del aura, el MOBA y Proving Grounds | [Bitácora de validación](Bit%C3%A1cora%20de%20validaci%C3%B3n.md) |
| 2026-12-09 | Titán de piedra con runas por equipo y animaciones para el Titán del Nether, el del Caos y el liberado | [Titán con modelo propio](Tit%C3%A1n%20con%20modelo%20propio.md) |
| 2026-12-09 | Titanes de las jaulas (demonio y serafín) con modelo propio | [Titán con modelo propio](Tit%C3%A1n%20con%20modelo%20propio.md) |
| 2026-12-09 | Escenarios entre un 30 % y un 60 % más ligeros de dibujar | [Rendimiento de escenarios](Rendimiento%20de%20escenarios.md) |
| 2026-12-10 | Santuarios de Halvalas: torres → 2 santuarios → jaula, como dice la wiki | [Fidelidad Capture Points y ARAM](Fidelidad%20Capture%20Points%20y%20ARAM.md) |
| 2026-12-10 | Primer sonido del juego: 11 efectos propios, riff de guitarra en el aura y viento ambiente | [Sonido propio](Sonido%20propio.md) |
| 2026-12-10 | Control de volumen general en el atlas, guardado entre sesiones | [Sonido propio](Sonido%20propio.md) |
| 2026-12-10 | Música original en bucle para el atlas y las partidas | [Sonido propio](Sonido%20propio.md) |
| 2026-12-10 | Prueba de resistencia de los 7 modos (bots solos, 2 a 6 minutos): 0 errores de script | [Bitácora de validación](Bit%C3%A1cora%20de%20validaci%C3%B3n.md) |
| 2026-12-10 | MOBA: 1 punto de mejora por nivel, nivel máximo 15, y mejoras de Garras y Escamas | [Niveles y mejoras del MOBA](Niveles%20y%20mejoras%20del%20MOBA.md) |
| 2026-12-10 | Capture Points: nivel máximo 15 y puntos de mejora, con el panel compartido | [Niveles y mejoras del MOBA](Niveles%20y%20mejoras%20del%20MOBA.md) |
| 2026-12-10 | Hechizos D y F: Blink y Rejuvenate (nombres del Códice, cifras provisionales) | [Hechizos](Hechizos.md) |
| 2026-12-10 | Selector de hechizos D/F en «Dragones y equipo», con Iron Hide e Immunity | [Hechizos](Hechizos.md) |
| 2026-12-10 | Se recuerdan dragón, arma y hechizos entre sesiones; cada prueba tiene su propia carpeta de datos | [Bitácora de validación](Bit%C3%A1cora%20de%20validaci%C3%B3n.md) |
| 2026-12-10 | ZIP v1.0 (`bd79d27`, PR #3 a #21) verificado desde una extracción limpia | [Bitácora de validación](Bit%C3%A1cora%20de%20validaci%C3%B3n.md) |
| 2026-12-10 | Bloque «Cómo jugar» en la guía del atlas | [Bitácora de validación](Bit%C3%A1cora%20de%20validaci%C3%B3n.md) |
| 2026-12-10 | Titanes en la galería 3D con sus propias acciones | [Titán con modelo propio](Tit%C3%A1n%20con%20modelo%20propio.md) |
| 2026-12-10 | La galería 3D muestra a la jinete (y la guitarra) sobre Cobre y Jade | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 2026-12-10 | La jinete también en el duelo LAN | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 2026-12-10 | Tesoro de Halvalas que limpia el aturdimiento sin curar, como dice la wiki | [Fidelidad Capture Points y ARAM](Fidelidad%20Capture%20Points%20y%20ARAM.md) |
| 2026-12-10 | Escudo de la jaula del MOBA como medidor: trozo por obelisco y desgaste por santuario | [Fidelidad MOBA](Fidelidad%20MOBA.md) |
| 2026-12-10 | Saeta de balista con modelo propio y estela; la ballesta de Halvalas retrocede, se recarga y suena | [Fidelidad Capture Points y ARAM](Fidelidad%20Capture%20Points%20y%20ARAM.md) |
| 2026-12-10 | Pociones de ARAM con forma de matraz (vida verde, maná azul) que flotan y giran | [Fidelidad Capture Points y ARAM](Fidelidad%20Capture%20Points%20y%20ARAM.md) |
| 2026-12-10 | Teletransportadores de Capture Points con runa tallada, haz de luz al activarse y número legible | [Fidelidad Capture Points y ARAM](Fidelidad%20Capture%20Points%20y%20ARAM.md) |
| 2026-12-10 | ZIP v1.1 (`8b1d7a4`, PR #3 a #31) verificado desde una extracción limpia | [Bitácora de validación](Bit%C3%A1cora%20de%20validaci%C3%B3n.md) |
| 2026-12-10 | Martillo astral y Ascua con modelo propio, a la espalda de la jinete como la guitarra | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 2026-12-10 | Arena de vuelo y Santuario sobre una isla de adoquín del kit; balizas con runa y haz; panel de estado con la paleta del HUD | [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) |
| 2026-12-10 | Mire Bog como pantano: claro de barro, charcas, juncos, árboles retorcidos con raíces y musgo, choza de la aldea y anciano con modelo propio | [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) |
| 2026-12-12 | Agua y bruma de Nethergate: agua gris azulada con destellos que laten sobre las crestas y bruma que aclara el fondo del cañón | [Fidelidad Nethergate](Fidelidad%20Nethergate.md) |
| 2026-12-12 | Follaje de Nethergate: matas que cubren un costado de cada pedestal y caen por el pilar, copas de árbol sobre las paredes del cañón y matas en los pilares sueltos, con hojas que se mecen | [Fidelidad Nethergate](Fidelidad%20Nethergate.md) |
| 2026-12-12 | La jinete cobra vida: se inclina hacia el giro y hacia delante con la velocidad, rebota con el aleteo y da un respingo al recibir un golpe | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 2026-12-12 | Titanes con movimiento v2: claves en cada fotograma a 30 fps, la cadera se hunde al pisar, brazos con retraso, golpe con anticipación y temblor, y alas con hueso propio | [Titán con modelo propio](Tit%C3%A1n%20con%20modelo%20propio.md) |
| 2026-12-12 | ZIP v1.5 (`e8c4f37`, PR #3 a #48) verificado desde una extracción limpia | [Bitácora de validación](Bit%C3%A1cora%20de%20validaci%C3%B3n.md) |
| 2026-12-12 | Pedido del usuario: dragones v3 (Cobre, Jade y Sentinela) con más detalle y movimiento más real: 27 huesos y clips horneados fotograma a fotograma | [Equipo por defecto](Equipo%20por%20defecto.md) |
| 2026-12-12 | Lado cercano de Halvalas con casas bajas modeladas: tejas, chimeneas y buhardillas | [Fidelidad Capture Points y ARAM](Fidelidad%20Capture%20Points%20y%20ARAM.md) |
| 2026-12-11 | Bases del MOBA y de Capture Points con fachadas y torres modeladas: arenisca y cúpulas verdes en la aliada, basalto con ventanas al rojo y torres de púas en la rival | [Fidelidad MOBA](Fidelidad%20MOBA.md) |
| 2026-12-11 | ZIP v1.4 (`36fcba8`, PR #3 a #45) verificado desde una extracción limpia | [Bitácora de validación](Bit%C3%A1cora%20de%20validaci%C3%B3n.md) |
| 2026-12-11 | Muros con runas del color del equipo en el arco trasero de las mesetas de Nethergate (video B, 2:40-3:20) | [Fidelidad Nethergate](Fidelidad%20Nethergate.md) |
| 2026-12-11 | Base enemiga de Proving Grounds con placas de costra negra y la lava en las grietas (video A, 10:25) | [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) |
| 2026-12-11 | Obelisco de Proving Grounds sobre roca alta modelada con una espiral de piedra (video A, 7:25) | [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) |
| 2026-12-11 | Columnas de humo blanco que suben de las nubes en Proving Grounds (video A, 6:40) | [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) |
| 2026-12-10 | Calles de Halvalas con casas modeladas (entramado, tejados de terracota, balcón, torreón) y torres de cúpula del kit | [Fidelidad Capture Points y ARAM](Fidelidad%20Capture%20Points%20y%20ARAM.md) |
| 2026-12-10 | Base de Proving Grounds con fachada de arenisca (ventanas de arco, almenas, contrafuertes) y torres de cúpula verde de 12 nervios, modeladas en Blender | [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) |
| 2026-12-10 | Cañón de Nethergate con pilares de roca modelados (contorno irregular, cornisas con musgo) en lugar de cilindros | [Fidelidad Nethergate](Fidelidad%20Nethergate.md) |
| 2026-12-10 | Torres de obsidiana con cristal del equipo en Asedio de la Caldera y Frontera de Ceniza | [Fidelidad MOBA](Fidelidad%20MOBA.md) |
| 2026-12-10 | ZIP v1.3 (`112d2cf`, PR #3 a #37) verificado desde una extracción limpia | [Bitácora de validación](Bit%C3%A1cora%20de%20validaci%C3%B3n.md) |
| 2026-12-10 | Pantalla «Dragones y equipo» con la paleta del HUD (tinta y bronce) sin mover la disposición | [Menús y carga](Men%C3%BAs%20y%20carga.md) |
| 2026-12-10 | Lobby de ARAM como previa 3D del dragón sorteado (con su único nuevo sorteo) y duelo LAN sobre la plaza del kit | [Menús y carga](Men%C3%BAs%20y%20carga.md) |
| 2026-12-10 | ZIP v1.2 (`f44f621`, PR #3 a #35) verificado desde una extracción limpia | [Bitácora de validación](Bit%C3%A1cora%20de%20validaci%C3%B3n.md) |
| 2026-12-10 | Pedido del usuario: previa 3D para elegir dragón y arma antes de cada modalidad, pantalla de carga al abrir y al entrar, y dragones semitransparentes sobre el atlas | [Menús y carga](Men%C3%BAs%20y%20carga.md) |
| 2026-12-09 | Pruebas nuevas: `test_control_scheme` (11) y `test_guitar_aura` (18, luego 22); la suite pasó de 27 a 29 | [Bitácora de validación](Bit%C3%A1cora%20de%20validaci%C3%B3n.md) |

## Lecciones para agentes

- **Lee antes de afirmar.** Comprueba en el código lo que dice un documento; la referencia afirmaba algo falso sobre los controles.
- **Un solo `WorldEnvironment`.** Para cambiar la luz de un mapa, modifica el nodo de `arena.tscn` (`pg_props.apply_environment`), no añadas otro.
- **Lanza las pruebas como el script.** `tools/run_all_tests.sh` usa `--fixed-fps 60`, una carpeta de datos temporal (`XDG_DATA_HOME`) y ventana con xvfb para las pruebas gráficas. Fuera de esas condiciones salen fallos falsos.
- **No inventes cifras.** Lo que no venga del original ni del usuario se marca como provisional, o se deja neutro (×1,0).
- **El arma por defecto es la Guitarra.** Una prueba que valide el pulso de la E debe fijar `selected_weapon_id = &"ascua"`.
- **Antes de entregar, corre `tools/qa/resistencia.gd`** en los modos que tocaste: detecta errores que solo salen tras minutos de juego.
- **Revisa la interfaz con captura** cada vez que añadas un control a una barra; a 1280 px el espacio se acaba pronto.
- **Arreglos tipados en GDScript:** un `[]` literal no sirve donde se espera `Array[Node3D]`; declara la variable con su tipo, o usa `assign()` para rellenar un arreglo tipado. Si una prueba no termina, busca un `SCRIPT ERROR` en la salida guardada en archivo.
- **Recursos compartidos del kit:** no modifiques un material de `shader()` o `solid()`, ni una malla de `cylinder()`, después de crearlos: los comparten muchas piezas. Para cambiar uno, usa `unique = true` o `duplicate()`.
- **El repo es público.** Nunca subas capturas, modelos, texturas, logos ni audio del juego original. Las comparaciones visuales se guardan fuera del repo.
- **PR en GitHub:** usa la API REST; GraphQL, etiquetas y releases están bloqueados aquí.
- **Cierre de cada entrega:** `docs/ESTADO.md`, esta bóveda ([Punto de reanudación](Punto%20de%20reanudaci%C3%B3n.md), [Bitácora de validación](Bit%C3%A1cora%20de%20validaci%C3%B3n.md) y este registro) y, si cambian los controles, el README.
- Antes de vestir una escena que usan las pruebas de ventana (`arena.tscn` y derivadas), mide su coste con `tools/perf/medir_escena.gd`: con renderizado por software, el resplandor y los shaders procedurales a pantalla completa multiplican el tiempo de esas pruebas.
- Al entrar en una modalidad desde el atlas, no esperes un solo `scene_changed`: el flujo es atlas → previa → carga → modalidad. Espera por ruta de escena con plazo en milisegundos, no en fotogramas.

Related: [Punto de reanudación](Punto%20de%20reanudaci%C3%B3n.md) · [Bitácora de validación](Bit%C3%A1cora%20de%20validaci%C3%B3n.md) · [Mapa de desarrollo](Mapa%20de%20desarrollo.md)
