---
title: Fidelidad MOBA
date: 2026-12-09
tags: [fidelidad, moba, arte]
aliases: [El Pacto]
---
# Fidelidad MOBA

PR #8 · rama `feat/fidelidad-moba` · base `feat/jinete-toca-guitarra` (apilado sobre el #7).

## Fuente

No hay fotogramas de una partida MOBA del original. Proving Grounds es el tutorial del MOBA y comparte sus piezas (obelisco, santuario, torres elementales, jaula y tesoro), así que se reutilizó el kit de [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md). La distribución está verificada en la wiki; la escenografía concreta es provisional.

## Qué cambió

- `game/scripts/moba_landscape.gd`:
  - nubes, dos plazas de base, pasarelas por carril y medallones;
  - tesoros, fachadas y etiquetas en el suelo;
  - islas flotantes bajo los carriles;
  - base aliada de arenisca con agua; base rival de basalto con agua oscura y lava.
- `game/scripts/classic_moba.gd`:
  - aspectos `shrine` y `obelisk`;
  - rayos de enlace torre → estructura (`links`);
  - velos de energía (`_veil`);
  - cámara en perspectiva;
  - jaulas en x = ±45 (`CAGE_X`);
  - `_tower_skin()` → `elemental` y `_make_landscape()` → el escenario nuevo.
- `game/scenes/classic_moba.tscn`: aspectos de las jaulas y de las torres del carril central.

## Escudo de la jaula (PR #28)

Sigue la regla de la wiki: cada obelisco quita 25 de golpe y cada santuario desgasta 1,5 por segundo, sobre un escudo de 100 (cifras provisionales). El estandarte muestra el escudo mientras existe. Código en `classic_moba.gd` (`cage_shield`, `_on_structure_down`, `shrines_down`); prueba `test_moba_escudo`.

## Torres en otros modos (PR #38)

Asedio de la Caldera y Frontera de Ceniza usan ya la torre de obsidiana con cristal del color del equipo (`skin = "elemental"`), en lugar del cono con esfera del prototipo.

## Bases modeladas (PR #46)

Las bases del MOBA y de Capture Points usan los modelos de `tools/art/build_base_pg.py`:

- **Aliada:** fachada de arenisca y torres con cúpula verde nervada, como el tutorial.
- **Rival:** fachada de basalto con ventanas al rojo y torres de basalto con corona de púas, por el santuario enemigo «negro y rojo con púas» del video A.

## Pendiente

- Material de referencia de una partida MOBA real para afinar colores y escenografía.
- ~~Titán del Caos con modelo propio~~: usa `titan.glb` (ver [Titán con modelo propio](Tit%C3%A1n%20con%20modelo%20propio.md)).

## Islas de los carriles (PR #72)

Bajo cada carril, las islas usaban todavía esferas color arena, distintas de los peñascos oscuros y facetados del cielo (PR #60 y #62). Ahora las islas y las tres islas centrales usan `floating_rock()` con roca oscura cuarteada, y el 40 % lleva algo de musgo. La isla central baja de −3,6 a −3,9 m para que su cara abombada quede bajo el medallón (cara de arriba en −2,48; medallón en −2,35).

**Coste:** con llvmpipe, el MOBA da 266-269 ms frente a 262-269 ms antes. **Prueba:** `test_rocas_flotantes` exige al menos 60 peñascos en el MOBA.

## Santuario y obelisco modelados (PR #100)

- **Santuario** (`santuario.glb`, de `tools/art/build_santuario.py`): sigue el santuario «negro y rojo con púas» del video A. Es un modelo de Blender con:
  - zócalo heptagonal de obsidiana;
  - siete cuernos curvos y estriados que se cierran sobre el corazón como garras;
  - vetas al rojo por dentro de cada cuerno;
  - grieta en anillo, cuenco de piedra y aguja retorcida.
  - Va escalado ×1,25. El corazón brillante sigue siendo `main`, y las vetas usan el material que se apaga al caer.
- **Obelisco** (`build_obelisco_cristales.py`):
  - el haz pasa de nueve cilindros a nueve prismas hexagonales con punta tallada (`obelisco_cristales.glb`, que es `main`);
  - la escalera pasa de veinte cajas sueltas a una espiral continua de peldaños biselados con ménsulas y zanca (`obelisco_escalera.glb`).
- **Rendimiento del MOBA** (`tools/perf/medir_escena.gd`): las llamadas de dibujo bajan de 1262 a 1084 (−14 %) y las mallas de 1009 a 733. Las primitivas suben de 367 000 a 398 000 por el mayor detalle.
- **Prueba:** `test_obelisco` pasa a 10 comprobaciones.

## Torres elementales (PR #77)

Según la wiki («Getting Started», verificado), hay tres torres elementales:

- **Cannon:** proyectil recto de largo alcance.
- **Fireball:** bolas de fuego que persiguen.
- **Lightning:** ataca a varios enemigos a la vez dentro de su alcance.

Cada bando del MOBA tiene ahora una de cada tipo (`classic_moba._tower_element`):

| Carril | Tipo | Cómo ataca (cifras provisionales) |
|---|---|---|
| Centro | Fireball | Bola buscadora de 150 °/s, del color del equipo mezclado con fuego |
| Superior | Cannon | Proyectil recto 1,35 veces más grande; alcance 15 m, 2 m más que las otras |
| Inferior | Lightning | Rayos quebrados (núcleo blanco y halo aditivo) a los tres enemigos más cercanos dentro de 13 m, con el daño y la recarga del arma de la torre |

- **Código:** `siege_tower.gd` (`element`, `set_element()`, `reach()`, `_strike()` y `_bolt()`) y `frontier._tower_element()`. Frontera y Halvalas siguen con torres básicas.
- **Prueba:** `test_torres_elementales`, con 11 comprobaciones.
- **Emblemas (PR #81):**
  - Sobre cada torre gira un emblema con un núcleo luminoso del color de su elemento:
    - acero con aro y núcleo del equipo para el cañón;
    - naranja con brasas para el fuego;
    - diamante azul pálido con chispas para los rayos.
  - En el minimapa, cada torre lleva un punto de ese color con borde oscuro.
  - Dibujo propio.
  - La prueba comprueba los emblemas (12 comprobaciones).


## Núcleo modelado de La Caldera y la Frontera de Ceniza (PR #103)

El núcleo genérico (`siege_core.gd` sin `skin`), el que se defiende en La Caldera (2 contra 2) y en la Frontera de Ceniza (5 contra 5), era un cilindro de ocho lados, un prisma, cuatro cajas y un toro. Ahora son dos modelos de Blender, de `tools/art/build_nucleo.py`, ambos de diseño propio:

- **`nucleo_base.glb`** (1088 triángulos):
  - zócalo octogonal de cuatro gradas;
  - cuatro garras curvas de metal oscuro («Marco») que se abren desde las esquinas y se cierran sobre la gema;
  - dieciséis runas incrustadas en la grada alta («Runa»).
- **`nucleo_gema.glb`** (32 triángulos): gema tallada de ocho caras con cintura («Cristal»). Es `gem_node`, la pieza que se oculta y estalla.
- La gema y las runas comparten el material del color del equipo y se apagan cuando cae el núcleo. El escudo de cristal se conserva.
- **Prueba:** `test_nucleo`, 11 comprobaciones.
Related: [Alcances y proyectiles](Alcances%20y%20proyectiles.md) · [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) · [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md)
