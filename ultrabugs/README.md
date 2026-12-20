# 🐛 UltraBugs para PortMaster — Smok v1

![UltraBugs](screenshots/screenshot.png)


Táctica por turnos de **Diego Barbera (dbrabera)**, hecho para la jam Game Off 2021 con LÖVE: mandas un escuadrón de tres marines espaciales (capitán, soldado y francotirador) dentro de la colonia de bichos gigantes, nivel a nivel hasta derrotar a la reina en el nivel siete.

- Oficial: https://dbrabera.itch.io/ultrabugs · Código: https://github.com/dbrabera/ultrabugs
- En inglés, tal cual el original (poco texto: misión, nombres de unidades y botones).
- Sin música ni sonidos: el original no tiene audio.
- Runtime `love_11.5` incluido en PortMaster: listo para jugar, sin ficheros extra.
- Imagen 320×180 escalada ×2 y centrada en 640×480 (barras negras arriba y abajo, sin deformar).

## 🎮 Controles

El original es de ratón y teclado; el port pone un cursor virtual:

- **Stick izquierdo**: mover el cursor (velocidad ajustable en `ultrabugs/gamedata/handheld.lua`, variable `CURSOR_SPEED`, 150 por defecto)
- **Cruceta**: cursor paso a paso, una casilla por toque (mantener repite)
- **A**: seleccionar marine / mover / atacar / confirmar en menús
- **B**: deseleccionar / atrás (en el título no hace nada)
- **X**: ciclar modo de acción: mover → disparar → melee (iconos M/S/H del HUD)
- **Y**: fin de turno
- **L1 / R1**: marine anterior / siguiente (lo selecciona y lleva el cursor a él)
- **Start**: pausa (en menús, confirmar)
- **Select**: ayuda en pantalla con los controles
- **Select+Start**: salir

Cada marine puede moverse una casilla y disparar o pegar una vez por turno (si se mueve, ya no puede disparar, pero sí pegar si queda junto a un bicho). También puedes usar el cursor sobre los botones del HUD (modos y «End turn») como en el original.

## 📦 Instalación

Descomprime el zip en `ports/` de la tarjeta (o instálalo desde PortMaster con autoinstall) y lanza **UltraBugs** desde el menú de ports. No guarda partida en disco: cada partida empieza en el nivel 1, como el original.

## ⚖️ Licencias

Código GPLv3 y assets CC BY-NC-SA 4.0 (**no comercial**, compartir igual) de Diego Barbera; fuente Gravity de John Watson (jotson), libre para proyectos comerciales y no comerciales según su página. Textos y créditos en `ultrabugs/licenses/`. Port de Smok sin ánimo de lucro.

---
Parte de la colección [LÖVE para PortMaster](../README.md) de Smok. Release: [UltraBugs v1](../../releases/tag/ultrabugs-v1) · Cómo se hizo: [COMO-SE-HIZO.md](COMO-SE-HIZO.md) · Post en el canal: https://t.me/smok008/392
