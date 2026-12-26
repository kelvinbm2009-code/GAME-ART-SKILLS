# GAME-ART-SKILLS

<p align="center"><a href="README.md">Español</a> &nbsp; · &nbsp; <a href="EN.md">English</a> &nbsp; · &nbsp; <a href="DE.md">Deutsch</a> &nbsp; · &nbsp; <a href="FR.md">Français</a> &nbsp; · &nbsp; <strong>Русский</strong></p>

<p align="center"><img src="portada.png" width="810" alt="Каменный двор среди храмов с синими крышами, пагода и лесистые горы."><br><em>Изображение создано с помощью Claude Opus 5.6</em></p>

**От схемы до игровой улицы.** Создай ночной перекрёсток в Blender и Roblox Studio. Выбери один из 20 навыков для Claude, ChatGPT или Codex и проверь результат на конкретном примере.

<a name="descargas"></a>

[![Всего загрузок](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/total.svg?style=flat-square&logo=github&label=%D0%92%D1%81%D0%B5%D0%B3%D0%BE%20%D0%B7%D0%B0%D0%B3%D1%80%D1%83%D0%B7%D0%BE%D0%BA&color=036b6b)](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases) &nbsp; [Открыть релиз](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest)

| Набор | ZIP ↓ | Загрузки |
| --- | --- | ---: |
| 20 авторских навыков | [game-art-pack.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/game-art-pack.zip) | ![Загрузки · game-art-pack.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/game-art-pack.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| 95 навыков для Blender | [blender-skills.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/blender-skills.zip) | ![Загрузки · blender-skills.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/blender-skills.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| 18 навыков и 7 агентов для Roblox | [roblox-ai-skills.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/roblox-ai-skills.zip) | ![Загрузки · roblox-ai-skills.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/roblox-ai-skills.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |

Счётчики учитывают загрузки 23 ZIP-архивов из GitHub Releases начиная с версии 1.0.0. Один человек может скачать несколько файлов. Счётчики могут обновляться с задержкой.

[Установка](#setup) &nbsp; · &nbsp; [Урок про метро](#metro) &nbsp; · &nbsp; [Каталог](#skills) &nbsp; · &nbsp; [Внешние навыки](#market)

**Дополнительные руководства на испанском**

[**95 для Blender**](COLECCIONES.md#blender) · [**18 для Roblox**](COLECCIONES.md#roblox) · [**29 для дизайна**](COLECCIONES.md#astra)

[Навыки Claude и ChatGPT](ASISTENTES.md) · [Плагины](PLUGINS.md) · [Руководства по MCP](MCP.md)

<a name="setup"></a>

## Установка

Начни с [mapa-rutas](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/mapa-rutas.zip) и [acceso-metro](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/acceso-metro.zip). В каждом отдельном архиве есть папка с файлом `SKILL.md`. Если скачал весь набор, распакуй его и выбери нужные папки в `game-art-skills/skills`. Имена папок одинаковы во всех пяти языковых версиях.

**Без установки** · Вставь в чат запрос из урока и нужную строку каталога. Если доступен только чат, попроси план или скрипт для проверки. Навык даёт инструкции. Для редактирования открытой сцены нужна интеграция, например [Roblox Studio](https://github.com/Roblox/roblox-studio-agent-plugin) или [MCP for Blender](https://github.com/ahujasid/mcp-for-blender).

- **[Claude](https://support.claude.com/en/articles/12512180-use-skills-in-claude)** · Plugins → Add → Upload plugin. Загрузи отдельный ZIP и включи навык. Если видишь Customize, открой Skills и выбери загрузку навыка.
- **[ChatGPT](https://help.openai.com/en/articles/20001066-skills-in-chatgpt)** · Plugins → Skills → Add → Upload from your computer. Если настройки рабочего пространства позволяют, импортируй один навык в поддерживаемом формате. Если вкладки нет, используй [инструкции проекта](https://help.openai.com/en/articles/10169521-projects-in-chatgpt).
- **Claude Code / Codex** · Скопируй папку в проект, начни новый сеанс и вызови навык. Если его нет в списке, убедись, что между названием навыка и `SKILL.md` нет второй одноимённой папки.

|  | SKILL.md | Попробовать в чате |
| --- | --- | --- |
| [Claude Code](https://code.claude.com/docs/en/skills) | `.claude/skills/mapa-rutas/SKILL.md` | `/mapa-rutas` |
| [Codex](https://developers.openai.com/codex/skills/) | `.agents/skills/mapa-rutas/SKILL.md` | `$mapa-rutas` |

<a name="metro"></a>

## Ночной перекрёсток и вход в метро

<p align="center"><a href="README.md#metro">Español</a> &nbsp; · &nbsp; <a href="EN.md#metro">English</a> &nbsp; · &nbsp; <a href="DE.md#metro">Deutsch</a> &nbsp; · &nbsp; <a href="FR.md#metro">Français</a> &nbsp; · &nbsp; <strong>Русский</strong></p>

**`mapa-rutas` + `acceso-metro` + `kit-arquitectura`**

> Спроектируй перекрёсток 48 × 48 студов для аватара ростом 5,5 студа. Между A и B 36 студов. Сравни прямой маршрут с обходом на 6 студов севернее и возвращением на исходную ось при скорости 16 студов/с. В точке B спуск в метро на 12 студов. Дай план, разрез, набор модулей, точки привязки и список оставшихся проверок. Ответь по-русски.

| План XZ · 16 студов/с | Отрезки в студах | Время |
| --- | --- | ---: |
| Напрямую A → B | 36 | 2,25 с |
| Обход с севера | 6 + 36 + 6 = 48 | 3 с |
| Дальний обход | 18 + 36 + 18 = 72 | 4,5 с |

**Разрез в точке B.** С отметки 0 спустись на 6 студов. Пройди 4 студа по площадке на отметке −6 и спустись ещё на 6 студов до платформы на отметке −12.

1. **Проложи маршруты.** Помести A в (−18, 0), а B в (18, 0). Обход проходит через (−18, −6) и (18, −6). Атака радиусом 8 с центром в (0, −3) задевает оба пути. При расстоянии 18 студов она уже не накроет обе параллельные оси сразу. Проверь ширину аватара и укрытия у общих концов маршрутов.
2. **Смоделируй участок в Blender.** Сделай два марша по восемь подъёмов высотой 0,75 студа. На каждом марше семь проступей по 1,5 студа, затем площадка или пол. Длина по горизонтали равна 10,5 + 4 + 10,5 = 25. Повтори профиль с фаской через Array, задай поручень кривой и добавь толщину навесу через Solidify. Помести точку привязки в B на верхней кромке.
3. **Импортируй и проверь.** Настрой масштаб по двери высотой 9 студов. Импортируй копию в Studio. Проверь камеру под потолком, проходимость входа и поворот на площадке. Сравни неон со свечением и без него с одной точки. Испытай сенсорное управление и измерь производительность на настоящем телефоне.

Дополнительная проверка расчётов через [Luau CLI](https://luau.org/getting-started). Изучи и скачай [metro-check.luau](metro-check.luau). В папке файла выполни `luau metro-check.luau`. Скрипт проверяет расстояния, ступени и перезарядку. Камеру и столкновения проверь в Studio.

[3D Importer](https://create.roblox.com/docs/studio/importer) · [Studio](https://create.roblox.com/docs/studio/testing-modes) · [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler) · [Blender](https://docs.blender.org/manual/en/latest/modeling/modifiers/index.html)

<a name="skills"></a>

## Каталог · 20

<p align="center"><a href="README.md#skills">Español</a> &nbsp; · &nbsp; <a href="EN.md#skills">English</a> &nbsp; · &nbsp; <a href="DE.md#skills">Deutsch</a> &nbsp; · &nbsp; <a href="FR.md#skills">Français</a> &nbsp; · &nbsp; <strong>Русский</strong></p>

Каждая ссылка скачивает один навык. Внутри есть краткая инструкция на пяти языках и подробная техническая методика на испанском. Попроси ответить по-русски. Исходные тексты доступны в [SKILLS.md](SKILLS.md).

### Карты и моделирование

| ZIP ↓ | Задача и проверка | Загрузки |
| --- | --- | ---: |
| [mapa-rutas](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/mapa-rutas.zip) | Спланируй PvP-арену. Сравни длину, время и укрытия на двух путях. Проверь, перекрывает ли одна атака оба выхода. | ![Загрузки · mapa-rutas.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/mapa-rutas.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [kit-arquitectura](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/kit-arquitectura.zip) | Собери фасад в Blender из трёх секций по 8 студов. Поверни угол на 90° и проверь точки привязки и стыки. | ![Загрузки · kit-arquitectura.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/kit-arquitectura.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [acceso-metro](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/acceso-metro.zip) | Построй лестницу в метро. Раздели перепад на равные подъёмы, отдельно учти площадку. Проверь камеру и столкновения под потолком. | ![Загрузки · acceso-metro.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/acceso-metro.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [relieve-natural](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/relieve-natural.zip) | Озеленяй склон с фиксированным зерном. Фильтруй уклон и учитывай размер растений после масштабирования. Сверь позиции двух проходов. | ![Загрузки · relieve-natural.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/relieve-natural.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [mapa-materiales](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/mapa-materiales.zip) | Настрой текстуры улицы. Выровняй число пикселей на студ, оставь поля между UV-островами и проверь шов при боковом свете. | ![Загрузки · mapa-materiales.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/mapa-materiales.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [luz-nocturna](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/luz-nocturna.zip) | Освети ночной вход. Зафиксируй камеру и экспозицию, проверь силуэт в оттенках серого без свечения. | ![Загрузки · luz-nocturna.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/luz-nocturna.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [mapa-rendimiento](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/mapa-rendimiento.zip) | Измерь время кадра в мс. Повтори маршрут на том же устройстве, меняя один слой. Сравни медиану и 95-й процентиль. | ![Загрузки · mapa-rendimiento.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/mapa-rendimiento.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [roblox-entornos](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/roblox-entornos.zip) | Размести MeshPart на Terrain. Проверь масштаб, нормали и занятые объёмы. Повторный запуск не должен создавать копии. | ![Загрузки · roblox-entornos.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/roblox-entornos.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [blender-props](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/blender-props.zip) | Смоделируй предмет. Сохрани модификаторы. Импортируй копию и сравни размеры, точку вращения и ориентацию. | ![Загрузки · blender-props.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/blender-props.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |

### VFX, анимация и GFX

| ZIP ↓ | Задача и проверка | Загрузки |
| --- | --- | ---: |
| [vfx-impacto](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/vfx-impacto.zip) | Синхронизируй удар. Прими контакт за 0 мс, раздели замах и затухание. Проверь видимость при двух атаках сразу. | ![Загрузки · vfx-impacto.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/vfx-impacto.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [vfx-ambiente](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/vfx-ambiente.zip) | Настрой дождь. Плавно прекрати эмиссию под навесом, учти оставшиеся капли и пройди под навес в обе стороны. | ![Загрузки · vfx-ambiente.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/vfx-ambiente.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [flipbook-vfx](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/flipbook-vfx.zip) | Подготовь спрайты дыма. Зафиксируй опору, поля и порядок кадров. Проверь стык цикла и соседние пиксели в игровом масштабе. | ![Загрузки · flipbook-vfx.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/flipbook-vfx.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [animacion-acciones](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/animacion-acciones.zip) | Отладь уклонение. Проверь стопы в мировых координатах, однократное смещение корня и переход из бега. | ![Загрузки · animacion-acciones.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/animacion-acciones.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [gfx-portadas](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/gfx-portadas.zip) | Собери обложку. Выбери главный объект и проверь силуэт и заголовок на маленькой чёрно-белой копии. | ![Загрузки · gfx-portadas.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/gfx-portadas.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |

### UI, HUD и удобство игры

| ZIP ↓ | Задача и проверка | Загрузки |
| --- | --- | ---: |
| [ui-inventario](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/ui-inventario.zip) | Спроектируй инвентарь. Сравни два предмета и проверь возврат фокуса к выбранной ячейке после отмены на геймпаде и сенсорном экране. | ![Загрузки · ui-inventario.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/ui-inventario.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [hud-combate](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/hud-combate.zip) | Размести здоровье и перезарядку. Оставь центр свободным и проверь сенсорные кнопки во время боя с эффектами. | ![Загрузки · hud-combate.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/hud-combate.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [hud-navegacion](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/hud-navegacion.zip) | Проведи игрока между этажами. Сначала укажи доступную лестницу. Проверь разворот на 180°, отступы и прибытие. | ![Загрузки · hud-navegacion.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/hud-navegacion.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [qol-jugador](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/qol-jugador.zip) | Упрости повторяющиеся действия. Сравни число нажатий. Проверь отмену, задержку сети, длинные надписи и возрождение. | ![Загрузки · qol-jugador.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/qol-jugador.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |

### Lua и Luau

| ZIP ↓ | Задача и проверка | Загрузки |
| --- | --- | ---: |
| [luau-sistemas](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/luau-sistemas.zip) | Проверь систему Roblox. Сохрани удалённые события. Проверь состояние и цену на сервере и повтори запрос покупки, чтобы исключить двойную выдачу. | ![Загрузки · luau-sistemas.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/luau-sistemas.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [lua-pruebas](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/lua-pruebas.zip) | Отладь Lua или Luau. Определи среду, изолируй чистую функцию и проверь её до, в момент и после порога с тестовыми часами. | ![Загрузки · lua-pruebas.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/lua-pruebas.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |

[Lua 5.4](https://www.lua.org/manual/5.4/) · [Luau](https://luau.org/types/) · [Roblox · Client / Server](https://create.roblox.com/docs/scripting/security/client-server-boundary)

### Проверка в бою

Совмести `vfx-impacto` и `hud-combate`. Задай подготовку 180 мс и перезарядку 4 с с момента попадания. Через 320 мс останется 3,68 с. Отмени действие до попадания и проверь, какое событие запускает перезарядку.

<a name="market"></a>

## Внешние навыки · 17

<p align="center"><a href="README.md#market">Español</a> &nbsp; · &nbsp; <a href="EN.md#market">English</a> &nbsp; · &nbsp; <a href="DE.md#market">Deutsch</a> &nbsp; · &nbsp; <a href="FR.md#market">Français</a> &nbsp; · &nbsp; <strong>Русский</strong></p>

Критерии отбора — конкретная задача, открытые инструкции и понятные зависимости. Ссылки ведут на изученные версии авторов. Внешние навыки распространяются отдельно. Проверь репозиторий, лицензию, скрипты, разрешения и возможные расходы. Некоторым навыкам нужны локальные программы или платные сервисы.

Открой ссылку, перейди в папку навыка и прочитай README автора. Установи всю папку с ресурсами по его инструкции. Начни с чтения копии проекта. В Roblox перед изменениями проверь, какая локация открыта.

| SKILL.md | Источник | Когда применять |
| --- | --- | --- |
| [roblox-get-started](https://github.com/Roblox/roblox-studio-agent-plugin/blob/57d72048b1d36da3621628dc280baa86e0c6b125/skills/roblox-get-started/SKILL.md) | Roblox | Подключить Studio через MCP и определить локацию. |
| [blender-environment-kits](https://github.com/el4cteo/blender-skills/blob/04fbfe6f4e93a9c9df623144e4ba64e43645a58b/skills/blender-environment-kits/SKILL.md) | EL4CTEO | Рельеф, маски биомов и привязка модулей в Blender. |
| [blender-geometry-nodes](https://github.com/el4cteo/blender-skills/blob/04fbfe6f4e93a9c9df623144e4ba64e43645a58b/skills/blender-geometry-nodes/SKILL.md) | EL4CTEO | Проверить атрибуты и экземпляры в Geometry Nodes. |
| [blender-game-assets](https://github.com/setcodes/gamedev-skills/blob/096c224aa498a789fa99d476583029fcb9f538e1/skills/blender-game-assets/SKILL.md) | setcodes | Восстановить сетки и запечь детали через Blender MCP. |
| [blender-game-optimization](https://github.com/el4cteo/blender-skills/blob/04fbfe6f4e93a9c9df623144e4ba64e43645a58b/skills/blender-game-optimization/SKILL.md) | EL4CTEO | Сравнить LOD, коллизии и память текстур. |
| [roblox-map](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-map/SKILL.md) | SyphoDev | Проверить маршруты по JSON-плану до детализации. |
| [roblox-vfx-animation](https://github.com/KanzeroG/roblox-vfx-animation/blob/7a9ef2484e2cbb4d08e8dcc174165cf5513858df/SKILL.md) | KanzeroG | Согласовать следы и удары с ригом в Studio. |
| [roblox-vfx](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-vfx/SKILL.md) | SyphoDev | Посмотреть слои атаки в браузере. |
| [roblox-ui](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-ui/SKILL.md) | SyphoDev | Собрать прототип HUD из JSON для Rojo и Luau. |
| [figma-generate-design](https://github.com/figma/mcp-server-guide/blob/e72fb1f3551281c6e044c1fc6fcdb7e70317ff1e/skills/figma-generate-design/SKILL.md) | Figma | Создать экран Figma с figma-use и MCP. |
| [figma-implement-design](https://github.com/openai/skills/blob/49f948faa9258a0c61caceaf225e179651397431/skills/.curated/figma-implement-design/SKILL.md) | OpenAI | Перенести Figma в интерфейс и проверить адаптацию к Roblox. |
| [frontend-design](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/frontend-design/SKILL.md) | Anthropic | Веб-прототипы меню, иерархия и типографика. |
| [canvas-design](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/canvas-design/SKILL.md) | Anthropic | Статичная графика, постеры и обложки. |
| [roblox-code](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-code/SKILL.md) | SyphoDev | Проверить границы клиента и сервера в Luau и совместимость с фреймворком. |
| [systematic-debugging](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/systematic-debugging/SKILL.md) | obra | Найти причину повторяемой ошибки камеры или интерфейса. |
| [test-driven-development](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/test-driven-development/SKILL.md) | obra | Тестировать правила Lua и Luau в своей среде. |
| [gh-fix-ci](https://github.com/openai/skills/blob/49f948faa9258a0c61caceaf225e179651397431/skills/.curated/gh-fix-ci/SKILL.md) | OpenAI | Разобрать сбой GitHub Actions через GitHub CLI. |

[↑ GAME-ART-SKILLS](RU.md) · [**Скачать все 20 ↓**](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/game-art-pack.zip)
