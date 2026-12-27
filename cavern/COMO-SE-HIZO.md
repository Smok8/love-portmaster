# Cavern para PortMaster — cómo se ha hecho

Port v1 de **Cavern**, aventura/shooter 2D con jetpack de Kyle Schaub
(challacade), https://github.com/challacade/cavern, a consolas
PortMaster (RG40XX H, 640×480, Knulli/ROCKNIX), en español y con
mando twin-stick. Porter: Smok. Confirmado en RG40XX H/Knulli (v2, incluido R2).

## Licencias

- Código: MIT (© Kyle Schaub), en `gamedata/source/LICENSE.txt`.
  Traducción y adaptación de controles son modificaciones del código.
- Sprites, mapas, música y sonidos: CC BY-NC-ND 4.0 de su autor.
  **Sin modificar**: se distribuyen tal cual, con atribución y uso
  no comercial. No se han tocado los assets; la portada del paquete
  compone una captura y sprites sin alterarlos.
- Fuentes Russo One y VT323: OFL propia, incluidas con su licencia.
- Librerías incluidas (windfield, sti, hump, anim8, flux, slam,
  Tserial): licencias propias en sus carpetas.

## Qué se cambió

- `source/handheld.lua` (nuevo): capa de mando H700 con índices raw
  probados en RG40XX H (A=4 B=5 Y=6 X=7 L1=8 R1=9 Select=10
  Start=11; R2 botón 12/13 o eje analógico 6). Una sola fuente de
  botones, sin API gamepad de SDL.
  - Stick izquierdo o cruceta: moverse/jetpack (fuerza física
    analógica normalizada).
  - Stick derecho: apuntar; el vector sustituye la posición del
    ratón (`pad.aimPoint`) en brazo, cabeza, facing y armas. Sin
    tocar el stick, sigue valiendo el ratón en escritorio.
  - R2 o A: disparar. Y/R1: arma siguiente, L1: anterior.
  - Menú con cruceta/stick y A confirmar (reutiliza la lógica de
    clic original forzando el botón enfocado); izquierda/derecha
    saltan a sonido/GitHub.
  - A/B avanzan textos y saltan la intro (doble pulsación).
  - Start: pausa nueva (Start o B para seguir). Select+Start: salir.
- Traducción al español de todas las cadenas visibles (~35): menú,
  intro, tutorial, mensajes de objetos, créditos, «Guardando...»,
  «¿Saltar?» y «JEFE». Los textos que citaban ratón/WASD/espacio se
  reescribieron a botones H700.
- `scrollText.lua`: avance letra a letra pasado a UTF-8
  (`utf8.len/offset`) para no romper acentos ni ñ.
- Ventana fija 640×480: escala 0,556 sobre el nativo 1152×768, la
  interfaz centrada con banda vertical y la cámara viendo algo más
  de alto que en escritorio, sin bandas en partida.
- Guardado: el original (`savefile.txt` en la carpeta de datos de
  LÖVE, identidad `cavern-portmaster`); el lanzador pone
  `XDG_DATA_HOME` en `cavern/conf`, así la partida vive en la SD y
  sobrevive a reinstalar encima.
- Fuera del paquete: `.git`, carpeta web y `.tmx` de mapas (solo se
  usan los `.lua` exportados). Assets intactos.

## Paquete

`cavern-portmaster-v1.zip`: `Cavern.sh` + `cavern/` (gamedata,
portada, captura, README), `port.json` versión 4 (esquema
PortMaster), `gameinfo.xml`, runtime `love_11.5` de PortMaster.
Instalación: copiar el zip en `ports/autoinstall`, abrir PortMaster.

## Pruebas

Harness con mando falso en LÖVE 11.5 (Xvfb, 640×480), 21 PASS:
menú y foco con cruceta, nueva partida, intro y salto con A,
jugador en control en rm1, guardado creado, stick izquierdo mueve,
stick derecho apunta y gira el facing, Y/L1/R1 ciclan armas, A
dispara, Start pausa y B sigue, caja de texto en español con
acentos («¡Has conseguido…») avanzando con A hasta cerrar, y salida
con Select+Start (código 0). Capturas de menú, intro, partida,
pausa y texto revisadas a 640×480.

El harness prueba la lógica, no los rótulos físicos, la GPU Mali,
el audio de Knulli ni R2 analógico en hardware real.

## Pendiente

- Prueba en RG40XX H/Knulli: rótulos, puntería fina con stick
  derecho (si cuesta, ayuda de apuntado suave), R2, audio, fps y
  legibilidad del tutorial.
- ROCKNIX sin probar.
- Rebuscar en la app de PortMaster antes de publicar (verificado
  ausente el 2026-12-27 en el catálogo oficial).

## v2 (2026-12-27, prueba en hardware en RG40XX H)

Se confirmó la v1 en hardware salvo dos cosas: solo disparaba
con A (R2 no hacía nada) y la portada parecía tener el brazo movido.

- Causa R2: la v1 asumía L2/R2 como botones raw 12/13 o eje 6.
  En la H700, tras Start (11) van L3/R3 y luego L2/R2: índices
  14/15. La v2 dispara con R2=15 (y acepta 13 y el eje analógico 6
  por si otro firmware los expone así), además de A. Se añadió log
  de diagnóstico del mando (nombre, botones, ejes y cada pulsación)
  en `cavern/log.txt` por si hubiera que afinar en otro firmware.
- Portada regenerada componiendo sobre la captura real de partida,
  con el jugador recortado de la propia captura (brazo en su sitio),
  sin el sprite grande con el brazo descolocado de la v1.
- Pruebas: harness mando falso 23 PASS (los 21 de la v1 más R2
  botón 15 y R2 eje 6 disparando). Validador autoinstall OK,
  `port.json` versión 4. Pendiente: confirmar R2 en hardware.

## Publicación v2 (2026-12-27)

Se confirmó en RG40XX H/Knulli que la v2 funciona y que R2
dispara. Publicado en el canal @smok008 y añadido a la colección
LÖVE https://github.com/Smok8/love-portmaster (carpeta `cavern/`,
release `cavern-v2`). Zip `cavern-portmaster-v2.zip`, 19.017.895
bytes, MD5 `288695cfa2bd689d8f162b7ba22f6ede`, SHA-256
`f68468060e15cb03e4aa1bf58aec99181681a05a669d9850b78c389d0aa2a04b`.
ROCKNIX sigue sin probar.
