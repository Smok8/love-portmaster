# Vector Pinball para PortMaster

![Vector Pinball](screenshots/screenshot.png)


Recreación en LÖVE 11.5 de **Vector Pinball** de dozingcat
(https://github.com/dozingcat/Vector-Pinball), usando las 9 mesas originales
en JSON convertidas a Lua sin cambiar sus datos. Licencia **GPL-3.0**
(ver `vectorpinball/licenses/GPL-3.0.txt`).

Mesas: Classic, Round and Round, Ringmaster, Compound Interest, Eye of
Horus, Orbiters, Ad Astra, Pool Party y Royal Flush.

El motor es nuevo: física Box2D de LÖVE, capas de bola, bumpers con kick,
dianas abatibles, rollovers, spinners, barrera de lanzamiento, salvabolas,
empuje con tilt y récords por mesa guardados. La lógica de misiones de los
delegados originales no se reproduce; la puntuación sale de los elementos
de cada mesa.

## Controles (rótulos físicos H700)

- Cruceta: elegir mesa en el menú
- A: jugar / mantener y soltar para lanzar con fuerza
- L1 / R1: flippers izquierdo / derecho
- X / Y: empujar la mesa a izquierda / derecha (ojo al TILT)
- Start o B: pausa (en pausa, B vuelve a mesas)
- Select: sonido sí/no
- Select + Start: salir

## Instalación

Copia `vectorpinball-portmaster-v2.zip` en `ports/autoinstall` de la SD y
abre PortMaster: se instala solo y aparece en la lista de ports.
El runtime LÖVE 11.5 viene incluido en PortMaster.

## Novedades v2

Corregida la pala derecha, que en la v1 empezaba levantada en todas las
mesas y bajaba al pulsar R1 (conversión de ángulo equivocada para
flippers con longitud negativa). Ahora ambas palas reposan abajo y
L1/R1 las levantan; comprobado en las 9 mesas, incluidos los flippers
especiales superiores.

Port de Smok. La v1 se probó en consola (ahí salió el fallo de la pala
derecha); la v2 queda pendiente de confirmar en hardware real, junto
con audio y fps en Mali.

---
Parte de la colección [LÖVE para PortMaster](../README.md) de Smok. Release: [Vector Pinball v2](../../releases/tag/vector-pinball-v2) · Cómo se hizo: [COMO-SE-HIZO.md](COMO-SE-HIZO.md) · Post en el canal: https://t.me/smok008/390
