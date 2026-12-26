[← GAME-ART-SKILLS](README.md) · [Colecciones](COLECCIONES.md) · [Claude y ChatGPT](ASISTENTES.md) · [Plugins](PLUGINS.md) · [Servidores MCP](MCP.md)

# Plugins de producción

**Para usar un asistente**, abre los [plugins de Claude y las skills de Codex](COLECCIONES.md), las [funciones de ChatGPT](ASISTENTES.md) o las [guías de conexión MCP](MCP.md). Para trabajar directamente en el editor, elige una herramienta de esta página.

## Roblox Studio · 21 plugins de Creator Store

Abre la ficha, comprueba el autor y revisa el precio y los permisos. Instala el plugin desde la tienda si sigue disponible. En [Studio](https://create.roblox.com/docs/studio/plugins), empieza sobre una copia y guarda el resultado antes de probar otra herramienta. Los enlaces llevan a las fichas de sus autores, incluso cuando la venta o la distribución han cambiado.

Para reproducir el acceso de la portada, prueba primero una esquina del tejado con Archimedes y GapFill. Duplica el módulo, gíralo y comprueba la junta desde el patio. Para comprobar un efecto de lluvia, usa un único emisor y compara la misma toma con el emisor activado y desactivado.

### Construcción y superficies

| Ficha del plugin | Autor | Primera prueba |
| --- | --- | --- |
| [qCmdUtl](https://create.roblox.com/store/asset/142314093) | Quenty | Alinear una hilera de columnas y comprobar la separación. |
| [Building Tools by F3X](https://create.roblox.com/store/asset/144950355) | GigsD4X | Mover, escalar y rotar una selección de prueba. |
| [Studio Build Suite](https://create.roblox.com/store/asset/260276858) | Fractality | Ajustar un módulo respecto a la pieza contigua. |
| [Archimedes](https://create.roblox.com/store/asset/144938633) | Scriptos | Crear un arco y medir el cierre de la curva. |
| [GapFill & Extrude](https://create.roblox.com/store/asset/165687726) | stravant | Rellenar el espacio entre dos bordes inclinados. |
| [MaterialFlip](https://create.roblox.com/store/asset/166951203) | stravant | Orientar la veta de dos tablones consecutivos. |
| [Resurface](https://create.roblox.com/store/asset/5070921519) | cxmeels | Cambiar el acabado de una cara sin alterar las demás. |
| [Auto Anchor](https://create.roblox.com/store/asset/5551168412) | LegendOJ1 | Comprobar el anclaje de piezas nuevas y excluir las móviles. |

### Personajes y animación

| Ficha del plugin | Autor | Primera prueba |
| --- | --- | --- |
| [RigEdit Lite](https://create.roblox.com/store/asset/1274343708) | Arch_Mage | Revisar el eje de una articulación de prueba. |
| [Rig Editor](https://create.roblox.com/store/asset/2908380847) | goro7 | Construir una cadena corta de articulaciones y probar una pose. |
| [Moon Animator 2](https://create.roblox.com/store/asset/4725618216) | xsixx | Sincronizar una pose de contacto con la cámara. |
| [Legacy Animation Editor](https://create.roblox.com/store/asset/1882309978) | buildthomas | Examinar una animación antigua en una copia compatible. |
| [Blender rig exporter/animation importer](https://create.roblox.com/store/asset/716953901) | Den_S | Exportar el rig e importar una postura desde Blender. |
| [RBXMonkey · Blender Animations](https://create.roblox.com/store/asset/16708835782) | CAUTlONED | Comparar la duración y la orientación tras importar una animación. |

### Efectos visuales

| Ficha del plugin | Autor | Primera prueba |
| --- | --- | --- |
| [VFX Suite](https://create.roblox.com/store/asset/14328968969) | PrimeVoxel | Seleccionar un ParticleEmitter y probar el retraso de emisión. |
| [VFX Editor](https://create.roblox.com/store/asset/18800449515) | VirtualButFake | Revisar una capa de un efecto y su tiempo de vida. |
| [Ros Particle Editor](https://create.roblox.com/store/asset/8813198599) | rodele1i | Examinar la trayectoria de las partículas. |
| [ZonitoVisuals](https://create.roblox.com/store/asset/16908021877) | Z0nito | Comprobar la versión disponible y el canal de actualizaciones del autor. |

### Interfaz, etiquetas y código

| Ficha del plugin | Autor | Primera prueba |
| --- | --- | --- |
| [AutoScale Lite](https://create.roblox.com/store/asset/1496745047) | ZacBytes | Comparar posiciones y tamaños entre móvil y escritorio. |
| [Tag Editor](https://create.roblox.com/store/asset/948084095) | Sweetheartichoke | Etiquetar una pieza y comprobar su grupo en CollectionService. |
| [Rojo](https://create.roblox.com/store/asset/13916111004) | Rojo Foundation | Revisar el árbol y las rutas del proyecto antes de sincronizar. |

**Nota sobre Rojo.** El archivo [default.project.json](default.project.json) conserva la configuración de MortalGGG57. Apunta a `src/shared`, `src/server` y `src/client`, carpetas ausentes en este catálogo. Para sincronizar, abre el proyecto de tu experiencia y revisa su propio árbol en [Rojo](https://rojo.space/docs/).

## Conexiones de Studio y Blender

| Complemento | Cómo empezar | Qué revisar |
| --- | --- | --- |
| [Roblox Studio para asistentes](https://github.com/Roblox/roblox-studio-agent-plugin) | Habilita el servidor integrado y comprueba el lugar abierto. | [Conexión oficial](MCP.md#studio) |
| [Roblox Studio MCP de Chrrxs](https://github.com/Chrrxs/robloxstudio-mcp) | Empareja su plugin con la misma versión del servidor. | [Pruebas de ejecución](MCP.md#chrrxs) |
| [Ropilot](https://ropilot.ai/) | Revisa la cuenta, el plan y el proyecto en el panel del proveedor. | Pide identificar el lugar antes de permitir cambios. |
| [Roblox para Blender](https://github.com/Roblox/roblox-blender-plugin) | Revisa el objeto seleccionado y el propietario de destino. | Comprueba si una subida actualizaría un paquete que ya está en uso. |
| [MCP for Blender](https://github.com/ahujasid/mcp-for-blender) | Activa el complemento en Blender y conecta el cliente. | [Prueba de lectura de la escena](MCP.md#blender) |
| BlenderGPT | Busca el complemento en las preferencias de Blender. | Comprueba la versión y los permisos antes de conectar su agente. |

Para revisar una exportación sin subirla, vuelve a importar el archivo en una escena vacía y compara escala, orientación y pivote con el original.

[Guía de herramientas](HERRAMIENTAS.md) · [Pruebas de las skills](EJEMPLOS.md)
