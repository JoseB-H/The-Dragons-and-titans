# Referencia del juego original

Base de hechos para que la recreación se parezca al Dragons and Titans de
Wyrmbyte (Unity, 2013–2014). Cada dato lleva su estado:

- **Verificado**: aparece en una fuente citada o se ve en un video de referencia.
- **Provisional**: deducido o medido aproximadamente; se ajusta al jugar.
- **Pendiente**: falta una fuente.

Regla de recursos: el repositorio es público. **No se suben capturas, modelos,
texturas, logotipos ni audio del juego original.** Se recrean las formas, la
distribución y la paleta con recursos propios. Las capturas de estudio viven fuera
del repositorio y se citan aquí por minuto de video.

## Fuentes

| Fuente | Qué aporta |
| --- | --- |
| [Wiki oficial: Getting Started](https://dragonsandtitans.fandom.com/wiki/Getting_Started) | Controles, jaula, santuarios, obeliscos, oro, mejoras |
| [Wiki oficial: Game Modes](https://dragonsandtitans.fandom.com/wiki/Game_Modes) | MOBA, Capture Points, ARAM |
| [Wiki oficial: MOBA Map](https://dragonsandtitans.fandom.com/wiki/MOBA_Map) | Estructura de carriles y defensas |
| [Wiki oficial: Weapon](https://dragonsandtitans.fandom.com/wiki/Weapon) | Lista de armas y perfiles |
| [Wiki oficial: Dragon](https://dragonsandtitans.fandom.com/wiki/Dragon) | Lista de dragones, roles y estadísticas |
| [Guía Steam «Tips and Tricks»](https://steamcommunity.com/sharedfiles/filedetails/?id=439429617) | Mapas Nethergate, Ballista Alley, Towers and Titans, roles |
| [Guía Steam de runas](https://steamcommunity.com/sharedfiles/filedetails/?id=544600137) | Nivel máximo y espacios de runa |
| [Parche del 5-1-2017](https://steamcommunity.com/games/DragonsAndTitans/announcements/detail/600501981032525094) | Nether Titan solo ataca estructuras |
| [Reseña PC Gamer](https://www.pcgamer.com/dragons-and-titans-review/) | Controles, vista cenital, armas del jinete |
| Video A: «Gameplay Dragons and Titans – MOBA – Free to Play» (11:37) | Mundo, tienda, selección y Proving Grounds completo |
| Video B: «Dragons and Titans PvP Luna (New skin) Doom» (7:00) | Partida PvP completa en Nethergate |

## Reglas de juego

### Controles (verificado, wiki Getting Started y PC Gamer)

| Acción | Tecla |
| --- | --- |
| Volar hacia el cursor | Mantener clic derecho o Shift |
| Volar hacia atrás, alejándose del cursor | Barra espaciadora |
| Aliento (ataque principal) | Mantener clic izquierdo o pulsar Q |
| Ataque secundario del dragón | W (la wiki muestra Stoneform en [W]) |
| Habilidades del arma | E y R (la wiki muestra Chronoshift en [E] y Mana Focus en [R]) |
| Zoom | Rueda del ratón |
| Hechizos (2 por partida) | D y F |
| Volver al tesoro («Home») | T, solo en Capture Points y Aventura |
| Gastar un punto de mejora | Teclas 1 a 5, una por habilidad |

Verificado (wiki «Getting Started», diciembre de 2026): los puntos de mejora se gastan
en cualquiera de las cuatro habilidades (Q, W, E y R) o en la mejora del dragón. La
captura de HUD que pasó el usuario (no se sube al repo) muestra la barra en este orden:
orbe de vida, Q, W, retrato del dragón, E, R, D, F y orbe de maná, con un medallón de
puntos que se abre en cinco «+» numerados sobre Q, W, retrato, E y R. A la izquierda,
escudo de nivel con barra de oro (con tope) y de experiencia, y encima los dragones del
equipo con su arma. Minimapa abajo a la derecha.

### Torres y alcances (verificado, wiki)

- Hay tres torres elementales: **Cannon**, proyectil de largo alcance en línea recta;
  **Fireball**, bolas de fuego que persiguen al enemigo (misil buscador); **Lightning**,
  ataca a varios enemigos a la vez dentro de su alcance («Getting Started»).
- Algunos ataques de dragón buscan el objetivo pero viven poco: el Fear Swarm [Q] de
  Nightmare persigue a los enemigos, y si se dispara en dirección contraria puede no
  alcanzarlos (página «Nightmare»).
- Los ataques tienen alcance: Quetzalcoatl y Skyburst destacan porque atacan desde
  más lejos que la mayoría de dragones (sus páginas de la wiki).
- El usuario confirma que las torres alcanzan lo mismo que un dragón o más.
- **Vida:** de 1200 a 1600 de máximo en el grado 0 según el dragón, +70 por nivel, y 24/s de regeneración en el grado 0 (28, 31 y 35 en los grados 1 a 3). Páginas Solreign, Mistfallow, Twinscale, Autodrake e Imperial de la wiki.
- **Maná:** 1000 de máximo y 20/s de regeneración en el grado 0 (+50 de máximo por nivel). Los alientos [Q] gastan maná por tick de 0,1 s: 2 el Flame Breath de Hellfire y el Rot Breath de Gravelurker, 1 o 2 los rayos de Lunaveil y Solreign. Es decir, unos 20/s, lo mismo que la regeneración (páginas de la wiki).
- Cada dragón tiene **Gold Capacity**, el oro máximo que lleva encima: 1000, 1200, 1400
  y 1600 en los grados 0 a 3. La velocidad máxima típica es de 100 unidades/s (94 a 113),
  y el Fireball [W] de Hellfire vuela a 300 unidades/s (páginas Solreign, Hellfire,
  Twinscale, Tanglewing de la wiki).

### Partida MOBA (verificado, wiki)

- Tres carriles. Cada equipo tiene una **Jaula del Titán**, **2 santuarios (Shrines)**
  y **4 obeliscos**. Los santuarios están en el carril central; los obeliscos, en
  los carriles superior e inferior (reseña de usuario en Metacritic).
- La jaula tiene escudo y no recibe daño hasta que cae. Lo alimentan los 2
  santuarios y los 4 obeliscos.
- Destruir un santuario acelera mucho el desgaste del escudo de la jaula.
  Destruir un obelisco quita de golpe un gran trozo del escudo.
- Santuarios y obeliscos están protegidos por **Torres Elementales** enlazadas.
  Mientras vivan las torres, la estructura no recibe daño.
- Las torres también alimentan los **Velos de Disrupción**, que ralentizan a los
  enemigos que los tocan.
- El oro sale de minions, dragones y estructuras. Depositarlo en el **tesoro
  (Hoard)** acelera la subida de nivel y llena la invocación del **Titán del Caos**,
  que ataca estructuras y cura a los aliados cercanos.
- El tesoro también restaura vida y maná (en ARAM solo limpia estados negativos).
- Al subir de nivel se gana 1 punto de mejora. El nivel máximo en partida es 15
  (guía de runas).

### Otros mapas (verificado salvo indicación)

| Mapa | Objetivo | Detalles |
| --- | --- | --- |
| Capture Points | Controlar los 5 puntos | Todos empiezan neutrales. Capturar uno crea 4 torretas. Hay 5 teletransportadores en la base y se gana experiencia con el tiempo. |
| ARAM (Halvalas) | Un solo carril por las calles de Halvalas | Dragón aleatorio con 1 cambio. El oro se deposita solo. Ballestas gigantes disparan cuando el equipo junta oro. 2 santuarios alimentan la jaula. |
| Nethergate | Capturar pedestales | Los pedestales dan visión y cargan la invocación de un **Nether Titan** que rompe la **Keep Gate** (muro) enemiga. Desde 2017 el Nether Titan solo ataca estructuras. |
| Ballista Alley | Empujar juntos | Ballestas enemigas disparan cuando el rival junta oro. Aparecen 4 cofres en la base al inicio y a 1:30. |
| Towers and Titans | Tres carriles | Cíclopes muy fuertes cuerpo a cuerpo; dos «Big Cyclops» a mitad de partida. |

### Dragones, armas y progresión (verificado)

- Más de 30 dragones y 30 armas. El jinete lleva el arma; el arma aporta sus
  propias habilidades.
- Estadísticas de ejemplo (nivel 1, tier 0): Hellfire 1400 de vida (+70/nivel),
  1000 de maná; Stonepeak 2200 de vida; Ryujin 900 de vida (+40/nivel).
- Roles de la guía de Steam: tanque, ofensiva secundaria, apoyo, asesino y defensor.
- Hechizos: curación, armadura y teletransporte al tesoro; se llevan 2 por partida.
- Runas: 30 espacios; se activan 2 por nivel. Hay 15 tipos (daño, regeneración de vida, recargas…) con 3 grados cada uno; al completo siguen siendo débiles (wiki, página «Rune»).

## Referencia visual

Colores medidos sobre los fotogramas (mediana de una zona de 36 × 36 px). Los
marcados con ≈ son estimación visual.

### Cámara y lectura general (verificado en ambos videos)

- **Perspectiva**, no ortográfica: los pilares y edificios se abren hacia los
  bordes de la pantalla. Inclinación provisional de 55–65° y campo de visión de unos 40°.
- El dragón ocupa unos 120–180 px de ancho a 720p; se ven unos 25 × 14 m de mapa.
- Etiquetas en el mundo con tipografía serif de capitulares («Hoard», «Obelisk»,
  «Shrine», «Titan Cage»), color hueso con sombra, apoyadas en el suelo.
- Flechas verdes 3D, gruesas y planas, sobre el suelo marcando la ruta del tutorial.

### Proving Grounds (video A, 4:30–11:10)

| Zona (minuto) | Qué se ve | Colores |
| --- | --- | --- |
| Base aliada (5:05–6:20) | Plaza de **medallones circulares de adoquín** con bordes de piedra clara; canales de **agua azul** ondulada entre los medallones; fachada de piedra arenisca con ventanas; **cúpula verde nervada** sobre un tambor de piedra | Adoquín `#897e5c` (oscuro `#685f3e`); borde `#898470`–`#b2ad99`; cúpula `#2d3e30`–`#637464`; agua ≈ `#3f6fae` con crestas `#9cc4e8` |
| Tesoro (5:20) | Pila **octogonal** de piedra con un estanque de **oro amarillo brillante**; 4 **haces de luz cian** suben desde las esquinas | Oro `#fdfd24` |
| Torretas aliadas (5:05) | Tambor de piedra redondo con **domo de energía azul** translúcido y un tirador dentro | Domo ≈ `#5fc8ff` |
| Jaula (6:15) | Plataforma circular con un **titán rojo demoníaco** encadenado en **rayos azules** | Rayos ≈ `#7fdcff` |
| Borde y nubes (6:40) | La plaza termina en acantilado; debajo, **mar de nubes** gris azulado; columnas de humo blanco | Nubes `#5a6580`–`#79849c`; fondo `#383e4b` |
| Obelisco (7:25) | **Racimo de cristales dorados** que brillan sobre una roca alta; espiral de piedra | Cristal `#f8f96c`; roca `#6e5f42` (`#302b21`–`#a39474`) |
| Rocas flotantes (8:30) | Peñascos redondeados marrón grisáceo flotando sobre las nubes | Roca `#6e5f42` |
| Santuario enemigo (9:40) | Estructura **negra y roja con púas**, sobre roca oscura; estelas de fuego rojo | `#1f1815`, `#3b2428`, brillo rojo |
| Base enemiga (10:25) | Meseta de **roca negra** con **lava roja** cubierta de una **costra negra agrietada** en celdas; bordes de acantilado | Lava `#f7250e`; roca `#2c1a1d` |
| Jaula enemiga (10:55) | Titán aliado (alas, armadura clara) atrapado en rayos azules sobre la lava | — |

### Nethergate (video B)

| Zona (minuto) | Qué se ve | Colores |
| --- | --- | --- |
| Cañón (0:35–2:20) | **Cañón profundo**: agua oscura muy abajo; paredes verticales de roca con musgo | Agua `#292d31`; acantilado `#2d362a`; musgo `#33500c` |
| Pedestal de captura (0:35, 1:10) | **Tambor de piedra** con nudos tallados que brillan **verde**, sobre un pilar de roca con vegetación | Runa `#5f9c45`–`#87c16c` |
| Keep Gate (2:20) | Muro de **bloques de piedra redondeados** que corta el paso | ≈ `#5a5446` |
| Interior de la base (2:40–3:20) | **Empedrado irregular** de losas grandes marrón oscuro; muros con runas | Empedrado `#36271c` (`#65532d` claro); tierra `#352816` |
| Cristales (2:50) | Campos de **cristales azules** puntiagudos | ≈ `#3d7bff`–`#c8e4ff` |
| Portal (3:20) | **Vórtice giratorio de fuego dorado** en un marco de piedra | `#87691c`–`#ceb943` |
| Base de salida (0:05) | Estanque de oro con 4 púas; holograma azul del titán | — |

### HUD (verificado en ambos videos)

- Arriba en el centro: dos barras de objetivo enfrentadas (azul aliado y rojo
  rival) con nombre y valor («Titan Shield 500», «Keep Gate 200000») y el reloj.
- Arriba a la izquierda: menús y lista de aliados con barras.
- Abajo a la izquierda: retrato, nivel y barras de vida y experiencia.
- Abajo en el centro: barra de habilidades con marco ornamentado y orbes de vida
  (verde) y maná (azul) en los extremos.
- Abajo a la derecha: minimapa con marco tallado.
- Mensajes grandes en dorado («Gold is full») y textos de tutorial en serif.

## Brechas frente a la v0.7.1

| Tema | Original | v0.7.1 |
| --- | --- | --- |
| Cámara | Perspectiva | Perspectiva en Proving Grounds y Nethergate; ortográfica en el resto |
| Proving Grounds | Plaza ornamentada → nubes → obelisco → santuario → lava | Recreado en `feat/fidelidad-proving-grounds` |
| Capture Points | 5 puntos, 4 torretas por captura, 5 teletransportadores (wiki) | Islas-bastión y torretas de tambor en `feat/fidelidad-capture-aram`; sin imágenes del original |
| ARAM (Halvalas) | Un carril por calles de ciudad, ballestas (wiki) | Calle de ciudad con ballestas en `feat/fidelidad-capture-aram`; sin imágenes del original |
| MOBA (El Pacto) | 2 santuarios + 4 obeliscos por equipo, torres elementales, jaula, tesoro (wiki) | Vestido con el kit del tutorial en `feat/fidelidad-moba`; sin fotogramas de una partida MOBA real |
| Estructuras | Cada tipo con forma propia (tesoro, obelisco, santuario, jaula) | Un solo modelo genérico (`siege_core.gd`) con cristal de color |
| Nethergate | Cañón con pilares y pedestales tallados | Recreado en `feat/fidelidad-nethergate` |
| Etiquetas | Serif en el suelo | Label3D estándar |
| Controles | Clic derecho o Shift para volar al cursor; espacio hacia atrás | Ajuste «Original» en el atlas (`feat/controles-hud-original`); por defecto WASD + ratón |
| HUD | Distribución descrita arriba | Recreada en `feat/controles-hud-original`; hechizos D/F (Blink y Rejuvenate, provisionales) en `feat/hechizos` |

## Orden de trabajo

1. **Proving Grounds fiel** (rama `feat/fidelidad-proving-grounds`): escenario por
   zonas, estructuras con forma propia, cámara en perspectiva y etiquetas serif.
2. Llevar el kit de escenario (adoquín, agua, roca, nubes, lava) a Nethergate:
   cañón, pilares, pedestales, Keep Gate, empedrado, cristales y portal.
3. Controles originales como opción (clic derecho o Shift y espacio), manteniendo WASD.
4. HUD con la distribución original.
