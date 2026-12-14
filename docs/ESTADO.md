# Estado del proyecto

## Burbujas de Carpa · 14 de diciembre de 2026

Rama `feat/sonido-burbujas`, creada sobre `feat/dragon-carpa` (PR #114).

- **W de Carpa:** se ve como tres burbujas de vidrio azulado y suena a burbujas que revientan.
- **ZIP v3.1:** registrado.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 89/89 pasan.

## Carpa, dragón koi · 14 de diciembre de 2026

Rama `feat/dragon-carpa`, creada sobre `feat/atlas-nitido` (PR #113).

- **Carpa:** sexto dragón, un koi con aletas que baten como alas. Se puede elegir y también vuela entre los bots.
- **W:** lanza tres burbujas en abanico.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 89/89 pasan.

## Atlas nítido · 14 de diciembre de 2026

Rama `feat/atlas-nitido`, creada sobre `feat/tifon-sonido-retrato` (PR #112).

- **Atlas:** los dragones que lo sobrevuelan se dibujan a resolución completa con suavizado. Antes se veían borrosos.
- **ZIP v3.0:** registrado.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 88/88 pasan.

## Sonido y retrato de Tifón · 14 de diciembre de 2026

Rama `feat/tifon-sonido-retrato`, creada sobre `feat/tifon-jugable` (PR #111).

- **Sonido:** la W de Tifón suena a ráfaga de viento.
- **Retrato:** en el HUD se centra en la cabeza de Tifón.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 88/88 pasan.

## Tifón jugable · 14 de diciembre de 2026

Rama `feat/tifon-jugable`, creada sobre `feat/dragon-tifon` (PR #110).

- **Tifón:** se puede elegir. Su W es una ráfaga que atraviesa a los enemigos en línea.
- **«Elige tu dragón»:** muestra cinco tarjetas, con los modos en una sola fila.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 88/88 pasan.

## Tifón, dragón serpiente · 14 de diciembre de 2026

Rama `feat/dragon-tifon`, creada sobre `feat/pulido-aram` (PR #109).

- **Tifón:** dragón serpiente sin alas, de diseño propio, con modelo, esqueleto y animaciones propios. Vuela ondulando.
- **Dónde aparece:** entre los bots de los modos 5 contra 5, en el ARAM al azar, en la galería y sobre el atlas.
- **Pendiente:** hacerlo jugable rediseñando la selección para cinco o más dragones.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 88/88 pasan.

## Pulido: ARAM al azar y rendimiento · 14 de diciembre de 2026

Rama `feat/pulido-aram`, creada sobre `feat/estelas-sonidos` (PR #108).

- **ARAM:** cada bot sale con uno de los cuatro dragones al azar.
- **Atlas:** la ayuda nombra la R de cada arma.
- **Rendimiento:** medición actualizada. El MOBA tiene 1111 llamadas de dibujo, 27 más que en #100.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 87/87 pasan.

## Estelas en las alas y sonidos nuevos · 14 de diciembre de 2026

Rama `feat/estelas-sonidos`, creada sobre `feat/tridente` (PR #107).

- **Estelas:** los dragones dejan estelas claras en las puntas de las alas al volar deprisa.
- **Sonidos nuevos:** la W de Sentinela suena a escarcha y la de Ónix a drenaje. Son sonidos sintetizados propios.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 86/86 pasan.

## Tridente, cuarta arma · 14 de diciembre de 2026

Rama `feat/tridente`, creada sobre `feat/hud-duelo` (PR #106).

- **Tridente:** arma nueva de diseño propio, modelada en Blender. Su R, «marea», es la de mayor radio y menor daño.
- **Previa:** nombra la R de cada arma.
- **Bots:** los Ónix lo llevan.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 85/85 pasan.

## HUD del original en Santuario y Mire Bog · 14 de diciembre de 2026

Rama `feat/hud-duelo`, creada sobre `feat/dragon-onix` (PR #105).

- Los modos de uno contra uno (Santuario de balizas y Mire Bog) usan el HUD de los demás modos, en lugar del panel de texto del prototipo:
  - estandartes con la vida del jugador y del rival;
  - barra de acciones;
  - panel de objetivo;
  - minimapa con balizas o con la aldea y el anciano.
- La Arena de vuelo conserva su panel de texto.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 84/84 pasan.

## Ónix, cuarto dragón · 14 de diciembre de 2026

Rama `feat/dragon-onix`, creada sobre `feat/torreta-modelada` (PR #104).

- **Ónix:** dragón nuevo de sombra, de diseño propio, con corona de hueso y maza en la cola. Su modelo sale de `build_dragon_v3.py`.
- **Dónde aparece:** se puede elegir, vuela entre los bots de los modos 5 contra 5, en la galería y sobre el atlas.
- **W:** devuelve la mitad del daño como vida.
- **Selección:** «Elige tu dragón» muestra cuatro tarjetas.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 83/83 pasan.

## Torretas modeladas · 14 de diciembre de 2026

Rama `feat/torreta-modelada`, creada sobre `feat/nucleo-modelado` (PR #103).

- Las torretas de Capture Points y de las plazas de Proving Grounds son un modelo de Blender:
  - sillares biselados;
  - cornisa con ménsulas;
  - emisor con aletas bajo la cúpula de energía.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 82/82 pasan.

## Núcleo modelado · 14 de diciembre de 2026

Rama `feat/nucleo-modelado`, creada sobre `feat/sentinela-jugable` (PR #102).

- **Núcleo de La Caldera y la Frontera de Ceniza:** es un modelo de Blender. Tiene un zócalo octogonal con cuatro garras curvas y dieciséis runas, y una gema tallada.
- **Color y caída:** la gema y las runas brillan con el color del equipo y se apagan cuando cae el núcleo.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 81/81 pasan. Incluye los cambios de #102.

## Sentinela jugable y pociones modeladas · 14 de diciembre de 2026

Rama `feat/sentinela-jugable`, creada sobre `feat/balista-modelada` (PR #101).

- **Sentinela jugable:** es el tercer dragón que se puede elegir. Es un dragón de hielo, rápido y frágil (cifras provisionales).
  - Su W salta del objetivo a los dos enemigos más cercanos, con el 60 % del daño en cada salto.
  - Lleva montura y a la jinete.
  - Tiene su propia tarjeta en «Elige tu dragón».
- **Pociones del ARAM:** frascos modelados en Blender.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 78/80 en la primera pasada. Fallaban `test_v02_window` y `test_equipment_window`: con tres tarjetas, «Elige tu dragón» se salía de la ventana. Tras acortar la descripción de Sentinela, las dos pasan por separado (947/0 y 2004/0).

## Ballesta modelada · 14 de diciembre de 2026

Rama `feat/balista-modelada`, creada sobre `feat/santuario-modelado` (PR #100).

- **Nuevo:** la ballesta de Halvalas es un modelo de Blender: arco recurvado, culata, torno y plataforma giratoria sobre un zócalo octogonal.
- **Saeta:** también modelada, con plumas del color del equipo.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 79/79 pasan.

## Santuario y obelisco modelados · 14 de diciembre de 2026

Rama `feat/santuario-modelado`, creada sobre `feat/r-por-arma` (PR #99).

- **Santuario:** ahora es un modelo de Blender: corona de siete cuernos de obsidiana con vetas al rojo sobre un zócalo heptagonal.
- **Obelisco:** cristales tallados y una escalera en espiral de verdad.
- **Rendimiento:** el MOBA baja de 1262 a 1084 llamadas de dibujo.
- **Prueba:** `test_obelisco` actualizada.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 79/79 pasan.

## R propia de cada arma · 13 de diciembre de 2026

Rama `feat/r-por-arma`, creada sobre `feat/icono-w` (PR #98).

- **Ascua:** su R es una llamarada (45 de daño).
- **Martillo astral:** su R es un sismo que aturde 0,9 s.
- **Guitarra:** su R es un acorde dorado de 6 m.
- **ZIP v2.6** (`e3be8f3`, PR #3 a #98): entregado y verificado desde una extracción limpia.
- **Prueba:** nueva `test_r_arma`.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 79/79 pasan.

## Icono de la W · 13 de diciembre de 2026

Rama `feat/icono-w`, creada sobre `feat/ataque-w-dragon` (PR #97).

- **Barra:** la casilla W muestra el ataque del dragón (explosión de Cobre, lianas de Jade).
- **Pantalla previa:** lo nombra.
- **Fallo corregido:** en los modos de asedio, la W se pintaba siempre de dorado.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 78/78 pasan.

## Ataque W propio de cada dragón · 13 de diciembre de 2026

Rama `feat/ataque-w-dragon`, creada sobre `feat/clic-para-mover` (PR #96).

- **Cobre:** su W estalla en una bola de fuego de 3 m.
- **Jade:** su W enreda y aturde 1,2 s.
- Antes los dos compartían el mismo tiro potente.
- **ZIP v2.5** (`d656374`, PR #3 a #96): entregado y verificado desde una extracción limpia.
- **Prueba:** nueva `test_ataque_w`.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 78/78 pasan.

## Clic para mover · 13 de diciembre de 2026

Rama `feat/clic-para-mover`, creada sobre `feat/anillo-alcance` (PR #95).

- **Nuevo:** tercer esquema de controles, como el que añadió el original en 2014.
  - Un clic derecho fija un destino y el dragón vuela hasta él.
  - El aliento apunta solo al enemigo más cercano dentro de su alcance.
  - Las teclas son las mismas.
- **Atlas:** el botón pasa por Original → Clic para mover → WASD.
- **Pruebas:** nueva `test_clic_para_mover`.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 77/77 pasan.

## Anillo de alcance de las torres · 13 de diciembre de 2026

Rama `feat/anillo-alcance`, creada sobre `feat/paginas-runas` (PR #94).

- **Nuevo:** al acercarte a una torre enemiga aparece en el suelo un anillo rojo con su alcance. Se aviva cuando estás dentro. Es un diseño propio.
- **Prueba:** nueva `test_anillo_alcance`.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 76/76 pasan.

## Páginas de runas · 13 de diciembre de 2026

Rama `feat/paginas-runas`, creada sobre `feat/runas` (PR #93).

- **Nuevo:** antes de jugar el MOBA, Capture Points o Nethergate se elige la página de runas: equilibrada, ofensiva o defensiva. La elección se guarda.
- **Pantalla previa:** las teclas siguen el esquema de controles.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 75/75 pasan.

## Runas · 13 de diciembre de 2026

Rama `feat/runas`, creada sobre `feat/regeneracion-vida` (PR #92).

- **Nuevo:** página de 30 runas que se activan de 2 en 2 al subir de nivel (dato verificado): ataque, vida, regeneración, maná y recarga, con bonificaciones pequeñas.
- **HUD:** muestra «Runas N/30» con un rombo de color por runa.
- **Prueba:** nueva `test_runas`.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 74/75 en la pasada completa. `test_mana` esperaba 110 de maná máximo sin contar las runas de maná; se corrigió la prueba y pasa sola (10/0). El código del juego no cambió entre la pasada y la corrección.

## Regeneración de vida · 13 de diciembre de 2026

Rama `feat/regeneracion-vida`, creada sobre `docs/zip-v2.2` (PR #91).

- **Nuevo:** los dragones del jugador regeneran el 2 % de su vida base por segundo. Es la proporción de la wiki: 24/s sobre 1200.
- Solo en los modos con maná.
- **ZIP v2.3** (`081c811`, PR #3 a #91): entregado con todo lo implementado y verificado desde una extracción limpia.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 74/74 pasan.

## ZIP v2.2 · 13 de diciembre de 2026

Rama `docs/zip-v2.2`, creada sobre `feat/estallido-r` (PR #90). Solo documentación.

- **ZIP v2.2** (`1d12f72`, PR #3 a #90): entregado. `unzip -t` sin errores e importación limpia desde la extracción; `test_hechizos`, `test_hud_original` y `test_mana` pasan.
- **Siguiente trabajo posible:** regeneración de vida con la proporción de la wiki (24/s sobre unos 1400), torres Lightning y Fireball en otros modos, y cifras originales de las mejoras cuando haya datos.

**Validación:** sin cambios de código; la suite del PR #90 (74/74) sigue siendo la referencia.

## Estallido de la R · 13 de diciembre de 2026

Rama `feat/estallido-r`, creada sobre `feat/efectos-hechizos` (PR #89).

- **Nuevo:** el estallido de la R tiene anillo dorado y púas de luz. Antes era igual que el pulso cian de la E.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 74/74 pasan.

## Efectos de los hechizos · 13 de diciembre de 2026

Rama `feat/efectos-hechizos`, creada sobre `feat/nivel-aliados` (PR #88).

- **Rejuvenate:** chispas verdes que suben mientras cura.
- **Iron Hide** (acero) e **Immunity** (oro): brillo alrededor del dragón mientras dura el efecto.
- **Blink:** una nube morada al salir y otra al llegar.
- **Prueba:** `test_hechizos` comprueba los efectos.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 74/74 pasan.

## Nivel de los aliados · 13 de diciembre de 2026

Rama `feat/nivel-aliados`, creada sobre `feat/mana-por-nivel` (PR #87).

- **HUD:** la lista del equipo muestra el nivel de cada aliado sobre su retrato.
- **README:** resume las novedades de diciembre (PR #75 a #88).

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 74/74 pasan.

## Maná por nivel · 13 de diciembre de 2026

Rama `feat/mana-por-nivel`, creada sobre `feat/aliento-dragon` (PR #86).

- **Nuevo:** el maná máximo sube 5 por nivel (en el original, 50 sobre 1000) y se rellena lo añadido.
- **Coherencia:** el HUD, las pociones, el tesoro y la reaparición usan ese máximo.
- **ZIP v2.1** (`0891db3`, PR #3 a #86): entregado y verificado desde una extracción limpia.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 74/74 pasan.

## Aliento del dragón · 13 de diciembre de 2026

Rama `feat/aliento-dragon`, creada sobre `feat/subida-nivel` (PR #85).

- **Color:** el ataque principal tiene el color del dragón (fuego en Cobre, verde en Jade), porque en el original el Q es del dragón y E y R son del arma.
- **Aspecto:** los proyectiles con color brillan y el aliento del jugador deja estela.
- **Prueba:** nueva `test_aliento_dragon`.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 74/74 pasan.

## Subida de nivel · 13 de diciembre de 2026

Rama `feat/subida-nivel`, creada sobre `feat/mana-original` (PR #84).

- **Nuevo:** al subir de nivel aparece un anillo dorado con destellos bajo el dragón.
- **Jugador:** además, la banda de anuncios dice «¡Has subido a nivel N!» y suena un arpegio propio.
- **Prueba:** nueva `test_subida_nivel`.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 73/73 pasan.

## Maná con las proporciones del original · 13 de diciembre de 2026

Rama `feat/mana-original`, creada sobre `feat/niveles-nethergate` (PR #83).

- **Regeneración:** el maná se recupera a 2/s.
- **Aliento:** gasta 2/s mientras se dispara. Es la proporción de la wiki: 20/s sobre 1000.
- Disparar sin parar no agota el maná; W, E y R sí lo gastan.
- **Prueba:** nueva `test_mana`.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 72/72 pasan.

## Niveles en Nethergate · 13 de diciembre de 2026

Rama `feat/niveles-nethergate`, creada sobre `feat/sonido-rayo-portal` (PR #82).

- **Nethergate** sube de nivel como Halvalas: con cada esbirro o dragón abatido cerca, árbol de mejoras y teclas 1 a 5.
- **Código común:** la progresión vive ahora en `frontier_levels.gd`, de la que heredan los dos modos.
- **ZIP v2.0** (`a7601f8`, PR #3 a #82): entregado y verificado desde una extracción limpia.
- **Prueba:** nueva `test_nethergate_niveles`.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 71/71 pasan.

## Sonidos del rayo y del portal · 13 de diciembre de 2026

Rama `feat/sonido-rayo-portal`, creada sobre `feat/emblemas-torres` (PR #81).

- **Rayo:** la torre de rayos suena con un chasquido eléctrico propio.
- **Portal:** Recall suena con un zumbido creciente que sigue al dragón y se corta si lo hieren.
- Generados con `tools/audio/sintetizar.c`; los WAV anteriores no cambian.
- **Pruebas:** `test_hechizos` y `test_torres_elementales` comprueban los sonidos.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 70/70 pasan.

## Emblemas de las torres elementales · 13 de diciembre de 2026

Rama `feat/emblemas-torres`, creada sobre `feat/portal-recall` (PR #80).

- **Nuevo:** sobre cada torre del MOBA gira un emblema de su elemento:
  - cañón, de acero;
  - fuego, naranja con brasas;
  - rayos, diamante azul con chispas.
- **Minimapa:** cada torre lleva un punto de ese color.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 70/70 pasan.

## Portal de Recall · 13 de diciembre de 2026

Rama `feat/portal-recall`, creada sobre `feat/niveles-aram` (PR #79).

- **Nuevo:** al pulsar F (Recall) se abre bajo el dragón un portal morado, con aro, remolino, chispas y columna de luz, que crece durante los 2 s de canalización.
- **Interrupción:** una herida corta el regreso, como la vuelta con T de Capture Points.
- **Prueba:** `test_hechizos` gana 3 comprobaciones.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 70/70 pasan.

## Niveles en Halvalas (ARAM) · 13 de diciembre de 2026

Rama `feat/niveles-aram`, creada sobre `feat/retratos-3d` (PR #78).

- **Antes:** en Halvalas el nivel siempre era 1.
- **Ahora** cada esbirro o dragón abatido da experiencia al aliado más cercano, porque en ARAM el oro se deposita solo (wiki).
  - Se aplica la regla del MOBA: 1 punto por nivel y nivel máximo 15.
  - El jugador gasta los puntos con el árbol de «+» o con las teclas 1 a 5.
  - La barra de oro muestra el banco de la balista.
- **Prueba:** nueva `test_aram_niveles`.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 70/70 pasan.

## Retratos 3D del HUD · 13 de diciembre de 2026

Rama `feat/retratos-3d`, creada sobre `feat/torres-elementales` (PR #77).

- **Antes:** los retratos de la barra y de la lista del equipo eran un dibujo vectorial.
- **Ahora** muestran la cabeza del modelo 3D de cada dragón, renderizada una sola vez, como el pequeño logotipo de la captura del original. Sin GPU vuelven al dibujo vectorial.
- **Prueba:** nueva `test_retratos_window`.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 69/69 pasan.

## Torres elementales del MOBA · 13 de diciembre de 2026

Rama `feat/torres-elementales`, creada sobre `feat/alcances` (PR #76).

- **Antes:** las tres torres de cada bando del MOBA eran iguales.
- **Ahora** hay una de cada tipo de la wiki:
  - **cañón**: dispara recto y llega 2 m más lejos;
  - **fuego**: sus bolas persiguen;
  - **rayos**: alcanzan a la vez a los tres enemigos más cercanos, con rayos quebrados blancos.
- **ZIP v1.9** (`24d1d5a`, PR #3 a #76): entregado y verificado desde una extracción limpia.
- **Prueba:** nueva `test_torres_elementales`.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 68/68 pasan.

## Alcances y proyectiles buscadores · 13 de diciembre de 2026

Rama `feat/alcances`, creada sobre `feat/controles-hud-v2` (PR #75). Pedido del usuario.

- **Antes:** el ataque principal llegaba a 58 m y el secundario a 74 m, casi de punta a punta del mapa. Las torres solo disparaban a 4,8 o 7,5 m.
- **Ahora:**
  - El principal llega a 11 m y el secundario a 13 m; los bots, a 11 m.
  - Las torres alcanzan 13 m: lo mismo que el dragón o más, como confirma el usuario.
- **Buscadores**, como las torres Fireball y el Fear Swarm de la wiki:
  - el aliento de Jade y las torres de fuego de Proving Grounds siguen al objetivo;
  - si el objetivo huye fuera de su alcance, desaparecen sin alcanzarlo.
- **Prueba:** nueva `test_alcances`. Cifras provisionales; detalle en [Alcances y proyectiles](obsidian/Alcances%20y%20proyectiles.md).

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 64/67 en la pasada completa. Las 3 que fallaron esperaban la vida de proyectil de 2 s o una torre sin alcance; se corrigieron y pasan solas (`test_dragon_profiles` 62/0, `test_siege_arena` 32/0, `test_t04_window` 49/0). El código del juego no cambió entre la pasada y las correcciones.

## HUD y controles como la captura del original · 13 de diciembre de 2026

Rama `feat/controles-hud-v2`, creada sobre `feat/marcadores-atlas` (PR #74). Pedido del usuario con dos capturas del HUD original.

- **Barra inferior:** orbe de vida, Q (ataque principal), W (secundario), retrato del dragón, E y R (habilidades del arma), D (cura), F (portal a la base) y orbe de maná. Todas con su recarga.
- **Árbol de mejoras:** medallón con los puntos y cinco «+» numerados sobre Q, W, retrato, E y R; las teclas 1 a 5 también gastan (verificado en la wiki). Cinco tipos de mejora, con cifras provisionales.
- **Izquierda:** escudo de nivel, barra de oro con tope (en el original, «Gold Capacity» de cada dragón; aquí 100 en el MOBA y Capture Points, a escala de la economía del proyecto) y barra de experiencia; encima, el equipo con el retrato de cada dragón y su arma.
- **Controles:** el esquema original es el predeterminado: Q o clic izquierdo, W, E, R (habilidad nueva del arma), D y F. Hechizos por defecto: Rejuvenate y **Recall** (nuevo: 2 s de canalización y vuelta a la base).
- **ZIP v1.8** (`a577967`, PR #3 a #74): entregado y verificado desde una extracción limpia.
- **Pruebas:** nueva `test_hud_original`; las pruebas de WASD fijan el esquema mixto.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 66/66 pasan.

## Marcadores del atlas · 13 de diciembre de 2026

Rama `feat/marcadores-atlas`, creada sobre `feat/bastiones-roca` (PR #73).

- **Antes:** los destinos del atlas eran botones grises.
- **Ahora** son cintas con el nombre en las letras del juego y un alfiler con una gema que señala el lugar, como en el mapa del video A (0:30). La gema del destino elegido brilla.
- **Prueba:** nueva `test_marcadores_atlas`.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 65/65 pasan.

## Bastiones de Capture Points sobre peñascos · 13 de diciembre de 2026

Rama `feat/bastiones-roca`, creada sobre `feat/islas-carril` (PR #72).

- **Antes:** cada bastión de Capture Points flotaba sobre dos esferas color arena.
- **Ahora** se apoya en un peñasco grande, oscuro, facetado y cuarteado, como el resto del cielo.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 64/64 pasan.

## Islas de los carriles del MOBA · 12 de diciembre de 2026

Rama `feat/islas-carril`, creada sobre `feat/acabado-escamas` (PR #71).

- **Antes:** bajo los carriles del MOBA seguían las esferas color arena.
- **Ahora** usan los peñascos oscuros, facetados y cuarteados del resto del cielo, así que el mapa es coherente.
- **Prueba:** `test_rocas_flotantes` exige más peñascos en el MOBA.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 64/64 pasan.

## Acabado de las escamas · 12 de diciembre de 2026

Rama `feat/acabado-escamas`, creada sobre `feat/bruma-vitrina` (PR #70).

- **Nuevo:** como en el video B (4:30), los tres dragones tienen:
  - escamas más lustrosas;
  - contorno iluminado en la piel y la membrana;
  - cuernos y garras pulidos;
  - ojos que brillan.
  Lo hace `dragon_presentation.polish()`, una vez por modelo, tanto en partida como en los menús.
- **Prueba:** nueva `test_acabado_dragones`.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 64/64 pasan.

## Bruma de la vitrina · 12 de diciembre de 2026

Rama `feat/bruma-vitrina`, creada sobre `feat/emblema-victoria` (PR #69).

- **Nuevo:** en la vitrina de la vista previa, una bruma morada sale del pie de cada menhir y una luz morada tiñe la piedra, como en el video A (2:00).
- **Prueba:** `test_vitrina` comprueba también la bruma.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 63/63 pasan.

## Emblema de victoria y derrota · 12 de diciembre de 2026

Rama `feat/emblema-victoria`, creada sobre `feat/vitrina-estrado` (PR #68).

- **Nuevo:** al terminar la partida sale un emblema como el del video A (11:10): placa azul con borde dorado, cresta con gema y abanicos de cuchillas doradas. En derrota la placa es granate.
  - Función: `hud_kit.outcome_emblem()`; en Frontera y Nethergate, mediante `outcome_emblem.gd`.
- **Prueba:** nueva `test_emblema`.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 63/63 pasan.

## Vitrina de la vista previa · 12 de diciembre de 2026

Rama `feat/vitrina-estrado`, creada sobre `feat/anuncios-partida` (PR #67).

- **Antes:** el dragón giraba sobre un tambor gris con un disco de runas.
- **Ahora** está sobre un estrado de losas entre tres menhires con anillos morados que giran, en un bosque oscuro con niebla, como la vitrina del video A (2:00).
  - Modelos: `tools/art/build_vitrina.py`.
- **Prueba:** nueva `test_vitrina`.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 62/62 pasan.

## Anuncios de partida · 12 de diciembre de 2026

Rama `feat/anuncios-partida`, creada sobre `feat/mantos-follaje` (PR #66).

- **Nuevo:** al tomar un punto de captura o invocar al titán en Nethergate cruza la pantalla una banda verde con el anuncio, como en el video B (2:00). Para el rival la banda es roja.
  - Función: `siege_hud.announce()`.
  - Textos del rival y duración: provisionales.
- **Prueba:** nueva `test_anuncios`.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 61/61 pasan.

## Mantos de follaje en Nethergate · 12 de diciembre de 2026

Rama `feat/mantos-follaje`, creada sobre `feat/torre-nethergate` (PR #65).

- **Nuevo:** las paredes del cañón tienen, además de las copas, mantos de matas grandes y matas que cuelgan hacia el cañón, como las masas de hojas del video B (4:30).
- **Prueba:** `test_follaje` cuenta los mantos.
- **Coste:** sin cambio apreciable.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 60/60 pasan.

## Torres de Nethergate · 12 de diciembre de 2026

Rama `feat/torre-nethergate`, creada sobre `feat/base-nethergate-tesoro` (PR #64).

- **Torres:** dado de piedra oscura con gemas del equipo y un cristal oscuro en rombo, como en el video B (0:05). Modelos de `tools/art/build_torre_nether.py`.
- **Prueba:** nueva `test_torre_nether`.
- **ZIP v1.7** (`40fc236`, PR #3 a #64): entregado y verificado desde una extracción limpia.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 60/60 pasan.

## Tesoro y copas doradas en Nethergate · 12 de diciembre de 2026

Rama `feat/base-nethergate-tesoro`, creada sobre `feat/rio-lava` (PR #63).

- **Nuevo:** cada base de Nethergate tiene ahora, como en el video B (0:05):
  - un tesoro, solo como decorado;
  - copas doradas de otoño alrededor.
- **Pruebas:**
  - `test_meseta_nethergate` comprueba los tesoros;
  - `test_follaje` mira el área de juego real.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 59/59 pasan.

## Río de lava de la base enemiga · 12 de diciembre de 2026

Rama `feat/rio-lava`, creada sobre `feat/obelisco-losas` (PR #62).

- **Antes:** toda la meseta enemiga de Proving Grounds era lava.
- **Ahora** es como en el video A (10:25):
  - un río de lava de 18 m con placas de costra;
  - orillas de basalto;
  - explanadas de losas oscuras a los lados.
- **Prueba:** nueva `test_rio_lava`.
- **Coste:** unos 10 ms más con llvmpipe.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 59/59 pasan.

## Obelisco con losas y roca cuarteada · 12 de diciembre de 2026

Rama `feat/obelisco-losas`, creada sobre `feat/gargolas-plaza` (PR #61).

- **Obelisco:** una corona de seis losas oscuras se abre alrededor de los cristales amarillos, como en el video A (7:25). Modelo de `tools/art/build_obelisco.py`.
- **Roca cuarteada:** `rock.gdshader` gana `cracks`. La usan los peñascos flotantes de PG, el MOBA y Capture Points, y la roca del obelisco.
- **Prueba:** nueva `test_obelisco`.
- **Coste:** sin cambio apreciable.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 58/58 pasan.

## Gárgolas del borde de la plaza · 12 de diciembre de 2026

Rama `feat/gargolas-plaza`, creada sobre `feat/rocas-flotantes` (PR #60).

- **Nuevo:** cuatro cabezas de dragón de piedra asoman del acantilado de la plaza de Proving Grounds y echan un chorro de bruma blanca al vacío, como en el video A (6:40).
- **Modelo:** `tools/art/build_gargola.py`. **Partículas:** `_gargoyles()`.
- **Prueba:** nueva `test_gargolas`.
- **Coste:** con llvmpipe, unos 4-8 ms más.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 57/57 pasan.

## Peñascos flotantes facetados · 12 de diciembre de 2026

Rama `feat/rocas-flotantes`, creada sobre `feat/cristales-nethergate` (PR #59).

- **Antes:** los peñascos flotantes eran esferas deformadas color arena.
- **Ahora** son rocas oscuras y angulosas, casi planas arriba y afiladas abajo, como en el video A.
  - Tres modelos de `tools/art/build_rocas_flotantes.py`.
  - Están en Proving Grounds, el MOBA y Capture Points.
- **Prueba:** nueva `test_rocas_flotantes`.
- **Coste:** sin cambio apreciable.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 56/56 pasan.

## Campos de cristales de Nethergate · 12 de diciembre de 2026

Rama `feat/cristales-nethergate`, creada sobre `feat/keep-gate-modelada` (PR #58).

- **Antes:** cada racimo tenía 9 púas sueltas.
- **Ahora** cada meseta tiene dos macizos de cientos de púas azules en abanico alrededor de una roca, como en el video B. Las puntas son claras y el contorno brilla.
  - Modelo: `tools/art/build_cristales.py`.
  - Sombreador: `cristal.gdshader`.
- **Prueba:** nueva `test_cristales`.
- **Coste:** sin cambio apreciable.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 55/55 pasan.

## Keep Gate modelada · 12 de diciembre de 2026

Rama `feat/keep-gate-modelada`, creada sobre `feat/meseta-nethergate` (PR #57).

- **Antes:** la Keep Gate eran bloques redondeados pardos y postes cilíndricos, sin puerta.
- **Ahora** es como en el video B:
  - muro de bloques grises facetados con pilares;
  - puerta de tablones con herrajes, que desaparece al caer y deja pasar al titán.
  Modelos de `tools/art/build_keep_gate.py`.
- **Prueba:** nueva `test_keep_gate`.
- **Coste:** sin empeorar, con 61 llamadas de dibujo menos.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 54/54 pasan.

## Mesetas de Nethergate · 12 de diciembre de 2026

Rama `feat/meseta-nethergate`, creada sobre `feat/jaula-modelada` (PR #56).

- **Suelo:** losas grises sueltas sobre tierra oscura, en vez del enlosado pardo continuo (`cobble.gdshader`: `gaps`).
- **Portal:** de 5,2 m, con llamas que suben por el aro (`P.portal(..., flames)`), como en el video B.
- **Prueba:** nueva `test_meseta_nethergate`.
- **Coste:** sin empeorar.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 53/53 pasan.

## Jaula del titán modelada · 12 de diciembre de 2026

Rama `feat/jaula-modelada`, creada sobre `feat/adoquin-medallones` (PR #55).

- **Antes:** la jaula eran diez barras de energía rectas y un aro.
- **Ahora** es como en el video A:
  - ocho barrotes curvos, como cuernos, que se cierran sobre el titán;
  - rayos azules quebrados entre ellos.
  Modelo de `tools/art/build_jaula.py`; sirve a PG, al MOBA, a Capture Points y a ARAM.
- **Prueba:** nueva `test_jaula`.
- **Coste:** sin empeorar.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 52/52 pasan.

## Medallones de adoquín y agua con ondas · 12 de diciembre de 2026

Rama `feat/adoquin-medallones`, creada sobre `feat/tesoro-modelado` (PR #54).

- **Medallones:** de adoquín menudo y gris en anillos, con abombado simulado, como en el video A (`cobble.gdshader`: `setts`, `dome`). Las calles y la arena no cambian.
- **Agua:** azul media con muchas ondas pequeñas (`water.gdshader`: `ripples` y paleta nueva).
- **Prueba:** nueva `test_adoquin_medallones`.
- **ZIP v1.6** (`c475292`, PR #3 a #54): entregado y verificado desde una extracción limpia.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 51/51 pasan.

## Tesoro modelado · 12 de diciembre de 2026

Rama `feat/tesoro-modelado`, creada sobre `feat/pedestales-medallones` (PR #53).

- **Antes:** el tesoro (Hoard) era un octógono liso con postes y haces casi verticales.
- **Ahora** es como en el video A:
  - borde de bloques pardos;
  - cuatro colmillos de cristal cuyos haces cian se abren hacia fuera;
  - monedas desparramadas alrededor.
  Modelo de `tools/art/build_tesoro.py`; sirve a Proving Grounds, al MOBA y a Halvalas.
- **Prueba:** nueva `test_tesoro`.
- **Coste:** sin cambio (el modelo no proyecta sombra).

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 50/50 pasan.

## Pedestales con medallones · 12 de diciembre de 2026

Rama `feat/pedestales-medallones`, creada sobre `feat/agua-nethergate` (PR #52).

- **Antes:** los pedestales de Nethergate usaban el disco trenzado de Capture Points, que al capturarse se veía casi blanco.
- **Ahora** se parecen al video B:
  - piedra oscura con cuatro medallones de nudos y gemas (`rune_disc.gdshader`, `style = 1`);
  - aro de 24 tachones modelado en Blender (`tools/art/build_aro_pedestal.py`).
- **Prueba:** nueva `test_pedestales`.
- **Coste:** sin cambio apreciable.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 49/49 pasan.

## Agua y bruma de Nethergate · 12 de diciembre de 2026

Rama `feat/agua-nethergate`, creada sobre `feat/follaje-nethergate` (PR #51).

- **Antes:** el agua del cañón era casi negra y el fondo se hundía en negro.
- **Ahora:**
  - el agua es gris azulada, con destellos que laten sobre las crestas (`water.gdshader`, parámetro `glints`, apagado en los demás mapas);
  - una bruma de altura gris azulada aclara la profundidad del cañón, como en el video B.
- **Prueba:** nueva `test_agua_nethergate`.
- **Coste con llvmpipe:** mediana de 302 ms frente a 291-298 ms antes.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 48/48 pasan.

## Follaje de Nethergate · 12 de diciembre de 2026

Rama `feat/follaje-nethergate`, creada sobre `feat/jinete-vivo` (PR #50).

- **Antes:** el cañón solo tenía rocas con musgo.
- **Ahora** tiene el follaje del video B:
  - dos matas que cubren un costado de cada pedestal y caen por el pilar;
  - copas de árbol sobre las paredes;
  - matas en los pilares sueltos.
- **Modelos:** `tools/art/build_follaje.py` (Blender) y texturas de `tools/art/hornear_hojas.py`.
- **Sombreado:** hojas triplanares, oclusión en el color de vértice y balanceo con el viento (`scripts/foliage.gd`).
- **Coste:** prácticamente el mismo (llvmpipe: 291-298 ms frente a 286-294 ms).
- **Prueba:** nueva `test_follaje`.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 47/47 pasan.

## Jinete viva · 12 de diciembre de 2026

Rama `feat/jinete-vivo`, creada sobre `feat/titanes-movimiento` (PR #49).

- **Antes:** la jinete iba rígida sobre la silla.
- **Ahora** se mueve por código (`_animate_rider`):
  - se inclina hacia el giro y hacia delante con la velocidad;
  - rebota con un leve retraso respecto al aleteo;
  - da un respingo al recibir un golpe.
- **Pruebas:** nueva `test_jinete_vivo`. `test_guitar_aura` tolera el rebote al guardar la guitarra.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 46/46 pasan.

## Titanes con movimiento v2 · 12 de diciembre de 2026

Rama `feat/titanes-movimiento`, creada sobre `feat/dragones-v3` (PR #48).

- **Fallo de animación:** los titanes se movían a saltos, con claves cada 4-6 fotogramas, un ataque de 4 poses y alas rígidas.
- **Ahora,** horneados en cada fotograma a 30 fps:
  - **reposo** con respiración;
  - **paso pesado** en el que la cadera se hunde al pisar;
  - **golpe** con anticipación, temblor del impacto y recuperación.
- **Alas articuladas:** el demonio y el serafín tienen huesos de ala propios.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 45/45 pasan.

## Dragones v3 · 12 de diciembre de 2026

Rama `feat/dragones-v3`, creada sobre `feat/tejados-halvalas` (PR #47). Pedido del usuario: dragones con arte y movimiento más nítidos y reales.

- **Generador:** Cobre, Jade y Sentinela salen del mismo `tools/art/build_dragon_v3.py`.
- **Esqueleto de 27 huesos.** El ala tiene seis: húmero, antebrazo, dedo guía y tres dedos de membrana.
- **Animaciones horneadas fotograma a fotograma a 30 fps:**
  - aleteo asimétrico con el ala plegada en la subida;
  - cabeza estabilizada y onda en la cola;
  - ataque con carga, impacto con rebote y muerte en espiral.
- **Detalle:** dientes, cejas, fosas nasales y nudillos, más rasgos de cada especie.
- **Fallos corregidos durante el trabajo:**
  - alas que colgaban arrugadas al empezar la subida;
  - escamas tan finas que parecían un tejido de punto.
- **Ajustes:** Jade usa la misma silla que Cobre. Se borraron las texturas de los modelos anteriores.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 45/45 pasan.

## Tejados del lado cercano de Halvalas · 12 de diciembre de 2026

Rama `feat/tejados-halvalas`, creada sobre `feat/bases-modeladas` (PR #46).

- **Fallo de aspecto:** el lado cercano de la calle eran cajas con una losa inclinada por tejado.
- **Ahora:** dos casas bajas de Blender (`tejado_a.glb`, `tejado_b.glb`), con hileras de teja, chimeneas y buhardillas. Son bajas para no tapar la cámara.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 45/45 pasan.

## Bases del MOBA y de Capture Points modeladas · 11 de diciembre de 2026

Rama `feat/bases-modeladas`, creada sobre `feat/muros-runas-nethergate` (PR #45).

- **Fallo de aspecto:** las bases conservaban fachadas en caja y torres de primitivas.
- **Ahora** usan los modelos de Blender del tutorial (PR #40) y dos variantes rivales nuevas:
  - **Aliada:** arenisca con cúpulas verdes.
  - **Rival:** basalto con ventanas al rojo y torres con corona de púas (`fachada_basalto.glb`, `torre_puas.glb`).
- **Coste:** 254 ms por fotograma en el MOBA con renderizado por software, frente a 243.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 45/45 pasan.

## Muros con runas en Nethergate · 11 de diciembre de 2026

Rama `feat/muros-runas-nethergate`, creada sobre `feat/costra-lava` (PR #44).

- **Detalle que faltaba:** los «muros con runas» del interior de la base, que se ven en el video B (2:40-3:20) del original.
- **Ahora:** cada meseta tiene 7 tramos de muro de sillares oscuros en el arco trasero, con un glifo del color del equipo en la cara interior.
- **Juego:** los muros quedan por debajo del plano de vuelo y no tapan la boca de la meseta.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 45/45 pasan.

## Costra de lava en la base enemiga de Proving Grounds · 11 de diciembre de 2026

Rama `feat/costra-lava`, creada sobre `feat/obelisco-pg` (PR #43).

- **Fallo de fidelidad:** la lava estaba al revés que en el original. Era casi todo lava con una red fina de costra, y el video A (10:25) muestra costra negra en celdas con la lava en las grietas.
- **Ahora:** `lava.gdshader` tiene un modo `plates` con placas de costra negra y grietas al rojo. La Caldera sigue como antes.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 45/45 pasan.

## Obelisco de Proving Grounds con espiral · 11 de diciembre de 2026

Rama `feat/obelisco-pg`, creada sobre `feat/humo-proving-grounds` (PR #42).

- **Roca:** la roca alta del obelisco es ahora el pilar modelado (`rock_pillar`), en lugar de un cilindro liso.
- **Espiral:** 20 peldaños de piedra bajan en espiral alrededor de la roca, como en el video A (7:25) del original.
- **Fallo corregido:** la primera espiral parecía una rueda dentada vista desde arriba. Ahora es más abierta, con los peldaños tangentes, y empieza bajo la corona.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 45/45 pasan.

## Columnas de humo en Proving Grounds · 11 de diciembre de 2026

Rama `feat/humo-proving-grounds`, creada sobre `feat/casas-halvalas` (PR #41).

- **Detalle que faltaba:** las columnas de humo blanco que suben de las nubes junto al borde de la plaza, en el video A (6:40) del original.
- **Ahora:** tres emisores de partículas sin sombra. Suben como mucho 13,5 m, así que no tapan el plano de vuelo.
- **Prueba nueva:** `test_humo`, 7 comprobaciones.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 45/45 pasan.

## Calles de Halvalas con casas modeladas · 10 de diciembre de 2026

Rama `feat/casas-halvalas`, creada sobre `feat/base-proving-grounds` (PR #40).

- **Fallo de aspecto:** las casas de ARAM eran cajas con rectángulos oscuros por ventanas.
- **Ahora:** tres casas modeladas en Blender (`tools/art/build_halvalas.py`), con tejados de terracota y ventanas encendidas:
  - con entramado;
  - alta, con balcón;
  - con torreón.
- **Cúpulas:** cada cuarta parcela lleva detrás una torre con la cúpula del kit.
- **Diseño:** propio. Las fuentes del original solo hablan de «calles de Halvalas», sin imágenes.
- **Coste:** 252 ms por fotograma con renderizado por software, frente a 239.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 44/44 pasan.

## Base de Proving Grounds modelada · 10 de diciembre de 2026

Rama `feat/base-proving-grounds`, creada sobre `feat/pilares-nethergate` (PR #39).

- **Fallo de aspecto:** la fachada era una caja con rectángulos oscuros por ventanas, y las torres, un cilindro con media esfera.
- **Modelos nuevos**, de Blender (`tools/art/build_base_pg.py`), según el video A del original:
  - **Fachada de arenisca:** ventanas de arco, contrafuertes y almenas.
  - **Torre:** tambor con pilastras y ventanas, y cúpula verde de 12 nervios con linterna y aguja dorada.
- **Coste:** el mismo, 213 ms por fotograma con renderizado por software frente a 208.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 44/44 pasan.

## Cañón de Nethergate con pilares de roca modelados · 10 de diciembre de 2026

Rama `feat/pilares-nethergate`, creada sobre `feat/torres-caldera` (PR #38). Pedido del usuario: usar toda la información del original y modelos para recrear mejor los mapas.

- **Fallo de aspecto:** las paredes del cañón eran cilindros lisos que parecían troncos.
- **Ahora:** tres pilares modelados en Blender (`tools/art/build_pilares.py`), con contorno irregular, cornisas y ensanche hacia el fondo.
  - El sombreado de roca pone el musgo en las cornisas, como en el video B del original.
  - Se usan en las paredes del cañón, en los pilares sueltos, bajo la meseta y bajo los pedestales.
- **Fallos corregidos:**
  - la roca asomaba por el empedrado: tapa plana y roca casi sin relieve bajo la meseta y los pedestales;
  - el coste subió a 320 ms por fotograma con renderizado por software: modelo de 1080 triángulos y sin sombra en los pilares del fondo, 268 ms frente a 227.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 44/44 pasan.

## Torres de la Caldera y de Frontera · 10 de diciembre de 2026

Rama `feat/torres-caldera`, creada sobre `feat/estilo-seleccion` (PR #37).

- **Fallo de aspecto:** las torres de Asedio de la Caldera y de Frontera de Ceniza seguían siendo un cono con una esfera, del prototipo.
- **Ahora:** usan la torre de obsidiana con cristal del color del equipo, la misma del MOBA (`skin = "elemental"`).

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 44/44 pasan.

## «Dragones y equipo» con la paleta del HUD · 10 de diciembre de 2026

Rama `feat/estilo-seleccion`, creada sobre `feat/pulido-menus` (PR #36).

- **Paleta:** fondo de tinta, filete y título en bronce y oro, y botones de arma y de modo en tinta y bronce.
- **Disposición:** cada botón usa una copia de la caja del tema por defecto con otros colores, así que los tamaños no cambian. Las pruebas de ventana miden esta pantalla al píxel y siguen pasando.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 44/44 pasan.

## Lobby de ARAM y duelo LAN · 10 de diciembre de 2026

Rama `feat/pulido-menus`, creada sobre `feat/previa-carga-atlas` (PR #35).

- **Lobby de ARAM:** ahora es la previa 3D del dragón sorteado, con el único nuevo sorteo (dato verificado) y la elección de arma. Antes era un formulario gris. Entra por la pantalla de carga.
- **Duelo LAN:** se juega sobre la plaza del kit, ampliada a 34 × 24 m. Antes había una caja azul que la tapaba.
- **Plaza** (`arena_presentation.gd`): admite otros tamaños con `half` y `play_half`.
- **Fallo corregido:** `grab_focus` diferido sobre un botón que ya había salido de la escena.
- **Pruebas:** `test_codex_modes` comprueba la previa del sorteo (24 comprobaciones).

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 44/44 pasan, incluido el duelo LAN.

## Previa, pantalla de carga y dragones en el atlas · 10 de diciembre de 2026

Rama `feat/previa-carga-atlas`, creada sobre `feat/pantano-mire-bog` (PR #34). Pedido del usuario.

- **Pantalla de carga** (`loading.tscn`): ahora es la escena principal.
  - Carga en segundo plano y muestra el título, el destino, una barra, un consejo y un dragón que cruza la pantalla.
  - Se usa también al entrar en cada modalidad.
  - Va precedida de una imagen de arranque propia (`assets/menu/arranque.png`).
- **Atlas:** tres dragones semitransparentes sobrevuelan el mapa (`atlas_flyers.gd`), por debajo de los marcadores y sin bloquear los clics.
- **Previa** (`prematch.tscn`):
  - antes de cada modalidad se ve el dragón en 3D, con la jinete y el arma, girando sobre un pedestal;
  - se eligen dragón, arma y, con los controles originales, los hechizos D y F;
  - en Proving Grounds incluye la tienda de la estela, que reemplaza al diálogo anterior.
- **Sin previa:** LAN, ARAM (dragón al azar) y la práctica de vuelo entran directos.
- **Fallos corregidos:** cámara de la previa sin orientar, dragones del atlas demasiado pequeños y cinco pruebas que esperaban entrar directo desde el atlas.
- **Pruebas:** `test_previa`, 19 comprobaciones.
- **Pendiente:** confirmar el origen de `assets/menu/atlas.jpg`, que llegó con la v0.7.1 sin documentar.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 44/44 pasan.

## Mire Bog como pantano · 10 de diciembre de 2026

Rama `feat/pantano-mire-bog`, creada sobre `feat/arena-isla` (PR #33).

- **Fallo de aspecto:** Mire Bog era un suelo gris con un anillo de árboles «piruleta» (cilindro y esfera), y el anciano era un cilindro con una esfera.
- **Ahora** (`mire_landscape.gd`):
  - claro de barro y musgo (textura horneada por `tools/art/hornear_lodo.py`) en medio de agua quieta, con charcas y juncos;
  - corro de árboles retorcidos con raíces en zanco y musgo colgante;
  - choza sobre pilotes en la aldea.
- **Anciano de Morth:** modelo propio con capucha, barba y cayado con farol. Mira hacia el dragón cuando lo sigue.
- **Modelos:** de `tools/art/build_pantano.py` (Blender 5.3). La procedencia está en `assets/pantano/PROCEDENCIA.md`. Mire Bog es del prototipo: todo el diseño es propio.
- **Fallo de distribución corregido:** las copas tapaban al jugador y, después, la choza. Los árboles van ahora en el agua, a 15,5-17 m, y ninguno a menos de 7 m de la choza.
- **Coste con renderizado por software:** 71 ms por fotograma, frente a 44 antes. Ninguna prueba de ventana usa esta escena.
- **Prueba nueva:** `test_mire_bog`, 9 comprobaciones. `test_codex_modes` sigue pasando.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 43/43 pasan.

## Arena de vuelo y Santuario con el kit · 10 de diciembre de 2026

Rama `feat/arena-isla`, creada sobre `feat/armas-jinete` (PR #32).

- **Fallo de aspecto:** Arena de vuelo y Santuario conservaban el prototipo: suelo gris con cuadrícula, ruinas de cajas, balizas como discos marrones y un panel azul.
- **Escenario nuevo** (`arena_presentation.gd`), con el kit del tutorial:
  - plaza de adoquín sobre una isla de roca;
  - pretil almenado, pilares rotos y medallón central;
  - mar de nubes e islotes.
- **Límite jugable** (±10 m): sigue marcado, ahora con una franja dorada.
- **Balizas:** runas talladas que se iluminan al capturar y encienden un haz (`beacon.gd`).
- **Panel de estado** (`hud.tscn`): paleta del HUD, con tinta oscura, filo de bronce y texto marfil. Afecta también a Mire Bog.
- **Sin colisiones nuevas.** Los dos modos son del prototipo; no existen en el original.
- **Fallo de rendimiento:** la primera versión costaba 314 ms por fotograma con renderizado por software, frente a 88 ms antes, y `test_equipment_window` pasó su límite. Causas: resplandor, mar de nubes, adoquín procedural a pantalla completa y medallón procedural.
- **Arreglo:**
  - adoquín horneado en textura (`tools/art/hornear_adoquin.py`, `pg_props.cobble_baked`);
  - medallón de sillares;
  - sin resplandor ni nubes;
  - rocas lejanas sin sombra.
- **Resultado:** 67 ms por fotograma, frente a 48 ms de la arena antigua. La prueba tarda 377 s.
- **Ejecutor de pruebas:** el límite por prueba sube de 360 a 600 s. Esa prueba ya usaba 300 s antes de este cambio.
- **Prueba nueva:** `test_arena_isla`, 10 comprobaciones.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 42/42 pasan.

## Armas de la jinete · 10 de diciembre de 2026

Rama `feat/armas-jinete`, creada sobre `feat/portales-capture` (PR #31).

- **Fallo de aspecto:** con Martillo astral o Ascua, la jinete no llevaba nada y junto al dragón flotaba un prisma de color.
- **Modelos nuevos**, hechos en Blender por `tools/art/build_armas.py`:
  - **Martillo astral:** cabeza de piedra azul con runas que brillan y bandas de plata.
  - **Ascua:** vara de madera con garras de bronce y una brasa encendida.
- **Cómo se llevan:** las tres armas cuelgan a la espalda de la jinete con la misma postura (`dragon_presentation.WEAPON_MODELS`). Solo la guitarra se toca durante el aura.
- **Dragones sin silla:** conservan el marcador genérico del arma.
- **Galería 3D:** muestra el arma equipada.
- **Diseño:** las armas son del proyecto. La procedencia está en `assets/weapons/PROCEDENCIA.md`.
- **Prueba nueva:** `test_armas_jinete`, 13 comprobaciones.
- **ZIP v1.1** (`8b1d7a4`, PR #3 a #31): verificado desde una extracción limpia.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 41/41 pasan.

## Teletransportadores de Capture Points · 10 de diciembre de 2026

Rama `feat/portales-capture`, creada sobre `feat/pociones-aram` (PR #30).

- **Fallo de aspecto:** los 5 portales de cada base eran tambores con un aro gris y un número casi invisible.
- **Ahora** cada portal tiene:
  - una runa tallada propia;
  - un haz de energía que se enciende solo cuando el equipo controla ese punto;
  - un número grande, del 1 al 5.
- **Fallo de distribución:** la etiqueta «Teleporters» cruzaba la fila de portales y tapaba «Titan Cage». Se movieron las dos.
- **Prueba nueva:** `test_portales`, 8 comprobaciones.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 40/40 pasan.

## Pociones de ARAM · 10 de diciembre de 2026

Rama `feat/pociones-aram`, creada sobre `feat/saeta-balista` (PR #29).

- **Fallo de aspecto:** las pociones que sueltan los esbirros eran prismas planos.
- **Ahora:** son matraces con líquido verde (vida) o azul (maná), vidrio, cuello, corcho y luz suave (`pg_props.potion_flask`).
- **Movimiento:** flotan y giran.
- **Recogida:** a 1,8 m en horizontal, como antes. Así subirlas del suelo no cambia la distancia.
- **Prueba nueva:** `test_pociones`, 8 comprobaciones.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 39/39 pasan.

## Saeta de la balista de ARAM · 10 de diciembre de 2026

Rama `feat/saeta-balista`, creada sobre `feat/escudo-jaula` (PR #28).

- **Fallo de aspecto:** la saeta era un prisma plano de un solo color.
- **Ahora:** tiene astil, punta de hierro, tres plumas y una estela del color del equipo (`pg_props.ballista_bolt`).
- **Ballesta:** la de Halvalas retrocede al disparar y se recarga en 1,2 s (`halvalas_landscape.fire_ballista`).
- **Sonido:** suenan el disparo (`tiro_potente`) y cada impacto.
- **Diseño:** propio; no hay imágenes de la balista original.
- **Prueba nueva:** `test_balista`, 8 comprobaciones.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 38/38 pasan.

## Escudo de la jaula del MOBA · 10 de diciembre de 2026

Rama `feat/escudo-jaula`, creada sobre `feat/tesoro-halvalas` (PR #27).

- **Regla verificada (wiki y reseña):** destruir un obelisco quita de golpe un gran trozo del escudo de la jaula, y cada santuario destruido acelera mucho su desgaste. Antes el escudo era todo o nada: caía cuando caían las 6 estructuras.
- **Ahora** (`scripts/classic_moba.gd`):
  - escudo de 100 por equipo (`cage_shield`);
  - cada obelisco caído resta 25 de golpe (`OBELISK_CHUNK`);
  - cada santuario caído desgasta 1,5 por segundo (`SHRINE_DECAY`);
  - al llegar a 0 la jaula pierde el escudo. Con las 6 estructuras caídas también lo pierde, como antes.
- **HUD:** mientras hay escudo, el estandarte muestra su valor (como el «Titan Shield» del tutorial original); después, la vida de la jaula. `siege_hud.gd` gana `_banner_value()` y `_banner_fraction()`.
- **Provisional:** las cifras 100, 25 y 1,5.
- **Prueba nueva** `test_moba_escudo` (10 comprobaciones). `test_codex_modes` sigue pasando. Prueba de resistencia: 6 minutos de MOBA solo, sin errores, con victoria aliada.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: 37/37 pasan.

**Siguiente tarea:** escuchar el sonido y medir FPS en Windows. Los otros 9 hechizos y las runas cuando haya datos o los defina el usuario.

## Tesoro de Halvalas · 10 de diciembre de 2026

Rama `feat/tesoro-halvalas`, creada sobre `feat/lan-jinete` (PR #26).

- **Regla verificada en la wiki:** en ARAM el oro se deposita solo, y el tesoro únicamente limpia estados negativos; no cura. Ya está en `scripts/aram.gd`: un tesoro por base (`hoards`, x = ±35) quita el aturdimiento a los dragones de su equipo que están a menos de 2,4 m. El tesoro rival no limpia.
- **Escenario:** tesoro dorado reducido al 60 % entre los santuarios y la jaula, con la etiqueta «Hoard». Con el tamaño completo en x = 37 se encimaba con la jaula (x = 40), así que se movió y se redujo.
- **Provisional:** posición y radio.
- `test_halvalas` sube a 14 comprobaciones: limpia, no cura y el tesoro rival no limpia.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: **36/36 pasan**. Captura de la base rival (privada).

**Siguiente tarea:** escuchar el sonido y medir FPS en Windows. Los otros 9 hechizos y las runas cuando haya datos o los defina el usuario.

## La jinete en el duelo LAN · 10 de diciembre de 2026

Rama `feat/lan-jinete`, creada sobre `feat/galeria-jinete` (PR #25).

- El duelo LAN (`scripts/lan_duel.gd`) instanciaba los modelos de Cobre y Jade sin la jinete. Ahora usa `dragon_presentation.mount_rider_on()`, como la partida y la galería.
- `test_lan_duel` (anfitrión e invitado por 127.0.0.1) sigue dando movimiento, daño y resultados opuestos.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: **36/36 pasan**.

**Siguiente tarea:** escuchar el sonido y medir FPS en Windows. Los otros 9 hechizos y las runas cuando haya datos o los defina el usuario.

## La jinete en la galería 3D · 10 de diciembre de 2026

Rama `feat/galeria-jinete`, creada sobre `feat/galeria-titanes` (PR #24).

- **Función compartida `dragon_presentation.mount_rider_on(model, kind, with_guitar)`**: monta a la jinete sobre el hueso Spine y, si se pide, la guitarra colgada. Devuelve `{rider, guitar}`. La usan la partida (`_mount_rider`) y la galería.
- **Galería:** Cobre y Jade se ven con la jinete, y con la guitarra a la espalda si es el arma elegida.
- `GUITAR_SLUNG` pasa a ser constante, con la misma base exacta que antes, para poder usarla sin instancia.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: **36/36 pasan**. `test_guitar_aura` (22) y `test_presentation` (49) siguen pasando. Captura de Cobre con la jinete en la galería (privada).

**Siguiente tarea:** escuchar el sonido y medir FPS en Windows. Los otros 9 hechizos y las runas cuando haya datos o los defina el usuario.

## Titanes en la galería 3D · 10 de diciembre de 2026

Rama `feat/galeria-titanes`, creada sobre `feat/guia-juego` (PR #23).

- **Fila «Titanes»** en la galería («Ver dragones 3D»): Titán (piedra), Demonio y Serafín, con los modelos de la partida.
- Al elegir un titán, los botones de acción pasan a Caminar, Golpe y Reposo. Al volver a un dragón recuperan Vuelo, Ataque, Impacto y Muerte. Cada modelo tiene su nombre y su descripción.
- **Encuadre propio para los titanes:** se mira más arriba (1,5 m) y desde más lejos, porque miden unos 3 m y tienen el origen en los pies. La primera versión los cortaba por arriba.
- `test_gallery` sube a 84 comprobaciones: titanes caminando, acciones propias, golpe y vuelta a un dragón. Todos los botones caben a 1280×720 y 960×540.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: **36/36 pasan**. Captura del serafín en la galería (privada).

**Siguiente tarea:** escuchar el sonido y medir FPS en Windows. Los otros 9 hechizos y las runas cuando haya datos o los defina el usuario.

## Guía del juego en el atlas · 10 de diciembre de 2026

Rama `feat/guia-juego`, creada sobre `feat/guardar-eleccion` (PR #22).

- La «Guía de modos» del atlas empieza ahora con un bloque **«Cómo jugar»**: disparo, Q y E (pulso o aura), los dos esquemas de controles, los hechizos D y F, niveles y puntos de mejora, volumen y que la elección se recuerda.
- **Arreglo:** el diálogo medía 834 px de alto y se salía de la pantalla a 720 px, incluso antes de este cambio. Ahora el texto va en una zona con desplazamiento de 900×520; con esto el diálogo mide 577 px. Revisado con captura.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: **36/36 pasan**. Captura de la guía abierta (privada).

**Siguiente tarea:** escuchar el sonido y medir FPS en Windows. Los otros 9 hechizos y las runas cuando haya datos o los defina el usuario.

## Recordar la elección entre sesiones · 10 de diciembre de 2026

Rama `feat/guardar-eleccion`, creada sobre `feat/selector-hechizos` (PR #21).

- **Ahora se recuerdan entre sesiones** el dragón, el arma y los dos hechizos, en `user://ajustes.cfg` (sección `eleccion`), junto a los controles y el volumen.
  - `DragonRoster` guarda al elegir (`select_dragon`, `select_weapon`, `select_spell`) y carga al iniciar (`_load_choices`).
  - Ignora los valores no válidos, como un dragón inexistente o dos hechizos iguales.
- **`tools/run_all_tests.sh`:** cada prueba usa su propia carpeta de datos (`$logs/data/<prueba>`). Así lo que guarda una (por ejemplo, Jade y Martillo en `test_gallery`) no cambia los valores por defecto que espera otra.
- **Prueba nueva** `test_guardar_eleccion` (6 comprobaciones).
- **Arreglo durante el desarrollo:** se asignaba un literal sin tipo a `selected_spells` (`Array[StringName]`). Ahora se usa `assign()`.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: **36/36 pasan**, cada prueba con su propia carpeta de datos.

**Siguiente tarea:** escuchar el sonido y medir FPS en Windows. Los otros 9 hechizos cuando el usuario defina sus efectos.

## Selector de hechizos, Iron Hide e Immunity · 10 de diciembre de 2026

Rama `feat/selector-hechizos`, creada sobre `feat/hechizos` (PR #20).

- **Dos hechizos más del Códice**, con efecto deducido del nombre y cifras **provisionales**:
  - **Iron Hide:** recibe un 40 % menos de daño durante 4 s; recarga 18 s, 20 de maná.
  - **Immunity:** quita el aturdimiento y protege de él 2,5 s; se puede lanzar aturdido. Recarga 24 s, 25 de maná.
- **`combat_actor.gd`:** `damage_taken_multiplier` (1 por defecto, así que el daño no cambia en ningún otro caso) y `cleanse(seconds)` con inmunidad temporal al aturdimiento.
- **Selector en «Dragones y equipo»:** «D» y «F» con desplegables en la fila de las armas. Solo se ven con el esquema original. `DragonRoster.select_spell()` intercambia si eliges el hechizo de la otra ranura. El dragón usa los elegidos.
- **HUD:** iconos de escudo (Iron Hide) y estrella (Immunity).
- **Arreglo durante el desarrollo:** una fila aparte para el selector sacaba el contenido de la ventana a 960×540 (`test_equipment_window`, 16 fallos). Ahora los desplegables van en la fila de las armas y solo con el esquema original.
- `test_hechizos` sube a 22 comprobaciones.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: **35/35 pasan**. Capturas del selector a 1280×720 y 960×540 (privadas).

**Siguiente tarea:** escuchar el sonido y medir FPS en Windows; los otros 9 hechizos cuando el usuario defina sus efectos.

## Hechizos D y F · 10 de diciembre de 2026

Rama `feat/hechizos`, creada sobre `feat/mejoras-capture` (PR #19).

- **Verificado (Códice, a partir de la wiki):** existen 13 hechizos (Snare, Minion Hunter, Recall, Elemental, Totem, Reveal, Rejuvenate, Iron Hide, Dragon Roar, Mana Strike, Immunity, Immobilize, Blink). Cada uno tiene coste de maná y recarga propios, y en la sala se eligen dos.
- **Implementado** (`scripts/spell.gd`) con dos cuyo efecto se deduce del nombre; efectos y cifras son **provisionales**:
  - **D · Blink:** salto instantáneo de 8 m hacia el cursor. Recarga 12 s, 20 de maná.
  - **F · Rejuvenate:** cura 40 de vida en 4 s. Recarga 20 s, 25 de maná.
- **Solo con el esquema de controles original:** en el esquema WASD, la D mueve. `dragon_controller.gd` crea `SpellD` y `SpellF` y escucha D y F. El maná solo se cobra en los modos que lo usan. Aturdido no se puede lanzar.
- **HUD:** las ranuras D y F muestran el icono (flecha con estela o cruz) y la recarga.
- **Arreglo:** Rejuvenate curaba 39 en vez de 40 por el error de redondeo al sumar fracciones. Ahora tolera un margen de 0,0001.
- **Prueba nueva** `test_hechizos` (10 comprobaciones).
- **Pendiente:** elegir los dos hechizos en «Dragones y equipo» e implementar los otros 11, cuando el usuario defina sus efectos.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: **35/35 pasan**. Captura de la barra con D y F (privada).

**Siguiente tarea:** selector de hechizos en «Dragones y equipo»; escuchar el sonido y medir FPS en Windows.

## Niveles y mejoras en Capture Points · 10 de diciembre de 2026

Rama `feat/mejoras-capture`, creada sobre `feat/mejoras-moba` (PR #18).

- La regla del PR #18 (nivel máximo 15 y 1 punto de mejora por nivel, verificada en la guía de runas) se aplica también en Capture Points (`scripts/capture_points.gd`):
  - el nivel por experiencia pasiva y por depósitos tiene tope en 15;
  - cada nivel da 1 punto, que se gasta en Garras (+4 de daño) o Escamas (+20 de vida); los bots gastan solos;
  - el HUD muestra la barra de experiencia llena en 15.
- **Componente nuevo** `scripts/upgrade_panel.gd`: el panel «Tienes N puntos de mejora» con sus dos botones, compartido por el MOBA y Capture Points. El MOBA conserva los nombres `upgrade_panel`, `upgrade_claws`, `upgrade_scales` y `points_label`.
- **Prueba nueva** `test_capture_mejoras` (6 comprobaciones). `test_moba_mejoras` sigue pasando con el componente.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: **34/34 pasan**.

**Siguiente tarea:** escuchar el sonido y la música, y medir FPS en Windows. Hechizos D/F pendientes hasta que el usuario los defina.

## Niveles y mejoras en el MOBA · 10 de diciembre de 2026

Rama `feat/mejoras-moba`, creada sobre `qa/resistencia` (PR #17).

- **Regla verificada** (guía de runas): al subir de nivel se gana 1 punto de mejora, y el nivel máximo en partida es 15. Ya está en `scripts/classic_moba.gd`:
  - `level_of(dragon)` = 1 + experiencia / 30, con tope en 15 (`MAX_LEVEL`). Por encima de 15 no hay más puntos ni vida extra.
  - Cada nivel ganado al depositar en el tesoro da 1 punto (`points`).
  - `spend(dragon, "claws" | "scales")`: «Garras» suma 4 al daño del disparo; «Escamas» suma 20 de vida máxima y cura 20.
  - Los bots gastan sus puntos solos, alternando entre las dos mejoras.
- **Interfaz:** el panel «Tienes N puntos de mejora», con los botones «+ Garras (daño)» y «+ Escamas (vida)», aparece sobre la barra de habilidades cuando hay puntos y se oculta al gastarlos o al terminar la partida. El HUD muestra el nivel con tope y la barra llena en 15.
- **Provisional:** 30 de experiencia por nivel y el valor de cada mejora.
- **Prueba nueva** `test_moba_mejoras` (10 comprobaciones).

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: **33/33 pasan**. Captura del panel de mejora (privada).

**Siguiente tarea:** escuchar el sonido y la música, y medir FPS en Windows. Hechizos D/F pendientes hasta que el usuario los defina.

## Prueba de resistencia de los modos · 10 de diciembre de 2026

Rama `qa/resistencia`, creada sobre `feat/musica` (PR #16).

- **`tools/qa/resistencia.gd`** carga un modo y lo deja jugar solo (bots, oleadas, titanes) durante N fotogramas de física. Al final imprime el estado de la partida y el número de nodos.
- **Resultados** (Godot 4.6.3 sin ventana, 60 fotogramas por segundo, sin jugador humano):

  | Modo | Tiempo simulado | Errores de script | Estado final | Nodos |
  |---|---|---|---|---|
  | MOBA | 2 min / 6 min | 0 / 0 | en juego / victoria | 97 / 62 |
  | Nethergate | 2 min | 0 | derrota | 34 |
  | Capture Points | 2 min | 0 | derrota | 56 |
  | ARAM | 2 min | 0 | en juego | 47 |
  | Frontera | 2 min | 0 | en juego | 76 |
  | Asedio | 2 min | 0 | derrota | 17 |
  | Proving Grounds | 2 min | 0 | primera fase (espera al jugador) | 15 |

- El único aviso del motor es «resources still in use at exit»: sale al cerrar con la escena viva y no afecta al juego.
- El número de nodos se mantiene estable, sin crecer sin control.
- Los 6 minutos de MOBA se simulan en unos 23 s.

**Siguiente tarea:** escuchar el sonido y la música, y medir FPS en Windows. Hechizos D/F pendientes hasta que el usuario los defina.

## Música propia · 10 de diciembre de 2026

Rama `feat/musica`, creada sobre `feat/volumen` (PR #15).

- **Dos temas originales**, compuestos y sintetizados por `tools/audio/musica.c` y codificados a OGG (426 KB y 289 KB):
  - **Tema del atlas:** re menor, 80 ppm, 48 s, con pad de cuerdas, arpa en arpegio (Karplus-Strong) y melodía en la segunda mitad.
  - **Tema de batalla:** re menor, 126 ppm, 30,5 s, con ostinato de cuerdas graves, golpes de metales, bombo, caja, redoble de toms y melodía heroica.
- **Bucles sin cortes:** la cola de la reverberación se suma al principio, con fundidos de 8 ms en los bordes; el empalme mide 0.
- **`sfx.gd`:** `music(parent, track)` crea un único nodo «Musica» por escena, en bucle; `fade_music()` lo desvanece.
- **Dónde suena:** el tema del atlas en el atlas y el selector de dragones; el de batalla en todas las partidas (`arena.gd`) y en Proving Grounds. Al terminar la partida, la música se desvanece y suena la fanfarria.
- El volumen general del atlas también controla la música.
- `test_sfx` sube a 24 comprobaciones.
- **Verificación sin oído:** se revisaron la duración, el volumen medio y el empalme del bucle. **Pendiente:** escucharla en Windows.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: **32/32 pasan**.

**Siguiente tarea:** escuchar la música y el sonido, y medir FPS en Windows. Hechizos D/F pendientes hasta que el usuario los defina.

## Control de volumen · 10 de diciembre de 2026

Rama `feat/volumen`, creada sobre `feat/sonido` (PR #14).

- **Deslizador «Vol.»** en la cabecera del atlas (nodo `Volume`). Controla el volumen general (bus Master) de 0 a 1; por defecto 0,8, y con 0 se silencia.
- Se guarda en `user://ajustes.cfg` (sección `audio`) con `DragonRoster.set_volume()` y se aplica al iniciar (`DragonRoster._ready()`).
- **Arreglo:** la cabecera del atlas se salía de la pantalla a 1280 px desde el PR #5, y «Dragones y equipo» quedaba cortado. Se redujo el título de 29 a 23 px y se acortaron las etiquetas: «Controles: WASD» u «Original», y «Vol.».
- `test_sfx` sube a 21 comprobaciones: deslizador, bus, guardado, silencio y vuelta a subir.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: **32/32 pasan**. Captura de la cabecera del atlas a 1280×720 (privada).

**Siguiente tarea:** escuchar el sonido y medir FPS en Windows; música propia. Hechizos D/F pendientes hasta que el usuario los defina.

## Sonido propio · 10 de diciembre de 2026

Rama `feat/sonido`, creada sobre `feat/santuarios-halvalas` (PR #13).

Hasta ahora el juego no tenía ningún sonido. Ahora tiene 11 efectos propios, generados con código por `tools/audio/sintetizar.c` (procedencia en `assets/audio/PROCEDENCIA.md`).

- **`scripts/sfx.gd`:**
  - `play_at()` reproduce un sonido 3D en la posición del emisor y libera el reproductor al terminar; con `follow` va pegado al emisor.
  - `play_ui()` reproduce sonidos de interfaz.
  - `ambience()` pone el viento en bucle.
- **Dónde suena:**
  - Disparo y tiro potente desde `weapon.gd` (propiedad `sound`; las torres y los súbditos no suenan, para no saturar), pulso desde `pulse_ability.gd` e impactos desde `dragon_presentation.gd`.
  - Riff de guitarra durante el aura, siguiendo al dragón; es un power chord a 2 golpes por segundo, el mismo compás de la animación de la jinete.
  - Campanillas al aturdir (`guitar_aura.gd`).
  - Derrumbe al caer una estructura (`siege_core.gd`).
  - Fanfarria de victoria o derrota (`arena.gd` y `proving_grounds.gd`).
  - Viento ambiente en los escenarios del kit (`pg_props.apply_environment`).
  - Clic en los botones del atlas.
- **Verificación sin oído:** en este entorno no se puede escuchar. Se revisaron las envolventes y frecuencias de los WAV; la guitarra marca un golpe cada 0,5 s con la corchea apagada en medio. **Pendiente:** escucharlo en Windows y ajustar volúmenes.
- **Prueba nueva** `test_sfx` (15 comprobaciones).

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: **32/32 pasan**.

**Siguiente tarea:** volumen de efectos y música en un ajuste del atlas; escuchar y ajustar en Windows. Hechizos D/F pendientes hasta que el usuario los defina.

## Santuarios de Halvalas · 10 de diciembre de 2026

Rama `feat/santuarios-halvalas`, creada sobre `perf/optimizar-escenarios` (PR #12).

- **Regla verificada en la wiki:** en ARAM, 2 santuarios por equipo alimentan la jaula. Ya está en el juego (`scripts/aram.gd`):
  - dos santuarios (`siege_core` con aspecto `shrine`, 170 de vida) a los lados de la calle, en x = ±31 y z = ±3,6;
  - tienen escudo mientras viva alguna torre de su equipo, y la torre más cercana a la base los enlaza con un rayo;
  - la jaula solo pierde el escudo cuando han caído las torres y los dos santuarios;
  - los bots atacan los santuarios expuestos antes que la jaula, y los santuarios cuentan en `_match_actors()` (barras y minimapa).
- **Provisional:** posición, vida y protección por torres son decisiones del proyecto.
- Etiqueta «Shrines» en el suelo de Halvalas.
- **Prueba nueva** `test_halvalas` (10 comprobaciones): torres → santuarios → jaula, sin afectar al otro equipo.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: **31/31 pasan**.

**Siguiente tarea:** Halvalas no tiene tesoro ni Titán del Caos; revisar en la wiki qué más falta de ARAM. Hechizos D/F pendientes hasta que el usuario los defina.

## Rendimiento de los escenarios · 9 de diciembre de 2026

Rama `perf/optimizar-escenarios`, creada sobre `feat/titanes-jaula` (PR #11).

Con los mapas recreados, el MOBA llegaba a 1 563 llamadas de dibujo y 640 000 primitivas por fotograma, demasiado para una GPU de laptop. Hay tres causas:
1. Cada pieza de decoración creaba su propia malla y su propio material.
2. La decoración muy por debajo del plano de vuelo proyectaba sombras que no se ven.
3. La sombra del sol tenía 4 divisiones, así que cada objeto con sombra se dibujaba 4 veces más.

**Cambios en `scripts/pg_props.gd`:**
- `shader()` y `solid()` comparten el material cuando los parámetros coinciden. `shader(..., unique = true)` crea uno propio para lo que cambia por pieza: las runas de Nethergate y Capture Points. `glow()` sigue siendo único, porque las luces de cada estructura se apagan por separado.
- `cylinder()`, `boulder()` y `pillar()` comparten malla.
- `mount()` desactiva la sombra de lo que queda por debajo de y = −2,5 (`SHADOW_FLOOR`).
- `apply_environment()` limita la sombra del sol a 60 m con 2 divisiones.

**Medición** (`tools/perf/medir_escena.gd`, 1280×720, promedio de 120 fotogramas):

| Modo | Llamadas de dibujo antes → después | Primitivas antes → después |
|---|---|---|
| Proving Grounds | 756 → 456 | 258 801 → 104 309 |
| Nethergate | 1 230 → 786 | 469 385 → 241 502 |
| MOBA | 1 563 → 945 | 639 915 → 303 353 |
| Capture Points | 900 → 631 | 387 850 → 190 928 |
| ARAM | 1 055 → 719 | 388 941 → 219 955 |
| Asedio | 1 042 → 1 042 | 127 831 → 127 853 |
| Frontera | 517 → 517 | 67 029 → 67 029 |

Asedio y Frontera no usan el kit y no cambian. Las capturas antes y después se ven iguales.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: **30/30 pasan**.

**Pendiente:** medir FPS reales en Windows con GPU; aquí el render es por software (llvmpipe).

**Siguiente tarea:** ZIP v0.9 verificado con todo lo anterior. Hechizos D/F pendientes hasta que el usuario los defina.

## Titanes de las jaulas con modelo propio · 9 de diciembre de 2026

Rama `feat/titanes-jaula`, creada sobre `feat/titan-modelo` (PR #10).

- `tools/art/build_titan.py` genera tres variantes a partir del mismo cuerpo, con los mismos 11 huesos y clips:
  - `stone`: el gólem de piedra (`titan.glb`);
  - `demon`: piel rojiza, cuernos grandes y alas de murciélago (`titan_demon.glb`);
  - `seraph`: mármol pálido con oro, alas de plumas, yelmo y halo (`titan_seraph.glb`).
- `pg_props.titan()` instancia el demonio o el serafín en lugar de la figura de cápsulas:
  - tiñe las runas (naranja o azul claro) y reproduce Idle en bucle;
  - cada titán mira hacia el campo rival, así que la cámara los ve de perfil con las alas.
  - Lo usan las jaulas de Proving Grounds y del MOBA (`cage_demon` y `cage_seraph`).
- `test_titan` sube a 15 comprobaciones: modelo, reposo y orientación de los titanes de las jaulas.
- **Provisional:** no hay referencia del aspecto de los titanes del original.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: **30/30 pasan**. Capturas de ambas jaulas (privadas).

**Siguiente tarea:** revisar el rendimiento con todos los modelos nuevos y preparar un ZIP v0.9. Hechizos D/F pendientes hasta que el usuario los defina.

## Titán con modelo propio · 9 de diciembre de 2026

Rama `feat/titan-modelo`, creada sobre `feat/fidelidad-capture-aram` (PR #9).

- **Modelo** `assets/titans/titan.glb`, generado por `tools/art/build_titan.py`: gólem de piedra violácea con joroba de púas, cabeza con cuernos y brazos que casi tocan el suelo.
  - Tiene grietas de runa en pecho, vientre, hombros, puños y ojos.
  - 5 620 triángulos, 11 huesos con piezas rígidas y los clips Idle, Walk y Attack.
  - Procedencia en `assets/titans/PROCEDENCIA.md`.
- **`scripts/nether_effigy.gd` reescrito:** carga el modelo, tiñe las runas (cian aliado `#45edec`, rojo rival `#ff6748`) y ofrece `play(clip)`. Se sustituye la figura de esferas.
- **Usos:**
  - El Titán del Nether camina hacia la puerta (Walk) y golpea (Attack) en cada impacto.
  - El Titán del Caos del MOBA camina.
  - El titán liberado en Nethergate golpea al emerger.
- **Prueba nueva** `test_titan` (11 comprobaciones): modelo, esqueleto, clips, tinte de runas por equipo y materiales aislados.
- **Provisional:** el aspecto del titán es del proyecto; no hay referencia del Titán del Nether ni del Caos del original. Los titanes de las jaulas de Proving Grounds (demonio y serafín) siguen siendo primitivas.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: **30/30 pasan** (con `test_titan`). Capturas de frente del titán aliado y del rival (privadas).

**Siguiente tarea:** titanes de las jaulas (demonio y serafín) con modelo propio. Hechizos D/F pendientes hasta que el usuario los defina.

## Fidelidad visual · Capture Points y Halvalas (ARAM) · 9 de diciembre de 2026

Rama `feat/fidelidad-capture-aram`, creada sobre `feat/fidelidad-moba` (PR #8).

No hay imágenes de estos mapas del original. Las reglas sí están verificadas en la wiki:
- **Capture Points:** 5 puntos neutrales, 4 torretas por punto capturado y 5 teletransportadores por base.
- **ARAM:** un solo carril por las calles de Halvalas, con ballestas gigantes.

La escenografía es del proyecto (**provisional**) y reutiliza el kit del tutorial.

- **Capture Points** (`scripts/capture_landscape.gd`, nuevo; sustituye al cañón de Nethergate):
  - Cinco islas-bastión flotantes sobre nubes, con plaza de adoquín, muralla almenada con cuatro accesos y runa de captura (verde neutral, azul o roja).
  - Mantiene la interfaz `points`, `signs` y `show_rune()`.
  - Bases con plaza y canal de agua, jaulas `cage_demon` y `cage_seraph`, y cinco teletransportadores: anillo de energía sobre tambor de piedra, con número en Cinzel.
  - Torretas de punto con el nuevo aspecto `turret` de `siege_tower.gd`: el tambor con domo de energía del tutorial.
- **Halvalas** (`scripts/halvalas_landscape.gd`, reescrito):
  - Calle empedrada con bordillos, faroles y plazoletas.
  - Lado lejano: fachadas de arenisca con ventanas, cúpulas y estandartes del color de cada equipo.
  - Lado cercano: construcciones bajas con tejas, para no tapar la calle desde la cámara.
  - Puertas con arco en los extremos y una ballesta gigante en cada base, en el eje del disparo.
  - Jaulas y torres `elemental` (`aram.tscn` y `_tower_skin()`).
- **Cámara en perspectiva** en ambos modos.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: **29/29 pasan**. Capturas de la vista general, bases y carril de ambos mapas (privadas).

**Siguiente tarea:** titanes con modelo propio (Titán del Caos, Titán del Nether y los de las jaulas), que hoy son primitivas. Hechizos D/F pendientes hasta que el usuario los defina.

## Fidelidad visual · MOBA (El Pacto) · 9 de diciembre de 2026

Rama `feat/fidelidad-moba`, creada sobre `feat/jinete-toca-guitarra` (PR #7).

No hay fotogramas de una partida MOBA del original. Proving Grounds es el tutorial del MOBA y usa las mismas piezas, así que el MOBA se viste con el kit ya recreado y sigue la distribución que da la wiki (verificada): por equipo, 2 santuarios en el carril central, 4 obeliscos en los laterales, torres elementales que los protegen y la jaula del titán.

- **Escenario** (`scripts/moba_landscape.gd`, nuevo):
  - Mar de nubes y dos plazas de base con acantilado.
  - Pasarelas por carril, medallones bajo cada estructura, tesoros, fachadas y etiquetas en el suelo (Hoard, Titan Cage, Shrine, Obelisk).
  - Base aliada de arenisca con agua y torres de cúpula.
  - Base rival de basalto con agua oscura, una franja de lava y agujas rojas.
  - Islas flotantes bajo los tres carriles y rocas entre ellos.
- **Estructuras:**
  - Santuarios con aspecto `shrine` y obeliscos con `obelisk`.
  - Jaulas `cage_demon` (aliada) y `cage_seraph` (rival), en `classic_moba.tscn`.
  - Torres `elemental` con un rayo hacia cada estructura que protegen; el rayo se apaga al caer la torre.
  - Se quitaron los rótulos flotantes y la escala deformada de los obeliscos.
- **Velos de Disrupción:** cortina de energía del color del equipo entre dos postes, en lugar de la caja translúcida. Misma lógica de ralentización.
- **Cámara en perspectiva** (FOV 40), como en Proving Grounds y Nethergate.
- **Cambio provisional de distribución:** las jaulas pasan de x = ±40 a x = ±45, para no encimarse con el tesoro del carril central (x = ±36).
- **Arreglo:** el HUD ya no dibuja placas de vida de unidades fuera de pantalla. Con la cámara en perspectiva daban coordenadas enormes y errores de triangulación.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: **29/29 pasan** (incluida `test_codex_modes`, que cubre estructuras, tesoros y escudos del MOBA). Capturas de la vista general, ambas bases y un carril (privadas).

**Siguiente tarea:** fidelidad visual de Capture Points y ARAM (Halvalas); buscar antes material de referencia. Hechizos D/F pendientes hasta que el usuario los defina.

## La jinete toca la guitarra · 9 de diciembre de 2026

Rama `feat/jinete-toca-guitarra`, creada sobre `feat/equipo-cobre-jinete` (PR #6).

- Al activar el aura, `dragon_presentation.gd` pasa la guitarra de la espalda al frente en 0,25 s (`guitar_playing`): queda cruzada sobre el pecho, con el cuerpo a la derecha y el mástil hacia arriba a la izquierda.
- Mientras dura el aura, la jinete marca el ritmo a 2 golpes por segundo (sube y baja 2,5 cm) y la guitarra vibra al rasguear.
- Al terminar el aura, o si cae el dragón, la guitarra vuelve a la espalda en 0,35 s (`guitar_slung`).
- La animación es procedimental, porque el modelo de la jinete no tiene huesos.
- `test_guitar_aura` sube a 22 comprobaciones: toca al activar, marca el ritmo y la guarda al terminar.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: **29/29 pasan**. Captura revisada de la jinete tocando (privada).

**Siguiente tarea:** fidelidad visual de Capture Points, ARAM y MOBA. Hechizos D/F pendientes hasta que el usuario los defina.

## Equipo por defecto: Cobre v2, jinete y guitarra · 9 de diciembre de 2026

Rama `feat/equipo-cobre-jinete`, creada sobre `feat/controles-hud-original` (PR #5).

- **Cobre v2** sustituye a `assets/dragons/cobre.glb`: cuello más corto, cola normal sin maza, 16 huesos y los mismos clips (Flight, Attack, Hit, Death). Lo genera `tools/art/build_cobre_v2.py`, que ahora también produce mapas de normales para la piel y la membrana.
- **Jinete** (`assets/riders/jinete.glb`): sentada en la silla de Cobre y de Jade, sujeta con `BoneAttachment3D` al hueso Spine, así que sigue el aleteo. La silla se midió sobre el lomo de cada modelo (`SADDLES` en `dragon_presentation.gd`). Sentinela no la lleva.
- **Guitarra** (`data/weapons/guitarra.tres`, `assets/weapons/guitarra.glb`): nueva arma **por defecto**, colgada a la espalda de la jinete. Con ella, la tecla E lanza el **aura** (`scripts/guitar_aura.gd`) en lugar del pulso:
  - dura 4 s y cubre un radio de 3,5 m;
  - hace 12 de daño por segundo a cada hostil dentro;
  - quien sigue dentro 1,5 s queda aturdido 1,2 s (halo amarillo) y su cuenta vuelve a cero; salir del aura también la reinicia;
  - recarga de 14 s y 25 de maná en los modos con maná.

  El HUD muestra la ranura E con el icono del aura y su recarga.
- **Aturdimiento** (`combat_actor.gd`: `stun()`, `is_stunned()`): impide moverse y disparar a dragones, súbditos y torres, pero el aturdido sigue siendo un objetivo válido.
- Ascua y Martillo siguen disponibles, en el mismo orden.

**Datos provisionales:** las cifras del aura son diseño propio del usuario, no del juego original. La guitarra usa daño y recarga ×1,0 sobre el perfil del dragón.

**Pruebas:** como la guitarra es ahora el arma por defecto, `test_match_state`, `test_t04`, `test_t04_window` y `test_v02_window` fijan Ascua al empezar, porque validan el pulso de la tecla E.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: **29/29 pasan**, con la prueba nueva `test_guitar_aura` (18 comprobaciones). Capturas revisadas de la jinete montada, la guitarra y el aura con súbditos aturdidos (privadas).

**Bóveda:** las entregas #3 a #6 quedan documentadas en `docs/obsidian` (notas por entrega, bitácora y [Registro de fallos y mejoras](obsidian/Registro%20de%20fallos%20y%20mejoras.md)). Los wikilinks pasaron a enlaces de markdown para que se vean en GitHub.

**Siguiente tarea:** animación de la jinete tocando la guitarra al activar el aura; después, la fidelidad visual de Capture Points, ARAM y MOBA. Hechizos D/F pendientes hasta que el usuario los defina.

## Controles y HUD del original · 8 de diciembre de 2026

Rama `feat/controles-hud-original`, creada sobre `feat/fidelidad-nethergate` (PR #4).

**Controles**
- El vuelo hacia el cursor ya existía: clic derecho o Shift para avanzar y espacio para retroceder. Se añade el ajuste **Controles** en el atlas, que alterna entre:
  - **WASD + ratón** (por defecto): WASD mueve, y el vuelo al cursor también funciona.
  - **Original**: WASD no mueve, como en el juego de referencia.
- El ajuste se guarda en `user://ajustes.cfg` (`DragonRoster.set_control_scheme`) y lo lee `dragon_controller.gd` al aparecer el dragón.
- Las pruebas usan una carpeta de datos temporal, así que siempre corren con el esquema por defecto.

**HUD** (`scripts/hud_kit.gd`, `scripts/siege_hud.gd`, `scripts/pg_hud.gd`): distribución verificada en ambos videos, dibujada con código y la fuente Cinzel (OFL), sin imágenes del original.
- **Arriba al centro:** estandartes de objetivo azul y rojo con blasón y valor, y reloj. Entre ellos van las gemas de estado: 3 runas en Nethergate y 5 puntos en Capture Points. Debajo, la carga del titán en Nethergate.
- **Arriba a la izquierda:** cinta metálica con el modo, bajas y muertes del equipo, y lista de aliados con barras.
- **Abajo a la izquierda:** nombre, puntaje, escudo de nivel y dos barras con punta, amarilla y morada.
- **Abajo al centro:** orbe de vida con garra de bronce, ranuras con chapa de tecla roja y barrido de enfriamiento, y orbe de maná con red.
- **Abajo a la derecha:** minimapa con marco tallado.
- **A la derecha:** panel de objetivo con la ayuda de controles.
- **Sobre las unidades:** placas con remates metálicos.
- **Proving Grounds:** aviso dorado de bolsa llena, aviso de punto de mejora y botón de mejora encima de la barra, como el árbol de habilidades del original.
- Un solo HUD base sirve a Asedio, Frontera, Nethergate, MOBA, Capture Points y ARAM; cada modo aporta sus datos por métodos (`_banner_title`, `_center_gems`, `_titan_bars`, `_allies`, `_team_counts`, `_player_level`, etc.).

**Decisiones provisionales**
- La cinta muestra el título del modo en lugar de los menús «Help? / Options / Score», que no existen en el proyecto.
- En Proving Grounds la barra amarilla muestra la bolsa de oro; en los demás modos, la experiencia.
- Las ranuras D y F de hechizos solo aparecen con el esquema original y están vacías: los hechizos están **pendientes**.

**Validación:** Godot 4.6.3, `tools/run_all_tests.sh`: **28/28 pasan**, con la prueba nueva `test_control_scheme` (11 comprobaciones: botón del atlas, guardado, WASD libre en original, vuelo al cursor, vuelta al esquema mixto). Capturas revisadas en Proving Grounds, Nethergate, Capture Points y MOBA (privadas, no se suben).

**Siguiente tarea:** integrar el dragón Cobre v2, la jinete y la guitarra como equipo por defecto, o hechizos D/F (pendiente: definirlos).

## Fidelidad visual · Nethergate · 8 de diciembre de 2026

Rama `feat/fidelidad-nethergate`, creada sobre `feat/fidelidad-proving-grounds` (PR #3) porque reutiliza su kit. Sigue la referencia del video B en [docs/referencia/REFERENCIA_ORIGINAL.md](referencia/REFERENCIA_ORIGINAL.md).

- **Cañón** (`scripts/nether_landscape.gd`, reescrito): agua oscura a 24 m de profundidad, bruma baja, paredes de pilares de roca con musgo a ambos lados y pilares sueltos entre los carriles, por debajo del vuelo.
- **Pedestales de captura** sobre pilares: tambor de piedra con cara de nudos tallados que brillan (`assets/pg/rune_disc.gdshader`), verde en neutral como en el original y azul o rojo al capturarlos.
- **Mesetas de base** con empedrado de losas oscuras, campos de cristales azules y un portal de fuego dorado (`assets/pg/portal.gdshader`).
- **Keep Gate** como muro de bloques redondeados con puerta y runa (`skin = "keep_gate"` en `nethergate.tscn`); el dintel se sigue derribando al caer el muro.
- **Torres de cristal** en los carriles (`skin = "crystal"`, método `_tower_skin()` en `frontier.gd`; Frontera no cambia).
- **Cámara en perspectiva** en Nethergate, como en Proving Grounds.
- **Arreglo:** los paisajes reemplazan el `WorldEnvironment` de `arena.tscn` en lugar de añadir otro (Godot ignora el segundo). Proving Grounds ajustó su exposición en consecuencia.

Posiciones de bases, torres, pedestales y titanes sin cambios; la lógica del modo es la misma.

**Siguiente tarea:** controles originales como opción (clic derecho o Shift para volar al cursor, espacio hacia atrás) y HUD con la distribución original.

## Fidelidad visual · Proving Grounds · 8 de diciembre de 2026

Rama `feat/fidelidad-proving-grounds`, creada desde `main` (`cbe893c`). Objetivo: que el juego se parezca al original. La investigación está en [docs/referencia/REFERENCIA_ORIGINAL.md](referencia/REFERENCIA_ORIGINAL.md): reglas verificadas con fuentes, minutos de los videos de referencia y colores medidos. El repositorio es público, así que **no incluye capturas ni recursos del juego original**; todo se recrea con geometría, shaders y tipografía propios o con licencia libre.

Hecho en Proving Grounds, siguiendo el recorrido del video A (4:30–11:10):

- **Escenario por zonas** (`scripts/proving_landscape.gd`): plaza aliada con medallones de adoquín en anillos, pasarelas, canales de agua, fachadas de arenisca y torres con cúpula verde nervada; acantilado hacia un mar de nubes; rocas flotantes; isla de roca oscura del santuario; meseta de basalto con lava roja y costra negra.
- **Estructuras con forma propia** (`scripts/pg_props.gd` y la propiedad `skin` de `siege_core.gd` y `siege_tower.gd`): tesoro octogonal con estanque de oro y haces cian, torretas con domo de energía, obelisco de cristales dorados sobre pilar de roca, santuario de obsidiana con púas y núcleo rojo, torres elementales enlazadas al santuario con rayos, jaulas con rayos azules y un titán dentro (demonio rojo en la base aliada, serafín alado en la enemiga). Sin `skin`, los demás modos conservan sus modelos.
- **Kit de shaders** en `assets/pg/`: adoquín, piedra, agua, nubes, roca, lava, cúpula, oro y energía, con ruido propio.
- **Cámara en perspectiva** en Proving Grounds (40° de campo, unos 58° de inclinación) y zoom con rueda compatible con perspectiva en `dragon_controller.gd`.
- **Etiquetas en el suelo** con Cinzel (OFL, `assets/fonts/`): «Titan Cage», «Hoard», «Obelisk», «Shrine».

Validación en Linux con Godot 4.6.3 y pantalla X11 virtual: **27 de 27 pruebas pasaron** con `tools/run_all_tests.sh`, y se capturó cada zona para compararla con el original.

Limitaciones: los titanes y estructuras son geometría simple con buena silueta, no modelos esculpidos. La lógica, los textos del HUD y los controles no cambian. Falta probarlo en Windows.

**Siguiente tarea:** llevar el kit a Nethergate (cañón, pilares, pedestales tallados, Keep Gate, empedrado, cristales y portal), luego los controles originales como opción y el HUD con la distribución original.

## v0.7.1 · Fase 0 · 19 de noviembre de 2026

Base de entrega `release/v0.7.1` en `ff4ec9e`. Rama de mantenimiento `chore/v0.7.1-fase0`. El atlas reúne doce destinos, incluidos Nethergate, Proving Grounds, el laboratorio de vuelo y Las Agujas (1v1 LAN). La tabla del [README](../README.md) describe cada modo.

Las pruebas `test_v02_window` y `test_equipment_window` entran desde el atlas al selector y a la arena. `test_presentation` comprueba la conexión de ataque en ambos dragones y la llamarada adicional en Cobre después de reiniciar. `tools/run_all_tests.sh` prueba todos los scripts y separa host y join en el duelo LAN.

Validación de Fase 0 en Linux con Godot 4.6.3 y pantalla X11 virtual: **27 de 27 pruebas pasaron**. El duelo LAN por 127.0.0.1 registró movimiento y daño en ambos procesos, derrota del anfitrión y victoria del invitado.

Windows x86_64 exportado desde Linux con Godot 4.6.3 Compatibility. Se verificaron el formato PE, el paquete PCK, la extracción del ZIP y las huellas SHA-256. Pendientes la ejecución nativa en Windows y la prueba entre dos PC. La versión carece de audio.

**Siguiente tarea:** Fase 1 en Nethergate.

## Histórico — V0.2 T03, primer incremento visual de Cobre

Rama local `feat/v0.2-t03-cobre-animado`, creada desde la entrega publicada T02
`38c9fa5d76b799841cf8d6673cbf8ee0c3d76f42`. Código exportado `f5a5dcc`.
Cobre con detalle y animación propios; Jade conserva su modelo previo.
La publicación GitHub fue rechazada por revisión automática por considerar
insuficiente la autorización de publicación de estos cambios. No se usó otro
canal para evitar ese rechazo. Rama y commits T03 son LOCALES, sin merge.
La descarga del candidato sí está disponible para el usuario.

[Descargar candidato Windows T03](https://chatgpt.com/library?file_id=libfile_dfab7f1a5ecc81918d65d854f1b25c94&account_id=personal).

## Histórico — V0.2 T02, candidato Windows preparado
Rama `feat/v0.2-t02-armas-equipamiento-reimplementacion`. Código exportado:
`daa8a1bdbd9e597f919ef04111ce89f068142b01`. Armas y cuatro combinaciones
validadas en Linux, con revisión gráfica y paquete Windows comprobable.
Windows nativo y prueba humana V0.2 siguen pendientes. Sin merge ni T03.
La sección de reimplementación registra el bloqueo gráfico inicial; el cierre
posterior de este documento lo resuelve. Los reportes previos son históricos.

[Descargar candidato Windows V0.2 T02](https://chatgpt.com/library?file_id=libfile_6075c6e6f5888191af9a8cba50e5ff3c&account_id=personal).

## Histórico — entrega V0.2 T01 (17 de noviembre de 2026)
**Selección de dos dragones implementada y validada en Linux** con Godot4.6.3
Compatibility: Cobre conserva V0.1; Jade tiene menos salud/daño por impacto y más
velocidad/menor recarga. Balance en recursos separados, selector previo, reinicio
con la elección actual y retorno al selector tras victoria/derrota.

El usuario informó que **probó el prototipo en su laptop y lo consideró «decente»**.
Se registra como valoración humana general. No reportó sistema operativo, GPU,
SHA ni resultados de controles, combate, resoluciones o reinicios individuales;
esas comprobaciones permanecen pendientes. No equivale a aceptación integral T06.
La petición actual autoriza el primer incremento V0.2, aunque el encargo antiguo
de main sigue indicando completar T06. Rama nueva `feat/v0.2-t01-seleccion-dragones`,
desde `b42ceef`, conservando V0.1 y su candidato exportado e40276a.

### Continuidad V0.1 conservada
**T01–T05 conservadas y regresiones repetidas en Linux** con Godot 4.6.3
Compatibility. T06 prepara un candidato **V0.1 RC1 Windows x86_64**, exportado
realmente en release desde un commit identificado, con ZIP íntegro y guía española.
El PCK exportado también pasó el ciclo gráfico completo en Godot Linux.
**Los casos individuales de Windows/laptop siguen pendientes**; existe la valoración
general del usuario, pero T06 no está validada íntegramente. La release preliminar
está bloqueada por `Forbidden` en la API:
el ZIP se conserva en el entorno y se entrega mediante enlace de archivo del chat,
sin URL estable de release verificada. Rama de código publicada, sin merge.
Continuidad del encargo main `c33bad1`: candidato e40276a/ZIP conservados,
integridad comprobada de nuevo y una única consulta API todavía `Forbidden`.
Registro Windows preparado en `docs/validacion/T06-prueba-windows.md`, pendiente
de resultados individuales. No se ha reexportado el candidato V0.1.

## Lectura
- AGENTS.md: instrucciones para agentes.
- docs/CONTEXTO_IA.md: objetivo, fuentes y límites de conocimiento.
- docs/PLAN_INICIAL.md: visión general.
- docs/IMPLEMENTACION.md: tareas y aceptación.

## Seguimiento V0.1
| Tarea | Estado | Evidencia |
| --- | --- | --- |
| T01 Proyecto ejecutable | Terminada (Linux) | Importación y arranque headless con salida 0; renderizado Compatibility e imagen inspeccionada, ver registro abajo |
| T02 Dragón y cámara | Terminada (Linux) | 34 comprobaciones headless y 22 de ventana; capturas de inicio/esquina inspeccionadas |
| T03 Combate y enemigo | Terminada (Linux) | Núcleo 51/0, integración 52/0, gráfica T03 34/0; regresión T02 34/0 y 22/0; importación/arranque sin errores |
| T04 Habilidades | Terminada (Linux) | Q 57/0, E 78/0, integración 42/0, ventana 49/0; regresión T02/T03 y arranque sin errores |
| T05 Ciclo e interfaz | Terminada (Linux) | Estados 51/0, ventana 145/0 en dos tamaños; regresiones T02–T04 sin fallos y seis capturas inspeccionadas |
| T06 Validación y entrega | Candidato conservado; valoración general recibida | Pruebas Linux/exportación previas conservadas. Usuario: probado en laptop, «decente». Casos individuales/datos Windows y release alojada pendientes |

## Seguimiento V0.2
| Incremento | Estado | Evidencia |
| --- | --- | --- |
| T01 Selección de dos dragones y balance | Terminado (Linux) | Perfiles93/0, selector64/0, partida46/0; ventana777/0; regresiones V0.1 y revisión independiente |

## Próxima acción registrada en V0.2
Recoger observaciones del usuario sobre la selección y diferencias entre perfiles;
corregir cualquier fallo reproducido. El siguiente incremento propuesto de V0.2
es selección de arma y sus datos; requiere su encargo antes de implementarlo.
Mantener los casos individuales no reportados pendientes. Conservar como
pendientes de T06 el informe Windows detallado y la publicación del mismo ZIP/sidecar en
una release preliminar ligada a `e40276a` cuando el acceso a GitHub API lo permita;
descargar ese artefacto y comparar el SHA256. No se hizo merge ni se modificó la
configuración de red para sortear el bloqueo. Conservar la rama/candidato V0.1
y la nueva rama `feat/v0.2-t01-seleccion-dragones`.

## Registro del incremento T01

### Cambios y archivos
- Rama de trabajo: `feat/v0.1-t01-proyecto-ejecutable`, creada desde
  `e357b74c210823b61db522fa0d3a1d575e67ae0f` después de incorporar por avance rápido
  los documentos de `origin/main`. El checkout estaba limpio antes de los cambios.
- `game/project.godot`: escena principal `res://scenes/arena.tscn`, viewport
  1280×720 y renderizador `gl_compatibility` explícito.
- `game/scenes/arena.tscn`: raíz `Arena`, suelo `BoxMesh`, `WorldEnvironment`,
  luz direccional y `Camera3D` activa. Escena declarativa sin lógica de juego.
- `.gitignore`: excluye `.godot/`, temporales y exportaciones locales en `builds/`.
- `README.md`: requisitos, versión exacta, importación y ejecución Linux/Windows,
  comprobaciones y procedencia de recursos.
- `docs/superpowers/plans/2026-11-16-t01-proyecto-ejecutable.md`: alcance y plan del incremento.
- `docs/validacion/T01-arena-linux.png`: fotograma del renderizado final, revisado
  visualmente; plataforma completa dentro del encuadre, iluminación y fondo visibles.

### Decisiones provisionales
- **Motor fijado:** Godot **4.6.3 estable**, edición estándar/GDScript, versión
  ejecutada `4.6.3.stable.official.7d41c59c4`. Disponible en el entorno y con
  [publicación oficial](https://github.com/godotengine/godot/releases/tag/4.6.3-stable)
  accesible. Importa y renderiza el proyecto con Compatibility; no requiere .NET.
- Suelo de 24×24 unidades con superficie en Y=0, cámara ortográfica fija y
  materiales simples propios. Son decisiones de prototipo, no parámetros del juego original.
- No se añadieron scripts GDScript vacíos, directorios de datos sin uso ni dependencias.
  Incorporarlos cuando T02 y las tareas siguientes necesiten comportamiento o balance.
- Geometría y materiales creados para el repositorio mediante primitivas de Godot;
  sin arte, código ni servidores del juego original, ni recursos externos.

### Comprobaciones realizadas
Comandos ejecutados desde `/workspace/The-Dragons-and-titans` con Godot 4.6.3:

| Comprobación | Comando real | Resultado |
| --- | --- | --- |
| Versión | `godot --version` | `4.6.3.stable.official.7d41c59c4` |
| Importación | `godot --headless --path game --import` | Salida 0, sin errores; repetida después del ajuste final de iluminación |
| Escena principal | `godot --headless --path game --quit-after 120` | Salida 0, 120 iteraciones sin errores; no implica revisión de imagen |
| Renderizado final | `DISPLAY=:93 godot --path game --display-driver x11 --audio-driver Dummy --disable-vsync --quit-after 2 --write-movie /tmp/dragons-t01/final.png` | Salida 0; OpenGL 4.5, Compatibility, Mesa llvmpipe; 2 fotogramas de 1280×720, imagen inspeccionada |
| Higiene | `git diff --check` y `git check-ignore -v game/.godot/` | Sin errores de espacios; caché excluida por `.gitignore` |

Antes de ejecutar se prepararon `XDG_CACHE_HOME`, `XDG_DATA_HOME` y
`XDG_CONFIG_HOME` en `/tmp/dragons-t01/`, como explica el README, para evitar
directorios de usuario no escribibles y el aviso de caché de Fontconfig.
El renderizado se realizó con un Xorg temporal y driver `dummy` en `:93`, porque
no había herramientas accesibles para iniciar el escritorio compartido. Se usó
la captura `final00000001.png` como evidencia. También se ejecutó una primera
prueba gráfica de 120 fotogramas, antes del ajuste final de luz ambiental.

El driver virtual emitió un aviso de V-Sync no soportado incluso con
`--disable-vsync`; no hubo errores de carga de escena ni recursos. La documentación
oficial del motor se consultó para usar luz ambiental de color (sin recurso Sky)
y desactivar reflexiones del cielo. No existen scripts ni una suite de lógica de
juego en T01; no se presentan estas comprobaciones como pruebas de combate.

Revisión independiente del incremento: aprobada sin hallazgos. El revisor repitió
la importación y las 120 iteraciones en una copia temporal sin caché: ambas con
salida 0 y sin errores. También verificó que la captura guardada coincide con el
fotograma final del renderizado Compatibility.

## Registro del incremento T02

### Referencias y conservación
- T01 conservada en `dba0564` y publicada en
  `feat/v0.1-t01-proyecto-ejecutable`; punta sincronizada `35954f2`, que incorpora
  los documentos remotos recibidos sin modificar `main` ni forzar pushes.
- Rama T02: `feat/v0.1-t02-dragon-y-camara`, basada en `35954f2`.
- Commit de código T02: `66815e5f1d9ccd899baea84f76bce0ef9f5301b9`.
  La documentación de cierre se conserva en un commit posterior de la misma rama.
- La creación de PR mediante `gh` no fue posible: la API de GitHub devolvió
  `Forbidden`, tanto al leer como al crear. El acceso Git y el push de T01 sí
  funcionaron; no se solicitaron ni copiaron credenciales.

### Archivos y decisiones provisionales
- `game/scenes/dragon_visual.tscn`: cuerpo, cabeza/hocico -Z, alas con membranas
  CSG, cola, patas, cuernos y ojos. Geometría y materiales propios sin descargas.
  Comprobación de vértices: radio XZ máximo 1.95; mínimo Y local −0.44.
- `game/scenes/dragon.tscn`: controlador, hijo `Facing` y cámara de T01. Solo
  `Facing` gira: cámara y movimiento no cambian con el apuntado.
- `game/scripts/dragon_controller.gd`: movimiento en física, diagonal normalizada,
  límites y apuntado. Velocidad 6 unidades/s, altura 1.5, semitamaño 12×12 y
  margen 2 exportados. Centro limitado a [−10,10] en X/Z, incluyendo esquinas.
- `game/project.godot`: Input Map físico WASD e interpolación física activada.
- `game/scenes/arena.tscn`: conserva suelo/luz/entorno, instancia el dragón y
  muestra controles visibles; solo anuncia movimiento y orientación.
- Cámara: conserva posición relativa (18,22,18) y ángulo de T01; tamaño
  ortográfico 18 para legibilidad. Hereda traslación sin retardo. W/S se mueve
  arriba/abajo en pantalla y A/D a izquierda/derecha, independientemente del hocico.
- El cursor se proyecta al plano de vuelo Y=1.5. Un rayo sin intersección, cursor
  fuera del viewport o punto a menos de 0.01 unidades conserva el giro anterior;
  el dragón solo gira alrededor de Y. No se implementaron ataques, Q/E ni reinicio.
- `game/tests/test_t02.gd` y `test_t02_window.gd`: integración real sin mocks ni
  plugins externos. Los UID de GDScript generados por Godot están versionados.
- `README.md`, este estado y el encargo: controles, convenciones y continuidad.
- Evidencia propia: `docs/validacion/T02-inicio-linux.png`,
  `T02-esquina-linux.png` y `T02-linux.log`.

### Pruebas realizadas con Godot 4.6.3 en Linux
Directorio: `/workspace/The-Dragons-and-titans`. Se usaron los directorios XDG
escribibles del README y Xorg temporal `:93` con driver `dummy` para la ventana.

| Prueba | Comando real | Resultado final |
| --- | --- | --- |
| Importación | `godot --headless --path game --import` | Salida 0; sin errores de scripts ni recursos |
| Integración | `godot --headless --path game --script res://tests/test_t02.gd` | Salida 0; 34 comprobaciones, 0 fallos |
| Escena principal | `godot --headless --path game --quit-after 120` | Salida 0; sin errores |
| Ventana | `DISPLAY=:93 godot --path game --display-driver x11 --audio-driver Dummy --script res://tests/test_t02_window.gd -- --output-dir=/tmp/dragons-t02` | Salida 0; 22 comprobaciones, 0 fallos; OpenGL 4.5 Compatibility, Mesa llvmpipe |
| Higiene | `git diff --check` | Sin errores de espacios; `.godot/` continúa excluido |

La suite headless prueba desplazamiento axial/diagonal, altura, teclas opuestas,
ausencia de deriva, cuatro esquinas, offset/encuadre de cámara, orientación sin
inclinación y casos degenerados. En headless no hay cursor OS: las coordenadas
se pasan al mismo método de apuntado usado en física. La prueba de ventana sí
lee el cursor real y recorre las cuatro esquinas con eventos de teclas físicas a
través de Input Map durante 360 ticks por tecla. Comprueba encuadre interpolado
y offset por fotograma. Las dos capturas se inspeccionaron: silueta reconocible,
controles legibles y personaje centrado tanto al inicio como en la esquina.

Las primeras ejecuciones detectaron errores del montaje de pruebas: proyección
interpolada consultada fuera de física, cursor inexistente en headless y duración
insuficiente para cruzar la arena. Se corrigieron esos supuestos y se repitieron
las pruebas, sin desactivar comprobaciones ni alterar el movimiento para pasarlas.
El único aviso gráfico final fue V-Sync no soportado por el driver virtual.
La importación y las 34 comprobaciones también pasaron en una copia temporal
sin caché durante la revisión independiente.
La revisión final aprobó T02 sin hallazgos funcionales ni bloqueantes. Se
actualizaron las casillas de avance del plan señaladas durante la revisión.

## Registro del incremento T03

### Base, rama y conservación
- Base exacta: `f436099969a70df498ee46c92b3fba60d30c6ba9`, entrega T02 publicada.
- Nueva rama: `feat/v0.1-t03-combate-y-enemigo`.
- Código de T03: `973e989096a602814c34d7fff4241f9ee0ab14c3`; el cierre documental es un commit posterior.
- Encargo leído y recuperado mediante `git show origin/main:docs/SIGUIENTE_TAREA.md`,
  desde `main` en `54dba3bf4aebca80343175faf6c5cf962d3cb504`. No se sustituyó el
  ESTADO de T02 ni se hizo merge, rebase o force push. T02 permanece en su rama.
- No se modificaron permisos ni se exigió PR: la entrega anterior registró
  `Forbidden` en la API de GitHub; este incremento se publica mediante Git.

### Archivos y decisiones provisionales
- `game/scripts/combat_actor.gd`: raíz CharacterBody3D compartida para salud y
  facciones; salud limitada a [0,máxima], máximo mínimo 1, rechazo de daño negativo,
  cero, aliado o posterior a muerte. Señal de muerte única incluso con daño
  reentrante desde una señal. Cambiar el máximo no cura ni revive.
- `game/scripts/weapon.gd`: parámetros exportados y recarga física. Solo dispara
  con propietario vivo, dirección XZ válida y contenedor activo.
- `game/scripts/projectile.gd` y `game/scenes/projectile.tscn`: esfera luminosa
  propia y rayquery continuo del tramo físico. El primer barrido incluye actor→hocico;
  excluye RID del emisor, aliados y muertos, y daña solo al primer hostil válido.
  Vida restante limita el último desplazamiento; impacto o caducidad eliminan el nodo.
- `game/scripts/enemy_controller.gd` y `game/scenes/enemy.tscn`: enemigo cian propio,
  objetivo jugador, persecución XZ sin sobrepasar alcance, altura/límites y recarga;
  sin acciones si él o su objetivo son muertos, inválidos o aliados.
- `game/scripts/dragon_controller.gd`/`game/scenes/dragon.tscn`: conservan
  movimiento, Facing y cámara T02; incorporan salud, collider central y arma.
  Clic izquierdo mantenido dispara hacia -Z de Facing; un jugador muerto no actúa.
- `game/scripts/arena.gd`, `arena.tscn`, `project.godot`: composición, contenedor
  Projectiles, HUD mínimo de salud/recarga y acción física R para recargar escena.
  R restablece actores, posiciones, orientación, vida, recargas y objetivo, sin
  conservar proyectiles ni conexiones del árbol anterior. Sin pantalla final T05.
- Balance exportado: salud jugador/enemigo 100/80, daño 20/10, recarga 0.4/1 s;
  proyectil 28 unidades/s y 2 s de vida, origen visual a 1.9 unidades. IA velocidad
  3 y alcance 7. Colisión central esférica de radio 0.8; alas/cola cosméticas.
  Los actores pueden cruzarse: sus límites se controlan por posición, no por
  bloqueo mutuo. Todos estos datos son provisionales, no hechos del juego original.
- `game/tests/test_combat_core.gd`, `test_t03.gd`, `test_t03_window.gd`: pruebas
  reales sin mocks; UID versionados. Las suites T02 solo añaden una pausa de la IA
  en su montaje; no se retiró ni relajó ninguna de sus aserciones de comportamiento.
- README actualizado y frase obsoleta de versión pendiente corregida en CONTEXTO_IA.
  Geometría, materiales y capturas propios, sin arte original ni descargas externas.

### Comprobaciones y resultados
Godot `4.6.3.stable.official.7d41c59c4`, desde `/workspace/The-Dragons-and-titans`.
Directorios XDG escribibles en `/tmp/dragons-t03/{cache,data,config}`; para gráficos,
Xorg temporal `:93` con driver dummy y OpenGL 4.5 Compatibility, Mesa llvmpipe.

| Prueba | Comando real | Resultado final |
| --- | --- | --- |
| Importación | `godot --headless --path game --import` | Salida 0, sin errores de scripts/recursos |
| Núcleo | `godot --headless --path game --script res://tests/test_combat_core.gd` | Salida 0; 51 comprobaciones, 0 fallos |
| Integración | `godot --headless --path game --script res://tests/test_t03.gd` | Salida 0; 52 comprobaciones, 0 fallos |
| Regresión T02 | `godot --headless --path game --script res://tests/test_t02.gd` | Salida 0; 34 comprobaciones, 0 fallos |
| Arranque | `godot --headless --path game --quit-after 120` | Salida 0, sin errores |
| Regresión gráfica | `DISPLAY=:93 godot --path game --display-driver x11 --audio-driver Dummy --script res://tests/test_t02_window.gd -- --output-dir=/tmp/dragons-t03/graphics` | Salida 0; 22 comprobaciones, 0 fallos |
| Combate gráfico | `DISPLAY=:93 godot --path game --display-driver x11 --audio-driver Dummy --script res://tests/test_t03_window.gd -- --output-dir=/tmp/dragons-t03/graphics` | Salida 0; 34 comprobaciones, 0 fallos |
| Higiene | `git diff --check`; revisión de historial desde `f436099` | Sin errores de espacios ni merges nuevos; `.godot/` excluido |

Núcleo: impacto único a 600 unidades/s cruzando emisor, aliado y muerto; primer
hostil y objetivo cercano dentro del tramo al hocico; caducidad fraccionaria y
proyectil inmóvil; recarga real, salud/facciones y muerte única reentrante.
Integración: entrada, daño en ambos sentidos, persecución en pasos reales,
entrada/salida de alcance, límites/altura, objetivo nulo/aliado/muerto/retirado, actores
muertos inmóviles y tres recargas completas comprobando salud, posiciones,
recargas, eliminación de nodos antiguos y ausencia de conexiones heredadas.
Gráficos: clic/cursor/R reales de ventana, cámara, daño, enemigo abatido,
tres restauraciones mediante R y jugador caído por ataques reales de IA.

Se inspeccionaron `docs/validacion/T03-combate-linux.png`,
`T03-enemigo-abatido-linux.png` y `T03-jugador-caido-linux.png`: actor cian
distinguible, disparo visible, cámara funcional y HUD legible con salud coherente.
Transcripción final en `docs/validacion/T03-linux.log`. La prueba gráfica es
automatizada y las capturas son estáticas; no equivalen a manejo humano prolongado.

Antes del resultado final se reprodujeron y corrigieron cuatro defectos: muerte
duplicada por daño reentrante, salto de objetivos entre actor y origen del disparo,
acceso a viewport retirado al pulsar R y persecución de un objetivo vivo fuera del árbol. Se corrigió además el montaje de la
prueba gráfica para pausar la IA tras `_ready` mediante `scene_changed`, evitando
que disparase antes de comprobar la restauración limpia. Después se repitieron
las pruebas afectadas: sin errores de script; único aviso gráfico de V-Sync no
soportado por el driver virtual. No se cambiaron assertions para ocultar fallos.

Revisión independiente en copia temporal sin caché: importación, núcleo 51/0,
integración entonces 51/0, T02 34/0 y arranque sin errores. Identificó el objetivo
vivo fuera del árbol; tras reproducirlo (52 comprobaciones, 1 fallo), se corrigió
y la integración final pasó 52/0 junto a las demás suites headless. La corrección
solo añade una condición de validez y no altera el recorrido gráfico ya comprobado.

## Registro del incremento T04

### Base y archivos
- Base exacta: `b9da1e4ddaa3b138b41275961d2144c8de72a5a9`, conservada en la rama T03.
  Nueva rama: `feat/v0.1-t04-habilidades`. Sin merge, rebase ni force push.
- Código T04: `c0a02d1e2bf9b78d78164d764918c34bdaeaf0a0`; cierre documental posterior.
- Encargo recuperado de `origin/main` en `27918fc8276b5900818d5768aa4b69879a0c2c18`
  mediante `git show`, sin sustituir este ESTADO por el de main.
- `weapon.gd`: PackedScene exportada, básica por defecto. `PowerWeapon` usa
  `power_projectile.tscn` y el mismo `projectile.gd` de T03, sin modificar su barrido.
  Escena nula/vacía/incompatible se rechaza sin efectos ni consumo de recarga.
- `power_projectile.tscn`: esfera magenta propia, radio visual 0.3 frente a 0.15
  amarilla del básico. Q exportada: daño45, velocidad36, vida2s, recarga2.5s.
- `pulse_ability.gd`: daño instantáneo, radio4 inclusivo por centros XZ
  (**d² <= radio²**, sin usar altura Y), daño30, recarga4s y efecto0.5s.
  Excluye emisor, aliados, muertos, retirados, encolados y otros nodos inválidos.
  Revalida cada objetivo después de callbacks; reserva la activación para impedir
  reentrada incluso con recarga configurada a cero. E sin objetivos es válida.
- `pulse_effect.gd`/`pulse_effect.tscn`: anillo propio cian verde, radio visual
  coincidente con el daño y duración configurada. No tiene autoridad de daño:
  permanecer en él no causa impactos repetidos; se elimina al terminar.
- `combat_actor.gd`: registra actores en `combat_actors`. `dragon.tscn` compone
  PowerWeapon/PulseAbility; `dragon_controller.gd` recibe Q/E físicos por pulsación,
  ignora eco y mantiene latch hasta soltar. Pérdida de foco limpia el latch.
- `arena.gd`/`arena.tscn`: conecta contenedores Projectiles/Effects y HUD de
  disponibilidad, segundos restantes y bloqueo por muerte. R recarga todo el árbol,
  restaurando salud, posiciones, armas, habilidades y efectos sin acumulación.
- `project.godot`: acciones `ability_q` (Q físico) y `ability_e` (E físico).
- Pruebas nuevas: `test_power_projectile.gd`, `test_pulse.gd`, `test_t04.gd`,
  `test_t04_window.gd`, con UID versionados. No se modificaron las aserciones ni
  montajes de las suites T02/T03 respecto a la base de este incremento.
- Balance, materiales y geometría son propios y provisionales, no datos originales.
  Sin dependencias nuevas, servicios online ni implementación de T05/T06.

### Comprobaciones reales
Godot `4.6.3.stable.official.7d41c59c4`, desde `/workspace/The-Dragons-and-titans`.
XDG_CACHE_HOME/DATA_HOME/CONFIG_HOME apuntaron a directorios escribibles bajo
`/tmp/dragons-t04/`; gráficos con Xorg temporal `:93`, OpenGL 4.5 Compatibility
por Mesa llvmpipe. Estas son comprobaciones Linux, no ejecución Windows.

| Suite/comando | Resultado final |
| --- | --- |
| `godot --headless --path game --import` | Salida 0, sin errores |
| `godot --headless --path game --script res://tests/test_power_projectile.gd` | 57 comprobaciones, 0 fallos, salida 0 |
| `godot --headless --path game --script res://tests/test_pulse.gd` | 78 comprobaciones, 0 fallos, salida 0 |
| `godot --headless --path game --script res://tests/test_t04.gd` | 42 comprobaciones, 0 fallos, salida 0 |
| `godot --headless --path game --script res://tests/test_t02.gd` | 34 comprobaciones, 0 fallos, salida 0 |
| `godot --headless --path game --script res://tests/test_combat_core.gd` | 51 comprobaciones, 0 fallos, salida 0 |
| `godot --headless --path game --script res://tests/test_t03.gd` | 52 comprobaciones, 0 fallos, salida 0 |
| `godot --headless --path game --quit-after 120` | Salida 0, sin errores |

Cada suite de ventana se ejecutó con:
`DISPLAY=:93 godot --path game --display-driver x11 --audio-driver Dummy --script res://tests/<suite>.gd -- --output-dir=/tmp/dragons-t04/graphics`.

| Suite gráfica | Resultado final |
| --- | --- |
| `test_t04_window` | 49 comprobaciones, 0 fallos, salida 0 |
| `test_t02_window` | 22 comprobaciones, 0 fallos, salida 0 |
| `test_t03_window` | 34 comprobaciones, 0 fallos, salida 0 |

Q verifica dirección, datos, recarga, escenas rechazadas, facciones, impacto único,
objetivo cercano y barrido a 600 unidades/s, caducidad y visual distinto. E verifica
varios hostiles, frontera exacta, fuera del radio, otra altura, aliado, muerto,
candidatos invalidados por callbacks, daño instantáneo sin repetición, recarga,
rechazos sin consumo y eliminación del VFX. La integración usa entradas físicas,
independencia entre básico/Q/E, eco, hold tras terminar CD, nueva pulsación,
foco simulado, muerte y tres reinicios con estado activo.

La ventana usa teclas Q/E/R y cursor reales de la ventana con entrada automatizada;
IA pausada solo en el montaje de T04. Q impacta al enemigo inicialmente en Z=-7;
para E se coloca en Z=-3. Se acortan esperas de recarga únicamente en la prueba
de hold, sin modificar datos de producción. La regresión T03 ejercita IA activa.
Se inspeccionaron las capturas propias `docs/validacion/T04-proyectil-potente-linux.png`
y `T04-pulso-y-recargas-linux.png`: Q magenta distinguible, anillo visible y HUD
legible con salud/tiempos coherentes. Transcripción: `docs/validacion/T04-linux.log`.

La primera ventana dio 49 comprobaciones/1 fallo al leer el HUD antes de
`Arena._process`; la captura posterior ya mostraba los tiempos correctos. Se
corrigió solo la sincronización del montaje con `frame_post_draw` y se reforzó
la comprobación de ambos segundos. Repetición: 49/0 y regresiones gráficas 22/0,
34/0, sin errores de script. Único aviso: V-Sync no soportado por el driver virtual.

Revisión independiente de código e integración: sin hallazgos de aceptación.
En copia temporal sin caché se repitieron importación, Q57/0, E78/0, integración42/0,
T02 34/0, núcleo51/0, T03 52/0 y arranque, todos con salida 0. Esa revisión no
repitió gráficos. `git diff --check` limpio; sin merges nuevos desde `b9da1e4`.

## Registro del incremento T05

### Base, referencias y archivos
- Base exacta: `37e1ee96e41023bb28965dcd87c90abdf0e706e8`, cierre T04 conservado.
  Nueva rama: `feat/v0.1-t05-ciclo-partida`. Sin merge, rebase ni force push.
- Código T05: `a9be6e5e31d0d6fe8c2c7acfb85264f72393f44d`; el cierre documental
  está en un commit posterior de la misma rama.
- Encargo recuperado mediante `git show origin/main:docs/SIGUIENTE_TAREA.md`
  desde main en `a5ea2f1cfa392625bcc7177039be078ce6f587f4`. Se conservaron
  ESTADO y código de T04; no se incorporó main mediante merge.
- `arena.gd`: estados explícitos y señal final única; resolución con prioridad
  física 100 después de actores/proyectiles (0). El cierre deshabilita combate y
  pone velocidad cero en ambos actores, neutraliza y retira proyectiles/efectos.
  La interfaz continúa activa sin pausa global. Guardia de recarga contra
  solicitudes repetidas y eco de R.
- `combat_actor.gd`, controladores, `weapon.gd` y `pulse_ability.gd`: acciones y
  daño rechazan actores bloqueados, incluido el ganador vivo. El controlador
  registra solo las entradas mantenidas al crear la escena y exige soltarlas
  antes de actuar; nuevas pulsaciones no prolongan esa lista inicial.
- `hud.gd`/`hud.tscn`, instanciados por `arena.tscn`: objetivo, controles,
  salud/recargas, panel VICTORIA/DERROTA y botón Reiniciar con foco visible.
  Clic, Enter/Espacio y R; una sola petición del botón por final. El HUD anuncia
  cuándo hay que soltar entradas retenidas. Panel superior compacto para evitar
  cubrir al jugador y reducir la superposición sobre el enemigo.
- `test_match_state.gd` y `test_t05_window.gd`: suites nuevas con UID versionados.
  Los montajes T03/T04, headless y ventana, pausan solo la resolución de partida
  para conservar sus casos que continúan tras una muerte. No se retiraron ni
  relajaron aserciones; T05 comprueba el cierre real con resolución activa.
  Las suites aisladas de salud/proyectiles/habilidades y T02 se conservan.
- README, este ESTADO, REVISIONES, encargo, plan y evidencia actualizados.
  Sin dependencias nuevas ni ampliación de catálogo, arte u online.

### Reglas provisionales
- Si ambos actores mueren durante el mismo paso de resolución, **derrota tiene
  prioridad**, independientemente del orden del daño. Un resultado final no
  cambia ni vuelve a emitir la señal. No se atribuye esta regla al juego original.
- R se conserva durante el juego y al terminar. Reiniciar recarga la escena
  completa: salud, posiciones/orientación, objetivo, recargas, indicadores,
  estados, proyectiles, efectos y conexiones; no arrastra acciones mantenidas.

### Pruebas realizadas
Godot `4.6.3.stable.official.7d41c59c4`, desde `/workspace/The-Dragons-and-titans`.
Directorios XDG escribibles bajo `/tmp/dragons-t05/{cache,data,config}`.
Gráficos: Xorg temporal `:93` con driver dummy, Compatibility OpenGL 4.5,
Mesa llvmpipe. Todas las pruebas siguientes finalizaron con salida 0.

| Comando/suite | Resultado final |
| --- | --- |
| `godot --headless --path game --import` | Sin errores de scripts/recursos |
| `godot --headless --path game --script res://tests/test_match_state.gd` | 51 comprobaciones, 0 fallos |
| `godot --headless --path game --script res://tests/test_t02.gd` | 34 comprobaciones, 0 fallos |
| `godot --headless --path game --script res://tests/test_combat_core.gd` | 51 comprobaciones, 0 fallos |
| `godot --headless --path game --script res://tests/test_t03.gd` | 52 comprobaciones, 0 fallos |
| `godot --headless --path game --script res://tests/test_power_projectile.gd` | 57 comprobaciones, 0 fallos |
| `godot --headless --path game --script res://tests/test_pulse.gd` | 78 comprobaciones, 0 fallos |
| `godot --headless --path game --script res://tests/test_t04.gd` | 42 comprobaciones, 0 fallos |
| `godot --headless --path game --quit-after 120` | Arranque sin errores |

Cada suite gráfica se ejecutó con:
`DISPLAY=:93 godot --path game --display-driver x11 --audio-driver Dummy --script res://tests/<suite>.gd -- --output-dir=/tmp/dragons-t05/graphics`.

| Suite gráfica | Resultado final |
| --- | --- |
| `test_t05_window` | 145 comprobaciones, 0 fallos; ventanas nativas 1280×720 y 960×540 |
| `test_t02_window` | 22 comprobaciones, 0 fallos |
| `test_t03_window` | 34 comprobaciones, 0 fallos |
| `test_t04_window` | 49 comprobaciones, 0 fallos |

Estados: victoria y derrota por proyectiles reales; empate en ambos órdenes;
transición/señal única; bloqueo de movimiento, básico, Q/E y daño directo o
pendiente en ambos actores; eliminación de transitorios y árbol sin pausa.
También peticiones rápidas de reinicio, salud/posiciones/objetivo/recargas
restaurados y liberación de WASD/clic/Q/E/R/aceptar retenidos antes de volver a jugar.

Ventana: jugar→victoria→derrota→victoria en cada resolución, seguido cada final
de reinicio, alternando R, botón con Enter y botón con clic nativo. Comprueba
foco, bounds, texto, bloqueo posterior, tres restauraciones limpias por tamaño,
conexiones únicas y ausencia de acciones heredadas con varias teclas/clic
mantenidos. La automatización usa eventos físicos y colisiones reales.

Se inspeccionaron las seis capturas propias `docs/validacion/T05-{jugando,victoria,derrota}-{1280x720,960x540}-linux.png`:
objetivo/controles/salud/recargas legibles, resultado inequívoco, botón enfocado,
sin texto cortado ni panel sobre el jugador. La captura lee la pantalla del
servidor X11 y recorta la región de la ventana nativa; no redimensiona una imagen
para simular otra resolución. Transcripción final: `docs/validacion/T05-linux.log`.

Durante la validación se corrigieron sincronización de colliders en el montaje
de estados y envío de Enter lógico además de físico. Se detectó que capturar la
textura del viewport no acredita el tamaño nativo: se cambió al tamaño de Window
y captura de pantalla, con comprobaciones explícitas de dimensiones. También se
compactó el HUD tras inspección visual. Ninguna aserción se suprimió para pasar.
Se reprodujo y corrigió además el texto de salud del HUD en montajes legacy que
pausan la resolución: 4 comprobaciones/2 fallos antes, 4/0 después, sin cambiar
las reglas de final. Resultados finales anteriores sin errores de scripts;
único aviso gráfico: V-Sync no soportado por el driver virtual.

Revisión independiente en copia temporal sin caché: importación, estados51/0,
T02 34/0, núcleo51/0, T03 52/0, Q57/0, E78/0, T04 42/0 y arranque, todo con
salida 0; sin hallazgos de aceptación. No repitió gráficos. El implementador
ejecutó las suites gráficas e inspeccionó las capturas. No hubo manejo humano
prolongado ni prueba Windows. `git diff --check` limpio y caché Godot excluida.
La revisión documental final no encontró contradicciones entre alcance, pruebas,
referencias SHA y pendientes de T06/Windows.

## Registro del incremento T06 — candidato Windows

### Referencias y conservación
- Base exacta: `036553c7a9bd364f2e6d865a3d17b3ce46254ab1`, cierre T05 conservado.
  Nueva rama: `feat/v0.1-t06-entrega-windows`, publicada mediante Git sin merge,
  rebase ni force push. T01–T05 no tienen cambios de lógica, escenas ni balance.
- Código/configuración exportados: `e40276a5cb769e53794cd1f64832796772ec060f`.
  El cierre documental es un commit posterior; **el ZIP identifica e40276a**,
  no el commit documental. `git diff 036553c..e40276a` confirma que scripts,
  escenas y project.godot del juego están intactos.
- Encargo leído de main en `a19f7d0255c7ca997099d59cfc913d564339db6d` mediante
  `git show origin/main:docs/SIGUIENTE_TAREA.md`, conservando ESTADO de T05.

### Exportación y paquete
- `game/export_presets.cfg`: preset **Windows x86_64**, release, Compatibility,
  EXE/PCK externos, `tests/*` excluidos. Sin firma ni modificación de recursos EXE.
- `tools/package_windows.py`: Python 3.12+, biblioteca estándar; exporta un
  `git archive` del SHA indicado con XDG/caché temporales, sin cambios locales.
  Comprueba versión exacta de Godot y plantillas, incluye guía/licencias/manifiesto,
  verifica PE x86_64, PCK, CRC y extracción limpia con SHA256 de los archivos.
  Genera ZIP, sidecar SHA256, reporte JSON y log, sin reemplazar un ZIP existente.
- `docs/entrega/LEEME-WINDOWS.txt`: extracción completa, EXE sin instalar Godot,
  controles/objetivo, dos tamaños, ganar/perder/bloqueo y tres reinicios R/botón,
  entradas retenidas y reporte con Windows/GPU/captura/log/SHA. No recomienda
  desactivar protecciones del sistema ni promete rendimiento/requisitos medidos.
- `docs/entrega/LICENCIAS-GODOT.txt`: copia completa de COPYRIGHT.txt oficial de
  Godot `4.6.3-stable`, incluidos motor y terceros. SHA256:
  `b3330849267d56ddd3d62a513817506606c2195034411fe05859f0140bff9d8a`.
  Fuente: `https://raw.githubusercontent.com/godotengine/godot/4.6.3-stable/COPYRIGHT.txt`.
- Plantillas estándar oficiales de `godotengine/godot-builds`, versión4.6.3:
  `Godot_v4.6.3-stable_export_templates.tpz`, verificado contra SHA512 publicado:
  `da606b61c10157844f8300172df374472665f95015495cb1a7cd132c40ede404faa96cc1016a4b9662db9909ddea69632c4948b2cd11163438dad4808881fb68`.
  Solo se extrajeron `version.txt` y `windows_release_x86_64.exe`. ZIP/TPZ, EXE,
  PCK y cachés no se versionan; quedan bajo builds/ ignorado o /tmp.
- Comando final real, desde la raíz del repositorio:
  `python3 tools/package_windows.py --ref HEAD --templates /tmp/dragons-t06/templates --output-dir builds/t06`
  ejecutado cuando HEAD era `e40276a5cb769e53794cd1f64832796772ec060f`, salida0.
  El script ejecutó importación y `godot --headless --path <copia>/game --export-release "Windows x86_64" <paquete>/DragonsAndTitans.exe`, sin errores ni avisos de exportación.
  README contiene reproducción completa con SHA explícito y comprobación de plantillas.
  Se reproduce el proceso, sin prometer ZIP idéntico bit a bit por marcas temporales.

**Artefacto:** `builds/t06/DragonsAndTitans-v0.1-rc1-windows-x86_64-e40276a.zip`,
**35 977 332 bytes** (34.31 MiB).
SHA256: `aded62eaf281846fba54e2cd5437d3df8911b4cf1b34589b409e6f33a3adacda`.
Sidecar: mismo nombre con sufijo `.sha256`. Enlace de archivo entregado en el chat;
no hay todavía URL estable de GitHub Release. Los fuentes de la rama no incluyen
el binario y no deben ofrecerse como sustituto de esa descarga.

| Archivo dentro de la carpeta del ZIP | Bytes |
| --- | ---: |
| DragonsAndTitans.exe | 104 659 456 |
| DragonsAndTitans.pck | 65 124 |
| LEEME.txt | 4 314 |
| LICENCIAS-GODOT.txt | 99 790 |
| VERSION.json | 551 |
| SHA256SUMS.txt | 415 |

VERSION.json identifica SHA exportado, versión exacta, release, arquitectura,
Compatibility y hashes de preset/plantilla. Declara `native_windows_tested=false`
y `human_laptop_tested=false`. Integridad: ZIP CRC correcto, seis archivos exactos,
cinco hashes internos distintos/correctos y extracción en carpeta vacía.

### Validación Linux repetida desde copias limpias
Godot `4.6.3.stable.official.7d41c59c4`, Python3.12.14, Linux x86_64.
Dos copias creadas mediante `git archive` del SHA base036553c, inicialmente sin
`.godot`; los 81 archivos tracked coinciden antes y después. Ese código de juego
es idéntico al exportado en e40276a. Variables XDG propias en /tmp para cada copia.
Gráficos: Xorg1.21.1.16 dummy temporal `:94`, Compatibility OpenGL4.5, Mesa25.0.7
llvmpipe. Todas las suites finalizaron con salida0, sin errores de scripts.

| Suite/comprobación | Resultado |
| --- | --- |
| `godot --headless --path game --import` y `--quit-after 120` | Importación y arranque limpios |
| `test_t02.gd` | 34/0 |
| `test_combat_core.gd` | 51/0 |
| `test_t03.gd` | 52/0 |
| `test_power_projectile.gd` | 57/0 |
| `test_pulse.gd` | 78/0 |
| `test_t04.gd` | 42/0 |
| `test_match_state.gd` | 51/0 |
| Total lógica | **365 comprobaciones, 0 fallos** |
| `test_t02_window.gd` | 22/0 |
| `test_t03_window.gd` | 34/0 |
| `test_t04_window.gd` | 49/0 |
| `test_t05_window.gd` | 145/0 |
| Total gráfica de fuentes | **250 comprobaciones, 0 fallos** |

Comandos headless: `godot --headless --path game --script res://tests/<suite>.gd`.
Ventana: `DISPLAY=:94 godot --path game --display-driver x11 --audio-driver Dummy --script res://tests/<suite>.gd -- --output-dir=/tmp/dragons-t06-graphics/capturas`.
Comandos, versiones y salidas conservados en `docs/validacion/T06-headless-linux.log`
y `T06-graficas-linux.log`. Único aviso Godot gráfico: V-Sync no soportado por
driver virtual; Xorg también registró ausencia del bus D-Bus. Servidores temporales
propios detenidos al terminar. No se cambiaron ni relajaron aserciones.

### Comprobación del contenido exportado y revisión independiente
- PCK final extraído del ZIP: SHA256
  `9d51e43f92bb8645fbb1271cdfdc16564f14f2b154182e080e4d4f47508c4dfd`.
  Inspección de 37 entradas, formato3/Godot4.6.3, rangos y MD5 internos correctos;
  arena presente y sin tests, preset, docs, caché del editor ni rutas del desarrollador.
  Los remaps/recursos internos `.godot` del paquete son datos de ejecución necesarios.
- Carga del PCK final fuera del proyecto con
  `godot --headless --main-pack <extraído>/DragonsAndTitans.pck --quit-after 120`:
  salida0 sin errores. **Godot Linux cargando datos exportados, no el EXE Windows**.
- Se ejecutó además `test_t05_window.gd` como script externo al PCK final, con
  `--main-pack`, servidor X11 y los dos tamaños: **145/0**, salida0. Comprueba
  victoria/derrota, bloqueo, foco/botón/R y tres reinicios por tamaño sobre los
  recursos exportados. Hash PCK intacto antes/después. Registro específico en
  `docs/validacion/T06-pck-graficas-linux.log`; tampoco acredita Windows nativo.
- Se inspeccionaron seis capturas nativas del PCK en 1280×720 y 960×540, jugando,
  victoria y derrota: HUD legible/sin recorte, jugador visible, resultado y botón
  enfocado claros. Evidencia propia `docs/validacion/T06-pck-*-linux.png`.
  Entrada automatizada e inspección estática, sin sesión humana prolongada.
- Revisión independiente de script/preset/guía y ZIP final: sin hallazgos.
  Verificó extracción propia, PE32+ AMD64 idéntico a plantilla, hashes/tamaños,
  VERSION/LEEME/licencias/preset frente a `git show e40276a`, y PCK internamente.
  No ejecutó Windows ni repitió las suites; agentes separados ejecutaron lógica
  y gráficos. Reporte del paquete en `docs/validacion/T06-paquete.json`.
- Revisión documental final sin contradicciones entre artefacto, SHA/hash,
  resultados y pendientes. `git diff --check` limpio, caché y binarios excluidos.

### Publicación y pendientes de T06
- Rama publicada por Git con código e40276a. El intento concreto fue:
  `gh release create v0.1-rc1-t06 <ZIP> <ZIP.sha256> --repo JoseB-H/The-Dragons-and-titans --target e40276a5cb769e53794cd1f64832796772ec060f --prerelease --title <título> --notes-file <notas>`.
- Salida1 antes de crear/adjuntar:
  `error checking for existing release: Head "https://api.github.com/repos/JoseB-H/The-Dragons-and-titans/releases/tags/v0.1-rc1-t06": Forbidden`.
  Una comprobación HTTPS directa también recibió `CONNECT tunnel failed, response 403`.
  La política de red observada no incluye `api.github.com` ni `uploads.github.com`;
  no se acredita permiso del servicio ni se modifica la política para eludirlo.
  `git ls-remote --tags origin v0.1-rc1-t06` no devolvió un tag nuevo.
- ZIP/sidecar conservados y enlazados desde el chat. **Publicación estable y
  comprobación de descarga remota/hash pendientes**. Registro exacto en
  `docs/validacion/T06-publicacion.log`; no se inventa URL ni se adjunta binario a Git.
- **Windows nativo pendiente:** no hay entorno Windows disponible; este es Linux,
  no se ejecutó el EXE, ni con Wine ni en Windows. **Prueba humana en laptop pendiente**.
  Candidato listo para que el usuario descargue/extraiga y pruebe con LEEME;
  no declarar T06 validada íntegramente ni V0.1 aceptada hasta registrar esa prueba.

### Continuación del encargo de main c33bad1 — 17 de noviembre de 2026
- Leído `origin/main:docs/SIGUIENTE_TAREA.md` en
  `c33bad1b072a7138d06f86a2c6cc38279893b003`. Se continúa sobre la misma rama
  `feat/v0.1-t06-entrega-windows`, desde su cierre documental `d1cc1ac`, sin
  volver a T05, merge, force push ni cambios de juego o V0.2.
- Código exportado e40276a y artefacto original conservados. Nueva comprobación
  de tamaño 35 977 332 bytes, SHA256
  `aded62eaf281846fba54e2cd5437d3df8911b4cf1b34589b409e6f33a3adacda`,
  sidecar, CRC 6/6, VERSION.source_commit y cinco hashes internos: correctos.
  Verificación independiente sin hallazgos; no se reexportó ni se sustituyó ZIP.
  Los resultados Linux 365/0 y 250/0, y PCK 145/0 anteriores se conservan como evidencia
  histórica: no se repitieron suites ni se ejecutó Godot en esta continuación.
- Política actual observada y aplicada: restringida: `api.github.com` y
  `uploads.github.com` siguen fuera de la lista efectiva. Una sola consulta de
  disponibilidad: `gh api repos/JoseB-H/The-Dragons-and-titans/releases/tags/v0.1-rc1-t06`,
  salida 1: `Get "https://api.github.com/repos/JoseB-H/The-Dragons-and-titans/releases/tags/v0.1-rc1-t06": Forbidden`.
  No se repiten llamadas API ni intentos de crear/adjuntar; publicación, URL
  estable y verificación de descarga remota/hash siguen bloqueadas. No se cambió
  la configuración de red ni se inventó URL. Evidencia en `T06-continuidad.log`.
- Entorno disponible: Linux 6.18.57 x86_64; sin Windows nativo accesible ni informe
  humano incorporado. Se solicitó al usuario Windows/GPU y resultados concretos.
  `docs/validacion/T06-prueba-windows.md` prepara metadatos, comandos y matriz de
  controles/combate/final/reinicio en ambos tamaños, todos **pendientes**. No es
  un informe de prueba ejecutada y no cambia las instrucciones del ZIP existente.
- README y encargo actualizados para facilitar la prueba humana del mismo ZIP.
  Cualquier fallo real debe reproducirse y corregirse antes de V0.2; si cambia
  código, exportar un candidato nuevo con SHA/hash propios y repetir lo afectado.
  T06/V0.1 continúan sin aceptación integral.

## Registro del incremento V0.2 T01 — selección de dragones

### Base y autorización
- Rama nueva: `feat/v0.2-t01-seleccion-dragones`, desde
  `b42ceef776ce81b6af704466afb842f4959acd80`, conservando la entrega T06 y T01–T05.
- Código: `bc22940449b532d53789b29720237549a2de835c`; cierre documental posterior.
  Sin merge, rebase ni force push. La instrucción actual del usuario autoriza
  V0.2 y prevalece sobre el encargo antiguo T06 de main `c33bad1`.
- El usuario indicó que probó el prototipo en su laptop y lo consideró «decente».
  Es una valoración general reportada; no especificó OS/GPU, SHA ni casos. No se
  marcan aprobadas las filas de `T06-prueba-windows.md` ni se extrapola a V0.2.
- Candidato V0.1 e40276a, ZIP y sidecar conservados. SHA256 comprobado de nuevo:
  `aded62eaf281846fba54e2cd5437d3df8911b4cf1b34589b409e6f33a3adacda`.
  No se reexportó ni se modificó ese paquete. No se reiteraron llamadas API.

### Comportamiento, datos y recursos propios
- `game/scripts/dragon_profile.gd` y `game/data/dragons/{cobre,jade}.tres`:
  identidad, descripción, salud, velocidad, daños/recargas de básico/Q/E,
  velocidades/vida/origen de proyectiles, radio/duración del pulso y colores.
  El controlador aplica el recurso sin ramas de balance por nombre. La salud
  actual, las recargas y los materiales de cada instancia no mutan esos recursos.
- **Valores provisionales propios:** Cobre conserva salud100/velocidad6,
  básico20 cada0.4s, Q45 cada2.5s, E30/radio4/cada4s. Jade usa salud70/velocidad8,
  básico15 cada0.3s, Q35 cada2s y E20/radio3.5/cada3s. Jade cambia resistencia,
  velocidad y daño por golpe; no se afirma equilibrio final ni fidelidad original.
- `dragon_roster.gd`, autoload en `project.godot`: elección solo en memoria,
  Cobre inicial, rechazo de id desconocido sin cambiar selección. Sin guardado
  en disco, selección de armas, cuentas ni ampliación de catálogo.
- `dragon_selection.gd`/`dragon_selection.tscn`: nueva escena principal, tarjetas
  comparables con valores leídos del recurso y botón Jugar. Clic o Tab/flechas y
  Enter/Espacio; resaltado y foco visibles. Una sola navegación ante peticiones
  rápidas. Al regresar enfoca la elección anterior y no inicia combate por eco.
- `dragon_controller.gd`: aplica salud máxima al entrar en el árbol y el resto
  del perfil antes del ready heredado. Conserva movimiento, cámara, límites,
  bloqueo y snapshot de entradas retenidas de V0.1. Cobre conserva paleta original;
  Jade usa materiales locales verdes sobre la misma geometría propia. Ojos/cuernos,
  enemigo cian y otros dragones no se recolorean por compartir meshes.
- `arena.gd`, `hud.gd`/`hud.tscn`: HUD identifica el perfil. R/Reiniciar recargan
  Arena y conservan elección; el nuevo botón final Elegir dragón vuelve al selector.
  No se cambia durante combate. Guardia común impide duplicar escenas/conexiones.
  Los dos botones comparten fila sin agrandar el panel sobre el jugador.

### Pruebas realizadas y resultados
Godot `4.6.3.stable.official.7d41c59c4`, Compatibility, Linux x86_64. Directorio
del repositorio `/workspace/The-Dragons-and-titans`; XDG propios bajo
`/tmp/dragons-v02/headless/{cache,data,config}` y `window/{cache,data,config}`.
Todos los comandos finales terminaron con salida0, sin errores de scripts/recursos.

| Prueba | Comando o suite real | Resultado |
| --- | --- | --- |
| Importación | `godot --headless --path game --import` | Sin errores |
| Perfiles y aislamiento | `test_dragon_profiles.gd` | 93/0 |
| Selector e inputs | `test_dragon_selection.gd` | 64/0 |
| Selección/combate/reinicio/retorno | `test_v02_match.gd` | 46/0 |
| Regresión movimiento | `test_t02.gd` | 34/0 |
| Regresión núcleo | `test_combat_core.gd` | 51/0 |
| Regresión combate | `test_t03.gd` | 52/0 |
| Regresión Q | `test_power_projectile.gd` | 57/0 |
| Regresión E | `test_pulse.gd` | 78/0 |
| Regresión habilidades | `test_t04.gd` | 42/0 |
| Regresión estados | `test_match_state.gd` | 51/0 |
| Arranque del selector | `godot --headless --path game --quit-after 120` | Sin errores |
| Ventana V0.2 | `test_v02_window.gd` | 777/0 |
| Ventana T02/T03/T04/T05 | Suites heredadas `*_window.gd` | 22/0, 34/0, 49/0, 145/0 |

Cada suite headless usa `godot --headless --path game --script res://tests/<suite>.gd`.
Las gráficas usan `DISPLAY=:94 godot --path game --display-driver x11 --audio-driver Dummy --script res://tests/<suite>.gd -- --output-dir=/tmp/dragons-v02/graphics`.
Xorg temporal dummy, OpenGL4.5 Compatibility Mesa llvmpipe. Único aviso Godot
gráfico: V-Sync no soportado por el driver virtual. No se cambiaron las aserciones
ni montajes heredados para este incremento. Totales: nuevas headless203/0,
heredadas365/0; ventana nueva777/0 y heredadas250/0.

Perfiles prueba salud desde primera señal, movimiento real, impactos de básico/Q,
frontera del pulso, recargas y aislamiento de recursos/materiales/actores.
Selector prueba selección válida/inválida, texto de datos, mouse/Tab/Enter/Espacio,
foco y navegación única. Partida prueba daño real según ambos perfiles, victoria,
derrota, bloqueo, restauración completa, elección conservada y cambio posterior.
Ventana recorre dieciséis resultados reales y doce reinicios, ambas elecciones por
ratón/teclado, inputs retenidos/eco, vuelta al selector y cambio de perfil en los
dos tamaños nativos. Comprueba posiciones/salud/recargas y ausencia de acumulación.

### Evidencia, correcciones y revisión
- Pruebas escritas antes de producción: catálogo RED1/1→GREEN11/0; perfiles
  RED93/21→GREEN93/0; selector RED por escena ausente; integración RED por retorno
  ausente. Las cuentas crecieron al añadir cobertura, sin retirar aserciones.
- Se reprodujo una señal inicial transitoria de salud0/70 al aplicar Jade en
  ready (93/1). Preparar salud máxima en `_enter_tree` dejó primera señal70/70
  y suite93/0. Se reprodujo además foco diferido en un botón ya retirado al
  navegar inmediatamente (selector64/1 y ERROR de Godot); foco directo en ready
  corrigió el caso: selector64/0 y partida46/0, sin errores.
- Revisión independiente en copia completa de fuentes sin `.godot/builds`:
  importación y tres suites nuevas93/0,64/0,46/0. La revisión estática final del
  código y las cuatro suites nuevas no encontró defectos concretos. No repitió
  gráficos ni acredita Windows o manejo humano del selector.
- Dieciséis capturas nativas `docs/validacion/V02-*-linux.png`, ocho por tamaño,
  revisadas sin hallazgos: tarjetas, HUD, ambos dragones, finales y botones legibles,
  sin recortes ni paneles sobre el jugador. Informe visual independiente en
  `V02-T01-revision-visual.txt`. Es inspección estática de automatización Linux.
- Transcripción final `docs/validacion/V02-T01-linux.log`; metadatos/hashes de
  capturas y comprobaciones en `V02-T01-evidencia.json`. La pausa del entorno
  preservó los archivos; se recuperaron resultados y se registraron de nuevo los
  códigos de las regresiones gráficas antes del cierre, sin repetir implementación.
- No se exportó ni probó Windows de V0.2. La valoración de la laptop corresponde
  al prototipo anterior; no se atribuye a estos perfiles o a sus pruebas nuevas.
- Revisión documental final: se aclaró que el balance del jugador se modifica
  en `.tres`, mientras los nodos lo ejecutan. Sin contradicciones restantes entre
  resultados, código, evidencia y límites reportados.

## Limitaciones conocidas
- **Windows nativo pendiente:** se exportó un `.exe` release desde Linux, pero no
  se han reportado casos individuales de Windows. Editor, GPU/controladores y guía de PowerShell
  siguen sin verificación nativa; exportación no equivale a compatibilidad probada.
- Validación gráfica mediante renderizado por software y entrada automatizada en
  Linux, con inspección de capturas. El usuario reportó una prueba en laptop y
  valoración «decente» del prototipo anterior; no detalló duración, GPU, plataforma
  o casos. No hay prueba humana del nuevo selector reportada. No se acredita una
  sesión prolongada, rendimiento en GPU física ni comprobaciones individuales.
- T05 completa el ciclo offline; T06 aporta un candidato exportado, con ZIP y
  datos comprobados en Linux. La aceptación integral de V0.1 sigue pendiente.
- La prueba detallada Windows/laptop sigue pendiente; la valoración general sí
  está registrada. Release alojada bloqueada por acceso API. ZIP V0.1 conservado,
  fuera de Git; no se exportó un ZIP de V0.2 ni se le atribuye la prueba anterior.
- Chat compartido no accesible durante la preparación inicial; no se presupone su contenido.
- Wiki pendiente de investigar y contrastar.
- Cinco capturas de referencia del usuario pendientes de incorporar al repositorio;
  la imagen de validación de T01 es propia y no sustituye esas referencias.

## Formato de actualización
Por cada incremento registrar: tarea, cambio, archivos, comprobaciones y resultados, limitaciones, decisiones provisionales y siguiente paso. Actualizar las filas de seguimiento sin borrar limitaciones aún vigentes.

## V0.2 T02 — Reimplementación desde respaldo publicado
El entorno de la entrega anterior quedó inaccesible según el usuario. No se
recuperó ni verificó su commit 5a1f54a ni su ZIP. Durante esta recuperación se clonó
el remoto y no se encontró una rama T02 publicada. Se partió de 95337f2 en una
rama nueva; no se borró ni modificó el entorno anterior, main o entregas previas.

Implementados Ascua/Martillo astral, cuatro combinaciones, balance separado,
selector de armas con Tab/Enter y ratón, estadísticas combinadas, HUD, marca
geométrica sobre el dragón, proyectiles diferenciados e impacto temporal propio.
Ascua conserva básico anterior; Martillo multiplica daño ×1.8 y recarga ×2.
Q/E, salud y movimiento permanecen en los perfiles de dragón. Reinicios conservan
ambas elecciones y la arena impide cambiar de arma. No hay guardado en disco.

Validación: Godot 4.6.3 estable instalado. Importación headless aprobada. Las diez
suites heredadas de lógica aprobaron 568 comprobaciones antes del impacto visual.
La nueva suite test_equipment.gd aprobó inicialmente 225 comprobaciones: cuatro
combinaciones, impactos/recargas reales, finales alternados, tres reinicios por
combinación, vuelta al selector y aislamiento. Registro final de las once suites
en docs/validacion/V02-T02-reimplementacion.log, incluyendo los efectos finales.

Limitaciones: el servidor gráfico no pudo abrir sockets; no se ejecutaron suites
gráficas ni se inspeccionaron capturas en esta entrega. No se acredita foco real,
entradas físicas ni legibilidad en ventana. No hay plantillas Windows instaladas
ni se exportó ZIP nuevo. Windows nativo pendiente. T02 NO se declara cerrada:
siguiente paso validar gráficos a 1280×720/960×540, entradas retenidas y exportar.
Sin merge ni T03. El git push HTTPS local carecía de credenciales; se utiliza
el conector GitHub para publicar el respaldo si el acceso lo permite.

Se detectó durante regresión que los destellos contaban como efectos de habilidad
y alteraban las comprobaciones T04. Se corrigió su ubicación: ahora son hijos
visuales temporales del objetivo y se retiran también al terminar. No se modificó
ninguna aserción heredada.

Resultado final: once suites, 793 comprobaciones aprobadas (568 heredadas + 225
nuevas), cero fallos y sin errores de scripts en el registro final. Importación
final y git diff --check aprobados. Validación gráfica/exportación pendientes.

## V0.2 T02 — Cierre gráfico y candidato para laptop

### Evidencia final
- Código del juego sin cambios respecto a daa8a1b; solo se añadieron pruebas y
  documentación. Se conserva la evidencia de 793 comprobaciones de lógica.
- Se resolvió la indisponibilidad de pantalla ejecutando Xorg dummy y Godot en
  una misma sesión de comandos, mediante conexión TCP de loopback. OpenGL 4.5,
  Compatibility, Mesa llvmpipe; aviso esperado de V-Sync sin soporte.
- Regresiones gráficas: T02 22/0, T03 34/0, T04 49/0, T05 145/0 y V0.2 T01
  817/0. Las 40 comprobaciones extra de T01 provienen de sus inspecciones
  genéricas al encontrar los dos botones nuevos, sin cambiar aserciones.
  Total heredadas gráficas: **1067/0**, registro V02-T02-graficos.log.
- Nueva test_equipment_window.gd: **1745/0**, las cuatro combinaciones en
  1280×720 y 960×540; selección por ratón/Tab/Enter, datos combinados, impactos,
  recargas, bloqueo final, entradas mantenidas, tres reinicios por combinación
  y resolución, retorno y cambio posterior. 32 finales únicos por combate real.
  Reutiliza las comprobaciones previas y adapta salud/básico al recurso de arma;
  no cambia ni retira cobertura heredada.
- 32 capturas de selector, juego, victoria y derrota; todas inspeccionadas en
  cuatro láminas V02-T02-*-revision.png. Sin recortes, paneles sobre jugador o
  defectos visuales bloqueantes. Imágenes originales identificadas mediante
  tamaño y SHA256 en V02-T02-capturas.json. El arte sigue siendo provisional.
- Exportación release Windows x86_64 real con plantillas oficiales 4.6.3.
  V02-T02-exportacion.log. El PCK exportado pasó **225/0** de equipamiento en
  Godot Linux mediante --main-pack, con script externo (V02-T02-pck.log).
  El binario de plantilla Linux rechaza --main-pack; no se presenta como
  validado con esa plantilla, ni como ejecución Windows.

### Comandos reproducibles
Godot `4.6.3.stable.official.7d41c59c4`. Cada suite gráfica:
`DISPLAY=127.0.0.1:98 godot --path game --display-driver x11 --audio-driver Dummy --script res://tests/<suite>.gd -- --output-dir=/tmp/dragons-t02-graphics`.
Xorg dummy debe estar vivo en la misma sesión y aceptar TCP loopback. La suite
nueva utilizó display 99. El servidor y Godot deben compartir la sesión de red.
Exportación: `godot --headless --path game --export-release 'Windows x86_64' ../builds/v02-t02/windows/DragonsAndTitans.exe`.
PCK: `godot --headless --main-pack builds/v02-t02/windows/DragonsAndTitans.pck --script <ruta-absoluta>/game/tests/test_equipment.gd`.

### Paquete y límites
ZIP: `DragonsAndTitans-v0.2-t02-rc1-windows-x86_64-daa8a1b.zip`,
35 989 183 bytes; SHA256:
`0c67ede60e76449ed8026d5e93a01ff0bd12a859e1070d0ea5bf0a9cbf5872b7`.
PE x86_64, cabecera PCK, CRC ZIP, extracción limpia y hashes de cinco archivos
verificados con verify_package de tools/package_windows.py. Incluye EXE, PCK,
LEEME, VERSION.json, licencias Godot y SHA256SUMS.txt. Informe V02-T02-paquete.json.

La descarga del candidato está enlazada en el resumen actual y README. No es
una release de GitHub. Se conserva el paquete V0.1. No se han ejecutado pruebas
nativas Windows, sesión humana V0.2, GPU física ni rendimiento prolongado.
La aceptación de laptop sigue pendiente. Preparado V02-T02-prueba-windows.md.
Próximo hito acordado: T03 visual (primer dragón propio más detallado/animado).
No se inició en este cierre ni se hizo merge.

## V0.2 T03 — Presentación Cobre: evidencia y límites

Primer incremento propio y estilizado, no arte final: hocico facetado, placas,
escamas, cuernos, dientes, garras y nervaduras. Aleteo, cola, flotación, mandíbula
al atacar, impacto y pliegue/descenso visual al morir. Datos de balance y
colisiones intactos. Indicador de arma reducido y colocado al flanco. Fuente y
procedencia en docs/arte/COBRE.md. Sin dependencias nuevas ni servicios de pago.

Durante regresión se detectó que animar la raíz Facing introducía pitch al
apuntar. Se corrigió transformando exclusivamente sus hijos; test_t02 volvió
a aprobar sus 34 comprobaciones sin cambiar aserciones.

Pruebas Godot 4.6.3 Compatibility/Linux:
- Importación final sin errores de scripts.
- Once suites lógicas heredadas, 793/0; nueva test_presentation.gd 13/0.
  Total lógico 806/0. Registro docs/validacion/V02-T03/logica.log.
- Equipamiento en ventana: 1745/0. Cuatro combinaciones, dos resoluciones,
  controles de selección, daño, recargas, resultados, entradas y reinicios.
- Presentación en ventana: 13/0, incluida comprobación final tras cerrar la
  punta del hocico. Capturas de cámara normal en 1280×720 y 960×540 y vista
  cercana de inspección. Lámina de 32 capturas de integración inspeccionada:
  sin recortes visibles de HUD ni paneles que tapen al jugador.
- PCK del ZIP exportado: 225/0 de equipamiento mediante Godot Linux.
  Esto no prueba el ejecutable Windows. Registro pck.log.
- Métrica de geometría de Cobre: 80 MeshInstance3D visibles y 7998 triángulos
  en sus mallas, EXCLUYENDO CSG de membranas. 46 hijos adicionales en
  CobreDetails y seis nervaduras adicionales; radio físico medido 0.8.
  No equivale a draw calls, total GPU ni presupuesto final de polígonos.
- Mesa llvmpipe/OpenGL 4.5, Xorg dummy TCP. Aviso de V-Sync sin soporte.
  No se midieron FPS de GPU física, consumo ni rendimiento prolongado.

Comandos: `godot --headless --path game --script res://tests/test_presentation.gd`;
misma forma para suites heredadas. Para ventana, Xorg con configuración dummy
previa y `DISPLAY=127.0.0.1:94 godot --path game --display-driver x11
--audio-driver Dummy --script res://tests/test_equipment_window.gd --
--output-dir=/tmp/dragons-t03-graphics`. Evidencia en docs/validacion/V02-T03/.

Exportación real Windows x86_64 release con plantillas oficiales 4.6.3:
`python tools/package_windows.py --ref f5a5dcc --version-label 0.2-t03-rc1
--templates <directorio-plantillas-4.6.3> --output-dir builds/v02-t03`.
Paquete DragonsAndTitans-v0.2-t03-rc1-windows-x86_64-f5a5dcc.zip,
35 997 208 bytes; SHA256
`404c14e6c8e46cbfc3e1e72ce2e78767c84068e58ad4ce5bf362c41e3a47acb8`.
CRC, extracción, hashes, cabecera PE x86_64 y PCK comprobados.

Windows nativo y prueba humana de T03 pendientes. El escenario, Jade, materiales
avanzados, rig y clips importados no forman parte de este incremento. Siguiente:
publicar rama tras autorización y recoger la valoración visual del usuario en
laptop; después refinar anatomía/membranas y avanzar con arena/Jade. No iniciar
multijugador ni sustituir entregas anteriores.

## V0.2 T04 — Membranas y arena de piedra

T03 quedó publicada tras autorización del usuario: cb26867 en
feat/v0.2-t03-cobre-animado, contenido idéntico al árbol local d3793b2.
En esta continuación se crea feat/v0.2-t04-alas-y-arena, sin merge.

Cobre: membranas SurfaceTool dobles con borde cóncavo y comba; nervaduras
construidas con los mismos puntos y animadas con el mismo pivote. Se ocultan
las alas CSG anteriores solo en Cobre; cuatro placas conectan pecho/cuello.
Arena: juntas, roseta, marca +/-10 para centros, cuatro ruinas y rocas exteriores.
No se añaden colisiones, luces ni dependencias; arte original procedural.
Jade y enemigo conservan sus modelos, balance y controles intactos.

Godot 4.6.3 Compatibility/Linux: importación correcta; 810 comprobaciones
lógicas (793 heredadas + presentación ampliada 17), todas aprobadas.
Ventana X11/llvmpipe: presentación 17/0, equipamiento 1745/0 con cuatro
combinaciones, 1280x720 y 960x540, victoria/derrota y reinicios. 32 capturas y
las vistas cercana/jugables revisadas; sin recortes del HUD observados.
PCK exportado con script externo de equipamiento: 225/0 en Godot Linux.
Comandos: godot --headless --path game --script res://tests/<suite>.gd;
DISPLAY=127.0.0.1:97 godot --path game --display-driver x11 --audio-driver Dummy
--script res://tests/test_equipment_window.gd -- --output-dir=/tmp/dragons-t04-graphics.
Xorg dummy debe iniciarse y estar listo en la misma sesión. Los primeros
intentos X11 fallaron antes del arranque por disponibilidad del display;
se resolvió esperando su inicio. Aviso de V-Sync no soportado por llvmpipe.

Código local exportado: 2b4510b. ZIP Windows real preparado con
python tools/package_windows.py --ref 2b4510b --version-label 0.2-t04-rc1
--templates <plantillas-oficiales-4.6.3> --output-dir builds/v02-t04.
DragonsAndTitans-v0.2-t04-rc1-windows-x86_64-2b4510b.zip: 36000777 bytes;
SHA256 01bf3b6e4352dfff6f660d3075e4b40e0ba59c9143a7d229de71103743549b51.
CRC, extracción limpia, hashes y PE x86_64 verificados por empaquetador.
El ZIP está enlazado en README; conserva candidatos anteriores.
Evidencia: docs/validacion/V02-T04. Publicación por API (Git HTTPS sin
credenciales): commit remoto distinto, árbol de contenido idéntico al local.

Limitaciones: Windows nativo, valoración humana T04, GPU física y rendimiento
prolongado pendientes. No es arte final: geometría procedural sin rig importado
ni texturas. Próximo incremento visual: Jade; recoger feedback de laptop.

## V0.2 T05 — Acabado de Cobre, Jade y Sentinela

Autorización del usuario: completar el acabado visual de los dragones.
Rama feat/v0.2-t05-dragones-modelados, desde T04 local a158004. T04 remoto
f74b9c4 tiene ese mismo árbol. Se conservan las entregas previas; sin merge.

### Implementación
Se retiran los modelos de primitivas/CSG del jugador y enemigo. Se integran
GLB originales producidos con Blender 4.3.2: cuello curvo, cráneo/hocico,
mandíbula, ojos/iris/pupilas, fosas nasales, cuernos, placas, patas y dedos,
membranas combadas, cola. Cobre robusto, Jade esbelto de alas mayores y enemigo
Sentinela azul/cian. Son variantes de una anatomía compartida original.
Piel con textura de escamas de 256x256; siete materiales y una malla skinned
por GLB. 8669 vértices exportados, 15332 triángulos y 16 huesos por variante.
No se equiparan vértices Blender con vértices exportados ni materiales con
draw calls. Métricas/hash exactos: modelos.json.

Clips Flight/Attack/Hit/Death: alas y puntas desfasadas, cola/patas, mandíbula,
reacción y muerte sostenida. Los temporizadores de reacción usan la duración
real del clip. Señales de ataques aceptados disparan animación; las recargas
bloqueadas no la reinician. El rig nunca transforma actor físico ni Facing.
Materiales y animaciones locales por instancia. Se mantienen datos de balance.
La galería permite inspeccionar los tres modelos y cuatro clips, girar,
acercar y volver al menú con selección/equipo intactos.

Fuente reproducible: tools/art/build_dragons.py; recursos en game/assets/dragons.
Documentación/procedencia/límites: docs/arte/DRAGONES_3D.md. Sin modelos,
texturas ni animaciones extraídos de terceros; sin servicios o dependencias
de pago. Blender solo se requiere para editar/regenerar, no para jugar.

### Validación final Godot 4.6.3 Compatibility/Linux
- Importación limpia; doce suites de lógica: 806/0. La prueba de paletas antiguas
  se sustituyó por aislamiento de materiales GLB y comprobación del modelo real;
  las cuentas no son directamente comparables con T04.
- Presentación en ventana: 44/0. Comprueba hueso de ala animado, skin/textura,
  aislamiento físico, señales reales, muerte de ambos actores y reinicios.
- Galería en ventana: 58/0. Clic real en acceso/selección/clips, controles visibles
  en 1280x720 y 960x540, arrastre, rueda y vuelta conservando carga.
- Equipamiento en ventana final: 1777/0. Cuatro combinaciones en dos resoluciones,
  combate, victoria/derrota, entradas mantenidas y reinicios. La nueva parada de
  foco añade comprobaciones respecto al menú anterior. Total gráfico: 1879/0.
- 32 capturas de integración, seis de galería, ocho de presentación y dos de menú
  revisadas. Lámina comparativa basada en capturas reales; sin recortes del HUD
  o botones observados. Galería/cámara cercana no equivalen a FPS de laptop.
- Paquete exportado: equipamiento 225/0 y modelos 44/0 mediante Godot Linux
  --main-pack y scripts externos absolutos. No prueba el .exe nativo.

Durante revisión se corrigió oclusión del iris por la cuenca y se sustituyeron
placas esféricas por escudos facetados. La primera prueba de galería a 960 falló
por coordenadas sintéticas lógicas; se corrigió la simulación a píxeles nativos,
como las pruebas de UI existentes. Tras ajustar las reacciones a la duración
real de los clips, se amplió la espera de la prueba de vuelta al vuelo; versión
final sin fallos. No se recortaron clips para satisfacer un tiempo antiguo.

Comandos: blender -b --python tools/art/build_dragons.py;
godot --headless --path game --editor --import --quit;
godot --headless --path game --script res://tests/<suite>.gd.
Ventana: Xorg dummy TCP listo en la misma sesión;
DISPLAY=127.0.0.1:102 godot --path game --display-driver x11 --audio-driver Dummy
--script res://tests/test_equipment_window.gd -- --output-dir=/tmp/dragons-t05-final.
Galería/modelos: test_gallery.gd y test_presentation.gd con las mismas opciones.
Mesa llvmpipe/OpenGL 4.5; aviso de V-Sync no soportado. GPU física no probada.

### Entrega
Código local exportado 01646a3; publicación por API genera commit remoto distinto
con el mismo contenido. ZIP real Windows x86_64 release usando plantillas
oficiales Godot 4.6.3 y tools/package_windows.py, etiqueta 0.2-t05-rc1.
DragonsAndTitans-v0.2-t05-rc1-windows-x86_64-01646a3.zip: 36814955 bytes;
SHA256 178e2b0464d4f099c9b862722e264e5392ada18c399f8ba14c78db7cd4f489c4.
ZIP CRC, extracción limpia, hashes y cabeceras PE/PCK verificadas. Descarga en
README; evidencia completa en docs/validacion/V02-T05.

El lote visual solicitado queda implementado y validado como candidato
estilizado, sin afirmar arte final cinematográfico. Windows nativo, aceptación
artística humana y rendimiento físico/prolongado pendientes. El rig usa pesos
por regiones, no deformación orgánica avanzada. Próximo: prueba de laptop y
feedback antes de cambiar de dirección artística; después hito de objetivos/bots.

## V0.3 T01 — Captura de balizas

La arena adicional comparte el combate, equipo y dragones 3D del duelo.
Dos balizas se capturan al permanecer dos segundos dentro de cada zona.
Salir antes de completar la captura reinicia su progreso. Las zonas ya
capturadas se mantienen hasta reiniciar. La victoria exige capturar ambas
y abatir al Sentinela, en cualquier orden. Si cae el jugador, pierde.

Godot 4.6.3 Compatibility en Linux: importación limpia, objetivo 15/0 en
headless y en ventana de 960×540, selector 64/0, estados 51/0, partida 46/0,
equipamiento 225/0 y galería en ventana 58/0. El renderizado se ejecutó
con Mesa llvmpipe. Pendientes prueba nativa de Windows y rendimiento en GPU.

## V0.3 T02 — Asedio de la Caldera

Nuevo modo offline 2 contra 2 con un aliado IA, dos rivales IA y dos
núcleos vulnerables a las armas y habilidades existentes. Los bots eligen
amenazas cercanas o atacan el núcleo contrario. Victoria por destruir el
núcleo rival. Derrota si cae el jugador o su núcleo, con prioridad en empate.
El reinicio conserva el equipo elegido y recarga la arena. Posiciones, salud,
alcance y reglas del modo son provisionales y propios.

Arte original generado en Godot: terreno procedural de basalto y lava,
pavimento, rocas, núcleos, sombras, estelas e impactos. Los GLB existentes
añaden inclinación lateral puramente visual. El HUD táctico tiene reloj,
minimapa, estado de núcleos, salud por actor y recargas. La captura corresponde
al render del juego en Linux.

Godot 4.6.3 Compatibility, Linux: 20/0 en headless, 20/0 a 1280×720 y 20/0 a
960×540 con llvmpipe. Regresiones de selector, estados, equipamiento, balizas,
núcleo de combate, proyectil Q y pulso E: 541 comprobaciones sin fallos.
Validación nativa de Windows y rendimiento en laptop pendientes. Se entrega
proyecto fuente importable en Godot.

## V0.3 T03 — Torres y vuelo al cursor

Cada torre dispara a dragones rivales cercanos y protege su propio núcleo.
Cuando cae, los bots pasan a atacar el núcleo y el HUD cambia el objetivo.
Se agregaron clic derecho o Shift para avanzar hacia el cursor, Espacio para
retirarse y rueda para el zoom. WASD tiene prioridad mientras se pulsa.
Validado en Linux con 27 comprobaciones de asedio headless, 30 por resolución
en ventana y 325 regresiones headless, sin fallos. Windows sigue pendiente.
La bóveda de continuidad queda en `docs/obsidian`.

## V0.3 T04 — Arte de los dragones y la Caldera

Se regeneraron los GLB originales de Cobre, Jade y Sentinela con nuevas
siluetas de alas, armaduras y cuernos y texturas de piel y membranas de
512×512. Se conservaron 16 huesos y los clips de vuelo, ataque, impacto y
muerte. La Caldera incorpora acantilados, islas, bruma baja y basalto
agrietado. Las reglas de asedio y los límites jugables se conservan.

Asedio: 27/0 headless y 30/0 en cada resolución, 1280×720 y 960×540.
Galería: 58/0. Capturas Linux en `docs/validacion/V03-T04`. Windows y
rendimiento físico pendientes. Bóveda actualizada en `docs/obsidian`.

## V0.3 T05 — Relieve e impactos

Cobre, Jade y Sentinela reciben mapas de normales de 512×512 para piel
y membranas, además de cambios en la línea mandibular, ojos y cejas.
Las rocas de la Caldera reciben un mapa de relieve procedural. Los impactos
de proyectiles del asedio muestran destello, onda expansiva y nueve chispas
con un MultiMesh, agrupados para su limpieza al finalizar. Las reglas de
daño, escudo, vida y recarga se mantienen.

Validación Linux con Godot 4.6.3 Compatibility: asedio 29/0 headless,
32/0 a 1280×720 y 32/0 a 960×540; galería 58/0 y modelos 46/0.
Regresiones de combate, pulso, Q y balizas: 201/0. Capturas reales en
`docs/validacion/V03-T05`. Pendientes Windows nativo y medición en laptop.

## V0.4 T01 — Frontera de Ceniza 5v5 offline

Mapa original de hielo y lava de 101×58 unidades visuales, tres carriles
convergentes, seis torres, dos núcleos y diez dragones. El usuario juega
junto a cuatro bots contra cinco bots. Caen las tres torres de un lado
para abrir su núcleo; destruirlo decide la partida. Los dragones reaparecen
a los seis segundos con salud y recargas restauradas. HUD con bajas y
minimapa, vista táctica con M y cámara de seguimiento con zoom.

Godot 4.6.3 Compatibility en Linux: 16/0 a 1280×720 y 960×540. Simulación
automática de 35 s con 12 bajas y pico de cuatro proyectiles. Regresiones:
selector 64/0, asedio 29/0, balizas 15/0 y equipamiento 225/0. Windows,
rendimiento en laptop y balance humano pendientes. Afueras rocosas
decorativas, con límite de vuelo rectangular. Partida offline con IA.

## V0.4 T02 — Oleadas, retirada y Jade

Frontera recibe unidades ligeras por carril en ambos equipos. Avanzan,
atacan enemigos cercanos y desaparecen al morir, reiniciar o acabar la partida.
Primera oleada a 5 s, cadencia 12 s, máximo de dos unidades vivas por carril
y equipo. Los bots heridos interrumpen la persecución, regresan a su punto
de salida y se recuperan. Umbrales de retirada y regreso: 25 % y 75 %.
Jade usa un GLB original actualizado y conserva la selección de habilidades.

Godot 4.6.3 Compatibility en Linux: 22/0 en headless y 22/0 a 1280×720 y
960×540. Galería 58/0. Regresiones: asedio 29/0, T03 52/0, núcleo 51/0 y
balizas 15/0. Prueba humana de balance y rendimiento en Windows pendientes.

## V0.4 T03 — Cobre y ruptura del núcleo

Cobre lleva un jinete con yelmo, silla oscura, dos cuernos de basalto, espolón nasal y brazales con engastes turquesa. La membrana ámbar tiene bandas oscuras. El disparo básico produce una llamarada breve en la boca. Conserva el esqueleto y los cuatro clips de la versión anterior. La lámina original y el render del GLB están en `docs/arte`.

En Frontera de Ceniza, la lista lateral muestra la salud de los cinco aliados. Al caer un núcleo se cierra el combate, la cámara viaja hasta el objetivo y el cristal se rompe. Tras 2,7 s aparecen el resultado, las bajas, la duración y la oleada. La derrota usa el núcleo aliado. R permite reiniciar incluso durante la secuencia.

Validación en Linux con Godot 4.6.3 Compatibility sin ventana. Frontera 27/27, combate 51/51, equipamiento 225/225. El render procede del GLB en Blender. Quedan pendientes la inspección de la cinemática en pantalla y una partida completa con una persona en Windows.

## V0.4 T04 — Ángeles, demonios y anuncio de victoria

En Frontera de Ceniza, la primera oleada aparece a los cinco segundos. Los tres carriles aliados reciben ángeles con plumas, aureola y lanza. Los tres rivales reciben demonios con cuernos, cola y alas membranosas. Los modelos originales se generan en Blender con `tools/art/build_minions.py` y sus alas se animan durante el combate.

El estallido del núcleo rival muestra VICTORIA en el mismo instante. La ruptura del núcleo aliado muestra DERROTA. El cartel deja despejado el cristal y da paso al resumen con las bajas y la opción de reiniciar.

Godot 4.6.3 Linux sin ventana. Frontera 35/35. Inspección de ambos GLB en un render de Blender. Pendiente revisión en una partida en Windows.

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

## v0.7.1 · Laboratorio de vuelo

Escena de formas básicas conectada al atlas. Comparación y ajustes en [[Práctica de vuelo]]. Verificar el tacto con ratón en Windows. Siguiente sistema de la serie: disparo.

Pruebas en Godot 4.6.3 sin ventana: siete comprobaciones del laboratorio, treinta y cuatro del controlador previo y recorrido automatizado de Proving Grounds. La sesión carece de pantalla gráfica habilitada para guardar la comparación visual.
