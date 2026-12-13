---
title: Menús y carga
date: 2026-12-10
tags: [menu, interfaz, carga]
---

# Menús y carga

Pedido del usuario (10 de diciembre de 2026). Antes de jugar una modalidad debe haber una previa para elegir dragón y arma. Al abrir el juego, una pantalla de carga. En el mapa de modalidades, dragones volando medio transparentes para darle vida. Todo es diseño propio; no hay capturas del original de estas pantallas.

## Flujo

Imagen de arranque → pantalla de carga → atlas → previa → pantalla de carga → modalidad.

- **Imagen de arranque:** `assets/menu/arranque.png` (texto con la fuente Cinzel), configurada en `application/boot_splash`.
- **Pantalla de carga** (`scenes/loading.tscn`, `scripts/loading_screen.gd`): es la escena principal. Carga el destino con `ResourceLoader` por hilos y muestra el título, el destino, una barra de bronce, un consejo al azar y un Cobre semitransparente que cruza la pantalla. Se usa con `LoadingScreen.go(tree, ruta, título)`. Tiempo mínimo en pantalla: 0,6 s.
- **Atlas** (`scripts/atlas_flyers.gd`): tres dragones (Cobre con guitarra, Jade con martillo y el Sentinela) sobrevuelan el mapa en órbitas elípticas. Se dibujan en un SubViewport transparente a media resolución, con opacidad 0,6, debajo de los marcadores y sin capturar el ratón. El botón del panel dice «Elegir dragón y arma».
- **Previa** (`scenes/prematch.tscn`, `scripts/prematch.gd`):
  - a la izquierda, el dragón elegido gira sobre un pedestal con runa, con la jinete y el arma a la espalda;
  - a la derecha, botones de dragón y de arma, los hechizos D y F si se usan los controles originales, y un resumen de datos;
  - en Proving Grounds, también la tienda de la estela;
  - abajo, «Jugar con …» y «Volver al atlas».
- **Sin previa:** la sala LAN, el lobby de ARAM (dragón al azar) y la práctica de vuelo van directos por la pantalla de carga.
- **Ayudante compartido:** `scripts/dragon_showcase.gd` crea los dragones de exhibición, con el ciclo «Flight» en bucle sobre recursos duplicados y la jinete montada.

## Pruebas

- `test_previa`: 19 comprobaciones.
- `test_codex_modes`, `test_flight_lab`, `test_lan_duel` y `test_proving_grounds` esperan la llegada con `arrive()`.
- `test_v02_window` comprueba que la escena inicial es la carga y que esta lleva al atlas.

## Pendiente

- Procedencia de `assets/menu/atlas.jpg`: llegó con la v0.7.1 sin documentar.

Related: [Controles y HUD original](Controles%20y%20HUD%20original.md), [Equipo por defecto](Equipo%20por%20defecto.md), [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md)
