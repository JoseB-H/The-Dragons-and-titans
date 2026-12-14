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


## Sentinela jugable (PR #102)

Hasta ahora, Sentinela solo lo llevaban los bots. Pasa a ser el tercer dragón que se puede elegir.

- **Perfil** (`data/dragons/sentinela.tres`, cifras provisionales y propias, no del original): dragón de hielo rápido y frágil.

  | Dato | Valor |
  |---|---|
  | Salud | 85 |
  | Velocidad | 7 |
  | Básico | 16 daño cada 0,32 s |
  | Q | 36 daño cada 2,8 s |
  | E | 25 daño, radio 4, cada 3,5 s |
  | Aliento | azul hielo |

- **W en cadena (diseño propio):** al impactar, la W salta a los dos enemigos más cercanos que estén a menos de 6 m del último alcanzado. Cada salto hace el 60 % del daño y dibuja un arco de hielo quebrado.
  - Código: `projectile.chain_count` y `_chain`. El arco sale de `scripts/lightning_fx.gd`, que también usa ahora la torre de rayos del MOBA.
  - La casilla W muestra una línea quebrada con tres puntos. La previa la llama «hielo en cadena».
- **Montura:** `sentinela.glb` se regenera con montura y correas (`build_dragon_v3.py`, `RIDER`), así que lleva a la jinete y su arma como Cobre y Jade (`SADDLES` en `dragon_presentation.gd`).
- **Selección:** la pantalla «Elige tu dragón» añade una tercera tarjeta, azul, copiada de la de Jade con su propio estilo. La previa de cada modo ya creaba un botón por perfil.
- **Pruebas:**
  - `test_sentinela` (12): perfil, jinete, glifo, color, daño del impacto y de los saltos, alcance del salto y arcos dibujados.
  - `test_dragon_profiles` y `test_dragon_selection` cuentan tres perfiles.


## Ónix, cuarto dragón (PR #105)

Ónix es un dragón nuevo de diseño propio. El original tenía más de treinta dragones (ficha de Steam); con Ónix, el proyecto llega a cuatro.

- **Modelo:** `onix.glb`, de `build_dragon_v3.py` con `SPECIES=onix`. Mismo esqueleto y animaciones que los demás.
  - Escamas negro violáceo, membrana violeta y ojos que brillan en violeta.
  - Corona de hueso: un par de cuernos largos que se curvan hacia delante y otro bajo hacia atrás.
  - Maza de hueso con seis púas en la punta de la cola.
  - Montura con la jinete.
- **Perfil** (`data/dragons/onix.tres`), cifras provisionales y propias: pesado y resistente.

  | Dato | Valor |
  |---|---|
  | Salud | 120 |
  | Velocidad | 5,5 |
  | Básico | 22 daño cada 0,45 s |
  | Q | 40 daño cada 3 s |
  | E | 32 daño, radio 4,5, cada 4,5 s |
  | Aliento | violeta |

- **W robo de vida (diseño propio):** al impactar, Ónix recupera la mitad del daño, sin pasar de su máximo. Un hilo violeta une al objetivo con el dragón.
  - Código: `projectile.lifesteal`, `_drain` y `weapon.lifesteal`.
  - La casilla W muestra una gota violeta y la previa la llama «robo de vida».
- **Dónde aparece:**
  - Se puede elegir en «Elige tu dragón». Hay cuatro tarjetas en fila, con el texto a 16 px para que la pantalla siga midiendo menos de 720 px (707).
  - En la previa de cada modo.
  - En la galería 3D.
  - Sobre el atlas, como cuarto dragón que lo sobrevuela.
  - En los modos 5 contra 5, entre los bots: `frontier._bot_model` reparte cuatro modelos.
- **Pruebas:**
  - `test_onix` (10).
  - Cuentan cuatro dragones: `test_dragon_profiles`, `test_dragon_selection`, `test_previa`, `test_acabado_dragones` y `test_retratos_window`. Esta última ahora espera a los retratos que el HUD aún no había pedido.


## Tridente, cuarta arma (PR #107)

El original tenía más de treinta armas (ficha de Steam). El proyecto llega a cuatro con el Tridente, de diseño propio.

- **Modelo:** `tridente.glb`, generado por `tools/art/build_armas.py` (2618 triángulos).
  - Asta de madera de deriva con tres vueltas de cuerda y contera de acero.
  - Travesaño en media luna con una perla de marea que brilla.
  - Tres púas con lengüeta; la central es la más larga.
  - Lo lleva la jinete a la espalda, como las demás armas. Los materiales nuevos se crean después de las otras armas para no alterar sus texturas aleatorias.
- **Datos** (`data/weapons/tridente.tres`, cifras provisionales):
  - daño ×1,3 y recarga ×1,4;
  - color aguamarina;
  - R «marea»: 25 de daño en 7,5 m, la R de mayor radio y menor daño.
- **Interfaz:**
  - icono propio (asta y tres púas) en la lista de aliados;
  - botón en «Elige tu dragón» y en la previa. Se llama «Tridente» porque «Tridente de marea» no cabía en el botón de la previa.
  - La previa nombra ahora la R de cada arma (llamarada, sismo que aturde, acorde o marea) en lugar de «estallido» para todas.
- **Bots:** los Ónix de los modos 5 contra 5 llevan el tridente (`enemy_controller.BOT_WEAPONS`).
- **Pruebas:**
  - `test_tridente` (6);
  - `test_armas_jinete` y `test_guitar_aura` cuentan cuatro armas.


## Estelas en las puntas de las alas (PR #108)

- Cuando un dragón vuela a más de 4,5 m/s, cada punta de ala deja una cinta fina y clara. La cinta se desvanece hacia atrás y desaparece al frenar.
- Como sigue la punta real del ala, dibuja el aleteo.
- **Código:** `scripts/wing_trails.gd`.
  - Un `BoneAttachment3D` en los huesos `TipL` y `TipR`, desplazado 0,82 m: la longitud del hueso en `build_dragon_v3.py`.
  - Cintas de `ImmediateMesh` en espacio de mundo, de 16 puntos y 14 cm de ancho, con mezcla alfa. Con mezcla aditiva no se veían sobre el agua y el oro.
- La llevan todos los dragones, jugador y bots (`dragon_presentation.configure`).
- **Prueba:** `test_estelas` (7).


## Tifón, dragón serpiente (PR #110)

Según la reseña de PC Gamer, el original mezclaba formas muy distintas: wyrms, dragones perro y dragones koi japoneses. Los cuatro dragones anteriores comparten el cuerpo alado de `build_dragon_v3.py`. Tifón es la primera forma distinta, de diseño propio.

- **Modelo:** `tools/art/build_serpiente.py` genera `tifon.glb` (14 546 triángulos).
  - Cuerpo de serpiente de 5,3 m, sin alas, con escamas doradas pequeñas y vientre en bandas.
  - Cuatro patas cortas con garras.
  - Cuernos de ciervo con tres puntas, bigotes largos que ondulan, barba y melena de fuego del cuello a la cola, con un penacho al final.
  - Montura en el mismo sitio que los dragones alados, así que la jinete se sienta igual (`SADDLES`).
- **Esqueleto:** 19 huesos: Root, Spine, Neck, Neck2, Head, Jaw, Tail1–Tail9 y las cuatro patas.
- **Animaciones:** se llaman como en el juego (Flight, Attack, Hit y Death).
  - Vuelo: onda lateral de 1,5 s que recorre el cuerpo de la cabeza a la cola, más amplia hacia la punta, con la cabeza estabilizada.
  - Ataque: el cuello se recoge en S y la cabeza sale disparada con la boca abierta.
  - Impacto: latigazo amortiguado.
  - Muerte: el cuerpo se enrosca en espiral.
- **Dónde aparece:** entre los bots de los modos 5 contra 5, en el ARAM al azar, en la galería 3D y sobre el atlas.
  - `frontier._bot_model` usa ahora `(índice + 3 × bando) % 5`, para que los seis puestos de bot recorran los cinco dragones. Con `índice + bando` nunca salía el quinto.
  - Sin alas no hay huesos `TipL` y `TipR`, así que no deja estelas.
- **Pendiente:** hacerlo jugable. Hay que rediseñar «Elige tu dragón» y la fila de dragones de la previa para cinco o más dragones, porque cuatro tarjetas ya ocupan 707 de los 720 px.
- **Pruebas:**
  - `test_tifon` (10);
  - `test_previa` cuenta cinco dragones sobre el atlas;
  - `test_aram_azar` cuenta cinco al azar;
  - `test_retratos_window` incluye el retrato de Tifón.


## Tifón jugable y selección para cinco dragones (PR #111)

- **Perfil** (`data/dragons/tifon.tres`, cifras provisionales y propias): serpiente del viento, ágil.

  | Dato | Valor |
  |---|---|
  | Salud | 95 |
  | Velocidad | 6,5 |
  | Básico | 18 daño cada 0,36 s |
  | Q | 38 daño cada 2,6 s |
  | E | 28 daño, radio 4,2, cada 4 s |
  | Aliento | dorado |

- **W ráfaga que atraviesa (diseño propio):** el proyectil no se detiene en el primer enemigo y daña una vez a cada uno de los que encuentra en línea.
  - Código: `projectile.pierce` y `_pierced`.
  - La casilla W muestra tres líneas de viento.
- **«Elige tu dragón»:**
  - Cinco tarjetas en fila, con el texto a 16 px y 12 px de separación.
  - Para hacerles sitio, los cuatro modos van en una sola fila (`ModeRow`): «Santuario · balizas», «La Caldera · 2 contra 2», «Frontera de Ceniza · 5 contra 5» y «Nethergate · 5 contra 5». Antes ocupaban cuatro filas.
  - La pantalla pasa de 741 px (con cinco tarjetas y los modos en columna) a menos de 720.
  - Las pruebas que abrían los modos por ruta ahora usan `Margin/Content/ModeRow/…`.
- **Previa:** la fila de dragones es un `HFlowContainer`, que pasaría a dos líneas si no cupiera. Hoy caben los cinco.
- **Pruebas:**
  - `test_tifon`: 16 comprobaciones, entre ellas que la ráfaga daña a tres enemigos en línea, una sola vez a cada uno;
  - `test_dragon_profiles` y `test_dragon_selection` cuentan cinco dragones.


## Retrato de Tifón (PR #112)

- El retrato del HUD apunta a un centro de cara común (`FACE`), medido en los dragones alados. En Tifón mostraba el cuello y la melena, porque su cabeza está más adelantada y más alta.
- `dragon_portraits.FACES` permite un centro propio por dragón. Para Tifón es (0; 0,4; −1,78): el retrato muestra los cuernos de ciervo, los bigotes y los dientes.


## Carpa, dragón koi (PR #114)

Según la reseña de PC Gamer, el original tenía también dragones koi japoneses. Carpa es el sexto dragón, de diseño propio, y se puede elegir desde el primer momento.

- **Modelo:** `tools/art/build_koi.py` genera `carpa.glb` (8020 triángulos). Comparte con `build_serpiente.py` las utilidades de texturas, materiales y mallas.
  - Cuerpo grueso de carpa, blanco nacarado con grandes manchas naranja y algunas negras, pintadas por código.
  - Aletas pectorales grandes que baten como alas, aletas pélvicas, aleta dorsal, aleta caudal en abanico festoneada, bigotes, cuernos cortos y agallas.
  - Montura en el mismo sitio que los demás dragones. El lomo se bajó hasta 0,49 m para que la silla no quedara enterrada.
- **Esqueleto:** 15 huesos. Las aletas pectorales usan los nombres `WingL/R` y `TipL/R`, así que dejan estelas como las alas.
- **Animaciones:**
  - Vuelo: nado de 1,6 s, con la cola que barre más hacia la aleta, la cabeza estable y las aletas que baten.
  - Ataque: coletazo con la boca abierta.
  - Impacto: sacudida.
  - Muerte: se vuelve panza arriba.
- **Perfil** (`data/dragons/carpa.tres`), cifras provisionales y propias:

  | Dato | Valor |
  |---|---|
  | Salud | 105 |
  | Velocidad | 6 |
  | Básico | 19 daño cada 0,38 s |
  | Aliento | azul agua |

- **W abanico de burbujas (diseño propio):** tres proyectiles: uno recto y dos laterales a ±15°. El central hace todo el daño y los laterales el 60 %.
  - Código: `weapon.spread` y `_launch`. El lanzamiento de un proyectil se separó en su propia función.
  - La casilla W muestra tres burbujas.
- **Dónde aparece:**
  - En «Elige tu dragón», con seis tarjetas; la pantalla mide 711 px.
  - En la previa, con seis botones en una fila.
  - En la galería, sobre el atlas y en el ARAM al azar.
  - Entre los bots: los seis puestos de bot de los modos 5 contra 5 llevan los seis dragones.
- **Pruebas:** `test_carpa` (16), y los conteos suben a seis dragones.


## Burbujas de Carpa (PR #115)

- Los tres proyectiles de la W de Carpa se ven como burbujas: esfera de vidrio azulado translúcido con borde iluminado y un reflejo blanco (`projectile.bubble`, `_make_bubble`).
- **Prueba:** `test_carpa` pasa a 18 comprobaciones (sonido y aspecto de burbuja).

Related: [Controles y HUD original](Controles%20y%20HUD%20original.md) · [Punto de reanudación](Punto%20de%20reanudaci%C3%B3n.md)
