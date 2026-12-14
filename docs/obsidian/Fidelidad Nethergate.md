---
title: Fidelidad Nethergate
date: 2026-12-08
tags: [fidelidad, nethergate, arte]
---
# Fidelidad Nethergate

PR #4 · rama `feat/fidelidad-nethergate` · commit `d2f5db5` · base `feat/fidelidad-proving-grounds` (apilado sobre el #3).

## Qué cambió

- **Cañón** (`game/scripts/nether_landscape.gd`, reescrito con la misma interfaz: `points`, `lintels`, `show_rune`, `signs`): agua oscura a −24 m, bruma, paredes de 32 pilares con musgo y pilares sueltos lejos de las runas.
- **Pedestales:** pilar, tambor de piedra y disco de nudos tallados (`game/assets/pg/rune_disc.gdshader`). Brilla en verde en neutral (`#5f9c45`), y en azul o rojo al capturarse.
- **Mesetas de base** en x = ±41: losas, anillo de rocas, cristales azules, portal dorado (`portal.gdshader`), brasero y el dintel que cae al romperse la puerta.
- **Keep Gate:** muro de bloques redondeados con puerta, postes y runa (`skin = "keep_gate"` en `nethergate.tscn`).
- **Torres de cristal** en los carriles: `skin = "crystal"` mediante el método `_tower_skin()` de `frontier.gd`, que Nethergate sobrescribe. Frontera no cambia.
- **Cámara en perspectiva** (FOV 40).
- **Arreglo compartido:** `pg_props.apply_environment()` reutiliza el `WorldEnvironment` de `arena.tscn`. Ver [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md).

## Pendiente

- Agua con reflejos.
- ~~Titán del Nether con modelo propio~~: usa `titan.glb` (ver [Titán con modelo propio](Tit%C3%A1n%20con%20modelo%20propio.md)).

## Pilares de roca modelados (PR #39)

Las paredes del cañón, los pilares sueltos, la meseta y los pilares de los pedestales usan tres modelos de Blender (`tools/art/build_pilares.py`, `pg_props.rock_pillar()`). Tienen contorno irregular, cornisas horizontales y ensanche hacia el fondo. El sombreado de roca del kit pone el musgo en las cornisas, como las paredes con musgo del video B. Bajo la meseta y los pedestales va una roca casi sin relieve, para que no asome por el empedrado.

## Muros con runas (PR #45)

En el arco trasero de cada meseta (lejos de la boca hacia el centro) hay 7 tramos de muro de sillares oscuros, de 1,4 m de alto, con un glifo del color del equipo en la cara interior: un hexágono con una barra vertical. Así se recrean los «muros con runas» del interior de la base del video B. Quedan por debajo del plano de vuelo.

## Follaje (PR #51)

En el video B, una mata de hojas cubre un costado de cada pedestal y cae por la cara del pilar, y hay copas de árbol de un verde lima sobre las paredes del cañón. Ahora:

- **Modelos** (`tools/art/build_follaje.py`):
  - `mata_colgante`: tapiz sobre el borde que cae 3 m por la cara;
  - `copa_arbol`: copa de unos 5 m con tronco y cuatro ramas;
  - `mata_redonda`: mata baja.
  Son racimos de bolas de hojas con relieve, con tarjetas de hojas que rompen el contorno.
- **Sombreado** (`follaje.gdshader`, `follaje_hojas.gdshader`, `scripts/foliage.gd`):
  - hojas en proyección triplanar, sin costuras;
  - el color de vértice oscurece los huecos y las caras de abajo;
  - las puntas se mecen con el viento.
- **Colocación:**
  - dos matas colgantes y una redonda por pedestal, del lado de la cámara;
  - una copa en una de cada tres columnas de las paredes del cañón;
  - matas en la mitad de los pilares sueltos.
  Dentro del mapa nada pasa de 1,3 m, por debajo del vuelo.

**Coste:** con llvmpipe, `medir_escena` da 291-298 ms frente a 286-294 ms sin follaje. **Prueba:** `test_follaje` (5 comprobaciones).

## Agua y bruma (PR #52)

En el video B (0:35, 1:10), el agua del fondo es gris azulada, con muchos destellos pequeños, y la bruma aclara la profundidad del cañón.

- **Agua:** `water.gdshader` gana el parámetro `glints`. Pone dos capas de celdas; en la mitad se enciende un destello alargado que late y brilla más sobre las crestas. Sale como emisión, así que el resplandor lo hace brillar. En Nethergate vale 2,2 y en los demás mapas sigue apagado (0).
- **Colores del agua:** de `#161b1e`/`#2c353a` a `#1f272a`/`#3b474b`.
- **Bruma:** de altura, gris azulada (0,15-0,19), desde −7 m.

**Coste:** con llvmpipe, `medir_escena` da 290-332 ms (mediana 302), frente a 291-298 ms antes. **Prueba:** `test_agua_nethergate` (5 comprobaciones).

## Pedestales con medallones (PR #53)

En el video B (0:35), el disco de cada pedestal es de piedra oscura, con cuatro medallones de nudos que brillan en verde, gemas entre ellos y un aro de tachones alrededor.

- **Disco:** `rune_disc.gdshader` gana `style = 1`:
  - cuatro medallones (aro, nudo de cuatro lazos y punto) y uno pequeño en el centro;
  - cuatro gemas en el anillo exterior;
  - juntas de losa en el borde.
  La emisión es moderada (`glow` 0,9, mínimo 0,4), así que el color del equipo no se satura a blanco. Capture Points, el faro y la vitrina siguen con el estilo 0.
- **Aro:** `aro_pedestal.glb` (`tools/art/build_aro_pedestal.py`), con 24 tachones abombados y moldura, en piedra tallada.

**Coste:** con llvmpipe, `medir_escena` da 289-292 ms, sin cambio apreciable. **Prueba:** `test_pedestales` (4 comprobaciones).

## Mesetas: losas sueltas y portal en llamas (PR #57)

En el video B (3:20), el suelo de cada base es tierra oscura con losas grises sueltas, y el portal es un vórtice dorado grande rodeado de llamas.

- **Suelo:** `cobble.gdshader` gana `gaps`. Falta la fracción indicada de losas y se ve la tierra con algo de variación; cada losa va algo girada, desplazada y con su propio tamaño. Las mesetas usan `setts` 1, `gaps` 0,32 y 0,7 losas por metro, en grises oscuros.
- **Portal:** `P.portal()` gana `flames`, con 90 partículas en un anillo alrededor del aro. Cada partícula es una lengua de fuego dibujada por código, que sube y se apaga de amarillo a rojo. En Nethergate el portal mide 5,2 m (antes 4); en los demás mapas no cambia.

**Coste:** con llvmpipe, `medir_escena` da 282-292 ms frente a 292-297 ms antes. **Prueba:** `test_meseta_nethergate` (4 comprobaciones).

## Keep Gate modelada (PR #58)

En el video B (2:20 y 6:25), la Keep Gate es un muro de grandes bloques de piedra gris, angulosos y de caras planas, con pilares a los lados de una puerta de tablones con herrajes. Ahora `pg_props.keep_gate()` usa dos modelos de `tools/art/build_keep_gate.py`:

- `keep_muro.glb`: tres hileras de bloques facetados (vértices movidos al azar y bisel corto), con hueco para la puerta en las dos de abajo, y dos pilares que se afinan hacia arriba;
- `keep_puerta.glb`: siete tablones con punta, dos bandas y clavos de hierro.

La puerta y la runa del equipo forman la pieza principal: al caer la Keep Gate se ocultan y queda el hueco por el que sale el titán. El dintel que cae usa la misma roca gris. `override_materials()` reparte los materiales por nombre.

**Coste:** con llvmpipe, `medir_escena` da 276-294 ms frente a 281-291 ms antes, con 61 llamadas de dibujo menos. **Prueba:** `test_keep_gate` (7 comprobaciones).

## Campos de cristales (PR #59)

En el video B (2:50), junto a cada base hay un macizo de cientos de púas de cristal azul claro que salen en abanico de un montículo, alrededor de una roca oscura. Ahora `pg_props.crystal_field()` coloca `campo_cristales.glb` (`tools/art/build_cristales.py`):

- unas 230 púas hexagonales, más largas en el centro y tumbadas hacia fuera en el borde;
- una roca facetada en medio.

`cristal.gdshader` pone azul en la base y casi blanco en la punta, según el color de vértice, con brillo de contorno. Cada campo lleva una luz azul suave y no proyecta sombra. Hay dos por meseta, al 85 %, en lugar de los racimos de 9 púas (`crystal_patch()`, retirada).

**Coste:** con llvmpipe, `medir_escena` da 278-279 ms frente a 275-278 ms antes, con 43 llamadas de dibujo menos. **Prueba:** `test_cristales` (4 comprobaciones).

## Tesoro y copas doradas en las bases (PR #64)

En el video B (0:05), la base del jugador tiene un tesoro (estanque de oro con colmillos y haces) y árboles de copa dorada alrededor. Ahora cada meseta lleva:

- el tesoro del PR #54, al 70 %, delante de la Keep Gate en (±34,5; ∓6). Es solo decorado: no tiene efecto de juego, porque las fuentes no dicen que lo tenga;
- tres copas doradas (`GOLDEN_TINT`) por fuera del arco trasero, colgando sobre el cañón, fuera del área de juego.

`test_follaje` ahora mira el área de juego real (\|x\| < 47, \|z\| < 26). **Prueba:** `test_meseta_nethergate` comprueba también los dos tesoros (5 comprobaciones).

## Torres de dado y cristal (PR #65)

En el video B (0:05), las torres de la base son un dado de piedra oscura con gemas del color del equipo en las esquinas y, encima, un cristal oscuro tallado en rombo. Ahora `pg_props.crystal_tower()` usa dos modelos de `tools/art/build_torre_nether.py`:

- `torre_nether_base.glb`: dado biselado con zócalo, marco elevado y cuatro gemas;
- `torre_nether_cristal.glb`: rombo de ocho caras sobre un vástago.

El cristal (`CristalTorre`) es la pieza que se oculta al caer la torre. La roca de apoyo sobre el cañón sigue.

**Nota:** `frontier.gd` cambia el color de la torre aliada después de construir su aspecto, así que sus gemas conservan el color de la escena: (0,30; 0,83; 1) frente a (0,32; 0,80; 1). La diferencia es imperceptible y ya pasaba con los cristales anteriores.

**Prueba:** `test_torre_nether` (5 comprobaciones).

## Mantos de follaje en las paredes (PR #66)

En el video B (4:30), la parte de arriba de las paredes del cañón está cubierta por grandes masas de hojas verde lima, no solo por copas sueltas. Ahora, en una de cada tres columnas de las paredes (las que no llevan copa) hay:

- un manto de tres matas redondas grandes (×1,6-2,3);
- una mata colgante (×1,3-1,7) que cae hacia el cañón.

Todo va con el tinte lima de las copas. Quedan fuera del área de juego (\|z\| ≥ 26), así que no tapan el vuelo.

**Coste:** con llvmpipe, `medir_escena` da 306-320 ms frente a 294-323 ms antes; unas 32.000 primitivas más. **Prueba:** `test_follaje` cuenta también los mantos (6 comprobaciones).

Related: [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md) · [Controles y HUD original](Controles%20y%20HUD%20original.md)
