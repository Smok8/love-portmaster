# Duck Marines a PortMaster — cómo se ha hecho (Smok, v1, 2026-12-26)

## Qué es y de dónde sale

Remake libre de *ChuChu Rocket* (Dreamcast) de **Tangram Games** (Simon Larsen):
guiar patos con flechas a tu submarino y desviar depredadores, 2–4 jugadores
con bots CPU de IA en 3 niveles. Era el nº1 del estudio de candidatos LÖVE
del 2026-12-16 por mando nativo y bots. Verificado el 2026-12-26 que **no
está en PortMaster** (ports.json de PortsMaster-Info sin Duck Marines).

Fuente: fork libre de **glitchapp** en https://codeberg.org/glitchapp/Duck-marines
(archive de la rama main, commit `5243c7af`), que porta el juego a LÖVE 11.5
y **sustituye la música original CC BY-NC-ND** por temas CC. La oficial
(github.com/SimonLarsen/duckmarines) es LÖVE antiguo y trae la música NC-ND:
no se usó. El clon git de Codeberg falló (504/credenciales); se bajó el
archive `.zip` de la rama, mismo contenido.

Licencias: código zlib (SLAM y Tserial con las suyas en el código), assets
CC BY-SA 4.0 © 2013 Tangram Games. Música del fork: UncleBibby (CC BY 4.0,
título y game over), Rolemusic (CC BY 4.0), RoccoW (CC BY / CC BY-SA 4.0),
Multifaros (CC BY 3.0 US) y congusbongus (CC0). Texto completo en
`duckmarines/licenses/LICENSE-duckmarines.md` dentro del zip y créditos en
el README y en el menú del juego.

## Adaptación (patch-src.py sobre la copia `src/`)

El fork es un port a móvil (Sailfish) y traía restos que en consola rompen:

1. **Ventana**: `conf.lua` pedía 2340×1080 y `main.lua` escalaba ×2 con
   rotaciones de orientación y controles táctiles. Ahora ventana fija
   640×480, juego 700×442 encajado entero (escala 640/700, letterbox
   arriba/abajo), sin touchControls ni checkOrientation.
2. **Música**: el fork reproducía `.opus` con FFI contra libopus/libogg del
   sistema (riesgo en Knulli). Se convirtieron los 8 temas a OGG Vorbis
   q3 con ffmpeg (19 MB → 15 MB; mismos temas y licencias, solo cambia el
   códec) y `musicmgr.lua` se reescribió para streaming nativo de LÖVE,
   conservando estados menú/partida/minijuego/game over. Fuera
   `OpusPlayer.lua` y `luaOpus/`.
3. **Controles, una sola fuente**: el juego usaba el mapeo gamepad SDL
   (`getGamepadMapping`). Se sustituyó por índices crudos H700 probados en
   el taller (A=4 este, B=5 sur, Y=6 oeste, X=7 norte, L1=8, R1=9,
   Select=10, Start=11): stick izquierdo y cruceta (hat) mueven el cursor,
   **A confirma/clic** y las flechas van **por posición física** (X arriba,
   A derecha, B abajo, Y izquierda), Start pausa/reanuda, Select+Start
   sale vía gptokeyb del runtime love_11.5. Sin mezclar API gamepad y
   crudos. Cada pulsación se loguea (`[handheld] button N`) en `log.txt`.
4. **Colores**: el fork mezcla `setColor` 0–255 y 0–1. Shim en
   `handheld.lua`: si algún componente pasa de 1, la llamada se interpreta
   como 0–255. Ojo al fallo cazado en prueba: `setColor(255,255,255)` sin
   alfa quedaba con alfa 1/255 y la partida salía negra salvo el HUD; el
   shim pone alfa 255 cuando falta y el RGB es 0–255.
5. **Menús de consola**: fuera LEVEL EDITOR (ratón/texto) y teclado del
   menú principal; OPTIONS solo volúmenes (fullscreen/vsync no aplican).
   En la pantalla de jugadores el mando entra solo como jugador 1 y los
   otros 3 huecos quedan AI con nivel elegible por estrellas; texto
   cambiado a «YOU + 3 CPU BOTS…». Inglés original respetado (juego simple,
   poco texto). Sin shaders propios: nada que auditar para la Mali estricta.

## Paquete

Patrón LÖVE del taller (como FLASH-BLIP): `DuckMarines.sh` +
`duckmarines/gamedata/` con el runtime `love_11.5` de PortMaster (motor no
empaquetado), `port.json` versión 4 (esquema), `gameinfo.xml`, portada
640×480 compuesta con el arte del menú del juego (no solo captura) y
`screenshot.png` de gameplay real de la prueba. Validador
`autoinstall-check.py`: OK. Zip 17 MB aprox. (244 entradas), por debajo del
límite de 20 MB del bot.

## Pruebas

- **Local** (LÖVE 11.5, Xvfb 640×480) y **Oracle** (contenedor desechable
  `mise-love-test`, LÖVE 11.5, Xvfb, audio dummy, copia en
  `~/mise-test/duckmarines/`): harness con mando falso crudo H700
  (`harness.lua`, solo en la copia de prueba, no va en el zip), **20 PASS,
  código 0** en ambas: ventana 640×480, menú sin editor, stick y cruceta
  mueven el cursor, A entra a jugadores con jugador 1 = mando y 3 huecos
  AI, nivel IA 3 elegido con clic en estrellas, CONTINUE a niveles
  (20 mapas), START GAME a partida con **3 bots CPU**, flechas X/A/B/Y
  colocadas (3 de 4 en casilla libre; la cuarta cayó en casilla ocupada,
  comportamiento del juego), entidades en juego, Start pausa, Start
  reanuda, pausa y QUIT al menú, OPTIONS volumen y BACK, QUIT cierra.
  Capturas de cada pantalla revisadas a ojo (menú, jugadores, niveles,
  partida con flechas y bots, pausa).
- Fallo intermedio documentado: con el `love-11.3` suelto del Oracle el
  juego segfaulta al entrar a selección de nivel (llvmpipe/batch); el
  runtime de PortMaster es 11.5 y con 11.5 pasa entero, así que no se
  persiguió el 11.3.

El Oracle prueba la lógica y las transiciones; **no** prueba rótulos
físicos, la Mali-G31, el hat/ejes reales ni el audio de Knulli.

## Qué queda sin probar (hardware, Smok)

- Instalación autoinstall y portada en EmulationStation/Knulli.
- Rótulos reales: que X/A/B/Y físicos pongan la flecha en su dirección y
  A confirme; cruceta y stick en menús y partida.
- Audio en Knulli: música OGG y efectos; volumen en OPTIONS.
- Partida completa de 3 min contra los 3 bots, eventos y minijuegos
  (Duck Dash/Escape/Duck Beat se juegan con A machacando), game over y
  revancha. Rendimiento en la Mali a 640×480.
- ROCKNIX sin probar. Online del original: fuera (no se incluye).

## Versión ES y publicación (2026-12-26)

Smok confirmó la v1 EN «perfecto» en RG40XX H y pidió versión en español
y publicar ambas. Traducción con `make-es.py`: 66 cadenas (menús, jugadores,
niveles, ajustes avanzados, pausa, game over, eventos y minijuegos) a
es-ES. La fuente del fork (singleday) no tiene glifos latinos acentuados
(solo ASCII + coreano), así que la ES usa joystix (ya en el paquete, con
áéíóúñ¡¿) en todos los tamaños; textos largos acortados para que quepan
(pie del menú, título de jugadores, volúmenes). Quedan en inglés solo
nombres propios/créditos y el logo. Paquete separado
`duckmarines-portmaster-v1-es.zip` con carpeta `duckmarines-es` y lanzador
`DuckMarinesES.sh` para convivir con la EN; título «Duck Marines ES».
Prueba Oracle con mando falso: 20 PASS, capturas revisadas. ES sin probar
en hardware; ROCKNIX sin probar.

Publicado en @smok008: captura /495, texto /496, zip EN /497, zip ES
/498, COMO-SE-JUEGA.md /499; índice /422 actualizado. Confirmación por
privado del bot (332), buzón confirmado vacío. GitHub pendiente de que
Smok lo pida (colección LÖVE entonces).
