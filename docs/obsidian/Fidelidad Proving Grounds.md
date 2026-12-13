---
title: Fidelidad Proving Grounds
date: 2026-12-08
tags: [fidelidad, proving-grounds, arte]
---
# Fidelidad Proving Grounds

PR #3 · rama `feat/fidelidad-proving-grounds` · commit `942876c` · base `main`.

## Qué cambió

- **Paisaje** (`game/scripts/proving_landscape.gd`, sustituye a `frontier_landscape` en `proving_grounds.tscn`):
  - plaza de adoquín con agua, losas y fachadas de arenisca;
  - mar de nubes debajo;
  - 34 rocas flotantes;
  - isla del santuario y meseta de lava;
  - nombres de zona tendidos en el suelo con la fuente Cinzel.
- **Kit de piezas** (`game/scripts/pg_props.gd`): pilares, medallones, tesoro, torres de cúpula, titanes (demonio y serafín), aspectos de estructura, rayos de enlace y entorno.
- **Shaders procedurales** (`game/assets/pg/`): adoquín, piedra, agua, nubes, roca con desplazamiento, lava con costra, cúpula, pozo de oro y energía aditiva.
- **Estructuras con aspecto** (`skin` en `siege_core.gd` y `siege_tower.gd`):
  - obelisco dorado y santuario de obsidiana con cúpula de energía;
  - jaulas de rayos con titán dentro;
  - torres elementales con rayo hacia el santuario, que se apaga al caer.

  Con `skin` vacío, los demás modos no cambian.
- **Cámara en perspectiva** (FOV 40); la rueda cambia el FOV entre 30 y 56.
- **Referencia del original:** `docs/referencia/REFERENCIA_ORIGINAL.md`, con fuentes, reglas, colores medidos por zona, distribución del HUD y diferencias.

## Cómo verlo

Atlas → Proving Grounds. Las comparaciones con el original son privadas y no están en el repo.

## Pendiente

- Texturas pintadas a mano.
- Titanes con modelo propio (hoy son primitivas).

Fallos encontrados: ver [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md).

## Arena de vuelo y Santuario (PR #33)

Estos dos modos son del prototipo (no existen en el original), pero usaban un suelo gris con cuadrícula y ruinas de cajas. Ahora comparten el kit del tutorial: plaza de adoquín de 24 m sobre una isla de roca, pretil almenado con aberturas, pilares rotos en las esquinas, medallón central, mar de nubes e islotes (`arena_presentation.gd`). El límite jugable (±10 m) se marca con una franja dorada. Las balizas del Santuario son runas talladas que se iluminan al capturar y encienden un haz. El panel de estado del prototipo usa la paleta del HUD. Sin colisiones nuevas. Para no encarecer las pruebas de ventana, el suelo usa el adoquín horneado en textura (`pg_props.cobble_baked`, generado por `tools/art/hornear_adoquin.py`), el medallón es un anillo de sillares y no hay resplandor ni mar de nubes: 67 ms por fotograma con renderizado por software, frente a 48 de la arena antigua. Prueba `test_arena_isla` (10 comprobaciones).

## Mire Bog (PR #34)

Misión del prototipo (no existe en el original). Ahora es un claro de barro y musgo (textura horneada) en medio de agua quieta, con charcas y juncos. Alrededor hay un corro de árboles retorcidos con raíces en zanco y musgo colgante, y en la esquina de la aldea, una choza sobre pilotes. El anciano de Morth tiene modelo propio (capucha, barba, cayado con farol) y mira hacia el dragón al seguirlo. Modelos de `tools/art/build_pantano.py`; sin colisiones nuevas. Coste con renderizado por software: 71 ms por fotograma, frente a 44 antes (ninguna prueba de ventana usa esta escena). Prueba `test_mire_bog` (9 comprobaciones).

## Base aliada modelada (PR #40)

La base usa dos modelos de Blender (`tools/art/build_base_pg.py`), hechos a partir de la descripción del video A: una fachada de arenisca de 22 × 5 m con ventanas de arco, alféizares, contrafuertes y almenas, y una torre con tambor de pilastras y ventanas de arco, coronada por una cúpula verde de 12 nervios con linterna y aguja dorada. Las cuatro torres (dos de 3,6 m y dos de 2,4 m de radio) se escalan del mismo modelo.

## Columnas de humo (PR #42)

Tres columnas de humo blanco suben del mar de nubes junto al borde de la plaza, como en el video A (6:40). Son emisores `CPUParticles3D` con bocanadas radiales, sin sombra, que suben como mucho 13,5 m y no llegan al plano de vuelo. Prueba `test_humo`.

## Obelisco con espiral (PR #43)

La roca alta del obelisco es ahora el pilar modelado de Nethergate (`rock_pillar`), con roca arenosa casi sin relieve, y la rodea una espiral de 20 peldaños de piedra que baja desde la corona, como en el video A (7:25). El racimo de cristales dorados no cambia.

## Costra de la base enemiga (PR #44)

La lava de la base enemiga usa el modo `plates` de `lava.gdshader`: placas de costra negra (`#1f1413`) con tonos algo distintos por celda, y la lava al rojo (emisión ×2,2) solo en las grietas. Así coincide con el video A (10:25). La Caldera conserva el modo anterior (lava con red de costra).

## Tesoro modelado (PR #54)

En el video A (5:05-5:20), el tesoro es un estanque de oro dentro de un borde de bloques pardos. Cuatro colmillos de cristal cian lanzan haces de luz hacia fuera y hay monedas desparramadas por el empedrado. Ahora `pg_props.hoard()` usa `tesoro.glb` (`tools/art/build_tesoro.py`):

- zócalo octogonal y 16 bloques biselados;
- cuatro colmillos curvos que se abren hacia fuera;
- unas 310 monedas, en cuatro montones y sueltas.

Los haces nacen en la punta de cada colmillo y se inclinan hacia fuera. El modelo no proyecta sombra. Sirve a Proving Grounds, al MOBA (6 tesoros) y a Halvalas (al 60 %).

**Coste:** con llvmpipe, Proving Grounds da 231 ms (antes 232) y el MOBA, 272-283 ms (antes 277-280). **Prueba:** `test_tesoro` (6 comprobaciones).

## Medallones de adoquín y agua con ondas (PR #55)

En el video A (5:20), los medallones de la plaza son discos algo abombados de adoquín menudo y gris, colocado en anillos. El agua de los canales es azul media, con muchas ondas pequeñas de cresta clara.

- **`cobble.gdshader`** gana `setts`: adoquín de cantos redondeados, con hileras desfasadas y un número entero de piezas por anillo, sin costura. También gana `dome`, un abombado simulado: la normal se abre hacia el borde y el borde se oscurece. `P.medallion()` lo usa en gris (`#6d6b66`-`#b9b6ad`) con 7 piezas por metro. Las calles y la arena conservan su adoquín (`setts` = 0 por defecto).
- **`water.gdshader`:**
  - paleta azul media por defecto;
  - parámetro `ripples` (1 por defecto): líneas claras donde se cruzan dos campos de ruido en movimiento.
  Afecta a Proving Grounds, a los lados aliados del MOBA y de Capture Points y, con sus propios colores, a Nethergate y a los lados rivales.

**Coste:** con llvmpipe, Proving Grounds da 224-249 ms (antes 227-232) y el MOBA, 291-337 ms (antes 275-298); la diferencia está dentro del ruido de la medición. **Prueba:** `test_adoquin_medallones` (7 comprobaciones).

## Jaula del titán modelada (PR #56)

En el video A (6:15), el titán aliado está encerrado entre grandes barrotes curvos, como cuernos o costillas, con rayos azules que chisporrotean. Ahora los aspectos `cage_demon` y `cage_seraph` usan `jaula.glb` (`tools/art/build_jaula.py`):

- zócalo con moldura y ocho dados;
- ocho barrotes estriados que suben y se cierran hacia dentro, con la punta ladeada como una garra;
- doce arcos quebrados de rayo, con la UV a lo largo del arco para que parpadeen.

Los barrotes son pardo rojizos en la jaula aliada y casi negros en la rival. Siguen el disco azul, la luz y el titán dentro. Sirve a Proving Grounds, al MOBA, a Capture Points y a ARAM.

**Coste:** con llvmpipe, Proving Grounds da 240-269 ms frente a 268-274 ms antes, sin empeorar. **Prueba:** `test_jaula` (12 comprobaciones).

## Peñascos flotantes facetados (PR #60)

En el video A (8:30), los peñascos que flotan entre las nubes son rocas oscuras y angulosas, casi planas arriba y afiladas abajo. Los nuestros eran esferas deformadas de color arena. Ahora `pg_props.floating_rock()` usa tres modelos de `tools/art/build_rocas_flotantes.py`:

- cara superior irregular y algo abombada;
- cuerpo en anillos que se estrechan hasta una punta descentrada;
- en dos variantes, una segunda punta más corta.

Usan roca gris oscura sin relieve (`lump` 0), porque las caras son planas y el relieve las separaría. Sirven a Proving Grounds (34), al MOBA (40) y a Capture Points.

**Coste:** con llvmpipe, Proving Grounds da 246 ms (antes 241) y el MOBA, 266 ms (antes 270). **Prueba:** `test_rocas_flotantes` (9 comprobaciones).

## Gárgolas del borde de la plaza (PR #61)

En el video A (6:40), del acantilado de la plaza salen cabezas de dragón de piedra oscura que echan un chorro de bruma blanca hacia el vacío. Ahora hay cuatro (`_gargoyles()` en `proving_landscape.gd`), en z = ±12,5 y ±21, lejos de la ruta. Usan el modelo `gargola.glb` (`tools/art/build_gargola.py`): ménsula, cuello, cráneo con cejas y cuernos, dientes y mandíbula abierta, facetado como piedra tallada.

Cada gárgola echa un chorro de 70 partículas que sale de la boca y cae con gravedad, se ensancha y se desvanece. No proyecta sombra y queda por debajo del plano de vuelo. Las columnas de humo del PR #42 siguen.

**Coste:** con llvmpipe, Proving Grounds da 224-226 ms frente a 216-222 ms antes. **Prueba:** `test_gargolas` (18 comprobaciones).

## Obelisco con losas y roca cuarteada (PR #62)

En el video A (7:25), los cristales amarillos del obelisco están encerrados por grandes losas de piedra oscura que se abren como pétalos. La roca de los peñascos está cuarteada en polígonos.

- **Losas:** `obelisco_losas.glb` (`tools/art/build_obelisco.py`), seis losas facetadas de canto mellado sobre un anillo. Sustituyen al aro de roca inclinado.
- **Grietas:** `rock.gdshader` gana `cracks`, con líneas oscuras de Voronoi más marcadas en las caras de arriba y algo de variación por celda. `rock_material()` lo acepta como sexto argumento (0 por defecto, sin cambiar las demás rocas). Lo usan los peñascos de Proving Grounds, el MOBA y Capture Points, la base y la columna del obelisco y, más suave, sus losas.

**Coste:** con llvmpipe, Proving Grounds da 237 ms (antes 231) y el MOBA, 278 ms (antes 280). **Prueba:** `test_obelisco` (6 comprobaciones).

## Río de lava y explanadas de basalto (PR #63)

En el video A (10:25), la lava de la base enemiga corre como un río, con placas de costra, entre explanadas de losas oscuras. Antes toda la meseta era lava. Ahora:

- el río (`RioLava`) mide 18 m de ancho (`LAVA_RIVER` = 9) y conserva las placas de costra del PR #44;
- a cada lado hay una explanada de losas oscuras sueltas (`ExplanadaBasalto0/1`), con el adoquín `setts` + `gaps` del PR #57 en tonos de basalto;
- piedras de basalto marcan las orillas;
- las losas sueltas dentro del río quedan en su cauce.

La jaula enemiga sigue sobre el río.

**Coste:** con llvmpipe, Proving Grounds da 234-237 ms frente a 225-226 ms antes. **Prueba:** `test_rio_lava` (7 comprobaciones).

Related: [Fidelidad Nethergate](Fidelidad%20Nethergate.md) · [Controles y HUD original](Controles%20y%20HUD%20original.md) · [Bitácora de validación](Bit%C3%A1cora%20de%20validaci%C3%B3n.md)
