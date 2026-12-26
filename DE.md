# GAME-ART-SKILLS

<p align="center"><a href="README.md">Español</a> &nbsp; · &nbsp; <a href="EN.md">English</a> &nbsp; · &nbsp; <strong>Deutsch</strong> &nbsp; · &nbsp; <a href="FR.md">Français</a> &nbsp; · &nbsp; <a href="RU.md">Русский</a></p>

<p align="center"><img src="portada.png" width="810" alt="Steinhof zwischen Tempeln mit blauen Dächern, einer Pagode und bewaldeten Bergen."><br><em>Bild erstellt von Claude Opus 5.6</em></p>

**Vom Grundriss zur spielbaren Straße.** Baue in Blender und Roblox Studio eine Kreuzung bei Nacht. Wähle eine von 20 Skills für Claude, ChatGPT oder Codex und überprüfe das Ergebnis mit einem konkreten Test.

<a name="descargas"></a>

[![Downloads insgesamt](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/total.svg?style=flat-square&logo=github&label=Downloads%20insgesamt&color=036b6b)](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases) &nbsp; [Zum Release](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest)

| Paket | ZIP ↓ | Downloads |
| --- | --- | ---: |
| 20 eigene Skills | [game-art-pack.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/game-art-pack.zip) | ![Downloads · game-art-pack.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/game-art-pack.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| 95 Blender-Skills | [blender-skills.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/blender-skills.zip) | ![Downloads · blender-skills.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/blender-skills.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| 18 Roblox-Skills und 7 Agenten | [roblox-ai-skills.zip](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/roblox-ai-skills.zip) | ![Downloads · roblox-ai-skills.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/roblox-ai-skills.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |

Die Zähler erfassen Downloads der 23 ZIP-Dateien auf GitHub Releases ab Version 1.0.0. Eine Person kann mehrere Dateien herunterladen. Die Anzeige kann sich verzögern.

[Einrichtung](#setup) &nbsp; · &nbsp; [U-Bahn-Tutorial](#metro) &nbsp; · &nbsp; [Katalog](#skills) &nbsp; · &nbsp; [Externe Empfehlungen](#market)

**Weitere Anleitungen auf Spanisch**

[**95 Blender-Skills**](COLECCIONES.md#blender) · [**18 Roblox-Skills**](COLECCIONES.md#roblox) · [**29 Design-Skills**](COLECCIONES.md#astra)

[Skills für Claude und ChatGPT](ASISTENTES.md) · [Plugins](PLUGINS.md) · [MCP-Anleitungen](MCP.md)

<a name="setup"></a>

## Einrichtung

Beginne mit [mapa-rutas](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/mapa-rutas.zip) und [acceso-metro](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/acceso-metro.zip). Jede einzelne ZIP-Datei enthält einen Ordner mit einer `SKILL.md`. Entpacke zuerst das Gesamtpaket und wähle unter `game-art-skills/skills` die gewünschten Ordner aus. Die Ordnernamen sind in allen fünf Sprachen gleich.

**Ohne Installation** · Kopiere die Aufgabe aus dem Tutorial und die passende Katalogzeile in den Chat. Ohne Zugriff auf die Szene kannst du einen Plan oder ein Skript zur Prüfung anfordern. Eine Skill liefert Anweisungen. Für die direkte Bearbeitung brauchst du eine Verbindung wie [Roblox Studio](https://github.com/Roblox/roblox-studio-agent-plugin) oder [MCP for Blender](https://github.com/ahujasid/mcp-for-blender).

- **[Claude](https://support.claude.com/en/articles/12512180-use-skills-in-claude)** · Plugins → Add → Upload plugin. Lade eine einzelne ZIP-Datei hoch und aktiviere die Skill. Unter Customize findest du den Upload gegebenenfalls im Bereich Skills.
- **[ChatGPT](https://help.openai.com/en/articles/20001066-skills-in-chatgpt)** · Plugins → Skills → Add → Upload from your computer. Falls dein Arbeitsbereich es erlaubt, importiere eine Skill im unterstützten Format. Fehlt der Reiter, verwende die [Projektanweisungen](https://help.openai.com/en/articles/10169521-projects-in-chatgpt).
- **Claude Code / Codex** · Kopiere den Ordner ins Projekt, starte eine neue Sitzung und rufe die Skill auf. Falls sie fehlt, prüfe, ob zwischen Skill-Name und `SKILL.md` ein doppelter Ordner liegt.

|  | SKILL.md | Im Chat testen |
| --- | --- | --- |
| [Claude Code](https://code.claude.com/docs/en/skills) | `.claude/skills/mapa-rutas/SKILL.md` | `/mapa-rutas` |
| [Codex](https://developers.openai.com/codex/skills/) | `.agents/skills/mapa-rutas/SKILL.md` | `$mapa-rutas` |

<a name="metro"></a>

## Kreuzung bei Nacht mit U-Bahn-Zugang

<p align="center"><a href="README.md#metro">Español</a> &nbsp; · &nbsp; <a href="EN.md#metro">English</a> &nbsp; · &nbsp; <strong>Deutsch</strong> &nbsp; · &nbsp; <a href="FR.md#metro">Français</a> &nbsp; · &nbsp; <a href="RU.md#metro">Русский</a></p>

**`mapa-rutas` + `acceso-metro` + `kit-arquitectura`**

> Plane eine 48 × 48 Studs große Kreuzung für einen 5,5 Studs großen Avatar. A und B liegen 36 Studs auseinander. Vergleiche bei 16 Studs/s den direkten Weg mit einem Umweg von 6 Studs nach Norden und zurück. Bei B geht es 12 Studs zur U-Bahn hinab. Liefere Grundriss, Schnitt, Module, Drehpunkte und offene Tests. Antworte auf Deutsch.

| Grundriss XZ · 16 Studs/s | Abschnitte in Studs | Zeit |
| --- | --- | ---: |
| Direkt von A → B | 36 | 2,25 s |
| Umweg nach Norden | 6 + 36 + 6 = 48 | 3 s |
| Weiter Umweg | 18 + 36 + 18 = 72 | 4,5 s |

**Schnitt bei B.** Beginne auf Höhe 0 und steige 6 Studs ab. Überquere das 4 Studs lange Podest auf Höhe −6. Weitere 6 Studs führen hinunter zum Bahnsteig auf Höhe −12.

1. **Wege planen.** Setze A auf (−18, 0) und B auf (18, 0). Der Umweg führt über (−18, −6) und (18, −6). Ein Angriff mit Radius 8 um (0, −3) trifft beide Wege. Bei 18 Studs Abstand kann er die parallelen Mittellinien nicht gleichzeitig treffen. Prüfe an den gemeinsamen Endpunkten die Breite des Avatars und die Deckung.
2. **Einen Abschnitt in Blender bauen.** Verwende zwei Läufe mit je acht Steigungen von 0,75 Studs. Jeder Lauf hat sieben Auftritte von 1,5 Studs und endet auf dem Podest oder Boden. Die horizontale Länge beträgt 10,5 + 4 + 10,5 = 25. Wiederhole das abgeschrägte Profil mit Array. Verwende eine Kurve für den Handlauf und Solidify für das Vordach. Setze den Drehpunkt bei B an die Oberkante.
3. **Importieren und testen.** Kalibriere den Maßstab mit einer 9 Studs hohen Tür. Importiere eine Kopie in Studio. Prüfe Kamera, Durchgang und Drehung auf dem Podest. Vergleiche die Neonbeleuchtung mit und ohne Bloom aus derselben Perspektive. Teste die Touchsteuerung und miss die Leistung auf einem echten Smartphone.

Optionaler Rechentest mit der [Luau CLI](https://luau.org/getting-started). Prüfe [metro-check.luau](metro-check.luau) und lade die Datei herunter. Führe im Ordner `luau metro-check.luau` aus. Geprüft werden Wege, Stufen und Abklingzeit. Kamera und Kollision prüfst du in Studio.

[3D Importer](https://create.roblox.com/docs/studio/importer) · [Studio](https://create.roblox.com/docs/studio/testing-modes) · [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler) · [Blender](https://docs.blender.org/manual/en/latest/modeling/modifiers/index.html)

<a name="skills"></a>

## Katalog · 20

<p align="center"><a href="README.md#skills">Español</a> &nbsp; · &nbsp; <a href="EN.md#skills">English</a> &nbsp; · &nbsp; <strong>Deutsch</strong> &nbsp; · &nbsp; <a href="FR.md#skills">Français</a> &nbsp; · &nbsp; <a href="RU.md#skills">Русский</a></p>

Jeder Link lädt eine Skill herunter. Sie enthält eine Kurzanleitung in fünf Sprachen und einen ausführlichen technischen Ablauf auf Spanisch. Bitte um Antworten auf Deutsch. Der Quelltext steht in [SKILLS.md](SKILLS.md).

### Karten und Modellierung

| ZIP ↓ | Aufgabe und Prüfung | Downloads |
| --- | --- | ---: |
| [mapa-rutas](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/mapa-rutas.zip) | Plane eine PvP-Arena. Vergleiche Länge, Zeit und Deckung zweier Wege. Kann ein Flächenangriff beide Ausgänge sperren? | ![Downloads · mapa-rutas.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/mapa-rutas.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [kit-arquitectura](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/kit-arquitectura.zip) | Baue eine Fassade in Blender. Verbinde drei je 8 Studs breite Module, drehe die Ecke um 90° und prüfe Ursprünge und Fugen. | ![Downloads · kit-arquitectura.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/kit-arquitectura.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [acceso-metro](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/acceso-metro.zip) | Baue eine U-Bahn-Treppe. Teile die Höhe in gleiche Steigungen, zähle das Podest separat und prüfe Kamera und Kollision unter der Decke. | ![Downloads · acceso-metro.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/acceso-metro.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [relieve-natural](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/relieve-natural.zip) | Begrüne einen Hang. Fixiere den Startwert, filtere nach Neigung und halte den Weg auch nach Skalierung frei. Vergleiche zwei Durchläufe. | ![Downloads · relieve-natural.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/relieve-natural.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [mapa-materiales](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/mapa-materiales.zip) | Texturiere ein Straßenset. Gleiche die Pixeldichte pro Stud an, lasse Platz zwischen UV-Inseln und prüfe die Naht im Streiflicht. | ![Downloads · mapa-materiales.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/mapa-materiales.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [luz-nocturna](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/luz-nocturna.zip) | Beleuchte den Eingang bei Nacht. Fixiere Kamera und Belichtung und prüfe die Silhouette in Graustufen ohne Bloom. | ![Downloads · luz-nocturna.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/luz-nocturna.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [mapa-rendimiento](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/mapa-rendimiento.zip) | Miss die Leistung. Wiederhole die Strecke auf demselben Gerät, ändere eine Ebene und vergleiche Median und 95. Perzentil der Framezeit in ms. | ![Downloads · mapa-rendimiento.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/mapa-rendimiento.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [roblox-entornos](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/roblox-entornos.zip) | Platziere MeshParts auf Terrain. Prüfe Maßstab, Bodennormalen und belegten Raum. Teste einen zweiten Lauf auf Duplikate. | ![Downloads · roblox-entornos.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/roblox-entornos.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [blender-props](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/blender-props.zip) | Modelliere ein Requisit. Behalte die Modifikatoren bei. Importiere eine Kopie erneut und vergleiche Maße, Drehpunkt und Ausrichtung. | ![Downloads · blender-props.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/blender-props.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |

### VFX, Animation und GFX

| ZIP ↓ | Aufgabe und Prüfung | Downloads |
| --- | --- | ---: |
| [vfx-impacto](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/vfx-impacto.zip) | Plane einen Treffer. Setze den Kontakt auf 0 ms, trenne Vorwarnung und Ausklang und prüfe die Sicht bei zwei gleichzeitigen Angriffen. | ![Downloads · vfx-impacto.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/vfx-impacto.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [vfx-ambiente](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/vfx-ambiente.zip) | Erzeuge Regen unter freiem Himmel. Blende die Emission am Vordach aus, beachte vorhandene Tropfen und teste beide Richtungen. | ![Downloads · vfx-ambiente.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/vfx-ambiente.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [flipbook-vfx](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/flipbook-vfx.zip) | Animiere Rauch als Spritebogen. Fixiere Anker, Abstand und Bildfolge. Prüfe die Schleife in Spielgröße auf überlaufende Ränder. | ![Downloads · flipbook-vfx.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/flipbook-vfx.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [animacion-acciones](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/animacion-acciones.zip) | Verfeinere das Ausweichen. Prüfe Standfüße im Weltraum, einmalige Wurzelbewegung und den Übergang aus dem Lauf. | ![Downloads · animacion-acciones.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/animacion-acciones.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [gfx-portadas](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/gfx-portadas.zip) | Gestalte ein Vorschaubild. Wähle einen Blickfang und prüfe Silhouette und Titel verkleinert in Graustufen. | ![Downloads · gfx-portadas.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/gfx-portadas.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |

### UI, HUD und Bedienkomfort

| ZIP ↓ | Aufgabe und Prüfung | Downloads |
| --- | --- | ---: |
| [ui-inventario](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/ui-inventario.zip) | Entwirf ein Inventar. Vergleiche zwei Objekte und prüfe nach Abbruch per Controller oder Touch, ob der gewählte Platz wieder aktiv ist. | ![Downloads · ui-inventario.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/ui-inventario.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [hud-combate](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/hud-combate.zip) | Ordne Leben und Abklingzeiten an. Halte die Mitte frei. Prüfe Touchflächen bei sichtbarem Gegner und aktiven Effekten. | ![Downloads · hud-combate.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/hud-combate.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [hud-navegacion](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/hud-navegacion.zip) | Führe durch mehrere Etagen. Markiere zuerst die erreichbare Treppe. Prüfe eine 180°-Drehung, sichere Ränder und Ankunft. | ![Downloads · hud-navegacion.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/hud-navegacion.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [qol-jugador](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/qol-jugador.zip) | Reduziere wiederholte Eingaben. Zähle Aktionen vorher und nachher. Teste Abbruch, Verzögerung, lange Texte und Wiedereinstieg. | ![Downloads · qol-jugador.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/qol-jugador.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |

### Lua und Luau

| ZIP ↓ | Aufgabe und Prüfung | Downloads |
| --- | --- | ---: |
| [luau-sistemas](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/luau-sistemas.zip) | Prüfe Roblox-Systeme. Behalte bestehende Remotes bei. Prüfe Zustand und Preis auf dem Server und teste eine doppelte Kaufanfrage. | ![Downloads · luau-sistemas.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/luau-sistemas.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |
| [lua-pruebas](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/lua-pruebas.zip) | Teste Lua oder Luau. Bestimme die Laufzeitumgebung. Isoliere eine reine Funktion und teste mit simulierter Uhr vor, an und nach der Grenze. | ![Downloads · lua-pruebas.zip](https://img.shields.io/github/downloads/kelvinbm2009-code/GAME-ART-SKILLS/lua-pruebas.zip.svg?displayAssetName=false&label=%E2%86%93&style=flat-square&color=036b6b) |

[Lua 5.4](https://www.lua.org/manual/5.4/) · [Luau](https://luau.org/types/) · [Roblox · Client / Server](https://create.roblox.com/docs/scripting/security/client-server-boundary)

### Kampftest

Kombiniere `vfx-impacto` und `hud-combate`. Plane 180 ms Vorbereitung und 4 s Abklingzeit ab dem Treffer. Nach 320 ms bleiben 3,68 s. Brich vor dem Treffer ab und prüfe, welches Ereignis die Abklingzeit auslöst.

<a name="market"></a>

## Externe Empfehlungen · 17

<p align="center"><a href="README.md#market">Español</a> &nbsp; · &nbsp; <a href="EN.md#market">English</a> &nbsp; · &nbsp; <strong>Deutsch</strong> &nbsp; · &nbsp; <a href="FR.md#market">Français</a> &nbsp; · &nbsp; <a href="RU.md#market">Русский</a></p>

Die Auswahl beruht auf konkreten Aufgaben, einsehbaren Anweisungen und nachvollziehbaren Abhängigkeiten. Die Links führen zum geprüften Stand des jeweiligen Autors. Externe Skills sind separat erhältlich. Prüfe Repository, Lizenz, Skripte, Berechtigungen und Kosten. Manche benötigen lokale Programme oder Bezahldienste.

Öffne den Link, wechsle in den übergeordneten Skill-Ordner und lies die README des Autors. Installiere nach dessen Anleitung den vollständigen Ordner mit den Ressourcen. Starte an einer Kopie mit einer reinen Leseaufgabe. Prüfe vor Änderungen in Roblox, welcher Ort geöffnet ist.

| SKILL.md | Quelle | Einsatzgebiet |
| --- | --- | --- |
| [roblox-get-started](https://github.com/Roblox/roblox-studio-agent-plugin/blob/57d72048b1d36da3621628dc280baa86e0c6b125/skills/roblox-get-started/SKILL.md) | Roblox | Studio per MCP verbinden und den Ort prüfen. |
| [blender-environment-kits](https://github.com/el4cteo/blender-skills/blob/04fbfe6f4e93a9c9df623144e4ba64e43645a58b/skills/blender-environment-kits/SKILL.md) | EL4CTEO | Gelände, Biommasken und Modulraster in Blender. |
| [blender-geometry-nodes](https://github.com/el4cteo/blender-skills/blob/04fbfe6f4e93a9c9df623144e4ba64e43645a58b/skills/blender-geometry-nodes/SKILL.md) | EL4CTEO | Attribute und Instanzen in Geometry Nodes prüfen. |
| [blender-game-assets](https://github.com/setcodes/gamedev-skills/blob/096c224aa498a789fa99d476583029fcb9f538e1/skills/blender-game-assets/SKILL.md) | setcodes | Meshes und Detail-Bakes mit Blender MCP. |
| [blender-game-optimization](https://github.com/el4cteo/blender-skills/blob/04fbfe6f4e93a9c9df623144e4ba64e43645a58b/skills/blender-game-optimization/SKILL.md) | EL4CTEO | LOD, Kollision und Texturspeicher vergleichen. |
| [roblox-map](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-map/SKILL.md) | SyphoDev | Wege anhand eines JSON-Plans vor der Ausarbeitung testen. |
| [roblox-vfx-animation](https://github.com/KanzeroG/roblox-vfx-animation/blob/7a9ef2484e2cbb4d08e8dcc174165cf5513858df/SKILL.md) | KanzeroG | Spuren und Treffer am Rig in Studio abstimmen. |
| [roblox-vfx](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-vfx/SKILL.md) | SyphoDev | Angriffsebenen im Browser ansehen. |
| [roblox-ui](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-ui/SKILL.md) | SyphoDev | Ein HUD aus JSON für Rojo und Luau entwerfen. |
| [figma-generate-design](https://github.com/figma/mcp-server-guide/blob/e72fb1f3551281c6e044c1fc6fcdb7e70317ff1e/skills/figma-generate-design/SKILL.md) | Figma | Einen Figma-Entwurf mit figma-use und MCP erstellen. |
| [figma-implement-design](https://github.com/openai/skills/blob/49f948faa9258a0c61caceaf225e179651397431/skills/.curated/figma-implement-design/SKILL.md) | OpenAI | Figma in die Projekt-UI übertragen und Roblox-Anpassungen prüfen. |
| [frontend-design](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/frontend-design/SKILL.md) | Anthropic | Webmenüs, Hierarchie und Typografie. |
| [canvas-design](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/canvas-design/SKILL.md) | Anthropic | Statische Grafiken, Poster und Werbemotive. |
| [roblox-code](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-code/SKILL.md) | SyphoDev | Luau auf Client und Server trennen. Framework-Annahmen prüfen. |
| [systematic-debugging](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/systematic-debugging/SKILL.md) | obra | Einen reproduzierbaren Kamera- oder UI-Fehler eingrenzen. |
| [test-driven-development](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/test-driven-development/SKILL.md) | obra | Lua- und Luau-Regeln mit eigenem Testwerkzeug prüfen. |
| [gh-fix-ci](https://github.com/openai/skills/blob/49f948faa9258a0c61caceaf225e179651397431/skills/.curated/gh-fix-ci/SKILL.md) | OpenAI | Fehler in GitHub Actions mit GitHub CLI untersuchen. |

[↑ GAME-ART-SKILLS](DE.md) · [**Alle 20 herunterladen ↓**](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/releases/latest/download/game-art-pack.zip)
