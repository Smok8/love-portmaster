# 🌆 NEON PHASE: cómo se ha hecho

## Qué es
NEON PHASE, de Eevee y GlitchedPuppet (2017, jam Games Made Quick), es un plataformas de exploración cortito (~30 min) en el mundo Floraverse: Kid Neon ha perdido sus llaves en un patio abandonado y las recupera explorando, hablando con los vecinos y con la ayuda de Chip, un robotito que se puede agarrar, lanzar y mejorar. Oficial: https://eevee.itch.io/neon-phase — No localizado en PortMaster el 2026-12-16 buscando por título y variantes; rebuscar en la app de la consola antes de publicar.

## Fuente y licencia
- Fuente oficial `github.com/eevee/neon-phase`, HEAD `e86f765`, versión del juego 1.2.1. Al clonarla saltó el aviso automático de ejecución del taller; Smok aceptó expresamente procesarla el 2026-12-17. No es prueba de que sea maliciosa: es el freno automático conocido.
- **Licencias comprobadas en el `LICENSE` del repo:** código ISC ©2017 Eevee y GlitchedPuppet; assets (arte y música) CC BY-SA 4.0. Librerías vendorizadas MIT (anim8, dkjson, flux, tick, HUMP) y SDL_GameControllerDB zlib, acreditadas en `vendor/README.md`; fuente m5x7 de Daniel Linssen (https://managore.itch.io/m5x7) sin licencia declarada en el repo, acreditada en `assets/fonts/README.md`. Todo ello va en `neonphase/licenses/` del paquete.
- Se excluyeron del zip solo `spec/` (tests), `.git`, y el README/LICENSE de raíz (van copiados a `licenses/`). El juego va entero: mapas, música y sonidos incluidos.

## Runtime y escala 640×480
Como Lady Bug / Not Tetris 2 / Ortho Robot / Sienna / Spectral Shift: PortMaster trae `love_11.5` de serie, el zip solo lleva Lua y assets, `runtime` nulo y `reqs: []` en `port.json` (versión de esquema 4), lanzador defensivo con GAMEDIR, log en `neonphase/log.txt` y datos en `neonphase/conf` vía `XDG_DATA_HOME`. El juego no guarda partida en disco (sin guardado persistente: se juega de una sentada, como el original).

El original diseña a 640×360 (16:9) con ventana redimensionable y escala entera según ventana. En la RG40XX H (640×480) se probó en Oracle la opción «más mundo vertical» frente a letterbox: el motor ya calcula `game.scale` y `game:getDimensions()` desde la ventana real, así que a 640×480 muestra 640×480 de mundo (scale 1), sin deformar ni barras, y la captura de partida lo confirma: se ve más cielo/terreno arriba y abajo que en 16:9, sin romper cámara ni diálogos (la caja de diálogo se ancla abajo). La imagen de título es 800×480 y se centra recortando los lados; la composición queda bien (captura Oracle). Solo se tocó `conf.lua`: `t.version` 11.3→11.5 y ventana 640×480 fullscreen desktop.

## Controles: una sola fuente, crudos H700
El original ya traía mando nativo, pero por la API gamepad SDL (`isGamepadDown('a'/'b'/'x'/'leftshoulder')`, `gamepadpressed`) cargando su propio `vendor/gamecontrollerdb.txt` de 2017. Problema: el GUID de la RG40XX H (`19000000010000000100000000010000`, del log de Not Tetris 2 en consola) **no está en esa base de datos**, así que la API sola podía dejar el juego sin mando en Knulli; y mezclar API con crudos ya cerró Not Tetris 2 v1 al tocar cualquier botón. Decisión: **botones crudos H700** en índices LÖVE — B=4, A=5, X=6, Y=7, L1=8, R1=9, Select=10, Start=11 — más hat (cruceta) y ejes 1/2 del stick izquierdo (umbral 0,5), en un shim nuevo `handheld.lua` que traduce a las teclas que el juego ya entiende (A=space, B=d, X=e, Y/L1=s, Start=pause, cruceta/stick=flechas) y alimenta `isScancodeDown`/`isDown` para las acciones continuas (andar, salto mantenido, disparo de Chip). Se retiraron todos los polling `isGamepadDown` y handlers `gamepadpressed/released/axis`, y la carga del gamecontrollerdb. El teclado original sigue funcionando como fallback, nunca a la vez que el mando en la misma acción. El log anota el joystick detectado y cada botón crudo con su acción, para verificar rótulos en hardware.

Mapa resultante (el del juego, con rótulos Nintendo): cruceta/stick moverse y elegir en diálogos, **A saltar/confirmar/avanzar diálogo**, **B disparo de Chip** (y atrás en pausa), **X usar/hablar**, **Y o L1 agarrar a Chip** (mantener; soltar lo suelta), **Start pausa** (B o Start reanudan), Select+Start salir vía gptokeyb. En el título solo A/X/Start avanzan: B ya no arranca (el original avanzaba con cualquier tecla/botón). Los textos de ayuda dentro del juego ya decían «(B) button» y «(L)» para Chip, y coinciden con este mapa; el bocadillo de «usar» dice X.

Inglés tal cual, sin traducir: juego simple y corto, criterio de Smok.

## Parches (9 ficheros sobre la fuente oficial)
1. `conf.lua` — LÖVE 11.5, ventana 640×480 fullscreen desktop.
2. `handheld.lua` — nuevo: shim de mando por crudos H700 + hat/ejes, una sola fuente, log de botones.
3. `main.lua` — carga e instala el shim, `handheld.update` en `love.update`; fuera `loadGamepadMappings`.
4. `neonphase/scenes/title.lua` — solo A/X/Start avanzan; fuera `gamepadpressed`.
5. `klinklang/scenes/world.lua` — fuera polling gamepad y handlers; `using_gamepad = true` para que las ayudas digan X/(B)/(L).
6. `klinklang/scenes/dialogue.lua` — fuera polling gamepad y handler; A/X confirman, cruceta elige, B diálogo rápido vía tecla d.
7. `klinklang/scenes/pause.lua` — B (d) también reanuda, además de Start/escape. El original no tenía pausa con mando (solo tecla Pause/Escape).
8. `klinklang/scenes/dead.lua` — A reinicia y X va al savepoint; se quitó el dibujo de un quad de `p8_spritesheet`, global inexistente en el original que crasheaba al dibujar la pantalla de muerte, y el texto ahora dice «press A to restart».
9. `neonphase/scenes/credits.lua` — fuera polling gamepad y handlers; cruceta arriba rebobina, A/Y salen al final.

Fallos cazados en Oracle antes de entregar: dos errores de sintaxis al retirar los polling (un `end` huérfano en dialogue y un comentario que partía la condición en pause), corregidos y reprobados. La primera pasada del harness también falló dos aserciones por tiempos (el fader del título y saltar ya cayendo a un foso), no por el juego; ajustado el harness, todo PASS.

## Pruebas
- **Oracle antes de entregar** (norma del taller): contenedor desechable `mise-love-test` (Debian trixie, LÖVE 11.5) bajo Xvfb 640×480 en el servidor de Smok, sin tocar MTProxy/OpenVPN, copia de prueba en `~/mise-test/neon-phase/` con harness solo en esa copia (`oracle-test/harness.lua`, mando falso 17 botones/4 ejes/1 hat con el GUID real de la RG40XX H; no va en el zip). Audio dummy en el contenedor.
- Recorrido con aserciones, **todo PASS y código 0** (`oracle-test/run3.log`, repetido para capturas): ventana 640×480 scale 1, logo Floraverse, B en título no avanza, A logo→título, A título→mundo (jugador en 8,425), cruceta derecha mueve +71 px, A salta (y 430→395), stick izquierdo vuelve, Start pausa, B reanuda, Start pausa y reanuda, X usar e Y agarrar sin crash, pantalla de muerte forzada se dibuja sin el crash del original y A reinicia al mundo.
- Portada y screenshot 640×480 salen de esas capturas Oracle (título y partida), en `oracle-test/shots/`.
- `bash -n` del lanzador OK, `port.json` válido, validador `~/workspace/terminal/tools/autoinstall-check.py` OK.
- **No prueba:** rótulos físicos reales A/B/X/Y/L1/Start, hat/ejes del mando real, audio/música en Knulli (en Oracle fue dummy), shaders de glitch en la Mali, rendimiento ni autoinstall en la RG40XX H. Eso lo confirma Smok en consola; el log dirá qué índice crudo llega con cada botón. Diálogos con menú, mejoras de Chip, créditos y el resto del mapa sin recorrer: es la lógica original sin tocar, solo cambia la fuente de entrada.

## Entrega v1
`neonphase-portmaster-v1.zip` — 8.686.861 bytes, 140 entradas, MD5 `7e5bc8b8bc1e6f97869448ec7b42f8ea`, validador autoinstall OK. Sin publicar; rebuscar en la app de PortMaster antes de publicar.

## v1.1 (2026-12-17) — pantallazo azul en RG40XX H
Smok probó la v1: pantalla azul de error LÖVE. Log: shader de `neonphase/glitch.lua` rechazado por la Mali (`float * uniform int`, GLSL ES estricto; llvmpipe del Oracle lo aceptaba). Arreglo: `float(y_bands)` en las dos multiplicaciones. Probado en Oracle (contenedor mise-love-test, harness mando falso): DONE ALL PASS. Parche `neonphase-parche-v1.1.zip` MD5 `7dba63e43cad3035855e95209fd0a090`; completo v1.1 MD5 `e1b86446ffd513eca79e1ceb74457422`, validador OK. Pendiente: confirmación en hardware.
