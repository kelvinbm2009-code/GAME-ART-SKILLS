[← GAME-ART-SKILLS](README.md) · [Colecciones](COLECCIONES.md) · [Claude y ChatGPT](ASISTENTES.md) · [Plugins](PLUGINS.md) · [Servidores MCP](MCP.md)

# Conectar herramientas por MCP

Una skill orienta el trabajo. Un servidor MCP permite al asistente consultar datos o actuar sobre una aplicación. Conecta solo el servidor necesario y prueba la lectura antes de editar. En una aplicación de escritorio, comprueba los permisos del proyecto y la cuenta activa.

| Quiero… | Servidor | Primera comprobación |
| --- | --- | --- |
| Consultar una experiencia abierta | [Roblox Studio](#studio) | Coinciden la ventana y el lugar. |
| Inspeccionar una escena 3D | [Blender](#blender) | Coinciden la selección y sus dimensiones. |
| Depurar una partida de prueba | [Roblox Studio MCP de Chrrxs](#chrrxs) | El plugin y el servidor se reconocen. |
| Leer archivos de una carpeta | [Filesystem](#filesystem) | Solo aparece la carpeta autorizada. |
| Organizar una decisión | [Sequential Thinking](#sequential) | El cliente detecta la herramienta. |
| Consultar documentación o revisar una interfaz | [Conexiones opcionales](#extras) | La fuente o el archivo de prueba coincide. |

## Elegir el cliente

- **[Claude Code](https://code.claude.com/docs/en/mcp)** y **[Codex CLI](https://developers.openai.com/codex/mcp/)**. Usa solo la línea de tu cliente. Antes de añadir una conexión, consulta `claude mcp list` o `codex mcp list` para evitar duplicados. Vuelve a abrir la sesión después de cambiar la configuración.
- **Claude Desktop**. Si utilizas un servidor local por comandos, añade su entrada en `mcpServers` desde la configuración de desarrollador. Conserva las demás entradas. Abajo hay un [ejemplo para Windows](#desktop).
- **ChatGPT de escritorio**. Para Studio, sigue el flujo del plugin oficial. La disponibilidad de otras conexiones depende de tu cliente y espacio de trabajo. Los comandos de Codex CLI se ejecutan en una terminal.

Los ejemplos con `npx` son para Windows y fijan las versiones de los paquetes. En macOS y Linux quita `cmd /c`. La primera ejecución puede descargar dependencias. Revisa antes el origen y los permisos. Evita subir rutas de usuario, tokens, claves o archivos de configuración personales a GitHub.

<a name="studio"></a>

## Roblox Studio · servidor oficial

1. Instala el [plugin oficial de Roblox](https://github.com/Roblox/roblox-studio-agent-plugin) para tu asistente. En Codex CLI puedes añadir su catálogo con `codex plugin marketplace add Roblox/roblox-studio-agent-plugin` y elegir Roblox Studio en `/plugins`.
2. Abre un lugar de prueba. En el asistente de Studio entra en **… → Settings → MCP Servers** y activa **Enable Studio as MCP server**. Para ChatGPT y Codex activa también **ChatGPT (codex)** en **Quick Connect**. Abre una sesión nueva.
3. Pide «Usa `list_roblox_studios` y dime qué lugares detectas. Si hay varios, espera a que elija uno. No edites nada». En el lugar elegido, comprueba el estado con `get_studio_state`.

**Si no conecta**, revisa que el cliente sea local, que haya un lugar abierto y que figure `Roblox_Studio` en la lista de conexiones cuando corresponda. En Windows, Studio proporciona su propio lanzador `%LOCALAPPDATA%\Roblox\mcp.bat`. Evita copiar rutas de una versión concreta de Studio. [Guía de Creator Hub](https://create.roblox.com/docs/studio/mcp).

<a name="blender"></a>

## Blender · MCP for Blender

Sigue la [instalación del autor](https://github.com/ahujasid/mcp-for-blender) para disponer de `uvx` y del complemento de Blender. Si usas la configuración automática, comprueba primero si ya registró el servidor. Para añadirlo manualmente al cliente usa una sola línea.

```powershell
claude mcp add blender -- uvx mcp-for-blender
codex mcp add blender -- uvx mcp-for-blender
```

En una escena de prueba abre el panel lateral con **N**, entra en **MCP for Blender** y pulsa **Connect to MCP server**. Pide «Indica el nombre y las dimensiones del objeto seleccionado, sin ejecutar cambios». Compara la respuesta con el panel de transformación.

Si falla, comprueba el complemento activo, que el cliente encuentre `uvx` y que coincidan los puertos. Desconecta el complemento al terminar. Esta integración puede ejecutar Python en Blender.

<a name="chrrxs"></a>

## Roblox Studio MCP · Chrrxs

[Este servidor comunitario](https://github.com/Chrrxs/robloxstudio-mcp) usa su propio plugin de Studio. Sirve para depurar partidas, capturar el visor y comparar servidor y clientes. Requiere Node.js 22 o posterior para la versión del ejemplo.

**Antes de ejecutar**, ten en cuenta que `--auto-install-plugin` instala o actualiza el plugin local al arrancar. Si ya usas el servidor oficial y solo necesitas consultar el proyecto, puedes omitir este paso.

```powershell
claude mcp add robloxstudio-mcp -- cmd /c npx -y @chrrxs/robloxstudio-mcp@3.7.0 --auto-install-plugin
codex mcp add robloxstudio-mcp -- cmd /c npx -y @chrrxs/robloxstudio-mcp@3.7.0 --auto-install-plugin
```

Reinicia Studio tras la instalación y comprueba la conexión del plugin. Pide «Identifica la sesión conectada y enumera los servicios de primer nivel. No inicies una partida». Si no responde, verifica que las versiones coincidan y que el asistente esté usando el servidor correcto. Para probar una partida local puedes dejar las claves de Open Cloud sin configurar.

<a name="filesystem"></a>

## Filesystem · acceso limitado a una carpeta

El [servidor de archivos](https://github.com/modelcontextprotocol/servers/tree/main/src/filesystem) permite limitar la carpeta y los permisos. La versión de ejemplo requiere Node.js 24 o posterior. Sustituye la ruta por una carpeta de prueba que ya exista y contenga un archivo de ejemplo.

```powershell
claude mcp add filesystem -- cmd /c npx -y @modelcontextprotocol/server-filesystem@2.6.0 --read-only "C:\Proyectos\Prueba"
codex mcp add filesystem -- cmd /c npx -y @modelcontextprotocol/server-filesystem@2.6.0 --read-only "C:\Proyectos\Prueba"
```

Pide «Consulta `list_allowed_directories` y enumera el contenido de la carpeta permitida con `list_directory`». Comprueba que ves el archivo de ejemplo. En modo `--read-only`, la lista de herramientas de ese servidor debe excluir `write_file` y `edit_file`. Otros servidores o el propio cliente pueden tener permisos independientes.

<a name="sequential"></a>

## Sequential Thinking · planificación

El [servidor de planificación](https://github.com/modelcontextprotocol/servers/tree/main/src/sequentialthinking) ayuda a revisar una decisión por etapas. La versión del ejemplo requiere Node.js 24 o posterior.

```powershell
claude mcp add sequential-thinking -- cmd /c npx -y @modelcontextprotocol/server-sequential-thinking@2.2.2
codex mcp add sequential-thinking -- cmd /c npx -y @modelcontextprotocol/server-sequential-thinking@2.2.2
```

Verifica que el cliente ofrece `sequentialthinking`. Prueba con «Compara una ruta de 36 studs y otra de 48 a 16 studs/s. Devuelve una tabla con tiempos, exposición y qué falta medir en Studio». Los tiempos esperados son 2,25 s y 3 s. Para medir colisiones o rendimiento necesitas la experiencia abierta.

<a name="desktop"></a>

## Ejemplo para Claude Desktop en Windows

Si ya tienes `mcpServers`, fusiona solo la entrada que falta. Cambia la ruta del ejemplo, guarda y reinicia el cliente. En JSON cada barra invertida de una ruta de Windows se escribe dos veces.

```json
{
  "mcpServers": {
    "filesystem": {
      "command": "cmd",
      "args": ["/c", "npx", "-y", "@modelcontextprotocol/server-filesystem@2.6.0", "--read-only", "C:\\Proyectos\\Prueba"]
    }
  }
}
```

Para retirar una conexión, elimina únicamente su entrada y reinicia el cliente. En las CLI puedes usar `claude mcp remove NOMBRE` o `codex mcp remove NOMBRE`. Un plugin instalado en Studio o Blender se gestiona por separado en su editor.

<a name="extras"></a>

## Conexiones opcionales

| Herramienta | Preparación | Prueba |
| --- | --- | --- |
| [Context7](https://github.com/upstash/context7) | Usa el conector oficial o configura `https://mcp.context7.com/mcp` con las credenciales en el gestor del cliente. | Consulta `/luau-lang/site` sobre iteración de tablas. Verifica las API del motor en [Creator Hub](https://create.roblox.com/docs). |
| [Visual Engineering Intelligence](https://github.com/nikunjkothiya/gpt-6-astra-skills/tree/c9e2b62c00be395c96c93979193b020c92e763b4) | Con Node.js 20 o posterior, en la raíz del proyecto descargado ejecuta `npm ci --omit=dev --ignore-scripts --no-audit --no-fund` y luego `node mcp/config.mjs`. Para Codex añade `--format toml` al segundo comando. | Añade solo la entrada generada y prueba `visual_engineering_list`. La salida de configuración contiene rutas locales. |
| [Figma](https://developers.figma.com/docs/figma-mcp-server/remote-server-installation/) | En un cliente compatible conecta `https://mcp.figma.com/mcp` e inicia sesión. | Pide los estilos de un marco de prueba al que tengas acceso. |
| [Playwright](https://github.com/microsoft/playwright-mcp) | Revisa la versión del paquete `@playwright/mcp` y sigue la configuración oficial para tu cliente. | Abre un prototipo local y comprueba el orden del foco con el teclado. |

### Herramientas integradas de escritorio

En algunos clientes de Codex, `node_repl` permite comprobar un cálculo de JavaScript, `cua_repl` interactúa con ventanas autorizadas y `codex_app` ofrece acciones de la aplicación. El cliente gestiona estas integraciones. Si ya están disponibles puedes pedir una operación de lectura, como identificar la pestaña activa, o verificar el cálculo `48 / 16`. Evita copiar la configuración interna de una instalación a otra.

[Volver a herramientas](HERRAMIENTAS.md) · [Ejemplo del metro](README.md#metro)
