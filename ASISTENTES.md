[← GAME-ART-SKILLS](README.md) · [Colecciones](COLECCIONES.md) · [Claude y ChatGPT](ASISTENTES.md) · [Plugins](PLUGINS.md) · [Servidores MCP](MCP.md)

# Skills de Claude, ChatGPT y Codex

Para instalar herramientas de arte, ve a [Blender, Roblox y Astra](COLECCIONES.md). Esta página recoge las demás funciones por cliente. Una misma etiqueta, como `pdf`, puede corresponder a implementaciones distintas. Las funciones integradas dependen del cliente, la cuenta y el espacio de trabajo. Se indican por nombre para encontrarlas en su aplicación, sin distribuir archivos internos.

## Claude

**Para empezar.** Busca la función en [Claude](https://support.claude.com/en/articles/12512180-use-skills-in-claude) y comprueba qué materiales tiene permiso para leer. En Claude Code, consulta [cómo invocar skills](https://code.claude.com/docs/en/skills). Para estudiar ejemplos públicos, Anthropic mantiene su [repositorio de skills](https://github.com/anthropics/skills).

| Tarea | Skills integradas | Prueba inicial |
| --- | --- | --- |
| Documentación de diseño | `docs`, `docx`, `pdf` | Resume un documento de diseño y marca las decisiones pendientes. |
| Presentación y producción | `pptx`, `xlsx` | Divide los objetos del escenario por coste y fecha de entrega. |
| Archivos compartidos | `google-workspace` | Consulta únicamente una hoja de recursos de prueba. |
| Investigación | `deep-research` | Compara requisitos de importación con fuentes y fechas. |
| Navegación y escritorio | `built-in-browser`, `chrome-browser`, `computer-use` | Comprueba qué pestaña o ventana está activa antes de interactuar. |
| Configuración | `setup-claude`, `setup-cowork`, `skill-creator` | Crea una instrucción reutilizable para revisar un modelo. |
| Continuidad | `import-memory`, `consolidate-memory` | Revisa qué notas se conservarían antes de importar o combinar. |
| Organización | `morning`, `explain-usage` | Prepara un resumen de tareas o consulta el uso de una sesión. |
| Widgets móviles | `android-widget-builder`, `iphone-widget-builder` | Diseña un contador de tareas para la pantalla de inicio. |

Los dos plugins de producción se descargan por separado. [Blender Skills](COLECCIONES.md#blender) incluye 95 especialistas y [Roblox AI Skills](COLECCIONES.md#roblox) incluye 18 skills y siete agentes.

**Entrada incompleta.** La ficha `a` de Claude carece de descripción y apunta a una ruta de ejemplo para un script ausente. La configuración describe un evento `PostToolUse` tras `Write`, `Edit`, `MultiEdit` o `NotebookEdit`. Intenta ejecutar `hook_written_file.py` en modo de comprobación, con un límite de 30 segundos. Se conserva como referencia. Activarla requiere el script y una configuración válida del evento.

## ChatGPT y Codex

Consulta las guías de [skills en ChatGPT](https://help.openai.com/en/articles/20001066-skills-in-chatgpt) y [skills en Codex](https://developers.openai.com/codex/skills/). Si una función solo aparece en un plugin, comprueba que esté habilitado en tu espacio. Para los flujos visuales, abre el [catálogo de Astra](COLECCIONES.md#astra).

| Plugin o función | Skills | Ejemplo de uso |
| --- | --- | --- |
| Imagen y Sound | `imagegen`, `generate-audio` | Preparar un icono o un efecto sonoro original. Revisa los créditos antes de generar. |
| Video Understanding | `video-understanding` | Localizar el fotograma de contacto en una grabación. |
| Visualize | `visualize` | Comparar el tiempo de dos recorridos. |
| Browser y Computer Use | `computer-use` | Revisar el foco de un menú abierto en el navegador o escritorio. |
| Documents y PDF | `documents`, `pdf` | Revisar una guía de arte y su versión para imprimir. |
| Presentations | `presentations` | Presentar tres variantes de iluminación. |
| Spreadsheets | `spreadsheets`, `excel-live-control` | Separar coste de malla y textura en un presupuesto. |
| Template Creator | `template-creator` | Preparar una ficha reutilizable de revisión de objetos. |
| Pages | `write-page`, `page-comments`, `organize-space`, `maintain-space`, `manage-schedules` | Documentar entregas, comentarios y revisiones programadas. |
| Sites | `sites`, `sites-remix` | Crear una galería o adaptar un sitio existente. |
| Pets | `create-pet`, `pets`, `update-pet` | Crear o ajustar un compañero de la aplicación. |
| Gestión de plugins | `plugin-management`, `create-plugin`, `update-plugin`, `prepare-plugin-submission` | Revisar dependencias y preparar la distribución de un plugin. |
| Skills y documentación | `skill-creator`, `skill-installer`, `openai-docs` | Preparar instrucciones, instalarlas y consultar documentación. |

### Componentes que pueden variar entre sesiones

Algunas instalaciones incluyen `plan`, `review-agent`, `create-statusline` y `match-settings-to-the-task` para planificación, revisión y ajustes. Su presencia en una instalación no garantiza que el cliente permita invocarlos manualmente.

El paquete **Default templates** incluye estos identificadores de plantilla. Comprueba su disponibilidad en el selector de tu aplicación.

| Grupo | Identificadores |
| --- | --- |
| Producción | `artifact-template-project-kickoff`, `artifact-template-project-tracker`, `artifact-template-team-alignment`, `artifact-template-operating-calendar`, `artifact-template-operating-review` |
| Diseño y sistemas | `artifact-template-design-report`, `artifact-template-system-design`, `artifact-template-experiment-analysis`, `artifact-template-analytics-dashboard` |
| Informes | `artifact-template-market-trends-report`, `artifact-template-business-review`, `artifact-template-strategy-memorandum`, `artifact-template-sales-pipeline` |
| Presupuesto | `artifact-template-financial-budget`, `artifact-template-investment-committee-memo`, `artifact-template-three-statement-forecast` |
| Formato | `artifact-template-minimal-letterhead`, `artifact-template-simple-dark-mode`, `artifact-template-simple-light-mode`, `artifact-template-legal-memorandum` |

[Elegir un plugin de Studio](PLUGINS.md) · [Conectar una aplicación](MCP.md)
