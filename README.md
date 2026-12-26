# GAME-ART-SKILLS

<p align="center"><strong>Español</strong> &nbsp; · &nbsp; <a href="EN.md">English</a> &nbsp; · &nbsp; <a href="DE.md">Deutsch</a> &nbsp; · &nbsp; <a href="FR.md">Français</a> &nbsp; · &nbsp; <a href="RU.md">Русский</a></p>

<p align="center"><img src="portada.png" width="810" alt="Patio de piedra entre templos de tejados azules, una pagoda y montañas boscosas."><br><em>Imagen creada por Claude Opus 5.6</em></p>

**Del plano a una calle jugable.** Empieza con el cruce nocturno o elige una colección para modelar, animar y probar una experiencia. Cada una de las 20 skills propias incluye un ejemplo y un criterio de prueba.

[**20 skills propias ↓**](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/raw/refs/heads/main/game-art-pack.zip) &nbsp; · &nbsp; [Instalación](#setup) &nbsp; · &nbsp; [Tutorial del metro](#metro) &nbsp; · &nbsp; [Catálogo](#skills) &nbsp; · &nbsp; [Selección externa](#market)

[**95 de Blender**](COLECCIONES.md#blender) · [**18 de Roblox**](COLECCIONES.md#roblox) · [**29 de diseño visual**](COLECCIONES.md#astra)

[Skills de Claude y ChatGPT](ASISTENTES.md) · [Plugins](PLUGINS.md) · [Guías MCP](MCP.md)

[20 ejemplos](EJEMPLOS.md) · [Tutorial de VFX y HUD](TUTORIAL.md) · [Qué instalar](HERRAMIENTAS.md)

<a name="setup"></a>

## Instalación

Empieza con [mapa-rutas](mapa-rutas.zip?raw=true) y [acceso-metro](acceso-metro.zip?raw=true). Los ZIP individuales contienen una carpeta con un archivo `SKILL.md`. El paquete completo se descomprime primero. Entra en `game-art-skills/skills` y elige las carpetas que necesites. Los nombres de las carpetas son iguales en los cinco idiomas.

**Sin instalar** · Copia la petición del tutorial junto con la fila de la skill que te interese. Si el asistente solo tiene acceso al chat, pide el plano o un script revisable. Una skill proporciona instrucciones. Modificar una escena abierta requiere una conexión como [Roblox Studio](https://github.com/Roblox/roblox-studio-agent-plugin) o [MCP for Blender](https://github.com/ahujasid/mcp-for-blender).

- **[Claude](https://support.claude.com/en/articles/12512180-use-skills-in-claude)** · Plugins → Add → Upload plugin. Carga un ZIP individual y actívalo. Si ves Customize, abre Skills y selecciona la opción para subir una skill.
- **[ChatGPT](https://help.openai.com/en/articles/20001066-skills-in-chatgpt)** · Plugins → Skills → Add → Upload from your computer. Si el espacio lo permite, importa una skill en el formato que ofrezca tu cliente. Sin esa pestaña, usa el editor de instrucciones de un [proyecto](https://help.openai.com/en/articles/10169521-projects-in-chatgpt).
- **Claude Code / Codex** · Copia la carpeta en el proyecto, abre una sesión nueva e invócala. Si no aparece, comprueba que no hay una carpeta duplicada entre el nombre y `SKILL.md`.

|  | SKILL.md | Probar con un chat |
| --- | --- | --- |
| [Claude Code](https://code.claude.com/docs/en/skills) | `.claude/skills/mapa-rutas/SKILL.md` | `/mapa-rutas` |
| [Codex](https://developers.openai.com/codex/skills/) | `.agents/skills/mapa-rutas/SKILL.md` | `$mapa-rutas` |

<a name="metro"></a>

## Cruce de noche y acceso al metro

<p align="center"><strong>Español</strong> &nbsp; · &nbsp; <a href="EN.md#metro">English</a> &nbsp; · &nbsp; <a href="DE.md#metro">Deutsch</a> &nbsp; · &nbsp; <a href="FR.md#metro">Français</a> &nbsp; · &nbsp; <a href="RU.md#metro">Русский</a></p>

**`mapa-rutas` + `acceso-metro` + `kit-arquitectura`**

> Diseña un cruce de 48 × 48 studs para un avatar de 5,5. A y B están separados 36 studs. Compara una recta con un desvío de 6 studs al norte y regreso. Usa 16 studs/s. En B baja 12 studs hasta el metro. Entrega planta, corte, kit modular, pivotes y pruebas pendientes. Responde en español.

| Planta XZ · 16 studs/s | Tramos en studs | Tiempo |
| --- | --- | ---: |
| Recta A → B | 36 | 2,25 s |
| Desvío al norte | 6 + 36 + 6 = 48 | 3 s |
| Desvío amplio | 18 + 36 + 18 = 72 | 4,5 s |

**Corte en B.** Desde la cota 0, baja 6 studs en el primer tramo. Cruza el rellano de 4 studs a cota −6 y baja otros 6 hasta el andén, a cota −12.

1. **Traza las rutas.** Coloca A en (−18, 0) y B en (18, 0). El desvío pasa por (−18, −6) y (18, −6). Un ataque de radio 8 centrado en (0, −3) alcanza ambas rectas. Con 18 studs de separación ya no cubre los dos ejes paralelos a la vez. Aún comparten los extremos. Prueba allí la cobertura y el ancho real del avatar.
2. **Modela una sección en Blender.** Usa dos tramos de ocho contrahuellas de 0,75. Cada tramo tiene siete huellas de 1,5 y termina en un rellano o en el suelo. El desarrollo horizontal es 10,5 + 4 + 10,5 = 25. Repite el perfil biselado con Array, traza la barandilla con una curva y da grosor a la marquesina con Solidify. Sitúa el pivote en B, al borde superior.
3. **Importa y prueba.** Calibra la escala con una puerta de 9 studs. Importa una copia en Studio y revisa la cámara bajo el techo, la colisión del hueco y el giro sobre el rellano. Con la misma cámara, compara el neón con y sin brillo. Repite con controles táctiles y mide el coste en un móvil real.

Prueba opcional de cálculo con [Luau CLI](https://luau.org/getting-started). Revisa y descarga [metro-check.luau](metro-check.luau). Desde su carpeta ejecuta `luau metro-check.luau`. Comprueba distancias, escalones y recarga. La colisión y la cámara se miden en Studio.

[3D Importer](https://create.roblox.com/docs/studio/importer) · [Studio](https://create.roblox.com/docs/studio/testing-modes) · [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler) · [Blender](https://docs.blender.org/manual/en/latest/modeling/modifiers/index.html)

<a name="skills"></a>

## Catálogo · 20

<p align="center"><strong>Español</strong> &nbsp; · &nbsp; <a href="EN.md#skills">English</a> &nbsp; · &nbsp; <a href="DE.md#skills">Deutsch</a> &nbsp; · &nbsp; <a href="FR.md#skills">Français</a> &nbsp; · &nbsp; <a href="RU.md#skills">Русский</a></p>

Cada enlace descarga una skill. Dentro hay una guía breve en cinco idiomas y un procedimiento técnico ampliado en español. Pide la respuesta en tu idioma. Para leerlas sin instalar nada, abre [SKILLS.md](SKILLS.md).

### Modelado y mapas

| ZIP ↓ | Qué pedir y cómo comprobarlo |
| --- | --- |
| [mapa-rutas](mapa-rutas.zip?raw=true) | Trazar una arena PvP. Compara dos accesos por longitud, tiempo y exposición. Comprueba si una sola habilidad bloquea ambos. |
| [kit-arquitectura](kit-arquitectura.zip?raw=true) | Modelar fachadas en Blender. Repite tres módulos de 8 studs y gira una esquina 90°. Revisa pivotes y juntas. |
| [acceso-metro](acceso-metro.zip?raw=true) | Modelar la escalera. Divide el desnivel en contrahuellas y revisa cámara y colisión bajo el techo. |
| [relieve-natural](relieve-natural.zip?raw=true) | Plantar una ladera. Fija la semilla, filtra la pendiente y protege el camino con el tamaño real de cada huella. |
| [mapa-materiales](mapa-materiales.zip?raw=true) | Unir pavimento y fachada. Iguala la densidad UV y observa la costura bajo luz rasante. |
| [luz-nocturna](luz-nocturna.zip?raw=true) | Iluminar el acceso. Compara la silueta desde la misma cámara en gris y sin brillo. |
| [mapa-rendimiento](mapa-rendimiento.zip?raw=true) | Medir tirones. Repite el recorrido y compara la mediana y el p95 al cambiar una sola capa. |
| [roblox-entornos](roblox-entornos.zip?raw=true) | Montar MeshParts sobre Terrain. Verifica escala, pendiente, colisiones y regeneración sin duplicados. |
| [blender-props](blender-props.zip?raw=true) | Modelar un objeto. Conserva los modificadores y mide la pieza reimportada y su pivote. |

### VFX, animación y GFX

| ZIP ↓ | Qué pedir y cómo comprobarlo |
| --- | --- |
| [vfx-impacto](vfx-impacto.zip?raw=true) | Sincronizar un impacto. Fija el contacto en 0 ms y comprueba la silueta con dos ataques simultáneos. |
| [vfx-ambiente](vfx-ambiente.zip?raw=true) | Crear lluvia bajo marquesinas. Limita la emisión en interiores y comprueba el cruce al entrar y salir. |
| [flipbook-vfx](flipbook-vfx.zip?raw=true) | Animar humo en una hoja de sprites. Fija el registro, el margen y el orden. Revisa el bucle a tamaño real. |
| [animacion-acciones](animacion-acciones.zip?raw=true) | Pulir una esquiva. Revisa los apoyos en el mundo y evita aplicar dos veces el movimiento de raíz. |
| [gfx-portadas](gfx-portadas.zip?raw=true) | Diseñar una miniatura. Define el foco y reduce la imagen para probar contorno y título. |

### UI, HUD y calidad de vida

| ZIP ↓ | Qué pedir y cómo comprobarlo |
| --- | --- |
| [ui-inventario](ui-inventario.zip?raw=true) | Diseñar un inventario. Compara objetos y devuelve el foco tras cancelar con mando o toque. |
| [hud-combate](hud-combate.zip?raw=true) | Organizar salud y recargas. Prueba los botones táctiles con rivales y VFX en pantalla. |
| [hud-navegacion](hud-navegacion.zip?raw=true) | Guiar entre plantas. Señala primero la escalera y comprueba el indicador al girar 180°. |
| [qol-jugador](qol-jugador.zip?raw=true) | Reducir pasos repetitivos. Mide acciones antes y después y prueba cancelación, latencia y reaparición. |

### Lua y Luau

| ZIP ↓ | Qué pedir y cómo comprobarlo |
| --- | --- |
| [luau-sistemas](luau-sistemas.zip?raw=true) | Revisar sistemas de Roblox. Mantén los remotos. Valida en servidor y prueba una compra duplicada. |
| [lua-pruebas](lua-pruebas.zip?raw=true) | Depurar Lua y Luau. Aísla una función y prueba los dos lados de un límite con reloj simulado. |

[Lua 5.4](https://www.lua.org/manual/5.4/) · [Luau](https://luau.org/types/) · [Roblox · Client / Server](https://create.roblox.com/docs/scripting/security/client-server-boundary)

### Prueba de combate

Combina `vfx-impacto` y `hud-combate`. Pide una carga de 180 ms y una recarga de 4 s desde el contacto. A los 320 ms deben quedar 3,68 s. Cancela antes del impacto y confirma qué evento autoriza la recarga. [Tutorial completo de VFX](TUTORIAL.md).

<a name="market"></a>

## Selección externa · 17

<p align="center"><strong>Español</strong> &nbsp; · &nbsp; <a href="EN.md#market">English</a> &nbsp; · &nbsp; <a href="DE.md#market">Deutsch</a> &nbsp; · &nbsp; <a href="FR.md#market">Français</a> &nbsp; · &nbsp; <a href="RU.md#market">Русский</a></p>

Elegimos por ajuste a tareas reales, instrucciones verificables y dependencias identificables. Los enlaces abren la versión revisada del autor. Son guías externas independientes de nuestros ZIP. Antes de instalar, revisa el repositorio completo, la licencia, los scripts, los permisos y los posibles costes. Algunas requieren aplicaciones locales o servicios de pago.

Para probar una externa, abre su enlace, sube a la carpeta de la skill y consulta el README del autor. Instala la carpeta completa con sus recursos siguiendo esa guía. Empieza en una copia con una tarea de lectura. Para Roblox, pide identificar el lugar abierto antes de modificarlo.

| SKILL.md | Fuente | Cuándo elegirla |
| --- | --- | --- |
| [roblox-get-started](https://github.com/Roblox/roblox-studio-agent-plugin/blob/57d72048b1d36da3621628dc280baa86e0c6b125/skills/roblox-get-started/SKILL.md) | Roblox | Conectar Studio por MCP. Empieza por identificar el lugar. |
| [blender-environment-kits](https://github.com/el4cteo/blender-skills/blob/04fbfe6f4e93a9c9df623144e4ba64e43645a58b/skills/blender-environment-kits/SKILL.md) | EL4CTEO | Terreno, biomas y encaje de módulos en Blender. |
| [blender-geometry-nodes](https://github.com/el4cteo/blender-skills/blob/04fbfe6f4e93a9c9df623144e4ba64e43645a58b/skills/blender-geometry-nodes/SKILL.md) | EL4CTEO | Depurar atributos e instancias de Geometry Nodes. |
| [blender-game-assets](https://github.com/setcodes/gamedev-skills/blob/096c224aa498a789fa99d476583029fcb9f538e1/skills/blender-game-assets/SKILL.md) | setcodes | Reconstruir mallas y hornear detalles con Blender MCP. |
| [blender-game-optimization](https://github.com/el4cteo/blender-skills/blob/04fbfe6f4e93a9c9df623144e4ba64e43645a58b/skills/blender-game-optimization/SKILL.md) | EL4CTEO | Comparar LOD, colisión y memoria de las texturas. |
| [roblox-map](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-map/SKILL.md) | SyphoDev | Probar rutas desde una especificación JSON antes del acabado. |
| [roblox-vfx-animation](https://github.com/KanzeroG/roblox-vfx-animation/blob/7a9ef2484e2cbb4d08e8dcc174165cf5513858df/SKILL.md) | KanzeroG | Ajustar estelas y golpes al rig dentro de Studio. |
| [roblox-vfx](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-vfx/SKILL.md) | SyphoDev | Previsualizar capas de un ataque en el navegador. |
| [roblox-ui](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-ui/SKILL.md) | SyphoDev | Prototipar un HUD desde JSON con salida para Rojo y Luau. |
| [figma-generate-design](https://github.com/figma/mcp-server-guide/blob/e72fb1f3551281c6e044c1fc6fcdb7e70317ff1e/skills/figma-generate-design/SKILL.md) | Figma | Llevar una pantalla a Figma con figma-use y MCP. |
| [figma-implement-design](https://github.com/openai/skills/blob/49f948faa9258a0c61caceaf225e179651397431/skills/.curated/figma-implement-design/SKILL.md) | OpenAI | Trasladar un diseño Figma a la UI del proyecto. Revisa la adaptación a Roblox. |
| [frontend-design](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/frontend-design/SKILL.md) | Anthropic | Prototipos web de menús, jerarquía y tipografía. |
| [canvas-design](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/canvas-design/SKILL.md) | Anthropic | GFX estáticos, pósteres y material promocional. |
| [roblox-code](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-code/SKILL.md) | SyphoDev | Revisar Luau y separar cliente y servidor. Contrasta sus convenciones con tu framework. |
| [systematic-debugging](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/systematic-debugging/SKILL.md) | obra | Aislar la causa de un fallo reproducible de cámara o UI. |
| [test-driven-development](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/test-driven-development/SKILL.md) | obra | Probar reglas de Lua y Luau con tu propio ejecutor de pruebas. |
| [gh-fix-ci](https://github.com/openai/skills/blob/49f948faa9258a0c61caceaf225e179651397431/skills/.curated/gh-fix-ci/SKILL.md) | OpenAI | Investigar un fallo de GitHub Actions con GitHub CLI. |

### Cómo contribuir

[Abre una propuesta](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/issues/new) con el enlace a la herramienta, su autor, el cliente que probaste y un ejemplo. Explica qué permisos y pagos necesita.

[↑ GAME-ART-SKILLS](README.md) · [**Descargar las 20 ↓**](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/raw/refs/heads/main/game-art-pack.zip)
