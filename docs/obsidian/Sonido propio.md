---
title: Sonido propio
date: 2026-12-10
tags: [sonido, audio]
---
# Sonido propio

PR #14 · rama `feat/sonido` · base `feat/santuarios-halvalas` (apilado sobre el #13).

## Qué hay

- `tools/audio/sintetizar.c` genera 11 WAV en `game/assets/audio`: disparo, tiro potente, pulso, impacto, derrumbe, aturdido, riff de guitarra, victoria, derrota, viento y clic. Son síntesis propia; la guitarra usa Karplus-Strong.
- `game/scripts/sfx.gd`: `play_at()` (3D, se libera solo; `follow` para ir pegado), `play_ui()` y `ambience()` (viento en bucle).
- Puntos de enganche:
  - `weapon.gd` (propiedad `sound`) y `pulse_ability.gd`: disparo, tiro potente y pulso; torres y súbditos en silencio;
  - `dragon_presentation.gd`: impactos y el riff del aura;
  - `guitar_aura.gd`: aturdido;
  - `siege_core.gd`: derrumbe;
  - `arena.gd` y `proving_grounds.gd`: fanfarrias;
  - `pg_props.apply_environment`: viento;
  - `world_menu.gd`: clics.
- Prueba `game/tests/test_sfx.gd`, con 15 comprobaciones.

## Notas

- Aquí no se puede escuchar. Se comprobaron las envolventes de volumen y la frecuencia dominante con un script.
- La primera versión del riff salía plana: la saturación era muy alta y las cuerdas casi no decaían. Ver [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md).
- Control de volumen: hecho en el PR #15 (`feat/volumen`), con el deslizador «Vol.» en el atlas guardado en `user://ajustes.cfg`.
- Música: hecha en el PR #16 (`feat/musica`). `tools/audio/musica.c` compone y sintetiza el tema del atlas (80 ppm) y el de batalla (126 ppm), en OGG y en bucle. `sfx.music()` y `sfx.fade_music()` la gestionan.
- **Pendiente:** escuchar en Windows y ajustar los volúmenes de cada efecto y de la música.

## Rayo y portal (PR #82)

- **`rayo.wav`** (0,55 s): chasquido eléctrico de la torre de rayos. Mezcla ráfagas de ruido brillante con un golpe grave. Sustituye a las campanillas de aturdimiento.
- **`portal.wav`** (2,1 s): zumbido creciente con campanillas para Recall. Sigue al dragón y se corta si una herida interrumpe el portal.
- Las dos funciones nuevas se añadieron al final de `sintetizar.c`, así que la secuencia de ruido de los efectos anteriores no cambia: sus WAV salen idénticos byte a byte (comprobado con `cmp`).
- Envolventes revisadas con un script (pico y RMS cada 100 ms), sin escucha.

## Subida de nivel (PR #85)

- **`nivel.wav`** (0,9 s): arpegio ascendente con cola de campana.
- Se añadió al final de `main()`; los WAV anteriores no cambian.


## Escarcha y drenaje (PR #108)

Dos sonidos nuevos, añadidos al final de `main()` en `tools/audio/sintetizar.c`. Así no cambia la secuencia de ruido de los anteriores: los WAV de antes salen idénticos byte a byte, comprobado con `cmp`.

- **`escarcha.wav`** (0,6 s): cinco campanillas agudas inarmónicas y un crujido. Suena una vez en el primer salto de la W de Sentinela.
- **`drenaje.wav`** (0,8 s): soplo grave que sube y un latido al final. Suena en Ónix cuando su W le devuelve vida.


## Ráfaga (PR #112)

- **`rafaga.wav`** (0,7 s): banda de ruido que sube y baja, como viento que pasa, con un silbido agudo que cae.
- Suena al lanzar la W de Tifón (`power_weapon.sound`).
- Se añadió al final de `main()`: los WAV anteriores no cambian, comprobado con `cmp`.


## Burbujas (PR #115)

- **`burbujas.wav`** (0,6 s): tres gotas, tonos que suben deprisa y revientan, con un chapoteo suave de fondo.
- Suena al lanzar la W de Carpa.
- Se añadió al final de `main()`: los WAV anteriores no cambian, comprobado con `cmp`.
- El sonido de la W se elige ahora con una tabla por tipo de W (`rafaga`, `abanico`; el resto, `tiro_potente`).

Related: [Equipo por defecto](Equipo%20por%20defecto.md) · [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md)
