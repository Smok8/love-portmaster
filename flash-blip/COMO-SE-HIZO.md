# ⚡ FLASH-BLIP: cómo se ha hecho

## Qué es
FLASH-BLIP, de plinkr, es esquiva/supervivencia geométrica en LÖVE: blip de punto en punto esquivando obstáculos orbitales, ping para recoger 6 powerups, modo Endless y Arcade de 100 niveles (desbloqueo progresivo, tal cual el original). Fuente **original** github.com/plinkr/flash-blip, commit `f87e9db7fbdca967262fc746be0553481b31ccfc` (2026-08-28), versión del juego 0.8.7 según `product.env`. Smok aceptó expresamente procesar la fuente pese al freno automático de seguridad. No localizado en PortMaster el 2026-12-16 (estudio LÖVE ampliado); rebuscar en la app antes de publicar. Ojo: en `~/workspace/flash-blip/src/` había un **fork móvil** (música CC BY-SA, shaders desactivados, retrato 1080×2400) que **no** se ha usado; el port sale del original en `original-src/plinkr-flash-blip/`.

## Licencias
MIT de plinkr (Aliet Exposito) para todo el juego: sin assets externos, fuente pixel dibujada por código, música bytebeat procedural y SFX sintetizados. Los shaders moonshine llevan sus avisos en el árbol (MIT de Matthias Richter/Tim Moore, dominio público en crt/glow/scanlines). `LICENSE` va en `flashblip/gamedata/` y en `flashblip/licenses/flash-blip-MIT.txt`. Publicable compartiendo con atribución.

## Runtime y ventana 640×480
Como el resto de ports LÖVE del taller: PortMaster trae `love_11.5` de serie, el zip solo lleva Lua (238 KB), `runtime` vacío en port.json, lanzador con GAMEDIR defensivo, log en `flashblip/log.txt` y guardados en `flashblip/conf` vía XDG_DATA_HOME. El juego ya declaraba LÖVE 11.5.
El original diseña 120×160 internos y en escritorio escala ×3 a ventana 360×480. En el port la ventana es 640×480 fullscreen desktop (`conf.lua` + `set_window_mode` en main.lua), escala interna fija ×3 (360×480) y la cadena moonshine presenta el buffer centrado con barras negras laterales (`lib/shaders/init.lua`): pillarbox sin deformar, confirmado en capturas Oracle 640×480.

## Shaders y Mali
Cadena moonshine glow → blur → scanlines → CRT sobre canvas 360×480. Auditoría GLSL ES estricta (lección NEON PHASE/Spectral Shift): literales float en crt/scanlines/glow (generados con `%f`), sin float×int; en el blur generado se cambió `texture2D` por `Texel` (alias LÖVE). Glow a strength 20 (sigma 20, ~121 taps ×2 pasadas) y blur venían **activados por defecto** en escritorio y el benchmark de glow solo corría en móvil/web: en el port ambos vienen **off por defecto** (`settings.lua`), activables en OPTIONS bajo responsabilidad del fps. Con glow off la pasada glow queda a strength 1 (barata) y scanlines+CRT dan el look retro. Que compilen en la Mali real solo lo prueba la consola; en Oracle (llvmpipe) compilaron los cuatro, incluidos glow/blur al activarlos en OPTIONS durante la prueba.

## Sin red
El original hablaba con un backend de récords globales/actualizaciones (IP placeholder `192.168.1.1:8080` en product.env) vía LuaSocket en hilos. En el port `http_client.lua` es un stub offline con la misma API: todo responde «offline» al instante, sin abrir sockets. Consecuencias: HI SCORES muestra récords locales y la vista global dice CONNECTION ERROR; el teclado virtual de récord global nunca se dispara (si apareciera, B cancela); no hay aviso de actualización. Progreso, niveles desbloqueados y récords locales se guardan igual que el original.

## Controles: una sola fuente, crudos H700
El original traía mando nativo con botones 1/2/3 y dpad por API gamepad, que en la H700 no coinciden con los rótulos. Se desactivaron esos handlers (`love.joystickpressed`/`gamepadpressed` inertes, mapeo nativo de input.lua vacío) y manda un shim nuevo `handheld.lua`: botones crudos H700 en índices LÖVE — B=4, A=5, X=6, Y=7, Select=10, Start=11 — más hat (cruceta) y ejes 1/2 del stick izquierdo, sin API gamepad SDL. Traduce a las teclas originales sin tocar la lógica:
- **A** (este): return — blip en partida, confirmar en menús/niveles/opciones; mantenido continúa en game over.
- **B** (sur): c (ping) en partida; escape (atrás) en submenús/niveles, reanudar en pausa; en el menú principal no hace nada para no salir por accidente.
- **X**: c (ping) en partida; izquierda en opciones/récords.
- **Y**: r (reiniciar) en partida; derecha en opciones/récords.
- **Start**: escape (pausa/reanudar) en partida; return (confirmar) en menú/niveles; escape (atrás) en submenús; mantenido continúa al completar nivel.
- **Cruceta/stick**: flechas con repetición (retardo 0,35 s, luego cada 0,12 s) para menús, scroll de ayuda y selector de niveles.
- **Select+Start**: salir vía gptokeyb del runtime.
Rótulos físicos según Smok: la B está al sur y X/Y van intercambiados respecto a Xbox; se mapea por rótulo (A confirma, B atrás/ping), como en Lady Bug/Not Tetris 2. El log anota cada botón crudo con el estado para verificar rótulos en hardware.
Arreglos de entrada que exigió el mando: el selector de niveles solo sondeaba `love.keyboard.isDown` en update (la cruceta no movía nada) → input.lua mueve con up/down; HI SCORES solo cambiaba local/global con ratón → izquierda/derecha; el «continuar» de game over/nivel completado sondeaba botón 1 → ahora A/Start mantenidos vía `Handheld.continue_held()`.

## Textos y encaje (inglés tal cual)
Juego simple: inglés original sin traducir. Solo se corrigieron rótulos que mentían con mando («A BUTTON» / «B OR X BUTTON» en ayuda, «PRESS B TO RETURN», «PRESS A» en continuar) y tres desbordes a 480 de alto que ya traía el original: EXIT quedaba fuera del menú principal, BLUR quedaba tapado en OPTIONS y QUIT TO MENU rozaba el borde en pausa; se ajustaron inicios/espaciados en text.lua/options.lua y el prompt de ayuda. Capturas Oracle lo confirman.

## Prueba Oracle antes de entregar
Contenedor desechable `mise-love-test` (Debian trixie, LÖVE 11.5) bajo Xvfb 640×480 en el Oracle de Smok, sin tocar MTProxy/OpenVPN, copia de prueba en `~/mise-test/flash-blip/` con harness solo en esa copia (`oracle-test/harness.lua`, mando falso 17 botones/4 ejes/1 hat; no va en el zip). Audio dummy en el contenedor (ALSA sin tarjeta: «Could not open device», el juego sigue). Splash+generación de música bytebeat: 4,3 s en Oracle.
Recorrido solo con botones, **46 PASS y código 0** (`oracle-test/run2.log`; la primera pasada, `run1.log`, falló solo en el blip de endless porque el harness puso invulnerabilidad sin timer y el juego la limpió: fallo del harness, no del port): ventana 640×480 y juego 360×480 ×3, glow/blur off por defecto, B en menú no sale, cruceta y stick mueven el menú, mantener cruceta repite, A→HELP con scroll y B atrás, A→OPTIONS con volumen izquierda/derecha y glow/blur on/off compilando shaders, B atrás, A→HI SCORES con derecha a global offline e izquierda a local, B atrás, A→ABOUT y B atrás, A→ARCADE/niveles con cruceta, A→nivel 1, B ping, Start pausa, B reanuda, Start pausa, cruceta+A RESTART, Start pausa, cruceta×4+A QUIT TO MENU, A→ENDLESS, A blip al siguiente punto (con invulnerabilidad de harness para no depender del azar), X ping, Y reinicia, A mantenido en game over vuelve a jugar, Start mantenido en nivel completado va a niveles, B a menú y EXIT cierra con código 0. Capturas en `oracle-test/shots/`; portada 640×480 con el icono oficial y screenshot de gameplay de esa prueba.
No prueba: rótulos físicos reales, hat/ejes del mando real, shaders/fps en la Mali, audio real, duración del splash en la H700 (la música se genera en un hilo; 4,3 s en Oracle, en consola puede ser más), autoinstall ni Select+Start en la RG40XX H.

## Entrega v1
`flashblip-portmaster-v1.zip` — 238 KB, 59 entradas, MD5 `0a0e4c665e9f37ccd1ef8647c16baba0`, validador autoinstall OK (`port.json` version 4, `reqs` vacío), sin el nombre real de Smok en el paquete (solo Smok). Enviado a Smok por el privado del bot de Telegram para probarlo en la RG40XX H; sin publicar en el canal hasta su visto bueno en hardware y rebuscar en la app de PortMaster.
