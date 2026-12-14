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

## Lobby de ARAM y duelo LAN (PR #36)

- **Lobby de ARAM** (`aram_lobby.gd`): extiende la previa. Muestra el dragón sorteado en 3D, el único «Repetir sorteo» (dato verificado: dragón aleatorio con 1 cambio) y la elección de arma. «Entrar en Halvalas» pasa por la pantalla de carga. La previa expone para esto los ganchos `_build_dragon_section()`, `_current_profile()` y `_play_text()`.
- **Duelo LAN:** usa la plaza del kit ampliada a 34 × 24 m (`half = (17, 12)`, `play_half = (15, 10)`) en lugar de la caja azul.

## Dragones y equipo (PR #37)

La pantalla del prototipo pasa a la paleta del HUD: fondo de tinta, filete y título en bronce y oro, y botones de arma y de modo en tinta y bronce. Para no tocar la disposición (las pruebas de ventana la miden al píxel), cada botón usa una copia de la caja del tema por defecto con otros colores, conservando sus márgenes.

## Pruebas

- `test_previa`: 19 comprobaciones.
- `test_codex_modes`, `test_flight_lab`, `test_lan_duel` y `test_proving_grounds` esperan la llegada con `arrive()`.
- `test_v02_window` comprueba que la escena inicial es la carga y que esta lleva al atlas.

## Pendiente

- Procedencia de `assets/menu/atlas.jpg`: llegó con la v0.7.1 sin documentar.

## Vitrina de la vista previa (PR #68)

En el video A (2:00), el dragón elegido se muestra sobre un estrado de losas de piedra rodeado de menhires con anillos de luz morada, en un bosque oscuro. Ahora la vista previa de `prematch.gd` (y el lobby de ARAM, que la hereda) monta esa escena con modelos de `tools/art/build_vitrina.py`:

- `estrado.glb`: losas biseladas en anillos sobre un zócalo, con cascotes;
- tres `menhir.glb` detrás del dragón, en roca gris morada, cada uno con dos anillos morados que giran;
- dieciocho `pino.glb` como siluetas sin sombreado, que la niebla del entorno funde con el fondo.

Sustituye al tambor gris con disco de runas.

**Prueba:** `test_vitrina` (5 comprobaciones).

### Bruma de los menhires (PR #70)

En el video A (2:00), una bruma morada sale de la base de los menhires y tiñe la piedra. Cada menhir lleva ahora 14 bocanadas aditivas moradas que se abren y se desvanecen (`BrumaMenhir0..2`) y una luz morada suave. **Prueba:** `test_vitrina` comprueba también la bruma (6 comprobaciones).

## Marcadores del atlas (PR #74)

En el mapa del mundo del video A (0:30), cada destino tiene un rótulo con su nombre y un alfiler luminoso que marca el lugar. Antes, los marcadores del atlas eran botones grises centrados en el punto. Ahora (`world_menu._style_marker()`):

- cinta oscura con borde de bronce y el nombre en Cinzel con contorno; el destino elegido se rellena de oro viejo;
- debajo, un alfiler (`Alfiler`) de 16 px con una gema que cae justo en el punto del mapa y brilla al elegirlo.

El estilo es propio: no se copian el pergamino ni los rótulos del original. **Prueba:** `test_marcadores_atlas` (5 comprobaciones).


## Dragones del atlas nítidos (PR #113)

- **Antes:** los dragones que sobrevuelan el atlas se dibujaban en un `SubViewport` a media resolución (`stretch_shrink = 2`) y se veían como manchas borrosas.
- **Ahora:** se dibujan a resolución completa con MSAA ×4. Se distinguen las alas, la jinete y el color de cada dragón.
- **Coste:** el atlas es un menú y solo dibuja cinco modelos.
- **Prueba:** `test_previa` comprueba la resolución y el suavizado.
- **Intento descartado:** sombras difusas bajo cada dragón (un plano con degradado radial varios metros por debajo). No aparecieron en el `SubViewport` transparente. Causa probable, sin comprobar: la mezcla alfa no deja alfa en el fondo transparente del viewport.

Related: [Controles y HUD original](Controles%20y%20HUD%20original.md), [Equipo por defecto](Equipo%20por%20defecto.md), [Registro de fallos y mejoras](Registro%20de%20fallos%20y%20mejoras.md)
