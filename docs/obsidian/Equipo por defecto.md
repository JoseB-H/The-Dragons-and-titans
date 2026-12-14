---
title: Equipo por defecto
date: 2026-12-09
tags: [equipo, modelos, habilidades]
aliases: [Cobre v2, Jinete, Guitarra]
---
# Equipo por defecto

PR #6 · rama `feat/equipo-cobre-jinete` · commit `a5184de` · base `feat/controles-hud-original` (apilado sobre el #5).

## Modelos

Los tres son originales y se generan con código en Blender 5.3 (`bpy`); la procedencia está en `game/assets/*/PROCEDENCIA.md`.

| Modelo | Archivo | Script | Notas |
|---|---|---|---|
| Cobre v2 | `game/assets/dragons/cobre.glb` | `tools/art/build_cobre_v2.py` | 16 huesos; clips Flight, Attack, Hit y Death; mapas de normales en piel y membrana; cuello corto y cola sin maza |
| Jinete | `game/assets/riders/jinete.glb` | `tools/art/build_jinete.py` | Chica introvertida amante de la música: pelo azul oscuro, audífonos, bufanda naranja, chaqueta de cuero. Origen en el asiento |
| Guitarra | `game/assets/weapons/guitarra.glb` | `tools/art/build_jinete.py` | Cuerpo en +Z del modelo, cabeza en −Z |

- `dragon_presentation.gd` monta a la jinete con un `BoneAttachment3D` en el hueso `Spine`, en la silla de `SADDLES`: Cobre (0, 0.535, −0.30) y Jade (0, 0.66, −0.30). Sentinela no la lleva.
- La guitarra cuelga a la espalda solo si el arma equipada es `guitarra`.

- Desde el PR #25, `dragon_presentation.mount_rider_on()` es estática y la galería 3D la usa para mostrar a Cobre y Jade con la jinete.

## Guitarra y aura

- `game/data/weapons/guitarra.tres` es el **arma por defecto** (`DragonRoster.selected_weapon_id`), con daño y recarga ×1,0. Ascua y Martillo conservan los índices 0 y 1.
- Con ella, la tecla E llama a `dragon_controller.e_ability()`, que devuelve `GuitarAura` (`game/scripts/guitar_aura.gd`) en lugar de `PulseAbility`.
- Cifras del aura (diseño del usuario, **provisionales**):
  - dura 4 s y cubre 3,5 m;
  - hace 12 de daño por segundo;
  - aturde 1,2 s a quien sigue dentro 1,5 s;
  - recarga de 14 s y 25 de maná en los modos con maná.

## Aturdimiento

- `combat_actor.gd`: `stun(seconds)`, `is_stunned()` y la señal `stunned`. Cuenta fotogramas de física.
- Lo respetan `dragon_controller`, `enemy_controller`, `lane_construct`, `siege_tower`, `weapon` y `pulse_ability`.
- No modifica `can_act()`, para que el aturdido siga siendo objetivo.

## Pruebas

- `game/tests/test_guitar_aura.gd`, con 18 comprobaciones.
- Las pruebas del pulso fijan Ascua (ver [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md)).

## Pendiente

- ~~Animación de la jinete tocando la guitarra al activar el aura~~: hecha en el PR #7 (`feat/jinete-toca-guitarra`). La guitarra pasa al frente, la jinete marca el ritmo y al final la vuelve a colgar.
- Sonido.
- Hechizos D y F.

## Armas a la espalda (PR #32)

La jinete lleva a la espalda el arma equipada: Guitarra, Martillo astral (cabeza de piedra azul con runas que brillan y bandas de plata) o Ascua (vara de madera con garras de bronce y una brasa encendida). Las tres son modelos propios con el origen en la empuñadura y cuelgan con la misma postura (`dragon_presentation.WEAPON_MODELS`). Solo la guitarra se toca durante el aura. En dragones sin silla sigue el marcador genérico del arma. Prueba `test_armas_jinete` (13 comprobaciones).

## Dragones v3 (PR #48)

Pedido del usuario: arte y movimiento nítidos, más reales. Los tres dragones salen de `tools/art/build_dragon_v3.py`:

- **Esqueleto de 27 huesos:**
  - cuello: `Neck` y `Neck2`;
  - cola: `Tail1` a `Tail5`;
  - cada ala: `Wing` (húmero), `Fore` (antebrazo), `Tip` (dedo guía) y `Finger1` a `Finger3`, a los que va pesada la membrana.
- **Animación horneada a 30 fps:**
  - **Vuelo:** 1,2 s, con la bajada en el 45 % del ciclo, la subida con el ala plegada y las puntas atrasadas, la cabeza estabilizada y una onda que recorre la cola.
  - **Ataque:** carga y latigazo con la boca abierta.
  - **Impacto:** rebote amortiguado.
  - **Muerte:** derrumbe en espiral.
- **Detalle:** dientes, arcos superciliares, fosas nasales y nudillos.
- **Rasgos de cada especie:**
  - **Cobre:** cuernos de carnero y hoja en la cola.
  - **Jade:** cuernos rectos, crestas foliadas y aletas en la cola.
  - **Sentinela:** dos pares de cuernos y cristales de hielo en alas, pecho y cola.
- **Silla:** Jade comparte cuerpo con Cobre y usa la misma posición (`SADDLES`).

## Jinete viva (PR #50)

La jinete no tiene huesos, así que `dragon_presentation._animate_rider()` la mueve por código:

- se inclina hacia el giro, el 70 % del alabeo del dragón (como mucho 0,22 rad);
- se inclina hacia delante con la velocidad, hasta 0,16 rad;
- da un respingo hacia atrás al recibir un golpe;
- rebota 1,8 cm con un leve retraso respecto al aleteo.

Mientras toca la guitarra manda la animación del rasgueo. Prueba `test_jinete_vivo`.

## Acabado de las escamas (PR #71)

En el video B (4:30), los dragones tienen brillo de contorno y escamas lustrosas. `dragon_presentation.polish()` ajusta una sola vez los materiales importados de cada modelo (los comparten la partida, la vista previa, el atlas y la carga):

| Material | Ajuste |
|---|---|
| Piel y vientre | contorno 0,5 (tinte 0,4), rugosidad 0,42 |
| Membrana | contorno 0,7 (tinte 0,85): se ilumina a contraluz |
| Cuernos, garras y dientes | rugosidad ≤ 0,28 |
| Ojos | emisión de su color ×1,6 |

**Prueba:** `test_acabado_dragones` (10 comprobaciones).

## Aliento del dragón (PR #86)

- En el original, el ataque principal [Q] es del dragón, y E y R son del arma (wiki «Getting Started»). Por eso el color del aliento sale ahora del perfil (`breath_color`): fuego naranja en Cobre, verde en Jade. Antes salía del arma.
- El daño y la recarga siguen combinando dragón y arma, como antes.
- **Aspecto:** los proyectiles con color propio son ahora emisivos, así que brillan como el proyectil por defecto en lugar de verse mates. El aliento del jugador deja estela, es 1,3 veces más grande y estalla con chispas al impactar.
- **Prueba:** `test_aliento_dragon`, con 9 comprobaciones.

## Ataque secundario (W) propio de cada dragón (PR #97)

En el original, la W es el ataque especial de cada dragón: por ejemplo, el Fireball [W] de Hellfire, de largo alcance (wiki). Hasta ahora, Cobre y Jade compartían un «tiro potente» igual. Ahora cada uno tiene el suyo (`power_kind` en el perfil). Diseño y cifras propios, provisionales:

| Dragón | W | Efecto |
|---|---|---|
| Cobre | Explosión | El impacto estalla en una bola de fuego de 3 m que hace el 60 % del daño a los demás enemigos dentro |
| Jade | Enredo | El impacto aturde 1,2 s al objetivo |

- El proyectil de la W toma el color del aliento (aclarado) y deja estela.
- `projectile.splash_radius`, `stun_seconds` y `_explode()`; `weapon` los pasa al proyectil.
- **Prueba:** `test_ataque_w`, con 7 comprobaciones.
- **R propia de cada arma (PR #99):** en el original, E y R son las dos habilidades del arma (wiki). La R ya no es igual para todas (`equipment_profile.r_ability`; diseño y cifras propios):

  | Arma | R | Daño | Radio | Efecto |
  |---|---|---|---|---|
  | Ascua | Llamarada | 45 | 5 m | Fuego naranja |
  | Martillo astral | Sismo | 30 | 5 m | Aturde 0,9 s a los alcanzados (azul acero) |
  | Guitarra | Acorde | 35 | 6 m | Dorado, el de mayor radio |

  - `pulse_ability.stun_seconds`; la casilla R del HUD toma el color de la R. Prueba `test_r_arma` (8 comprobaciones).
- **Iconos (PR #98):**
  - La casilla W de la barra muestra el ataque del dragón: bola de fuego con lenguas para Cobre y dos lianas cruzadas para Jade, del color de su W.
  - La pantalla previa lo nombra («W explosión», «W enredo que aturde»).
  - `test_ataque_w` pasa a 10 comprobaciones.

Related: [Controles y HUD original](Controles%20y%20HUD%20original.md) · [Punto de reanudación](Punto%20de%20reanudaci%C3%B3n.md)
