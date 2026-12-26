# 🦆 Duck Marines v1 para PortMaster

| Portada | En juego (EN) | Menú (ES) |
|---|---|---|
| [![Portada](screenshots/cover.png)](screenshots/cover.png) | [![En juego](screenshots/screenshot.png)](screenshots/screenshot.png) | [![Menú ES](screenshots/menu-es.png)](screenshots/menu-es.png) |


Remake libre de *ChuChu Rocket* de **Tangram Games**: los patos caminan solos y tú colocas flechas para guiarlos a tu submarino antes que los bots, desviando a los depredadores que te roban la puntuación. **Tú contra 3 bots CPU** (nivel de IA elegible por hueco, 3 niveles), 20 mapas, eventos (estampidas, congelación, intercambio de submarinos…) y minijuegos.

## 📥 Instalación

Dos versiones que conviven sin pisarse, elige la tuya:

- **EN:** [duckmarines-portmaster-v1.zip](../../releases/download/duck-marines-v1/duckmarines-portmaster-v1.zip) — probada en RG40XX H/Knulli («perfecto»). MD5 `155c92cd90e3a967c25c4eb4687849b8`
- **ES:** [duckmarines-portmaster-v1-es.zip](../../releases/download/duck-marines-v1/duckmarines-portmaster-v1-es.zip) — traducción completa de Smok (66 cadenas, fuente joystix por los acentos); probada en Oracle con mando falso, **sin probar todavía en hardware**. MD5 `a894a7c246009404b2ff73ea83aa4376`

Copia el zip elegido en `ports/autoinstall`, abre PortMaster y se instala solo. Listo para jugar, sin BYOF. Cómo se juega, paso a paso: [COMO-SE-JUEGA.md](COMO-SE-JUEGA.md).

## 🎮 Controles (rótulos físicos H700)

- **Stick izquierdo / cruceta:** mover el cursor
- **A:** confirmar / clic en menús
- **Flechas por posición física:** **X** arriba · **A** derecha · **B** abajo · **Y** izquierda
- **Start:** pausa (y reanudar) · **Select+Start:** salir

En la pantalla de jugadores ya entras tú solo: pulsa en las estrellas de cada hueco para el nivel de IA y **CONTINUE**. En niveles, elige mapa y **START GAME**.

## ⚖️ Licencias y créditos

- Juego original: Tangram Games (Simon Larsen), https://tangramgames.dk/games/duckmarines/
- Fork libre LÖVE 11: glitchapp, https://codeberg.org/glitchapp/Duck-marines
- Código zlib (SLAM y Tserial con sus licencias en el código), assets CC BY-SA 4.0.
- Música original CC BY-NC-ND **sustituida** en el fork por temas CC: UncleBibby (CC BY 4.0), Rolemusic (CC BY 4.0), RoccoW (CC BY / CC BY-SA 4.0), Multifaros (CC BY 3.0 US) y congusbongus (CC0). Detalle en `licenses/LICENSE-duckmarines.md`.
- Port PortMaster: Smok. Juego 700×442 encajado entero en 640×480 con letterbox.


---
Parte de la colección [LÖVE para PortMaster](../README.md) de Smok. Release: [Duck Marines v1 (EN + ES)](../../releases/tag/duck-marines-v1) · Cómo se hizo: [COMO-SE-HIZO.md](COMO-SE-HIZO.md) · Post en el canal: https://t.me/smok008/496
