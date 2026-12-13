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

Related: [Controles y HUD original](Controles%20y%20HUD%20original.md) · [Punto de reanudación](Punto%20de%20reanudaci%C3%B3n.md)
