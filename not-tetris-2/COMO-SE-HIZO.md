# 🧱 Not Tetris 2: cómo se ha hecho

## Qué es
Not Tetris 2, de Stabyourself (Maurice), es Tetris con física Box2D y rotación libre: las piezas no encajan en rejilla, caen, giran, se apoyan torcidas y las líneas se limpian por cobertura. Fuente oficial github.com/Stabyourself/nottetris2, commit b7a3024, licencia MIT (el estudio previo decía CC BY-NC-SA; el repo manda: MIT). Ya declara LÖVE 11.5, sin migración. No localizado en PortMaster el 2026-12-16 buscando variantes; rebuscar en la app antes de publicar. Smok aceptó procesarlo pese al aviso automático de seguridad al clonar.

## Runtime
Como Lady Bug: PortMaster trae `love_11.5` de serie, el zip solo lleva Lua y assets, `runtime` vacío en port.json, lanzador con GAMEDIR defensivo, log y guardados en `nottetris2/conf` vía XDG_DATA_HOME. Sin compilar, sin WestonPack, sin gl4es.

## Escala 640x480
El juego dibuja internamente a 160x144 y escala por enteros. En RG40XX H: fullscreen forzado tras cargar opciones, escala máxima floor(480/144)=3, imagen 480x432 centrada con offset (80,24), sin deformar. conf.lua pasa de 800x720 a 640x480 fullscreen desktop. El multijugador escala a x2 (548x288) por su ancho 274.

## Controles
Shim `handheld.lua` nuevo: traduce mando a las acciones originales sin tocar la lógica. Cruceta/stick izquierdo mover y bajar, A rotar derecha y confirmar (tecla x, que los menús ya mapean a return), X/Y rotar izquierda (z), B atrás (escape), Start return/pausa, Select+Start salir vía gptokeyb. Rótulos Nintendo con la lección de Lady Bug en H700: SDL a=rótulo B y b=rótulo A. Se lee API gamepad más hat, ejes y botones crudos, porque el d-pad no siempre llega como dp* en LÖVE. `controls.isDown` consulta también el estado mantenido del shim para mover/rotar en partida, y los bordes se despachan como teclas sintéticas para menús, pausa y récord (arriba/abajo letra, A fija). Sin traducir: juego simple, tal cual.

## Pruebas
- Lectura de fuente oficial, licencia MIT verificada en LICENSE.txt.
- bash -n del lanzador, validador autoinstall OK, portada y screenshot 640x480 desde el arte del juego.
- Sin probar aún en RG40XX H: arranque con runtime de Knulli, rótulos A/B/X, d-pad por hat, audio, física/rendimiento, récord y pausa. Modo 2P de teclado compartido sin adaptar a dos mandos.

## v2: cierre al tocar botones (2026-12-16)
En RG40XX H la cruceta movía pero cualquier botón de acción cerraba al momento, con salida código 0 y joystick RG40XX-H reconocido como gamepad (17 botones, 4 ejes, 1 hat). Causa raíz reproducida en Oracle: el shim mezclaba la API gamepad SDL (`a/b/x/y`, que con SDL_GAMECONTROLLERCONFIG nombra por rótulo: a=A, b=B) con botones crudos físicos asumiendo la convención contraria de Lady Bug. Un mismo botón generaba dos acciones contradictorias a la vez (A: escape+return; B: return+escape) y en el título escape cierra el juego. Sin `-c`, gptokeyb solo actúa como kill switch Select+Start, así que no era doble ruta suya.

Arreglo v2: una sola fuente de verdad, botones crudos físicos H700 (B=4, A=5, X=6, Y=7, Start=11 en índices LÖVE) + hat para cruceta + ejes para stick, sin API gamepad para caras. Orden de bordes determinista, B no cierra en título/logo/créditos (salir es Select+Start) y el log anota cada botón crudo pulsado con el estado, para verificar rótulos en hardware.

Prueba Oracle antes de entregar: LÖVE 11.3 extraído de .deb en directorio propio reprodujo el cierre v1 con joystick falso (A en título salía) y la v2 pasó menús; el segfault en partida era del entorno 11.3 sin GL/audio. La prueba buena fue en contenedor desechable Debian trixie con LÖVE 11.5 bajo Xvfb y joystick falso: A nil→title→menu, X menu→title, B menu→title, B en título no cierra, Start title→menu, A menu→gameA, Start pausa y despausa, B game→menu, DONE con código 0. No prueba: rótulos físicos reales, hat/ejes del mando real, audio ni Mali/Knulli; eso lo confirma Smok en la RG40XX H, y el log dirá qué índice crudo llega con cada botón.
