# 💙 LÖVE para PortMaster

Colección de ports **LÖVE 11.5** de **Smok** para consolas PortMaster
(pensados y probados en la RG40XX H, 640×480, Knulli, mando): juegos
libres pequeños adaptados con controles de consola de verdad, portada,
captura y documentación de cómo se hizo cada port.

Los juegos de cartas propios viven en su colección
[barajas-portmaster](https://github.com/Smok8/barajas-portmaster) y las
apps Python en
[apps-python-portmaster](https://github.com/Smok8/apps-python-portmaster).
Aquí solo hay ports publicables por licencia; los POC personales sin
licencia clara no se publican.

## 📸 Capturas

| | | | |
|---|---|---|---|
| ![Lady Bug](screenshots/ladybug.jpg) | ![Not Tetris 2](screenshots/not-tetris-2.png) | ![Ortho Robot](screenshots/ortho-robot.png) | ![Sienna](screenshots/sienna.png) |
| ![NEON PHASE](screenshots/neon-phase.png) | ![FLASH-BLIP](screenshots/flash-blip.png) | ![UltraBugs](screenshots/ultrabugs.png) | ![Vector Pinball](screenshots/vector-pinball.png) |
| ![Duck Marines](screenshots/duck-marines.png) | ![Cavern](screenshots/cavern.png) | | | EN: [descarga](https://github.com/Smok8/love-portmaster/releases/download/cavern-v2-en/cavern-portmaster-v2-en.zip) · [release EN](https://github.com/Smok8/love-portmaster/releases/tag/cavern-v2-en) |

## 🎮 Los juegos

| Juego | Versión | Qué es | Licencia | Descarga |
|---|---|---|---|---|
| 🐞 [Lady Bug](ladybug/README.md) | v2 | Remake del arcade de laberinto de 1981: puertas giratorias, EXTRA/SPECIAL y corazones multiplicadores. | MIT | [zip](../../releases/tag/ladybug-v2) |
| 🧱 [Not Tetris 2](not-tetris-2/README.md) | v2 | Tetris con física Box2D de Stabyourself: piezas que rotan libre y se apilan torcidas. | MIT | [zip](../../releases/tag/not-tetris-2-v2) |
| 🤖 [Ortho Robot](ortho-robot/README.md) | v1 | Puzzle de perspectiva de Stabyourself, 16 niveles, menús en español. | MIT | [zip](../../releases/tag/ortho-robot-v1) |
| 🐱 [Sienna](sienna/README.md) | v1 | Plataformas de un botón de Simon Larsen: la gata corre sola, tú saltas. En consola la B del sur es el botón principal (salto/confirmar). | zlib / CC BY-NC | [zip](../../releases/tag/sienna-v1) |
| 🌙 [NEON PHASE](neon-phase/README.md) | v1.1 | Plataformas de exploración cortito de Eevee y GlitchedPuppet, con Chip. | ISC / CC BY-SA 4.0 | [zip](../../releases/tag/neon-phase-v1.1) |
| ⚡ [FLASH-BLIP](flash-blip/README.md) | v1 | Esquiva geométrica de plinkr: Endless y Arcade de 100 niveles. | MIT | [zip](../../releases/tag/flash-blip-v1) |
| 🐛 [UltraBugs](ultrabugs/README.md) | v1 | Táctica por turnos contra bichos gigantes, cursor virtual con mando. | GPLv3 / CC BY-NC-SA 4.0 | [zip](../../releases/tag/ultrabugs-v1) |
| 🎰 [Vector Pinball](vector-pinball/README.md) | v2 | Recreación en LÖVE de Vector Pinball (dozingcat): 9 mesas originales, física Box2D, L1/R1 flippers. | GPL-3.0 | [zip](../../releases/tag/vector-pinball-v2) |
| 🦆 [Duck Marines](duck-marines/README.md) | v1 EN + ES | Remake libre de ChuChu Rocket de Tangram Games: guiar patos con flechas a tu submarino contra 3 bots CPU, 20 mapas, eventos y minijuegos. ES traducido por Smok, sin probar aún en hardware. | zlib / CC BY-SA 4.0 | [zips EN+ES](../../releases/tag/duck-marines-v1) |
| 🕳️ [Cavern](cavern/README.md) | v2 | Aventura/shooter con jetpack de Kyle Schaub: 28 salas, jefe final, tres armas y Aqua Pack, en español y twin-stick. | MIT / CC BY-NC-ND 4.0 | [zip](../../releases/tag/cavern-v2) |

Probados en consola por Smok (la ES de Duck Marines, de momento solo en Oracle) y publicados en su canal
[@smok008](https://t.me/smok008) (Not Tetris 2 lo publicó él mismo).
En juegos simples se respeta el idioma original; Ortho Robot lleva
menús en español y Duck Marines tiene versión ES completa y Cavern va en español completo.

## 📦 Instalación

Descarga el zip del juego desde [Releases](../../releases), cópialo en
`ports/autoinstall` de la SD, abre PortMaster y se instala solo. Usan
el runtime `love_11.5` que ya trae PortMaster: no hay que instalar
nada más.

## 🎮 Controles

Cada juego documenta los suyos en su README, con rótulos físicos H700
(B al sur, X/Y intercambiados respecto a Xbox). Común a la colección:
**Select+Start** sale del port.

## 🗂️ Estructura

El **código vive en el repo** (una carpeta por juego: lanzador `.sh`,
`port.json`, `gameinfo.xml`, `gamedata/` y `licenses/`, más su README
y su `COMO-SE-HIZO.md`) y los **zips jugables en Releases**, uno por
juego. Un port nuevo = carpeta nueva con la misma estructura.

Licencias: cada juego conserva la suya (ver su carpeta `licenses/`);
los ports de Smok se comparten sin ánimo de lucro y con crédito a los
autores originales. Sin afiliación con el catálogo oficial de
PortMaster.
