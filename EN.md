# GAME-ART-SKILLS

<p align="center"><a href="README.md">Español</a> &nbsp; · &nbsp; <strong>English</strong> &nbsp; · &nbsp; <a href="DE.md">Deutsch</a> &nbsp; · &nbsp; <a href="FR.md">Français</a> &nbsp; · &nbsp; <a href="RU.md">Русский</a></p>

<p align="center"><img src="portada.png" width="810" alt="Stone courtyard among blue-roofed temples, a pagoda and forested mountains."><br><em>Image created by Claude Opus 5.6</em></p>

**From floor plan to playable street.** Build a night crossing in Blender and Roblox Studio. Pick one of 20 skills for Claude, ChatGPT or Codex and check the result against a concrete test.

[**20 original skills ↓**](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/raw/refs/heads/main/game-art-pack.zip) &nbsp; · &nbsp; [Setup](#setup) &nbsp; · &nbsp; [Subway tutorial](#metro) &nbsp; · &nbsp; [Catalogue](#skills) &nbsp; · &nbsp; [External picks](#market)

**More guides in Spanish**

[**95 Blender skills**](COLECCIONES.md#blender) · [**18 Roblox skills**](COLECCIONES.md#roblox) · [**29 visual design skills**](COLECCIONES.md#astra)

[Claude and ChatGPT skills](ASISTENTES.md) · [Plugins](PLUGINS.md) · [MCP guides](MCP.md)

<a name="setup"></a>

## Setup

Start with [mapa-rutas](mapa-rutas.zip?raw=true) and [acceso-metro](acceso-metro.zip?raw=true). Each individual ZIP contains one folder with a `SKILL.md` file. Unzip the full pack first and select folders under `game-art-skills/skills`. Folder names stay the same across all five languages.

**No installation required** · Paste the tutorial prompt and the relevant catalogue row into a chat. If chat is all you have, ask for a plan or a script to review. A skill supplies instructions. Editing a live scene takes a connection such as [Roblox Studio](https://github.com/Roblox/roblox-studio-agent-plugin) or [MCP for Blender](https://github.com/ahujasid/mcp-for-blender).

- **[Claude](https://support.claude.com/en/articles/12512180-use-skills-in-claude)** · Plugins → Add → Upload plugin. Upload one individual ZIP and enable it. If you see Customize, open Skills and select the skill upload option.
- **[ChatGPT](https://help.openai.com/en/articles/20001066-skills-in-chatgpt)** · Plugins → Skills → Add → Upload from your computer. If your workspace allows it, import one skill in a format your client accepts. If the tab is missing, use [project instructions](https://help.openai.com/en/articles/10169521-projects-in-chatgpt).
- **Claude Code / Codex** · Copy the folder into your project, start a new session and invoke it. If it is missing, check for a duplicated folder between the skill name and `SKILL.md`.

|  | SKILL.md | Try it in chat |
| --- | --- | --- |
| [Claude Code](https://code.claude.com/docs/en/skills) | `.claude/skills/mapa-rutas/SKILL.md` | `/mapa-rutas` |
| [Codex](https://developers.openai.com/codex/skills/) | `.agents/skills/mapa-rutas/SKILL.md` | `$mapa-rutas` |

<a name="metro"></a>

## Night crossing and subway entrance

<p align="center"><a href="README.md#metro">Español</a> &nbsp; · &nbsp; <strong>English</strong> &nbsp; · &nbsp; <a href="DE.md#metro">Deutsch</a> &nbsp; · &nbsp; <a href="FR.md#metro">Français</a> &nbsp; · &nbsp; <a href="RU.md#metro">Русский</a></p>

**`mapa-rutas` + `acceso-metro` + `kit-arquitectura`**

> Design a 48 × 48 stud crossing for a 5.5-stud avatar. A and B are 36 studs apart. Compare the direct path to a detour 6 studs north and back at 16 studs/s. At B, descend 12 studs to the subway. Return a plan, section, modular kit, pivot points and pending tests. Answer in English.

| XZ plan · 16 studs/s | Segments in studs | Time |
| --- | --- | ---: |
| Direct A → B | 36 | 2.25 s |
| Northern detour | 6 + 36 + 6 = 48 | 3 s |
| Wide detour | 18 + 36 + 18 = 72 | 4.5 s |

**Section at B.** Start at elevation 0, descend 6 studs, cross the 4-stud landing at −6, then descend another 6 studs to reach the platform at −12.

1. **Plot the routes.** Place A at (−18, 0) and B at (18, 0). The detour passes through (−18, −6) and (18, −6). A radius-8 attack centered at (0, −3) reaches both paths. At 18 studs apart, the two parallel centerlines cannot both be hit. Test avatar width and cover at the shared endpoints.
2. **Model one section in Blender.** Build two flights of eight 0.75-stud risers each. Each flight has seven 1.5-stud treads, ending on the landing or floor. The horizontal run is 10.5 + 4 + 10.5 = 25. Repeat a beveled profile with Array, use a curve for the rail and Solidify for the canopy. Place the pivot at B on the top edge.
3. **Import and test.** Calibrate scale with a 9-stud door. Import a copy into Studio and check the camera under the ceiling, the opening’s collision and turning on the landing. Compare neon with bloom on and off from the same camera. Try touch controls and profile on a real phone.

Optional math check with the [Luau CLI](https://luau.org/getting-started). Review and download [metro-check.luau](metro-check.luau). Run `luau metro-check.luau` in its folder. It checks distances, steps and cooldown. Check camera and collision in Studio.

[3D Importer](https://create.roblox.com/docs/studio/importer) · [Studio](https://create.roblox.com/docs/studio/testing-modes) · [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler) · [Blender](https://docs.blender.org/manual/en/latest/modeling/modifiers/index.html)

<a name="skills"></a>

## Catalogue · 20

<p align="center"><a href="README.md#skills">Español</a> &nbsp; · &nbsp; <strong>English</strong> &nbsp; · &nbsp; <a href="DE.md#skills">Deutsch</a> &nbsp; · &nbsp; <a href="FR.md#skills">Français</a> &nbsp; · &nbsp; <a href="RU.md#skills">Русский</a></p>

Each link downloads one skill. Inside you will find a quick guide in five languages and an extended technical procedure in Spanish. Ask for the output in English. Browse the source in [SKILLS.md](SKILLS.md).

### Maps and modeling

| ZIP ↓ | What to ask and how to check it |
| --- | --- |
| [mapa-rutas](mapa-rutas.zip?raw=true) | Plan a PvP arena. Compare two paths by distance, time and exposure. Can one area attack cover both exits? |
| [kit-arquitectura](kit-arquitectura.zip?raw=true) | Model a Blender facade. Snap three 8-stud bays together, turn the corner 90° and check origins and seams. |
| [acceso-metro](acceso-metro.zip?raw=true) | Build a subway stair. Divide the rise into equal risers, count the landing separately and check the camera and collision under the ceiling. |
| [relieve-natural](relieve-natural.zip?raw=true) | Plant a slope. Fix the seed, filter by slope and keep scaled footprints off the path. Repeat to check identical positions. |
| [mapa-materiales](mapa-materiales.zip?raw=true) | Texture a street kit. Match pixels per stud across seams, allow atlas padding and inspect the join in grazing light. |
| [luz-nocturna](luz-nocturna.zip?raw=true) | Light a night entrance. Lock exposure and camera, then check the silhouette in grayscale with bloom off. |
| [mapa-rendimiento](mapa-rendimiento.zip?raw=true) | Profile a level. Repeat the same route on one device, change one layer and compare median and p95 frame time in ms. |
| [roblox-entornos](roblox-entornos.zip?raw=true) | Assemble MeshParts on Terrain. Check player scale, ground normals and occupied volumes. Run twice to catch duplicates. |
| [blender-props](blender-props.zip?raw=true) | Build a game prop. Keep the modifier stack editable. Reimport a copy and compare its dimensions, pivot and orientation. |

### VFX, animation and GFX

| ZIP ↓ | What to ask and how to check it |
| --- | --- |
| [vfx-impacto](vfx-impacto.zip?raw=true) | Time a hit. Set contact to 0 ms, separate anticipation from decay and check visibility with two overlapping attacks. |
| [vfx-ambiente](vfx-ambiente.zip?raw=true) | Make rain respect shelter. Fade emission at the canopy, account for live drops and cross the threshold both ways. |
| [flipbook-vfx](flipbook-vfx.zip?raw=true) | Animate a smoke sheet. Lock the anchor, padding and frame order. Inspect the loop at game size for texture bleed. |
| [animacion-acciones](animacion-acciones.zip?raw=true) | Polish a dodge. Track planted feet in world space, check root motion runs once and test the transition from running. |
| [gfx-portadas](gfx-portadas.zip?raw=true) | Compose a thumbnail. Choose one focal point and reduce the image to test the silhouette and title in grayscale. |

### UI, HUD and quality of life

| ZIP ↓ | What to ask and how to check it |
| --- | --- |
| [ui-inventario](ui-inventario.zip?raw=true) | Design an inventory. Compare two items and verify that cancel returns focus to the selected slot with gamepad or touch. |
| [hud-combate](hud-combate.zip?raw=true) | Lay out health and cooldowns. Keep the center clear. Test touch controls with an enemy and active VFX on screen. |
| [hud-navegacion](hud-navegacion.zip?raw=true) | Guide players between floors. Point to the reachable stairs first. Test a 180° turn, safe margins and arrival. |
| [qol-jugador](qol-jugador.zip?raw=true) | Reduce repetitive input. Count actions before and after. Test cancel, network delay, long labels and respawn. |

### Lua and Luau

| ZIP ↓ | What to ask and how to check it |
| --- | --- |
| [luau-sistemas](luau-sistemas.zip?raw=true) | Review Roblox systems. Preserve existing remotes. Validate state and cost on the server and replay a purchase to catch double grants. |
| [lua-pruebas](lua-pruebas.zip?raw=true) | Debug Lua or Luau. Identify the runtime. Isolate a pure function and test before, at and after a deadline with a fake clock. |

[Lua 5.4](https://www.lua.org/manual/5.4/) · [Luau](https://luau.org/types/) · [Roblox · Client / Server](https://create.roblox.com/docs/scripting/security/client-server-boundary)

### Combat test

Combine `vfx-impacto` and `hud-combate`. Request a 180 ms windup and a 4 s cooldown from contact. At 320 ms, 3.68 s should remain. Cancel before impact and identify the event that authorizes the cooldown.

<a name="market"></a>

## External picks · 17

<p align="center"><a href="README.md#market">Español</a> &nbsp; · &nbsp; <strong>English</strong> &nbsp; · &nbsp; <a href="DE.md#market">Deutsch</a> &nbsp; · &nbsp; <a href="FR.md#market">Français</a> &nbsp; · &nbsp; <a href="RU.md#market">Русский</a></p>

We chose these for specific tasks, inspectable instructions and identifiable dependencies. Links point to the author’s reviewed revision. These external skills are separate from our ZIPs. Check the full repository, license, scripts, permissions and costs first. Some need local software or paid services.

To try an external skill, open its link, go up to its folder and read the author’s README. Follow that guide to install the full folder with its resources. Start with a read-only task on a copy. For Roblox, identify the open place before editing.

| SKILL.md | Source | When to use it |
| --- | --- | --- |
| [roblox-get-started](https://github.com/Roblox/roblox-studio-agent-plugin/blob/57d72048b1d36da3621628dc280baa86e0c6b125/skills/roblox-get-started/SKILL.md) | Roblox | Connect Studio over MCP. Identify the place first. |
| [blender-environment-kits](https://github.com/el4cteo/blender-skills/blob/04fbfe6f4e93a9c9df623144e4ba64e43645a58b/skills/blender-environment-kits/SKILL.md) | EL4CTEO | Blender terrain, biome masks and modular snapping. |
| [blender-geometry-nodes](https://github.com/el4cteo/blender-skills/blob/04fbfe6f4e93a9c9df623144e4ba64e43645a58b/skills/blender-geometry-nodes/SKILL.md) | EL4CTEO | Debug Geometry Nodes attributes and instances. |
| [blender-game-assets](https://github.com/setcodes/gamedev-skills/blob/096c224aa498a789fa99d476583029fcb9f538e1/skills/blender-game-assets/SKILL.md) | setcodes | Rebuild meshes and bake details via Blender MCP. |
| [blender-game-optimization](https://github.com/el4cteo/blender-skills/blob/04fbfe6f4e93a9c9df623144e4ba64e43645a58b/skills/blender-game-optimization/SKILL.md) | EL4CTEO | Compare LODs, collisions and texture memory. |
| [roblox-map](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-map/SKILL.md) | SyphoDev | Test routes from a JSON layout before the art pass. |
| [roblox-vfx-animation](https://github.com/KanzeroG/roblox-vfx-animation/blob/7a9ef2484e2cbb4d08e8dcc174165cf5513858df/SKILL.md) | KanzeroG | Time trails and hits to a rig in Studio. |
| [roblox-vfx](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-vfx/SKILL.md) | SyphoDev | Preview attack layers in a browser. |
| [roblox-ui](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-ui/SKILL.md) | SyphoDev | Prototype a HUD from JSON for Rojo and Luau. |
| [figma-generate-design](https://github.com/figma/mcp-server-guide/blob/e72fb1f3551281c6e044c1fc6fcdb7e70317ff1e/skills/figma-generate-design/SKILL.md) | Figma | Build a Figma screen with figma-use and MCP. |
| [figma-implement-design](https://github.com/openai/skills/blob/49f948faa9258a0c61caceaf225e179651397431/skills/.curated/figma-implement-design/SKILL.md) | OpenAI | Bring Figma into a project UI. Review Roblox-specific layout manually. |
| [frontend-design](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/frontend-design/SKILL.md) | Anthropic | Web menu prototypes, hierarchy and typography. |
| [canvas-design](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/canvas-design/SKILL.md) | Anthropic | Static GFX, posters and promotional art. |
| [roblox-code](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-code/SKILL.md) | SyphoDev | Review Luau client/server boundaries. Check framework assumptions. |
| [systematic-debugging](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/systematic-debugging/SKILL.md) | obra | Isolate a repeatable camera or UI bug. |
| [test-driven-development](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/test-driven-development/SKILL.md) | obra | Test Lua and Luau rules with your own test runner. |
| [gh-fix-ci](https://github.com/openai/skills/blob/49f948faa9258a0c61caceaf225e179651397431/skills/.curated/gh-fix-ci/SKILL.md) | OpenAI | Investigate a GitHub Actions failure with GitHub CLI. |

[↑ GAME-ART-SKILLS](EN.md) · [**Download all 20 ↓**](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/raw/refs/heads/main/game-art-pack.zip)
