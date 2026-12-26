[← GAME-ART-SKILLS](README.md) · [Colecciones](COLECCIONES.md) · [Claude y ChatGPT](ASISTENTES.md) · [Plugins](PLUGINS.md) · [Servidores MCP](MCP.md)

# Colecciones de arte y desarrollo

Las [20 skills propias](README.md#skills) siguen en su paquete original. Estas tres colecciones se descargan por separado. Los enlaces de cada tabla abren la versión del autor que corresponde a la descarga.

| Colección | Archivo | Descargas | Primera prueba |
| --- | --- | ---: | --- |
| [Blender · 95](#blender) | [Plugin ZIP](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/blender-skills.zip) | ![Descargas · blender-skills.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/blender-skills.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) | Revisa la silueta y los pivotes de la puerta del patio. |
| [Roblox · 18](#roblox) | [Plugin ZIP](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/roblox-ai-skills.zip) | ![Descargas · roblox-ai-skills.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/roblox-ai-skills.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) | Comprueba si hay dos rutas jugables hasta la escalera. |
| [Astra · 29](#astra) | [ZIP del autor](https://codeload.github.com/nikunjkothiya/gpt-6-astra-skills/zip/c9e2b62c00be395c96c93979193b020c92e763b4) | Externo | Compara el contraste del HUD sobre piedra clara y sombra. |

**Instalación.** En Claude, usa la opción de cargar un plugin para los dos primeros ZIP si tu cliente la ofrece. En Claude Code o Codex puedes descomprimirlos y copiar las carpetas necesarias desde `skills/` a `.claude/skills/` o `.agents/skills/` del proyecto. Conserva los archivos de apoyo y las carpetas hermanas que use cada flujo. Para las tareas que necesitan agentes de Roblox, conserva también `agents/` y sigue la guía de SyphoDev. En ChatGPT revisa las [opciones de importación](https://help.openai.com/en/articles/20001066-skills-in-chatgpt) de tu espacio.

**Primera invocación.** En Claude Code, si instalaste los plugins completos, prueba `/blender-skills:lighting` o `/roblox-ai-skills:roblox-map`. Si copiaste las carpetas individuales al proyecto, prueba `/lighting` en Claude Code o `$lighting` en Codex. Pide una sola comprobación y confirma qué archivos o escenas tiene abiertos el asistente.

Antes de activar una colección, revisa sus dependencias. Los dos ZIP de plugins incluyen un manifiesto de Claude y conservan el cuerpo de las skills originales con cabeceras adaptadas. Para empezar, selecciona una sola tarea y pide una propuesta sin cambios. Conectar Blender o Studio es un [paso independiente](MCP.md).

<a name="blender"></a>

## Blender · 95 skills

[arjun988 · Blender Skills 1.3.0](https://github.com/arjun988/blender-skills/tree/7b6c2b12b00c9774d4e504f785db32ce9761f250) · [Licencia MIT](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/LICENSE) · [Descargar plugin](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/blender-skills.zip)

Para la portada prueba `environment-artist` y `lighting`. Pide identificar el camino desde la plaza hacia el portón y comprobar si la escalera se distingue al pasar la captura a escala de grises.

### Dirección, construcción y revisión

| Skill | Qué comprobar |
| --- | --- |
| [blender-director](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/blender-director/SKILL.md) | Planificar el orden de trabajo a partir de una referencia. |
| [blender-modeler](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/blender-modeler/SKILL.md) | Pasar de grandes volúmenes a una silueta que se lea a distancia. |
| [prop-artist](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/prop-artist/SKILL.md) | Modelar un objeto y verificar escala, agarre y pivote. |
| [hard-surface](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/hard-surface/SKILL.md) | Controlar biseles y reflejos en piezas mecánicas. |
| [vehicle-artist](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/vehicle-artist/SKILL.md) | Alinear ruedas, ejes y paneles de un vehículo. |
| [environment-artist](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/environment-artist/SKILL.md) | Organizar terreno, escala y puntos de interés. |
| [archviz](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/archviz/SKILL.md) | Representar arquitectura con proporciones coherentes. |
| [scene-assembly](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/scene-assembly/SKILL.md) | Integrar colecciones y comprobar las transformaciones. |
| [set-dressing](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/set-dressing/SKILL.md) | Distribuir atrezzo sin ocultar el recorrido. |
| [vegetation-artist](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/vegetation-artist/SKILL.md) | Variar troncos, hojas y densidad de una misma especie. |
| [geometry-nodes](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/geometry-nodes/SKILL.md) | Repartir instancias mediante atributos y máscaras. |
| [procedural-modeling](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/procedural-modeling/SKILL.md) | Construir variantes con parámetros y modificadores. |
| [meshy-3d](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/meshy-3d/SKILL.md) | Evaluar una malla generada con Meshy antes de retocarla. Requiere servicio externo. |
| [qa-review](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/qa-review/SKILL.md) | Inspeccionar el modelo terminado y ordenar los defectos por impacto. |

### Personajes y simulación

| Skill | Qué comprobar |
| --- | --- |
| [character-artist](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/character-artist/SKILL.md) | Ajustar proporciones y silueta del personaje. |
| [character-archetypes](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/character-archetypes/SKILL.md) | Diferenciar roles mediante postura, formas y vestuario. |
| [creature-artist](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/creature-artist/SKILL.md) | Comprobar apoyos, articulaciones y locomoción de una criatura. |
| [sculpting](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/sculpting/SKILL.md) | Separar formas primarias de pliegues y detalle superficial. |
| [retopology](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/retopology/SKILL.md) | Redibujar bucles alrededor de articulaciones. |
| [hair-groom](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/hair-groom/SKILL.md) | Organizar mechones siguiendo el crecimiento del pelo. |
| [cloth-sim](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/cloth-sim/SKILL.md) | Ajustar anclajes y colisiones de una prenda. |
| [rigging](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/rigging/SKILL.md) | Revisar jerarquía ósea, pesos y límites. |
| [animation](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/animation/SKILL.md) | Corregir poses, apoyos y ritmo de una acción. |
| [physics-sim](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/physics-sim/SKILL.md) | Revisar masas, contacto y estabilidad de una simulación. |
| [vfx-fx](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/vfx-fx/SKILL.md) | Coordinar partículas y otros efectos con el movimiento. |

### Superficies, cámara y salida

| Skill | Qué comprobar |
| --- | --- |
| [uv-workflow](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/uv-workflow/SKILL.md) | Distribuir islas UV y revisar costuras con una cuadrícula. |
| [texture-workflow](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/texture-workflow/SKILL.md) | Preparar mapas de textura y revisar canales. |
| [materials](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/materials/SKILL.md) | Ajustar color base, rugosidad y respuesta a la luz. |
| [lookdev](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/lookdev/SKILL.md) | Comparar acabados con encuadre e iluminación constantes. |
| [lighting](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/lighting/SKILL.md) | Separar fondo, sujeto y sombras con luz. |
| [camera-cinematography](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/camera-cinematography/SKILL.md) | Elegir distancia focal, encuadre y trayectoria. |
| [rendering](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/rendering/SKILL.md) | Ajustar muestreo, ruido y tiempo de render. |
| [compositing](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/compositing/SKILL.md) | Combinar pases y graduar color sin perder detalle. |
| [asset-optimization](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/asset-optimization/SKILL.md) | Reducir geometría y memoria conservando el contorno. |
| [collision-proxy](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/collision-proxy/SKILL.md) | Construir una colisión simple y probar el paso. |
| [lod-pipeline](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/lod-pipeline/SKILL.md) | Preparar niveles de detalle y comprobar las transiciones. |
| [export-pipeline](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/export-pipeline/SKILL.md) | Reimportar el archivo y comprobar unidades y ejes. |
| [unity-export](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/unity-export/SKILL.md) | Revisar escala y materiales en Unity. |
| [unreal-export](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/unreal-export/SKILL.md) | Preparar la entrega de mallas para Unreal Engine. |
| [godot-export](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/godot-export/SKILL.md) | Verificar jerarquía y orientación al importar en Godot. |

### Estilos y medios

| Skill | Qué comprobar |
| --- | --- |
| [realistic-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/realistic-style/SKILL.md) | Comparar escala, luz y materiales con una referencia real. |
| [stylized-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/stylized-style/SKILL.md) | Exagerar formas manteniendo reglas visuales comunes. |
| [lowpoly-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/lowpoly-style/SKILL.md) | Construir una silueta clara con pocas caras. |
| [voxel-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/voxel-style/SKILL.md) | Mantener tamaños de celda y alineación de bloques. |
| [isometric-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/isometric-style/SKILL.md) | Configurar una vista ortográfica legible. |
| [minimalist-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/minimalist-style/SKILL.md) | Reducir detalle y limitar la paleta. |
| [hand-painted-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/hand-painted-style/SKILL.md) | Pintar luces y sombras en la textura. |
| [painterly-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/painterly-style/SKILL.md) | Trabajar masas de color y huella de pincel. |
| [cartoon-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/cartoon-style/SKILL.md) | Simplificar volúmenes y exagerar expresiones. |
| [anime-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/anime-style/SKILL.md) | Controlar bandas de sombra, brillos y contorno. |
| [manga-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/manga-style/SKILL.md) | Traducir el volumen a tinta y tramas. |
| [comic-book-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/comic-book-style/SKILL.md) | Separar planos con tinta, color y semitonos. |
| [chibi-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/chibi-style/SKILL.md) | Estilizar proporciones y mantener expresividad. |
| [vector-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/vector-style/SKILL.md) | Priorizar curvas limpias y rellenos planos. |
| [stop-motion-craft-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/stop-motion-craft-style/SKILL.md) | Simular miniaturas y movimiento fotograma a fotograma. |
| [pixel-art-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/pixel-art-style/SKILL.md) | Controlar escala del píxel y paleta. |
| [hd-2d-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/hd-2d-style/SKILL.md) | Integrar sprites en un entorno tridimensional. |
| [retro-8bit-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/retro-8bit-style/SKILL.md) | Diseñar con restricciones de color y resolución. |
| [retro-16bit-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/retro-16bit-style/SKILL.md) | Organizar capas y sombreado de estética de 16 bits. |
| [visual-console-eras](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/visual-console-eras/SKILL.md) | Comparar rasgos visuales entre generaciones de consolas. |
| [frutiger-aero-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/frutiger-aero-style/SKILL.md) | Combinar transparencias, agua y reflejos pulidos. |
| [neon-retrofuturism](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/neon-retrofuturism/SKILL.md) | Equilibrar neón y superficies oscuras. |
| [noir-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/noir-style/SKILL.md) | Diseñar sombras gráficas y contraluces. |

### Mundos y atmósferas

| Skill | Qué comprobar |
| --- | --- |
| [fantasy-worlds](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/fantasy-worlds/SKILL.md) | Relacionar arquitectura, paisaje y elementos fantásticos. |
| [historical-worlds](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/historical-worlds/SKILL.md) | Comprobar coherencia de época en materiales y utilería. |
| [sci-fi-punk-worlds](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/sci-fi-punk-worlds/SKILL.md) | Diferenciar tecnología, desgaste y señalética por zona. |
| [apocalypse-worlds](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/apocalypse-worlds/SKILL.md) | Dar continuidad al daño y al abandono de una zona. |
| [biome-worlds](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/biome-worlds/SKILL.md) | Combinar terreno, clima y vegetación por bioma. |
| [brutalist-mood](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/brutalist-mood/SKILL.md) | Trabajar masas de hormigón y escala monumental. |
| [cozy-wholesome-mood](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/cozy-wholesome-mood/SKILL.md) | Conseguir calidez con proporciones, color y luz. |
| [dark-gritty-mood](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/dark-gritty-mood/SKILL.md) | Distribuir desgaste y suciedad sin perder lectura. |
| [dream-surreal-mood](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/dream-surreal-mood/SKILL.md) | Alterar escala y espacio con una lógica de sueño. |
| [dream-weirdcore-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/dream-weirdcore-style/SKILL.md) | Construir escenas extrañas con motivos cotidianos. |
| [liminal-space-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/liminal-space-style/SKILL.md) | Crear inquietud con espacios de tránsito vacíos. |
| [horror-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/horror-style/SKILL.md) | Dosificar visibilidad y contraste para generar tensión. |
| [indie-horror-aesthetics](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/indie-horror-aesthetics/SKILL.md) | Elegir recursos de terror para una producción pequeña. |
| [analog-found-footage-horror](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/analog-found-footage-horror/SKILL.md) | Simular defectos de captura y textura de vídeo. |
| [psx-horror-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/psx-horror-style/SKILL.md) | Combinar baja resolución y geometría de consola clásica. |
| [cosmic-eldritch-horror](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/cosmic-eldritch-horror/SKILL.md) | Sugerir escala desconocida mediante perspectiva. |
| [folk-horror-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/folk-horror-style/SKILL.md) | Combinar paisaje rural y motivos rituales. |
| [mascot-puppet-horror](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/mascot-puppet-horror/SKILL.md) | Contrastar materiales de juguete y actuación inquietante. |
| [body-horror-style](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/body-horror-style/SKILL.md) | Explorar transformaciones de silueta y anatomía fantástica. |

### Dirección visual por género

| Skill | Qué comprobar |
| --- | --- |
| [genre-action-combat](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/genre-action-combat/SKILL.md) | Priorizar lectura de alcance, movimientos y ataques. |
| [genre-card-party-idle](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/genre-card-party-idle/SKILL.md) | Separar piezas, manos y recompensas en pantalla. |
| [genre-metroidvania-roguelike](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/genre-metroidvania-roguelike/SKILL.md) | Distinguir salas, rutas y zonas de retorno. |
| [genre-narrative-vn](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/genre-narrative-vn/SKILL.md) | Enmarcar personajes y reservar espacio para diálogos. |
| [genre-open-world-sandbox](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/genre-open-world-sandbox/SKILL.md) | Crear puntos reconocibles a grandes distancias. |
| [genre-puzzle-platformer](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/genre-puzzle-platformer/SKILL.md) | Distinguir superficies transitables y objetos interactivos. |
| [genre-racing-sports](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/genre-racing-sports/SKILL.md) | Hacer legibles las curvas y los límites a velocidad. |
| [genre-rpg](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/genre-rpg/SKILL.md) | Diferenciar regiones, facciones y equipo. |
| [genre-shooter](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/genre-shooter/SKILL.md) | Marcar coberturas y líneas de visión. |
| [genre-soulslike](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/genre-soulslike/SKILL.md) | Enmarcar encuentros, atajos y señales de ataque. |
| [genre-stealth](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/genre-stealth/SKILL.md) | Comunicar exposición, sombra y rutas de evasión. |
| [genre-strategy-sim](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/genre-strategy-sim/SKILL.md) | Mantener unidades y recursos legibles a varias escalas. |
| [genre-survival](https://github.com/arjun988/blender-skills/blob/7b6c2b12b00c9774d4e504f785db32ce9761f250/.claude/skills/genre-survival/SKILL.md) | Diferenciar refugios, peligros y recursos aprovechables. |

<a name="roblox"></a>

## Roblox · 18 skills

[Canal de SyphoDev](https://www.youtube.com/@SyphoDev) · [Proyecto y requisitos](https://github.com/SyphoDev-yt/roblox-ai-skills/tree/cf6891a952c9dff7c6d102fc4fcedac8947bb90c) · [Licencia de distribución gratuita](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/LICENSE.txt) · [Descargar plugin](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/roblox-ai-skills.zip)

Este plugin incluye siete agentes, scripts y recursos. Algunas instrucciones contemplan instalar herramientas, modificar archivos, usar servicios externos o publicar. Revisa cada operación y define su alcance antes de ejecutarla. Conserva el framework, los remotos y la persistencia del proyecto. El servidor debe validar las acciones que afectan al progreso.

Para probar `roblox-map`, pide dos rutas por el patio de la portada, sus distancias estimadas y los puntos donde un solo ataque bloquearía ambos accesos. Usa una copia si vas a editar.

### Inicio y planificación

| Skill | Qué comprobar |
| --- | --- |
| [roblox-skills-setup](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-skills-setup/SKILL.md) | Comprobar dependencias. Revisa las rutas antes de crear archivos locales. |
| [roblox-game-ideas](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-game-ideas/SKILL.md) | Generar conceptos y anotar qué supuestos falta verificar. |
| [roblox-market-research](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-market-research/SKILL.md) | Buscar juegos comparables y contrastar la fecha de sus datos. |
| [game-feasibility](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/game-feasibility/SKILL.md) | Estimar riesgos de producción y coste del primer prototipo. |
| [create-roblox-game](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/create-roblox-game/SKILL.md) | Coordinar las etapas de desarrollo. Define el punto de parada antes de invocarla. |
| [roblox-build-orchestrator](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-build-orchestrator/SKILL.md) | Registrar duración y resultado de cada etapa de construcción. |
| [obsidian-brain](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/obsidian-brain/SKILL.md) | Conservar decisiones de proyecto en una carpeta de Obsidian autorizada. |

### Producción y pruebas

| Skill | Qué comprobar |
| --- | --- |
| [roblox-code](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-code/SKILL.md) | Revisar Luau, límites cliente-servidor y pruebas de lógica. |
| [roblox-map](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-map/SKILL.md) | Comprobar recorridos y coberturas en un modelo simplificado. |
| [roblox-3d-model](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-3d-model/SKILL.md) | Generar un modelo con Blender y verificar dimensiones tras exportar. |
| [roblox-animation](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-animation/SKILL.md) | Comprobar poses y apoyos de un rig R6 o R15. |
| [roblox-cutscene](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-cutscene/SKILL.md) | Alinear encuadres, eventos y retorno del control al jugador. |
| [roblox-texture-gen](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-texture-gen/SKILL.md) | Preparar una operación de texturizado en Studio. Verifica el consumo antes de ejecutar. |
| [roblox-ui](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-ui/SKILL.md) | Pasar de una especificación a una interfaz y probarla en distintos tamaños. |
| [roblox-vfx](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-vfx/SKILL.md) | Previsualizar un ataque y comprobar la duración de sus capas. |
| [roblox-sfx](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-sfx/SKILL.md) | Localizar efectos sonoros y comprobar permisos de uso en la experiencia. |
| [roblox-liveops](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-liveops/SKILL.md) | Definir eventos de incorporación y progresión antes del lanzamiento. |
| [roblox-game-health](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-game-health/SKILL.md) | Buscar abandonos en los datos del juego usando acceso de lectura. |

<a name="astra"></a>

## Astra · 29 skills de diseño visual

[Visual Engineering Intelligence 1.4.0 · nikunjkothiya](https://github.com/nikunjkothiya/gpt-6-astra-skills/tree/c9e2b62c00be395c96c93979193b020c92e763b4) · [Descargar del autor](https://codeload.github.com/nikunjkothiya/gpt-6-astra-skills/zip/c9e2b62c00be395c96c93979193b020c92e763b4) · [Instalación](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/install-visual-engineering/SKILL.md)

Descarga el proyecto completo y conserva juntas las 29 carpetas de `skills/` y sus 57 referencias. El paquete se enlaza en origen porque esta versión no incluye una licencia general de redistribución. Para un HUD de Roblox adapta los criterios visuales a Studio. Los ejemplos de navegador, WebGL y Three.js necesitan su propio entorno.

### Diseño de interfaces

| Skill | Qué comprobar |
| --- | --- |
| [visual-engineering-intelligence](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/visual-engineering-intelligence/SKILL.md) | Elegir especialistas según la pieza y las pruebas necesarias. |
| [visual-direction](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/visual-direction/SKILL.md) | Fijar intención, referencias y límites del estilo. |
| [visual-composition](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/visual-composition/SKILL.md) | Ordenar foco, jerarquía y espacio. |
| [visual-reconstruction](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/visual-reconstruction/SKILL.md) | Medir una referencia y comparar el resultado. |
| [visual-storytelling](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/visual-storytelling/SKILL.md) | Organizar lo que se revela en cada paso. |
| [award-craft](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/award-craft/SKILL.md) | Refinar un concepto de sitio web y comprobarlo en una sección. |
| [color-system](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/color-system/SKILL.md) | Asignar colores a funciones y estados. |
| [design-tokens](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/design-tokens/SKILL.md) | Compartir medidas y valores entre componentes. |
| [typography-system](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/typography-system/SKILL.md) | Ajustar escala de texto, peso e interlineado. |
| [component-craft](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/component-craft/SKILL.md) | Revisar variantes, contenido y estados de un componente. |
| [interaction-design](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/interaction-design/SKILL.md) | Definir acciones, respuesta y recuperación de errores. |
| [responsive-composition](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/responsive-composition/SKILL.md) | Adaptar orden y densidad a diferentes pantallas. |
| [visual-accessibility](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/visual-accessibility/SKILL.md) | Revisar contraste, foco y alternativas al movimiento. |
| [visual-qa](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/visual-qa/SKILL.md) | Comparar capturas y comprobar los flujos principales. |
| [visual-performance](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/visual-performance/SKILL.md) | Medir coste de efectos y respuesta de la interfaz. |

### Movimiento y 3D

| Skill | Qué comprobar |
| --- | --- |
| [motion-intelligence](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/motion-intelligence/SKILL.md) | Elegir qué cambio debe explicar la animación. |
| [motion-engineering](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/motion-engineering/SKILL.md) | Ajustar tiempos e interpolación de las transiciones. |
| [interactive-motion](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/interactive-motion/SKILL.md) | Vincular arrastre, gesto o desplazamiento con respuesta visual. |
| [cinematic-web](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/cinematic-web/SKILL.md) | Coordinar desplazamiento, cámara y ritmo en la web. |
| [assembly-choreography](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/assembly-choreography/SKILL.md) | Planear el montaje de piezas sin intersecciones. |
| [geometric-reasoning](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/geometric-reasoning/SKILL.md) | Medir proporciones, cortes y curvatura. |
| [spatial-reasoning](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/spatial-reasoning/SKILL.md) | Comprobar posiciones, profundidad y oclusión. |
| [object-structure](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/object-structure/SKILL.md) | Separar componentes y situar pivotes de articulación. |
| [material-reasoning](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/material-reasoning/SKILL.md) | Distinguir materiales por su respuesta a la luz. |
| [lighting-design](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/lighting-design/SKILL.md) | Definir luz principal, relleno y contorno. |
| [camera-composition](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/camera-composition/SKILL.md) | Elegir lente, distancia y punto de vista. |
| [rendering-judgment](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/rendering-judgment/SKILL.md) | Identificar defectos de sombreado y composición. |
| [procedural-webgl](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/procedural-webgl/SKILL.md) | Generar patrones y formas mediante shaders. |
| [threejs-engineering](https://github.com/nikunjkothiya/gpt-6-astra-skills/blob/c9e2b62c00be395c96c93979193b020c92e763b4/skills/threejs-engineering/SKILL.md) | Organizar una escena Three.js y liberar recursos al cerrarla. |

[Volver a las descargas](COLECCIONES.md) · [Ver las 20 skills propias](SKILLS.md)
