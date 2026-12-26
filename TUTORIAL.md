<p align="center"><a href="README.md">Español</a> &nbsp; · &nbsp; <a href="EN.md">English</a> &nbsp; · &nbsp; <a href="DE.md">Deutsch</a> &nbsp; · &nbsp; <a href="FR.md">Français</a> &nbsp; · &nbsp; <a href="RU.md">Русский</a></p>

[← GAME-ART-SKILLS](README.md) · [Tutorial del metro](README.md#metro) · [20 skills](README.md#skills) · [17 recomendaciones externas](README.md#market)

[Colecciones de arte](COLECCIONES.md) · [Claude y ChatGPT](ASISTENTES.md) · [Plugins](PLUGINS.md) · [Servidores MCP](MCP.md)

# Tutorial · Del primer ZIP al impacto de cristal

El objetivo es diseñar una habilidad que cargue durante **180 ms**, golpee en el instante correcto y muestre **4 segundos de recarga**. Puedes completar la primera parte en un chat. Para comprobar el resultado dentro del juego necesitarás Roblox Studio.

**Qué deberías ver al pulsar Q**

1. **Preparación · −180 ms.** Dos arcos rodean un cristal suspendido. El botón muestra «Preparando» y redondea la espera a 0,2 s.
2. **Impacto · 0 ms.** El cristal estalla sobre el anillo del suelo. Si el servidor confirma el golpe, el botón cambia a «En recarga» con 4,0 s.
3. **Disipación · +320 ms.** Se abre el anillo y caen los últimos fragmentos. Quedan 4,00 − 0,32 = 3,68 s. El HUD muestra 3,7 s.

[Ver las 20 pruebas](EJEMPLOS.md) · [Manual de herramientas](HERRAMIENTAS.md)

## 1. Descarga las dos skills

Descarga [vfx-impacto.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/vfx-impacto.zip) y [hud-combate.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/hud-combate.zip). Puedes revisar [el contenido en texto](SKILLS.md) antes de instalarlas.

Cada ZIP individual contiene una carpeta con un `SKILL.md`. Si has descargado [el paquete completo](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/game-art-pack.zip), descomprímelo y busca la carpeta `skills`. Evita anidar dos veces la carpeta de la misma skill.

## 2. Elige tu asistente

### Claude en la web o la aplicación

1. Abre **Plugins → Add → Upload plugin**. Si tu interfaz muestra **Customize**, entra en **Skills → + → Create skill → Upload a skill**.
2. En el menú para añadir una skill, elige la opción de cargarla y selecciona un ZIP individual. Repite con el segundo.
3. Actívalas y abre un chat nuevo. Si el espacio de trabajo restringe las cargas, usa la opción manual de abajo.

[Guía de skills de Claude](https://support.claude.com/en/articles/12512180-use-skills-in-claude)

### ChatGPT

1. Si tu cuenta muestra **Plugins → Skills**, entra en **Add → Upload from your computer**. Sube una skill cada vez, revisa los avisos y comprueba que esté disponible.
2. Si el selector de archivos de tu cliente no admite el ZIP, abre la carpeta descomprimida y sigue el formato que te solicite. También puedes usar el editor de creación de skills y pegar las instrucciones.
3. Si no ves **Skills**, crea un [Proyecto de ChatGPT](https://help.openai.com/en/articles/10169521-projects-in-chatgpt) y pega las instrucciones en la configuración del proyecto. Este método conserva las indicaciones dentro del proyecto.

[Disponibilidad y permisos de las skills en ChatGPT](https://help.openai.com/en/articles/20001066-skills-in-chatgpt)

### Claude Code y Codex

Descomprime el paquete y copia solo las carpetas que quieras al directorio del proyecto. Cada una debe contener su propio `SKILL.md`.

| Cliente | Ruta de ejemplo en tu proyecto | Invocación |
| --- | --- | --- |
| [Claude Code](https://code.claude.com/docs/en/skills) | `.claude/skills/vfx-impacto/SKILL.md` | `/vfx-impacto` |
| [Codex](https://developers.openai.com/codex/skills/) | `.agents/skills/vfx-impacto/SKILL.md` | `$vfx-impacto` |

Repite con `hud-combate`. Abre el proyecto en el cliente correspondiente e inicia una sesión nueva si no reconoce las carpetas.

**Prueba de instalación.** Invoca una skill y pídele que nombre las fases que revisará. Si aparece en el selector, pero la respuesta ignora la tarea, invócala de forma explícita con el nombre de la tabla.

### Sin instalar nada

Abre [SKILLS.md](SKILLS.md), copia las secciones «VFX de combate» y «HUD en combate» y pégalas en el chat junto con el mensaje del paso siguiente. Esto también funciona para probar si el método te resulta útil antes de guardarlo.

## 3. Pide la primera propuesta

Copia el siguiente mensaje. Si tienes una captura de tu juego, adjúntala y marca dónde aparecen los controles táctiles.

```text
Usa vfx-impacto y hud-combate. Mi juego tiene combates en tercera persona.
Quiero un golpe de cristal con 180 ms de preparación y 4 s de recarga.
El golpe ocurre en t = 0. El anillo debe alinearse con el suelo.
Dame una tabla por capas con tiempos, origen y limpieza, y una variante móvil.
Muestra qué ocurre con el botón Q si cancelo antes del impacto.
Indica qué puedes comprobar con la captura y qué necesita una prueba en Studio.
```

## 4. Comprueba los tiempos

Un resultado coherente puede parecerse a este. Los intervalos son una propuesta de diseño.

| Instante respecto al golpe | En el mundo | En el HUD |
| --- | --- | --- |
| −180 ms | Dos arcos se cierran alrededor del cristal. | El botón indica preparación. |
| 0 ms | Un destello breve marca el contacto. | Empieza la recarga si la habilidad se confirma. |
| +55 ms | El destello desaparece y el anillo sigue creciendo. | El tiempo restante sigue visible. |
| +320 ms | Quedan unos pocos fragmentos. | Quedan 3,68 s, que se muestran como 3,7 s. |
| +460 ms | Se apaga la última partícula del ejemplo. | La recarga continúa aunque el VFX haya terminado. |
| +4 s | El escenario queda despejado. | Vuelve el icono de habilidad disponible. |

Si el rival desaparece bajo el destello, pide reducir el tamaño y la duración de la capa blanca. Mantén el contorno del área para que el jugador siga leyendo el peligro. Si se cancela antes del contacto, la lógica del juego decide si se consume la habilidad.

## 5. Pruébalo en Studio

1. Abre un lugar de prueba. Si usas un cliente local, sigue [la configuración de Roblox Studio](HERRAMIENTAS.md#roblox-studio). Comprueba el nombre del lugar antes de editar.
2. Pide un prototipo visual local sobre una copia de la habilidad. Conserva los eventos y la validación del servidor. Una señal visual de contacto nunca debería conceder daño por sí sola.
3. Prueba fondo claro, fondo oscuro, dos ataques a la vez y cancelación a mitad de carga. Repite con el emulador de dispositivo y, cuando puedas, en un móvil real.
4. Si hay tirones, compara el tiempo por fotograma con y sin los fragmentos. Reduce primero las partículas transparentes que cubren más pantalla. Repite la misma toma.
5. Tras varios usos, revisa si quedan emisores, conexiones o luces sin limpiar. Comprueba que el botón vuelve al estado correcto al reaparecer el personaje.

## Si algo falla

| Síntoma | Qué revisar |
| --- | --- |
| El cliente ignora la skill | Comprueba la carpeta, el nombre del archivo y las primeras líneas de `SKILL.md`. Reabre la sesión. |
| Studio aparece desconectado | Verifica que el lugar está abierto, que el servidor MCP está activo y que usas un cliente local compatible. |
| El asistente entrega un plan cuando esperabas un modelo | Comprueba qué herramientas tiene conectadas. Pide un script de Blender si no puede abrir la escena. |
| El efecto se ve bien en PC y desaparece en móvil | Prueba una textura estática de respaldo y reduce el número de capas. |
| La barra de vida se pierde durante el golpe | Prueba un respaldo oscuro, un contorno y una segunda señal que no dependa del color. |

[Volver al catálogo de skills](README.md) · [Probar otro proyecto](EJEMPLOS.md)
