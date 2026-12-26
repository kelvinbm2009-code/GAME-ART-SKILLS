<p align="center"><a href="README.md">Español</a> &nbsp; · &nbsp; <a href="EN.md">English</a> &nbsp; · &nbsp; <a href="DE.md">Deutsch</a> &nbsp; · &nbsp; <a href="FR.md">Français</a> &nbsp; · &nbsp; <a href="RU.md">Русский</a></p>

[← GAME-ART-SKILLS](README.md) · [Tutorial del metro](README.md#metro) · [20 skills](README.md#skills) · [17 recomendaciones externas](README.md#market)

[Colecciones de arte](COLECCIONES.md) · [Claude y ChatGPT](ASISTENTES.md) · [Plugins](PLUGINS.md) · [Servidores MCP](MCP.md)

# Qué instalar según tu proyecto

Elige una herramienta que dé acceso al material que quieres modificar y una skill que explique cómo revisarlo. Si solo tienes una imagen, empieza con la crítica visual del chat y añade conexiones cuando necesites abrir la escena.

| Tarea | Primera combinación | Qué debería devolver |
| --- | --- | --- |
| Props y armas | Blender + `blender-props` | Medidas, pivote y comprobación de exportación. |
| Mapas | Roblox Studio + `roblox-entornos` | Recorrido jugable, escala y revisión de colisiones. |
| Ataques | Studio + `vfx-impacto` + `animacion-acciones` | Fotograma de contacto y tiempos de cada capa. |
| Menús | Figma MCP + `ui-inventario` | Componentes con estados y navegación. |
| Combate móvil | Emulador de Studio + `hud-combate` | Distribución comprobada con los controles táctiles. |
| Miniaturas | Cycles + `gfx-portadas` | Una imagen que se entiende al reducirla. |

## Blender

**[API de Python de Blender](https://docs.blender.org/api/current/)** · Si empiezas desde un chat, pide un script para crear una escena de prueba. Indica tu versión de Blender, las dimensiones y la ubicación del pivote. Revisa el script y ejecútalo en un archivo nuevo.

**[MCP for Blender de ahujasid](https://github.com/ahujasid/mcp-for-blender)** · Alternativa comunitaria para inspeccionar y manipular escenas. Su documentación incluye configuración de Claude Code y Codex. Requiere el complemento correspondiente en Blender y su servidor. Elige una integración y prueba que funcione antes de instalar otra.

1. Abre una copia de una escena de prueba. Sigue las instrucciones del proyecto elegido para habilitar el complemento y conectar el cliente.
2. Prueba con «Enumera los objetos visibles y sus dimensiones. No modifiques la escena».
3. Cuando la lista coincida, pide una vista del objeto desde el frente y desde un lateral. Comprueba qué eje apunta hacia delante y dónde se encuentra el origen.

Algunas integraciones pueden ejecutar Python. Revisa la procedencia, los permisos y las opciones de telemetría antes de conectar trabajos privados. Para GFX, consulta [Cycles](https://docs.blender.org/manual/en/latest/render/cycles/index.html).

## Roblox Studio

**[Plugin oficial de Roblox para agentes](https://github.com/Roblox/roblox-studio-agent-plugin)** · Conecta clientes compatibles al [servidor MCP integrado en Studio](https://create.roblox.com/docs/studio/mcp).

| Cliente local | Dónde empezar |
| --- | --- |
| Claude Code | Ejecuta `/plugin` y busca **Roblox Studio**. |
| Claude Cowork | Busca **Roblox Studio** en el catálogo de plugins. |
| ChatGPT de escritorio | Abre **Plugins**, busca **Roblox Studio** y abre un chat nuevo después de instalarlo. |
| Codex CLI | Añade el catálogo con `codex plugin marketplace add Roblox/roblox-studio-agent-plugin` y selecciona Roblox Studio en `/plugins`. |

Abre un lugar de prueba. En el asistente de Studio revisa **Settings → MCP Servers** y habilita el servidor. Para ChatGPT y Codex, revisa también **Quick Connect** en ese panel. Abre una sesión nueva y pide que identifique el lugar y enumere las carpetas de Workspace sin editar. Si aparecen varios lugares, selecciona el correcto antes de continuar.

El servidor se ejecuta en el ordenador. Desde el navegador o el móvil puedes planificar, revisar capturas y preparar Luau. Para actuar sobre una sesión local de Studio usa uno de los clientes compatibles de la tabla.

### Herramientas que ya vienen en el motor

| Recurso | Cuándo usarlo |
| --- | --- |
| [Importador 3D](https://create.roblox.com/docs/studio/importer) y [especificaciones de mallas](https://create.roblox.com/docs/art/modeling/specifications) | Comprobar escala, jerarquía, texturas y presupuesto de cada malla antes de insertar un conjunto. |
| [Emisores y flipbooks](https://create.roblox.com/docs/effects/particle-emitters) | Crear chispas o humo animado. Deja separación entre fotogramas para reducir el sangrado de textura. |
| [Editor de animación](https://create.roblox.com/docs/animation/editor) | Ajustar apoyos y comprobar el momento de contacto de una acción. |
| [Contenedores de pantalla](https://create.roblox.com/docs/ui/on-screen-containers) y [modos de prueba](https://create.roblox.com/docs/studio/testing-modes) | Revisar zonas seguras, recortes y controles en móvil. |
| [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler) | Comparar el coste por fotograma de una misma escena con el efecto activado y desactivado. |

## Interfaces y GFX

- **[Figma MCP](https://developers.figma.com/docs/figma-mcp-server/)**, de Figma. Conecta un archivo que puedas compartir. Pide la estructura y las variables de una pantalla antes de traducirlas a componentes. Para llevarla a Roblox, define por separado anclajes, escalado y estados de interacción.
- **[Playwright MCP](https://github.com/microsoft/playwright-mcp)**, de Microsoft. Útil cuando el menú se ha prototipado en una web. Prueba el foco, el cierre de modales y los tamaños estrechos. La versión de Roblox se comprueba en Studio.
- **[Context7](https://github.com/upstash/context7)**, de Upstash. Consulta documentación de bibliotecas desde el asistente. Usa nombres públicos y preguntas técnicas, sin pegar credenciales o trozos privados del juego. Comprueba las API del motor en Creator Hub.

### Más recursos de diseño y programación

| Fuente | Skill | Uso |
| --- | --- | --- |
| [Anthropic](https://github.com/anthropics/skills/tree/main/skills/frontend-design) | `frontend-design` | Prototipos de interfaz web con una dirección visual definida. |
| [Anthropic](https://github.com/anthropics/skills/tree/main/skills/canvas-design) | `canvas-design` | Carteles, composiciones y piezas gráficas estáticas. |
| [Anthropic](https://github.com/anthropics/skills/tree/main/skills/algorithmic-art) | `algorithmic-art` | Estudios generativos de patrones, partículas y formas. |
| [Figma](https://github.com/figma/mcp-server-guide/blob/main/skills/figma-generate-design/SKILL.md) | `figma-generate-design` | Construcción de vistas con los componentes disponibles en el archivo de diseño. |
| [OpenAI](https://github.com/openai/skills) | Catálogo de skills | Buscar flujos complementarios para Codex y revisar sus dependencias. |

Estos enlaces apuntan a proyectos externos. La guía no instala sus servidores ni distribuye su código. Comprueba la licencia, los permisos y los posibles costes de cada servicio antes de activarlo. Si una herramienta solicita acceso para publicar, generar recursos de pago o escribir en el proyecto, revisa la operación concreta.

[Volver al tutorial](TUTORIAL.md) · [Ver las skills propias](SKILLS.md)

## Elegir una skill externa

[Abre la selección de 17 skills](README.md#market). Para un kit urbano empieza por `blender-environment-kits`. Para un HUD de Roblox empieza por `roblox-ui` si usas Rojo, o por `figma-generate-design` si trabajas primero en Figma. Para Luau comprueba que las convenciones de `roblox-code` coinciden con tu proyecto antes de incorporar cambios.

En cada enlace, abre el directorio que contiene `SKILL.md` y comprueba qué otras carpetas y scripts necesita. Si un paquete incluye herramientas locales, consulta el procedimiento de su autor. En un chat sin acceso a esas herramientas puedes usar la lista de comprobaciones y pedir una revisión de una captura. Para código privado utiliza ejemplos mínimos sin credenciales.

[Lua](https://www.lua.org/manual/5.4/) · [Tipos de Luau](https://luau.org/types/) · [Raycasting](https://create.roblox.com/docs/workspace/raycasting) · [Validación en el servidor](https://create.roblox.com/docs/scripting/security/client-server-boundary)
