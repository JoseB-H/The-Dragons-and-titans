---
title: Controles y HUD original
date: 2026-12-08
tags: [fidelidad, controles, hud]
---
# Controles y HUD original

PR #5 · rama `feat/controles-hud-original` · commit `629421b` · base `feat/fidelidad-nethergate` (apilado sobre el #4).

## Controles

- El vuelo al cursor ya existía: clic derecho o Shift avanza y espacio retrocede (acciones `fly_to_cursor` y `fly_from_cursor`).
- El botón **Controles** del atlas alterna entre:
  - **Original** (por defecto desde el PR #75): WASD no mueve; se vuela con el ratón, Shift y espacio; Q o clic izquierdo, W, E, R, D y F son las habilidades.
  - **WASD + ratón**: WASD mueve; clic dispara, Q tiro potente, E y R el arma.
- Se guarda en `user://ajustes.cfg` con `DragonRoster.set_control_scheme()` y `uses_original_controls()`. `dragon_controller.gd` lo lee al aparecer (`original_controls`).

## HUD

- **Kit** `game/scripts/hud_kit.gd`: orbes, ranuras con tecla y recarga, estandartes, escudo de nivel, barras con punta, cinta, marco tallado, gemas, placas y panel. Todo se dibuja con código; los polígonos pasan por `poly()`.
- **Base** `game/scripts/siege_hud.gd`: sirve a Asedio, Frontera, Nethergate, MOBA, Capture Points y ARAM. Cada modo sobrescribe:

  | Método | Para qué |
  |---|---|
  | `_mode_title` | Título en la cinta |
  | `_mode_objective` | Texto del panel de objetivo |
  | `_banner_title` / `_banner_actor` | Estandartes de arriba |
  | `_center_gems` | Gemas entre estandartes (runas, puntos) |
  | `_titan_bars` | Carga del titán |
  | `_allies` / `_team_counts` | Lista de aliados, bajas y muertes |
  | `_player_level` / `_player_xp_fraction` / `_player_score` | Bloque del jugador |
  | `_extra_lines` | Líneas extra del panel |
  | `_playing` / `_elapsed` | Estado de la partida y reloj |

- **Proving Grounds** usa `game/scripts/pg_hud.gd`, que hereda del base y añade el aviso de bolsa llena, el punto de mejora y el botón `upgrade`, que sigue existiendo porque lo usa la prueba.

## Decisiones provisionales

- La cinta muestra el modo en lugar de los menús «Help / Options / Score», que no existen en el proyecto.
- En Proving Grounds, la barra amarilla es la bolsa de oro.
- Las ranuras D y F solo aparecen con el esquema original. Desde el PR #20 llevan Blink y Rejuvenate (ver [Hechizos](Hechizos.md)).

## Pruebas

`game/tests/test_control_scheme.gd`, con 11 comprobaciones. Necesita ventana.

## Anuncios de partida (PR #67)

En el video B (2:00), al tomar un punto de captura cruza la pantalla, bajo los estandartes, una banda verde con «We have taken a capture point». Al invocar al titán sale otra con «Summoned a Nether Titan». Ahora `siege_hud.announce(texto, aliado)` dibuja esa banda:

- ocupa todo el ancho y se desvanece hacia los lados;
- lleva el texto centrado en la fuente del HUD y dura 3,5 s de partida, con fundidos.

Nethergate la usa al tomar un punto («Hemos tomado un punto de captura») y al invocar al titán («Hemos invocado un Titán del Nether»).

| Dato | Estado |
|---|---|
| Banda verde y texto aliado | **Verificado** (video B) |
| Texto y color rojo de los anuncios del rival | **Provisional** |
| Duración de 3,5 s | **Provisional** |

**Prueba:** `test_anuncios` (5 comprobaciones).

## Emblema de fin de partida (PR #69)

En el video A (11:10), al ganar aparece un gran emblema: placa azul con borde dorado y «Victory!», cresta con una gema, cuernos curvos y dos abanicos de cuchillas doradas. Ahora `hud_kit.outcome_emblem()` lo dibuja en vectores:

- placa de doce lados con degradado;
- borde dorado doble;
- cresta y gemas en rombo;
- cuatro cuchillas curvas por lado;
- cuernos;
- halo oscuro detrás.

En derrota, la placa es granate y el metal, bronce oscuro. Lo usan Proving Grounds (en su HUD) y Frontera y Nethergate (`outcome_emblem.gd`, un Label que conserva «VICTORIA»/«DERROTA» para la lógica y las pruebas).

| Dato | Estado |
|---|---|
| Forma y colores de la victoria | **Verificado** a ojo (video A) |
| Aspecto de la derrota | **Provisional**: no hay derrota en las fuentes |

**Prueba:** `test_emblema` (5 comprobaciones).

## HUD y controles como la captura del original (PR #75)

Rama `feat/controles-hud-v2`, sobre `feat/marcadores-atlas` (PR #74). El usuario pasó dos capturas del HUD original (no se suben: el repo es público) y lo describió.

**Barra inferior** (`siege_hud._draw_action_bar`, `_action_slots`): orbe de vida · **Q** ataque principal · **W** ataque secundario · **retrato del dragón** (sin tecla; recibe la mejora 3) · **E** y **R** habilidades del arma · **D** cura · **F** portal a la base · orbe de maná. Cada casilla muestra su recarga. Un marco de bronce agrupa las casillas, con más separación alrededor del retrato y antes de los hechizos. Bajo cada casilla mejorada se ven gemas con su rango. `slot_rects` guarda lo dibujado.

**Árbol de mejoras** (`upgrade_panel.gd`): un medallón dorado con los puntos disponibles se abre en cinco botones «+» numerados 1 a 5, uno sobre Q, W, retrato, E y R. El HUD los coloca con `place()`. Las teclas 1 a 5 hacen lo mismo. Los efectos están en `ability_upgrades.gd`:

| Tecla | Casilla | Efecto (provisional) |
|---|---|---|
| 1 | Q | `claws`: +4 de daño del aliento |
| 2 | W | `power`: +8 de daño del tiro potente |
| 3 | Retrato | `scales`: +20 de vida máxima |
| 4 | E | `weapon_e`: +6 de daño del pulso o +3 de daño por segundo del aura |
| 5 | R | `weapon_r`: +8 de daño del estallido |

Los bots siguen gastando en `claws` y `scales`. En Capture Points, con puntos las teclas 1 a 5 mejoran; sin puntos siguen llevando a los portales desde la base.

**Bloque izquierdo** (`_draw_player_block`): escudo de nivel y, a su derecha, la **barra de oro con tope** (`_player_gold()`, cifra «actual/tope» y moneda) y debajo la **barra de experiencia**. El maná ya está en el orbe. El tope existe en el original: cada dragón tiene «Gold Capacity» (1000 en el grado 0, hasta 1600 en el 3, según sus páginas de la wiki). Aquí es de 100 en el MOBA y en Capture Points (`GOLD_CAP`), porque la economía del proyecto va a una décima parte, y de 25 en Proving Grounds (`LIMIT`). Cifras provisionales.

**Equipo** (`_draw_top_left`): cada aliado lleva el retrato de su dragón (`KIT.dragon_portrait`, color por dragón) y el icono de su arma (`KIT.weapon_icon`: ascua, martillo o guitarra). Los bots tienen `equipment_id` solo decorativo.

**Controles** (verificados en la wiki «Getting Started»): Q o clic izquierdo, ataque principal; W, secundario; E y R, habilidades del arma; D y F, hechizos; 1 a 5, mejoras. La **R** es una habilidad nueva del arma (`WeaponR`, estallido de 5 m y 35 de daño, 9 s de recarga, 30 de maná; provisional). Al terminar la partida, la R vuelve a reiniciar. En la Arena de vuelo del prototipo (T02 a T05) la R sigue reiniciando en cualquier momento, como pide su especificación (`r_restarts`).

**Hechizos por defecto:** D = Rejuvenate y F = **Recall** (nuevo; ver [Hechizos](Hechizos.md)). Mientras se canaliza, sobre la barra aparece «Portal a la base».

**Pruebas:** nueva `test_hud_original` (14 comprobaciones). Las pruebas que mueven con WASD fijan el esquema mixto al empezar.

## Maná con las proporciones del original (PR #84)

- **Datos verificados en la wiki:** 1000 de maná máximo y 20/s de regeneración. Los alientos gastan unos 2 por tick de 0,1 s, es decir, unos 20/s.
- **Aquí el máximo es 100**, así que se conservan las proporciones (`dragon_controller.gd`):
  - `MANA_REGEN` = 2/s;
  - `BREATH_MANA_PER_SECOND` = 2/s: cada disparo del aliento cuesta 2 × su recarga.
- **Efecto:** disparar sin parar no agota el maná, pero W (20), E (25) y R (30) sí lo gastan.
- Solo en los modos con maná: Proving Grounds, MOBA y Halvalas. La regeneración propia de Proving Grounds (3/s) se sustituye por la del dragón.
- **Prueba:** `test_mana`, con 6 comprobaciones.
- **Maná por nivel (PR #87):**
  - En el original, el maná máximo sube 50 por nivel sobre 1000 (wiki). Aquí sube 5 por nivel sobre 100 (`max_mana`, `grow_mana()`), y se rellena lo añadido.
  - Pasa en los cuatro modos con niveles.
  - El orbe del HUD, las pociones, el tesoro y la reaparición usan el máximo actual en lugar de 100.
  - `test_mana` pasa a 8 comprobaciones.

## Regeneración de vida (PR #92)

- **Dato de la wiki (verificado):** 24/s de regeneración con 1200 a 1600 de vida en el grado 0.
- **Aquí** se conserva la proporción con la vida base del perfil: el 2 % por segundo (`HEALTH_REGEN_FRACTION`); para Cobre, con 100 de vida, son 2/s. La vida que suma el nivel no acelera la regeneración.
- Solo en los modos con maná (Proving Grounds, MOBA y Halvalas), igual que la regeneración de maná.
- **Prueba:** `test_mana` pasa a 10 comprobaciones.

## Clic para mover (PR #96)

- **Dato verificado** (noticia de Steam de 2014): el original añadió un esquema con clic para mover y objetivo automático, y dejó el anterior como «legacy». Q, W, E, R, D, F y 1 a 5 no cambiaron.
- **Tercer esquema, `clic`** (`DragonRoster.uses_click_to_move()`). `uses_original_controls()` también vale para él, así que usa las mismas teclas y hechizos.
  - Un clic derecho fija un destino en el plano de vuelo (`cursor_point()`) y el dragón vuela hasta él; se para a 0,4 m.
  - Mantener el clic derecho o Shift sigue al cursor; Espacio retrocede y cancela el destino.
  - El aliento apunta solo al enemigo vivo más cercano dentro de su alcance (`auto_target()`) y gira al dragón hacia él.
- **Atlas:** el botón pasa por Original → Clic para mover → WASD.
- **Pruebas:** nueva `test_clic_para_mover` (6 comprobaciones); `test_control_scheme` pasa a 16.

## Estallido de la R (PR #90)

- El estallido de la R ya no es igual que el pulso cian de la E: su anillo es dorado y emisivo, con doce púas de luz.
- `pulse_ability.tint` y `pulse_effect._add_spikes()`. El pulso de la E no cambia.
- **Prueba:** `test_hud_original` pasa a 16 comprobaciones.

## Nivel de los aliados (PR #88)

- Cada retrato de la lista del equipo lleva en la esquina una placa roja con el nivel del aliado.
- `siege_hud._ally_level()` lo toma de `level_of()` del modo; Capture Points lo sobrescribe con su diccionario `level`.
- **README:** nueva sección «Novedades de diciembre de 2026».
- **Prueba:** `test_hud_original` pasa a 15 comprobaciones.

## Retratos con el modelo 3D (PR #78)

- **Antes:** el retrato de la barra y de la lista del equipo era una cabeza vectorial plana.
- **Ahora** es la cabeza real de cada dragón (Cobre, Jade y Sentinela), vista de tres cuartos sobre el fondo del color del dragón, como el pequeño logotipo de la captura del original.
- `game/scripts/dragon_portraits.gd`:
  - renderiza cada cabeza una vez en un `SubViewport` propio (128 px, fondo transparente, mundo propio, dos luces);
  - la copia a una `ImageTexture` y libera el viewport;
  - sin GPU (pruebas sin ventana) devuelve null y el HUD vuelve al dibujo vectorial.
- `KIT.dragon_portrait()` acepta la textura.
- **Prueba:** `test_retratos_window`, con 8 comprobaciones.


## HUD del original en Santuario y Mire Bog (PR #106)

Los dos modos de uno contra uno que heredan de `arena.gd` mostraban el panel de texto del prototipo («Jugador: 70 / 100 · Q: LISTA…»). Ahora usan el HUD de los demás modos, con `scripts/duel_hud.gd`, que hereda de `siege_hud.gd`:

- **Estandartes** con la vida del jugador y del rival («Sentinela» o «Guardián») y el reloj.
- **Arriba a la izquierda:** cinta con el modo y el retrato del dragón del jugador.
- **Panel de objetivo** con el texto del modo: balizas capturadas, o la tarea de la misión y las estrellas.
- **Barra de acciones:** Q, W, retrato, E, R, D y F, con nivel y experiencia.
- **Minimapa** con el jugador, el rival y los puntos de interés de cada modo (`_map_marks()`):
  - en Santuario, las balizas, doradas cuando están capturadas;
  - en Mire Bog, la aldea y el anciano.
- **Panel de texto:** se oculta. El panel de resultado (victoria o derrota) se sigue dibujando encima.
- **Arena de vuelo:** el prototipo T02–T05 conserva su panel de texto, porque sus pruebas lo comprueban.
- **Prueba:** `test_hud_duelo_window`, 17 comprobaciones.

Related: [Fidelidad Nethergate](Fidelidad%20Nethergate.md) · [Equipo por defecto](Equipo%20por%20defecto.md) · [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md)
