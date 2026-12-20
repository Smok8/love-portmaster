# 🤖 Ortho Robot: cómo se ha hecho

## Qué es
Ortho Robot, de Stabyourself (Maurice Guégan), es un puzzle de perspectiva: giras la vista 3D hasta que el FSWD se activa (fondo verde) y entonces el robot puede andar sin profundidad, cruzando huecos que en otra vista lo bloquean. 16 niveles, monedas y estrella de oro por nivel. Fuente oficial github.com/Stabyourself/orthorobot, commit 98e06cd («Switch license to MIT»), licencia MIT de código y assets según el repo; música de BlueAngelEagle («Trooped») y Capsadmin («oh») según créditos en main.lua. Ya declara LÖVE 11.5, sin migración. No localizado en PortMaster el 2026-12-16 buscando variantes; rebuscar en la app antes de publicar. Smok aceptó procesarlo pese al aviso automático de seguridad al clonar.

## Runtime y escala
Como Lady Bug y Not Tetris 2: PortMaster trae `love_11.5` de serie, el zip solo lleva Lua y assets, `runtime` vacío en port.json, lanzador con GAMEDIR defensivo, log y guardados en `orthorobot/conf` vía XDG_DATA_HOME. El juego dibuja a 1024×768 lógicos con variable `scale`; en RG40XX H se fija escala 0,625 exacta (1024×0,625=640, 768×0,625=480), fullscreen desktop en conf.lua, `fitwindow(640,480)` al cargar y botón de cambiar tamaño desactivado. Sin deformar y sin barras.

## Controles
El original es ratón (menús y arrastrar para girar) más flechas/WASD. Shim `handheld.lua` nuevo con una sola fuente: botones crudos H700 (B=4, A=5, X=6, Y=7, Select=10, Start=11) + hat + ejes, sin API gamepad SDL (lección de Not Tetris 2 v1). En menús y pausa, stick izquierdo mueve un cursor virtual dibujado sobre la escena y A hace clic sintético; `mymousegetPosition` devuelve el cursor para que el hover de botones funcione. En partida, cruceta manda flechas al robot y el stick izquierdo simula el arrastre de ratón sobre el centro: al soltar, el propio juego encaja la perspectiva (smoothtarget/pitchtarget) como con ratón. B/Start abren y cierran pausa (escape), B en menú vuelve atrás, arriba/abajo saltan entre botones principales, Select+Start sale vía gptokeyb. El log anota cada botón crudo con el estado.

## Traducción
Smok preguntó si se podía traducir. Auditoría: unas 40 cadenas visibles repartidas entre menu.lua (botones, ayuda, créditos, texto de victoria) y game.lua (pausa, ventana de nivel completado), sin sistema i18n pero pocas y localizables. Se tradujeron todas las visibles a español sembrado en el código, respetando los huecos para iconos en las líneas de ayuda. Cobertura: menús, ayuda, créditos, pausa y victoria en español; quedan en inglés solo el título, nombres propios y el mensaje de error de mapa. Verificado en captura Oracle: «Jugar niveles / Ayuda / Créditos / Salir».

## Pruebas
- Prueba Oracle antes de entregar (norma tras Not Tetris 2): LÖVE 11.5 en contenedor desechable `mise-love-test` bajo Xvfb 640×480, mando falso con botones crudos/hat/ejes. Recorrido: A salta intro→menú, A en «Jugar niveles»→selección, cursor al nivel 1, A→partida mapa 1, cruceta derecha mueve, stick gira la vista (rotation cambió y perspectiva encajó), Start pausa, B reanuda, DONE código 0. Capturas de menú y partida 640×480 tomadas en esa misma prueba y usadas como portada/screenshot.
- bash -n del lanzador, port.json válido, validador autoinstall OK.
- No prueba: rótulos físicos reales, hat/ejes del mando real, audio ni Mali/Knulli; eso lo confirma Smok en la RG40XX H y el log dirá qué índice crudo llega con cada botón. Girar con stick puede sentirse distinto al arrastre de ratón; si va rápido o lento, se ajusta el factor 420 en handheld.lua.
