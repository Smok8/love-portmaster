# Cómo se hizo Vector Pinball para PortMaster

## Origen
- Vector Pinball de dozingcat (github.com/dozingcat/Vector-Pinball), GPL-3.0.
- Smok aceptó procesar la fuente oficial el 2026-12-18 tras el aviso
  automático de riesgo de ejecución.
- No es un port del código Java/Android: es una recreación en LÖVE 11.5
  reutilizando las 9 mesas `shared-assets/tables/table1..9.json`, convertidas
  a `gamedata/tables.lua` por script sin cambiar datos (números como texto
  en JSON pasan a números Lua).

## Motor (main.lua, nuevo)
- Coordenadas de mesa con Y hacia arriba; se invierte a pantalla/Box2D.
- Paredes: segmentos Edge; arcos y paths: ChainShape (joints suaves, sin
  enganches), filtrando puntos a menos de ~0.14 unidades (aserción Box2D
  de distancia mínima) y guardando chains degeneradas.
- Capas: elementos sin capa = categoría común 1; capa N = categoría N+2;
  la bola (categoría 16) enmascara las capas que no son la suya. Los
  sensores con `ballLayer`/`ballLayerFrom` cambian la capa de la bola.
  Ojo: en LÖVE `setMask` lista categorías ignoradas, no un bitmask.
- Flippers cinemáticos: ángulo interpolado a upspeed/downspeed de la mesa,
  lado según signo de `length`, ángulos convertidos de Y-arriba a Y-abajo.
  L1/R1 mueven todos los flippers de su lado (también los superiores).
- Bumpers con kick radial, dianas que caen y se reponen, rollovers que se
  encienden, spinners con cooldown, paredes con kick/score/kill,
  salvabolas que se retraen al salvar, barrera de lanzamiento que se
  activa/retrae por sensores, empuje X/Y con TILT a los 6 empujes.
- Cambios de fixture (setSensor) encolados y aplicados tras el step:
  hacerlo dentro del callback de contacto aborta Box2D
  (`p == entry->data`).
- Mundo anterior destruido al cambiar de mesa; el mundo de la preview del
  menú se destruye tras construirla (se dibuja desde datos).
- Bola: radio original x0.84 y fricción 0.01. Con el radio original (1.0 de
  diámetro en carril de 1.2) rozaba ambas paredes y el lanzamiento se
  frenaba en seco. Restitución baja (0.05 paredes / 0.1 bola) para seguir
  el arco. Lanzamiento: velocidad de la mesa x1.35 x carga (0.72-1.10),
  con leve empuje a la izquierda. Soltar la A del menú no lanza: solo si
  se pulsó ya en estado ready.
- Física en 4 subpasos con dt x targetTimeRatio de la mesa.
- Sonido: beeps generados por código (SoundData), Select silencia.
- Récords por mesa en `vectorpinball-highs.txt` vía love.filesystem.

## Controles
Botones crudos H700, una sola fuente (tabla corregida en consola con Mus):
A=4, B=5, Y=6, X=7, L1=8, R1=9, Select=10, Start=11, cruceta por hat/ejes.
Teclado de respaldo: flechas, Enter/Espacio, Z/X flippers, C/V empuje.

## Pruebas (Oracle, LÖVE 11.5 real vía loader glibc238 + Xvfb + mando falso)
- Harness recorriendo: menú, cruceta a mesa 2 y vuelta, B en menú no sale,
  A entra en Classic en ready, mantener/soltar A lanza, L1 y R1 mueven sus
  flippers, Start pausa, B vuelve a menú, las 9 mesas arrancan y simulan
  ~6 s con toques de flipper, drenaje de última bola a fin de partida,
  B vuelve a menú. Resultado final: ALL PASS.
- Capturas revisadas a ojo (menú con preview, Classic, Pool Party...).
- Ojo: con LÖVE 11.3 del Oracle el juego segfaultea dibujando la preview;
  con 11.5 (el runtime de PortMaster) va bien. No se persiguió el bug 11.3.
- Esto prueba lógica y estados; NO prueba rótulos físicos, Mali, audio ni
  fps en la RG40XX H. Pendiente de Smok en hardware.
- Observación honesta: a máxima carga algunas mesas devuelven la bola al
  carril sin entrar en juego; variando la carga entra. En el harness, con
  lanzamiento a tope puntuaron en juego varias mesas (Orbiters, Pool Party,
  Compound Interest, Round and Round...).

## Paquete
- `port.json` versión de esquema 4 fija, `reqs` vacío, runtime null
  (LÖVE 11.5 viene en PortMaster), portada y captura 640x480.
- Validador autoinstall antes de entregar.

## v2 (2026-12-19): pala derecha invertida
- Smok probó la v1 en la RG40XX H: la pala derecha empezaba levantada
  en todas las mesas y al pulsar R1 bajaba. La izquierda iba bien.
- Causa: en `FlipperElement`, `screenAngle` para `len<0` usaba `-(a+pi)`.
  Eso es una rotación de 180°, no el espejo horizontal que necesita el
  flipper derecho, y cruza reposo/levantado: min -20 daba -160° (punta
  izquierda-arriba, levantada) y max +20 daba -200° (punta
  izquierda-abajo). En el log Oracle de la v1 se veía: R1 movía el ángulo
  -2.79 -> -3.49 rad, pero el harness solo comprobaba que se movía, no
  hacia dónde iba la punta.
- Arreglo: izquierdo `screen = -a`; derecho `screen = a - pi`
  (equiv. `-(pi-a)`). min -20 -> -200° (equiv. 160°, punta
  izquierda-abajo en reposo), max +20 -> -160° (punta izquierda-arriba).
- Especiales verificados uno a uno (en todos `max > min`, la punta
  levantada queda por encima de la de reposo aunque no cruce el pivote):
  izquierdos con min/max negativos Ringmaster (-69.4/-25 -> reposo
  +69.4°, levantado +25°), Compound Interest (-68/-18 -> +68°/+18°) y
  Pool Party (-60/-20 -> +60°/+20°); derecho de Royal Flush (-65/-10 ->
  -245° equiv. 115° en reposo, -190° equiv. 170° levantado). Superiores
  de Round and Round y Ad Astra como los normales.
- Harness reforzado (`oracle-test/harness.lua`): en Classic, L1 levanta
  solo el izquierdo y R1 levanta el derecho (puntaY baja en pantalla,
  el otro queda en reposo); en cada una de las 9 mesas, aserciones para
  TODOS los flippers (izquierdos, derechos y especiales) de reposo
  (punta por debajo del pivote y hacia su lado), levantado con L1+R1
  (puntaY al menos 0.3 por encima del reposo) y vuelta a reposo al
  soltar. Regresión completa en Oracle con LÖVE 11.5 real y mando falso:
  122 PASS, 0 FAIL, `DONE ALL PASS` (log en `oracle-test/run-v2.log`,
  capturas en `oracle-test/shots-v2/`). Captura del menú actualizada:
  en la preview de la v1 también se veía la pala derecha levantada.
- Esto prueba lógica y geometría de flippers; la confirmación de la v2
  en la RG40XX H (rótulos, Mali, audio, fps) queda pendiente de Smok.
- Paquete v2 completo + parche v2 sobre v1 (solo `main.lua`, README,
  `port.json` y lanzador), validador autoinstall antes de
  entregar, enviado por el bot privado de Telegram. Sin publicar en canal.

- MD5 v2 completo `8af14d6118250b7383188716e720d832`, parche v2
  `5d2d9220690a1adf642667012b972d80`. Validador autoinstall OK en ambos.
