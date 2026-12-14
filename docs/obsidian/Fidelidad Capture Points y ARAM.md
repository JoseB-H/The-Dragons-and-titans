---
title: Fidelidad Capture Points y ARAM
date: 2026-12-09
tags: [fidelidad, capture-points, aram, arte]
aliases: [Cinco bastiones, Halvalas]
---
# Fidelidad Capture Points y ARAM

PR #9 · rama `feat/fidelidad-capture-aram` · base `feat/fidelidad-moba` (apilado sobre el #8).

## Fuente

No hay imágenes del original de estos mapas, solo reglas verificadas en la wiki:
- **Capture Points:** 5 puntos neutrales, 4 torretas por punto capturado y 5 teletransportadores por base.
- **ARAM:** un solo carril por las calles de Halvalas, con ballestas.

Toda la escenografía es **provisional** y reutiliza el kit de [Fidelidad Proving Grounds](Fidelidad%20Proving%20Grounds.md).

## Capture Points

- `game/scripts/capture_landscape.gd`: islas-bastión con muralla almenada y runa de captura; bases con canal, jaula y teletransportadores. Mantiene la interfaz del paisaje de Nethergate (`points`, `signs`, `show_rune`).
- `game/scripts/capture_points.gd`:
  - las torretas de punto usan `skin = "turret"`;
  - los teletransportadores llevan tambor de piedra y brillan cuando el punto es aliado;
  - cámara en perspectiva.
- `game/scripts/siege_tower.gd`: nuevo aspecto `turret` (`pg_props.turret_drum`).

## Bastiones sobre peñascos (PR #73)

Cada bastión flotaba sobre dos esferas color arena. Ahora se apoya en un solo peñasco grande, oscuro, facetado y cuarteado (`floating_rock()`, como los del PR #60), cuya punta cuelga bajo la isla. Está en `TOP − 3,0` para que la cara abombada quede bajo la plaza de adoquín. Así los cinco puntos tienen el aspecto de los pedestales sobre roca del video B, sin copiar su forma.

## Halvalas (ARAM)

- `game/scripts/halvalas_landscape.gd`, reescrito:
  - calle empedrada con faroles y plazoletas;
  - fachadas altas del lado lejano y construcciones bajas del lado de la cámara;
  - puertas con arco y ballestas en el eje del disparo (x = ±45).
- `game/scripts/aram.gd` y `aram.tscn`: torres `elemental`, jaulas y cámara en perspectiva.

## Tesoro de Halvalas (PR #27)

Cumple la regla de la wiki: en ARAM el tesoro solo limpia estados negativos. Quita el aturdimiento a su equipo y no cura. Está en x = ±35, reducido al 60 % para no encimarse con la jaula.

## Saeta de la balista (PR #29)

La saeta era un prisma plano. Ahora tiene astil de madera, punta de hierro, tres plumas y una estela del color del equipo (`pg_props.ballista_bolt`). Al disparar, la ballesta de Halvalas retrocede, la saeta cargada desaparece y vuelve 1,2 s después (`halvalas_landscape.fire_ballista`). Suenan el disparo y cada impacto. El diseño es del proyecto: no hay imágenes de la balista original. Prueba `test_balista` (8 comprobaciones).

## Pociones de ARAM (PR #30)

Los esbirros sueltan pociones con forma de matraz: líquido verde (vida) o azul (maná), vidrio, cuello, corcho y una luz suave (`pg_props.potion_flask`). Flotan y giran para verse en el suelo. Se recogen a 1,8 m en horizontal, como antes. La forma es del proyecto. Prueba `test_pociones` (8 comprobaciones).

## Teletransportadores (PR #31)

Cada base tiene 5 portales (dato verificado). Antes eran tambores con un aro gris. Ahora cada uno tiene una runa tallada propia, un haz de energía que se enciende solo cuando el equipo controla ese punto y un número grande del 1 al 5. La etiqueta «Teleporters» ya no cruza la fila. Forma y color son del proyecto. Prueba `test_portales` (8 comprobaciones).

## Casas de Halvalas (PR #41)

El lado lejano de la calle usa tres casas modeladas en Blender (`tools/art/build_halvalas.py`):

- casa de planta de arenisca y piso de entramado volado;
- casa alta con piñón a la calle y balcón de madera;
- casa con torreón redondo de tejado cónico.

Todas tienen tejados de terracota y algunas ventanas encendidas. Cada cuarta parcela lleva detrás una torre con cúpula del kit. No hay imágenes de Halvalas en las fuentes: el diseño es propio.

## Tejados del lado cercano (PR #47)

El lado cercano de la calle usa dos casas bajas de Blender: una con tejado a cuatro aguas, hileras de teja y chimenea, y otra con tejado a dos aguas y buhardilla con la ventana encendida. Sus muros miden 1,4 m, para no tapar la cámara.

## Pendiente

- Material de referencia real para ambos mapas.
- ~~Santuarios de Halvalas~~: hechos en el PR #13 (`feat/santuarios-halvalas`). Torres → 2 santuarios → jaula, con la prueba `test_halvalas`.


## Ballesta modelada (PR #101)

- **Antes:** la ballesta de Halvalas era una caja, dos cilindros y un listón.
- **Ahora** es un modelo de Blender (`balista.glb`, de `tools/art/build_balista.py`), con zócalo octogonal, plataforma giratoria, montantes en A, culata con canal, arco recurvado, cuerda tensa y torno de dos ruedas. La saeta (`saeta.glb`) tiene astil, punta en hoja con collar y tres plumas del color del equipo.
- La saeta cargada (`Cargada`, que se oculta al disparar) y la que vuela usan el mismo modelo; solo la que vuela lleva estela (`pg_props.ballista_bolt(color, trail_on)`).
- **Prueba:** `test_balista` pasa a 9 comprobaciones.

## Frascos de poción modelados (PR #102)

- **Antes:** las pociones que sueltan los esbirros del ARAM eran una esfera, dos cilindros y una caja.
- **Ahora** son un modelo de Blender (`pocion.glb`, de `tools/art/build_pocion.py`): frasco redondo torneado con cuello y labio, líquido que brilla con su color (verde la de salud, azul la de maná), tapón de corcho y cordel atado con lazo.
- El vidrio es transparente, con reflejo de borde, y ya no modifica el material compartido de `solid()`.
- **Prueba:** `test_pociones` comprueba los cuatro materiales, que el líquido brille y que el vidrio sea transparente.

## Torretas modeladas (PR #104)

- Al ocupar un punto, aparecen cuatro torretas a su alrededor; las mismas torretas decoran las plazas de Proving Grounds (`pg_props.turret_drum`).
- **Antes** eran dos cilindros y un cilindro de metal bajo la cúpula de energía.
- **Ahora** son un modelo de Blender (`torreta.glb`, de `tools/art/build_torreta.py`, 4206 triángulos):
  - zócalo y tres hiladas de sillares biselados a matajunta;
  - cornisa con doce ménsulas y aro de la cúpula;
  - emisor con collarín, tres aletas y punta.
- La cúpula de energía sigue siendo de Godot (shader `ENERGY`, del color del equipo). La piedra usa el shader de piedra sin juntas pintadas, porque los sillares ya están modelados.
- **Prueba:** `test_torreta`, 13 comprobaciones.
Related: [Fidelidad MOBA](Fidelidad%20MOBA.md) · [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md)
