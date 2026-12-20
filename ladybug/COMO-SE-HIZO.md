# 🐞 Lady Bug: cómo se ha hecho

## Qué es
Lady Bug (Universal, 1981) es un arcade de laberinto tipo Pac-Man con una vuelta propia: las puertas giratorias solo las mueve la mariquita, así que el laberinto se reescribe al jugar para bloquear a los bichos o empujarlos a las calaveras. Letras EXTRA/SPECIAL y corazones multiplicadores completan la puntuación.

El paquete parte de un port anterior que Smok hizo con otra IA, sobre el remake MIT en LÖVE de Bernhard Mueller (github.com/muellerberndt/ladybug-love2d), con trabajo y arte previos de Cosimo y música de David Renda / FesliyanStudios.

## Por qué LÖVE es una vía nueva para el taller
LÖVE (Love2D) es un framework 2D en Lua. PortMaster trae el runtime `love_11.5` dentro de su propia carpeta: el port solo lleva el juego (Lua + assets), sin binario del motor ni librerías, y `runtime` queda vacío en port.json. El lanzador hace `source $controlfolder/runtimes/love_11.5/love.txt` y `$LOVE_RUN "$GAMEDIR/gamedata"`. Sin WestonPack, sin gl4es, sin compilar: es la familia de ports más ligera que hemos tocado (7,2 MB, casi todo la música). Sirve para cualquier juego LÖVE 11.x libre: carpeta o `.love` con `main.lua` en raíz, `conf.lua` declarando versión compatible, y a empaquetar.

## Revisión del paquete recibido y cambios v1
- Estructura ya correcta: Ladybug.sh + ladybug/gamedata con main.lua en raíz, portada y screenshot 640x480, licencias y créditos.
- A/B estaban al revés para rótulos Nintendo: SDL nombra por posición (a=sur=rótulo B, b=este=rótulo A) y el shim handheld.lua confirmaba con "a". Corregido: confirmar con "b"/Start, atrás con "a"/Select, comentado en el código.
- port.json: version de esquema 2 -> 4 fijo, porter a Smok, reqs analog_1 (stick izquierdo), arch aarch64+x86_64 (el runtime trae ambas), items sin barra final.
- Lanzador rehecho a nuestra manera: GAMEDIR defensivo (busca gamedata/main.lua en varias rutas, por si PortMaster aplana), log con cabecera y código de salida, guardados en ladybug/conf vía XDG_DATA_HOME.
- README en español con controles e instalación; juego en inglés como el remake.

## Controles
Cruceta/stick izquierdo moverse; A/Start confirmar; B/Select atrás y récords; Select+Start salir (gptokeyb vigila el proceso love). El shim handheld.lua traduce mando a las teclas originales (flechas, return, space) sin duplicar rutas. (En la v1/v1.1 aceptaba B; la v2 lo arregla con botones crudos, ver abajo.)

## Pruebas
- Inventario del zip recibido y lectura de README/port.json/lanzador/conf.lua/handheld.lua/main.lua.
- bash -n del lanzador, validador autoinstall OK, portada/screenshot 640x480 verificados.
- Sin probar aún en RG40XX H: arranque con el runtime de Knulli, rótulos A/B, audio, guardado de récords y si aparece o no en el catálogo oficial (rebuscar en la app antes de publicar).

## v2 (2026-12-16): controles crudos y enemigo del centro

Smok probó en la RG40XX H: la v1 solo aceptaba con B, y la primera v2 que cruzaba A/B en la API gamepad SDL creó un bug y se descartó. La v1.1 dejó los controles originales documentados (B acepta). Después Smok pidió arreglarlo de verdad probando en Oracle, con A acepta y B atrás/récords, y señaló que un bicho enemigo se quedaba fijo.

### Controles v2
Una sola fuente, como Not Tetris 2 v2: botones crudos H700 (B=4, A=5, X=6, Y=7, Select=10, Start=11), cruceta por hat y stick izquierdo por ejes. Sin mezclar la API gamepad SDL (`a/b/x/y`), que fue la mezcla que creó el bug. A o Start acepta, B o Select va a récords en el título y vuelve de récords, cruceta/stick mueve, Select+Start sale por gptokeyb. Oracle prueba la lógica con mando falso; el rótulo físico lo confirma Smok en la consola.

### Enemigo fijo: causa y arreglo
Simulación en Oracle de la v1.1 (LÖVE 11.5 bajo Xvfb, contenedor Debian trixie desechable `mise-love-test`, mando falso, 115 s acelerados): los 4 enemigos nacen apilados en el centro y salen de uno en uno por circuito del reloj del borde (tick 92/184, unos 16,5 s por salida en el nivel 1); el último no salía hasta unos 66 s de partida, así que la pila del centro parece un bicho fijo. En 180 s con el jugador moviéndose, ningún enemigo libre se quedó fijo más de 2 s. Salir por circuito es la mecánica original del arcade, así que se respeta para el resto, pero el primero ahora sale al entrar en partida y tras morir, en vez de esperar el primer circuito entero.

Dos arreglos más de la misma zona: congelar con la verdura ponía `state="trapped"` a todos y descongelar ponía `"roaming"` a todos, soltando de golpe a los que esperaban en el centro; ahora congelar solo pone `isFrozen` y respeta el estado. Y si un enemigo queda encerrado por puertas/paredes sin casilla libre, `getNextStep` pedía un aleatorio entre cero opciones; ahora se queda en su casilla.

### Prueba Oracle v2
Mando falso con índices crudos: B título→récords, B récords→título, A título→levelstart→play con el primer enemigo ya libre (trapped=3 al entrar), cruceta y stick mueven al jugador a la izquierda, congelar/descongelar conserva estados (trapped,trapped,trapped,roaming antes y después), salidas por circuito hasta trapped=0 y DONE con código 0, sin enemigos libres fijos. No prueba: rótulos físicos reales, hat/ejes del mando real, audio ni Mali/Knulli.
