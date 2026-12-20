# 🐱 Sienna: cómo se ha hecho

## Qué es
Sienna, de Simon Larsen (Tangram Games), es un plataformas de un solo botón: la gata corre sola y el jugador salta (altura según duración) y hace wall jumps, con checkpoints, monedas y 9 niveles. Fuente oficial github.com/SimonLarsen/sienna, commit dc36c40. Smok aceptó procesarlo pese al aviso automático de seguridad al clonar. No localizado en PortMaster el 2026-12-16 buscando variantes; rebuscar en la app antes de publicar.

## Licencias
Código zlib (excepto TSerial, slam y AdvTiledLoader, con sus avisos en el árbol), assets CC BY-NC 3.0, música «A Scent of Europe» de Rugar CC BY-NC-ND 3.0. Paquete no comercial y música sin derivados; LICENCE.txt va en `sienna/licenses/` y dentro de gamedata.

## Runtime y migración 11.0 → 11.5
Como Lady Bug/Not Tetris/Ortho Robot: PortMaster trae `love_11.5` de serie, el zip solo lleva Lua y assets, `runtime` vacío en port.json, lanzador con GAMEDIR defensivo, log y guardados en `sienna/conf` vía XDG_DATA_HOME. El juego ya declaraba LÖVE 11.0 y usa colores 0-1, así que la migración es mínima: `t.version` 11.5 en conf.lua y ventana 640x480 fullscreen desktop. Sin compilar, sin WestonPack, sin gl4es.

## Escala 640x480
El juego dibuja internamente a 300x200 (WIDTH/HEIGHT) y escalaba la ventana con setScale. En el port setScale queda fijo x2 sin tocar la ventana y love.draw traslada (20,40) antes de escalar: imagen 600x400 centrada en 640x480, sin deformar, fondo marrón del propio juego en los márgenes. La opción SCALE del menú de opciones ya no cambia nada visual (queda x2). Inglés tal cual, sin traducir: juego simple.

## Controles
Shim `handheld.lua` nuevo, una sola fuente de botones crudos H700 (B=4, A=5, X=6, Y=7, Select=10, Start=11) + hat cruceta + ejes stick, sin API gamepad SDL (lección Not Tetris 2 v2). Traduce a las teclas originales sin tocar la lógica:
- A: space en partida (pulsar y soltar, la duración manda en el salto) y return en menús/selección.
- B: r en partida (volver al checkpoint) y escape en menús.
- X/Y: escape (pausa en partida, atrás en menús).
- Start: return (reiniciar nivel en partida, confirmar en menús).
- Cruceta/stick: flechas en menús y selección de nivel.
- Select+Start: salir vía gptokeyb.
El log anota cada botón crudo con el estado para verificar rótulos en hardware.

## Prueba Oracle antes de entregar
Contenedor desechable con LÖVE 11.5 bajo Xvfb 640x480 y mando falso (17 botones, 4 ejes, 1 hat), harness solo en la copia de prueba: menú con captura, cruceta abajo/arriba cambia selección 1→2→1, A menú→selección de nivel, A nivel 1→partida en espera, A arranca a correr (x 24→98), captura en partida, B mata y reaparece en el inicio con deaths=1 (checkpoint), A corre otra vez, X pausa, A continúa, Start reinicia el nivel con deaths=0, DONE código 0. Portada y screenshot 640x480 salen de esas capturas.
No prueba: rótulos físicos reales, hat/ejes del mando real, audio ni Mali/Knulli; eso lo confirma Smok en la RG40XX H, y el log dirá qué índice crudo llega con cada botón.

## Sin probar en RG40XX H
Arranque con runtime de Knulli, rótulos A/B/X/Y/Start, cruceta por hat, tacto del salto por duración, audio/música y guardado de progreso. Modo difícil pero justo: es el juego tal cual.
