# Recursos del juego

Aquí van los **archivos fuente** de los recursos: los que se editan (`.bbmodel`, `.pxo`, audio original…). Lo que se exporta (`.gltf`, `.png` exportados, `.ogg`) va dentro del proyecto de Godot, en `client/src`.

Cada recurso tiene su propia carpeta, y el archivo principal se llama igual que ella: `characters/enemies/bunny/bunny.bbmodel`. Usad nombres en inglés y en `snake_case`, sin espacios ni tildes.

## Carpetas

| Carpeta | Qué va dentro |
|---|---|
| `characters/player/` | El personaje que controla el jugador (el pingüino) y sus variantes. |
| `characters/enemies/` | Enemigos normales. |
| `characters/bosses/` | Jefes finales. |
| `weapons/` | Armas que usa el jugador, con sus proyectiles, sonidos y texturas en la misma carpeta. |
| `equipment/` | Objetos que se lleva puestos el personaje y que no son armas (escafandra). |
| `items/` | Objetos que se recogen o se consumen (coca-cola). |
| `obstacles/` | Elementos del nivel que hacen daño o cortan el paso (pinchos de hielo). |
| `level/tiles/` | Piezas que encajan en la rejilla del nivel: bloques, suelos y plataformas, tengan colisión o sean decorativas (capa de nieve). |
| `level/props/` | Decorado colocado a mano que no afecta al juego (iglú, rocas, algas). |
| `level/backgrounds/` | Fondos 2D de cada nivel. |
| `ui/` | Interfaz: fuentes, título, pantallas de carga, HUD, iconos. |
| `vfx/` | Efectos visuales: efectos de pantalla, partículas. |
| `audio/` | Música, sonido ambiente y efectos de sonido que no son de un recurso concreto. Los sonidos de un arma o un personaje van en su carpeta. |
| `_templates/` | Plantillas de Blockbench con las medidas de referencia (cubo de 1 m, silueta del jugador) para empezar los modelos nuevos. |

Si un recurso es de terceros (descargado de internet), anotad en un `CREDITS.md` en su carpeta de dónde sale y qué licencia tiene.
