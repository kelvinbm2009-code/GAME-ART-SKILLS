![GAME-ART-SKILLS · Plugins y skills para Claude, ChatGPT y Codex](portada.png)

<p align="center">
  <a href="TUTORIAL.md"><strong>Tutorial paso a paso</strong></a> &nbsp; · &nbsp;
  <a href="HERRAMIENTAS.md"><strong>Plugins y MCP</strong></a> &nbsp; · &nbsp;
  <a href="SKILLS.md"><strong>Leer las skills</strong></a> &nbsp; · &nbsp;
  <a href="https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/raw/refs/heads/main/game-art-pack.zip"><strong>Descargar las 8</strong></a>
</p>

¿Tu arma se ve bien en Blender pero aparece diminuta en Roblox? ¿El destello de un ataque tapa la barra de vida? Aquí tienes **ocho skills en español** para resolver problemas concretos de arte de videojuegos con Claude, ChatGPT y Codex.

Una **skill** enseña al asistente cómo abordar una tarea. Un **plugin** puede reunir skills y herramientas. Un **servidor MCP** conecta al asistente con una aplicación compatible, como Blender o Roblox Studio. Puedes empezar solo con una captura y una skill.

## Empieza por el resultado

| Quiero… | Skill descargable | Herramienta que ayuda |
| --- | --- | --- |
| Modelar un objeto y exportarlo a escala | [blender-props ↓](blender-props.zip?raw=true) | Blender y su API de Python |
| Construir un mapa con rutas y cobertura | [roblox-entornos ↓](roblox-entornos.zip?raw=true) | Plugin oficial de Roblox Studio |
| Crear un impacto que deje ver al rival | [vfx-impacto ↓](vfx-impacto.zip?raw=true) | ParticleEmitter y MicroProfiler |
| Animar humo, fuego o energía en una textura | [flipbook-vfx ↓](flipbook-vfx.zip?raw=true) | Flipbooks de Roblox |
| Diseñar una tienda o un inventario | [ui-inventario ↓](ui-inventario.zip?raw=true) | Figma MCP |
| Encajar salud, habilidades y recargas en móvil | [hud-combate ↓](hud-combate.zip?raw=true) | Emulador de dispositivos de Studio |
| Crear una portada o un icono legible | [gfx-portadas ↓](gfx-portadas.zip?raw=true) | Blender Cycles y composición |
| Corregir el apoyo de pies y sincronizar golpes | [animacion-acciones ↓](animacion-acciones.zip?raw=true) | Animation Editor |

**Primera instalación** · Elige un ZIP individual y sigue [las instrucciones para tu asistente](TUTORIAL.md). El [paquete completo](game-art-pack.zip?raw=true) se descomprime antes de usarlo. Cada skill contiene un archivo `SKILL.md` que puedes [leer aquí](SKILLS.md).

## Tu primer efecto de combate

![Un cristal se carga durante 180 ms, estalla al contacto y deja un anillo a los 320 ms. El HUD indica la recarga sin cubrir el impacto.](secuencia.png)

Prueba este mensaje con `vfx-impacto` y `hud-combate`.

> Diseña un golpe de cristal para Roblox. El personaje prepara el ataque durante 180 ms y la habilidad tarda 4 s en recargarse desde el contacto. Dame una tabla de tiempos para el VFX, una propuesta de HUD para móvil y una versión ligera. Explica cómo probarías que el rival sigue visible.

[**Seguir el tutorial y comparar el resultado →**](TUTORIAL.md) · [Ver ejemplos de las ocho especialidades](EJEMPLOS.md)

## Qué conectar primero

- **Trabajo en Blender.** Para medir y corregir una escena, empieza con [la API de Blender o su integración MCP](HERRAMIENTAS.md#blender). Prueba primero en una copia.
- **Trabajo en Roblox Studio.** Usa [el plugin oficial y las herramientas del motor](HERRAMIENTAS.md#roblox-studio). Comprueba el nombre del lugar antes de modificarlo.
- **Trabajo con interfaces o imágenes.** Usa [Figma y las bibliotecas de skills](HERRAMIENTAS.md#interfaces-y-gfx) y revisa cómo se ve el resultado en el dispositivo final.

## Cómo contribuir

[Abre una propuesta](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/issues/new) indicando el enlace del proyecto, quién lo mantiene, con qué asistente lo probaste y qué problema resolvió. Si requiere pagos o acceso a archivos, inclúyelo en la propuesta.

Guía comunitaria en español. Los productos enlazados pertenecen a sus respectivos autores. Las descargas de este repositorio contienen instrucciones originales y se pueden revisar sin instalar programas.
