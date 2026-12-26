# GAME-ART-SKILLS

<p align="center"><a href="README.md">Español</a> &nbsp; · &nbsp; <a href="EN.md">English</a> &nbsp; · &nbsp; <a href="DE.md">Deutsch</a> &nbsp; · &nbsp; <strong>Français</strong> &nbsp; · &nbsp; <a href="RU.md">Русский</a></p>

<p align="center"><img src="portada.png" width="810" alt="Cour pavée entourée de temples aux toits bleus, d’une pagode et de montagnes boisées."><br><em>Image créée par Claude Opus 5.6</em></p>

**Du plan à une rue jouable.** Crée un carrefour de nuit dans Blender et Roblox Studio. Choisis l’une des 20 skills pour Claude, ChatGPT ou Codex et vérifie le résultat avec un test concret.

[**20 skills originales ↓**](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/raw/refs/heads/main/game-art-pack.zip) &nbsp; · &nbsp; [Installation](#setup) &nbsp; · &nbsp; [Tutoriel du métro](#metro) &nbsp; · &nbsp; [Catalogue](#skills) &nbsp; · &nbsp; [Sélection externe](#market)

**Autres guides en espagnol**

[**95 pour Blender**](COLECCIONES.md#blender) · [**18 pour Roblox**](COLECCIONES.md#roblox) · [**29 pour le design visuel**](COLECCIONES.md#astra)

[Skills de Claude et ChatGPT](ASISTENTES.md) · [Plugins](PLUGINS.md) · [Guides MCP](MCP.md)

<a name="setup"></a>

## Installation

Commence par [mapa-rutas](mapa-rutas.zip?raw=true) et [acceso-metro](acceso-metro.zip?raw=true). Chaque ZIP individuel contient un dossier avec un fichier `SKILL.md`. Décompresse d’abord le pack complet et sélectionne les dossiers dans `game-art-skills/skills`. Leurs noms restent les mêmes dans les cinq langues.

**Sans installation** · Colle dans le chat la consigne du tutoriel et la ligne correspondante du catalogue. Si tu disposes uniquement du chat, demande un plan ou un script à relire. Une skill donne des instructions. Pour modifier une scène en direct, utilise une connexion comme [Roblox Studio](https://github.com/Roblox/roblox-studio-agent-plugin) ou [MCP for Blender](https://github.com/ahujasid/mcp-for-blender).

- **[Claude](https://support.claude.com/en/articles/12512180-use-skills-in-claude)** · Plugins → Add → Upload plugin. Importe un seul ZIP individuel et active la skill. Si tu vois Customize, ouvre Skills et sélectionne l’option d’importation.
- **[ChatGPT](https://help.openai.com/en/articles/20001066-skills-in-chatgpt)** · Plugins → Skills → Add → Upload from your computer. Si ton espace le permet, importe une skill dans un format pris en charge. Si l’onglet est absent, utilise les [instructions du projet](https://help.openai.com/en/articles/10169521-projects-in-chatgpt).
- **Claude Code / Codex** · Copie le dossier dans ton projet, ouvre une nouvelle session et appelle la skill. Si elle reste introuvable, vérifie que le dossier entre son nom et `SKILL.md` n’est pas en double.

|  | SKILL.md | Essai dans le chat |
| --- | --- | --- |
| [Claude Code](https://code.claude.com/docs/en/skills) | `.claude/skills/mapa-rutas/SKILL.md` | `/mapa-rutas` |
| [Codex](https://developers.openai.com/codex/skills/) | `.agents/skills/mapa-rutas/SKILL.md` | `$mapa-rutas` |

<a name="metro"></a>

## Carrefour de nuit et accès au métro

<p align="center"><a href="README.md#metro">Español</a> &nbsp; · &nbsp; <a href="EN.md#metro">English</a> &nbsp; · &nbsp; <a href="DE.md#metro">Deutsch</a> &nbsp; · &nbsp; <strong>Français</strong> &nbsp; · &nbsp; <a href="RU.md#metro">Русский</a></p>

**`mapa-rutas` + `acceso-metro` + `kit-arquitectura`**

> Conçois un carrefour de 48 × 48 studs pour un avatar de 5,5 studs. A et B sont distants de 36 studs. À 16 studs/s, compare le trajet direct à un détour de 6 studs vers le nord avec retour sur l’axe. En B, descends de 12 studs jusqu’au métro. Fournis un plan, une coupe, un kit modulaire, les pivots et les tests à réaliser. Réponds en français.

| Plan XZ · 16 studs/s | Segments en studs | Temps |
| --- | --- | ---: |
| Ligne droite A → B | 36 | 2,25 s |
| Détour au nord | 6 + 36 + 6 = 48 | 3 s |
| Grand détour | 18 + 36 + 18 = 72 | 4,5 s |

**Coupe en B.** Pars de la cote 0 et descends de 6 studs. Traverse le palier de 4 studs à la cote −6, puis descends encore de 6 studs pour atteindre le quai à −12.

1. **Trace les trajets.** Place A en (−18, 0) et B en (18, 0). Le détour passe par (−18, −6) et (18, −6). Une attaque de rayon 8 centrée en (0, −3) touche les deux trajets. Avec 18 studs d’écart, elle ne peut plus atteindre les deux axes parallèles à la fois. Vérifie la largeur de l’avatar et les abris aux extrémités communes.
2. **Modélise une section dans Blender.** Prévois deux volées de huit contremarches de 0,75 stud. Chaque volée compte sept girons de 1,5 stud et débouche sur le palier ou le sol. La longueur horizontale vaut 10,5 + 4 + 10,5 = 25. Répète le profil biseauté avec Array, trace la rampe avec une courbe et donne de l’épaisseur à l’auvent avec Solidify. Place le pivot en B sur le bord supérieur.
3. **Importe et teste.** Étalonne l’échelle avec une porte de 9 studs. Importe une copie dans Studio et vérifie la caméra sous le plafond, les collisions dans le passage et le virage sur le palier. Compare les néons avec et sans halo depuis le même angle. Essaie les contrôles tactiles et mesure les performances sur un téléphone réel.

Vérification facultative avec [Luau CLI](https://luau.org/getting-started). Examine puis télécharge [metro-check.luau](metro-check.luau). Lance `luau metro-check.luau` depuis son dossier. Ce test contrôle distances, marches et recharge. Vérifie caméra et collisions dans Studio.

[3D Importer](https://create.roblox.com/docs/studio/importer) · [Studio](https://create.roblox.com/docs/studio/testing-modes) · [MicroProfiler](https://create.roblox.com/docs/performance-optimization/microprofiler) · [Blender](https://docs.blender.org/manual/en/latest/modeling/modifiers/index.html)

<a name="skills"></a>

## Catalogue · 20

<p align="center"><a href="README.md#skills">Español</a> &nbsp; · &nbsp; <a href="EN.md#skills">English</a> &nbsp; · &nbsp; <a href="DE.md#skills">Deutsch</a> &nbsp; · &nbsp; <strong>Français</strong> &nbsp; · &nbsp; <a href="RU.md#skills">Русский</a></p>

Chaque lien télécharge une skill. Elle contient un guide rapide en cinq langues et une procédure technique détaillée en espagnol. Demande une réponse en français. Consulte les sources dans [SKILLS.md](SKILLS.md).

### Cartes et modélisation

| ZIP ↓ | Demande et vérification |
| --- | --- |
| [mapa-rutas](mapa-rutas.zip?raw=true) | Trace une arène JcJ. Compare la longueur, le temps et l’exposition de deux trajets. Une seule attaque de zone bloque-t-elle les deux sorties ? |
| [kit-arquitectura](kit-arquitectura.zip?raw=true) | Modélise une façade dans Blender. Aligne trois modules de 8 studs, tourne l’angle de 90° et vérifie les origines et les raccords. |
| [acceso-metro](acceso-metro.zip?raw=true) | Modélise un escalier de métro. Répartis le dénivelé en contremarches égales, compte le palier à part et vérifie caméra et collisions sous le plafond. |
| [relieve-natural](relieve-natural.zip?raw=true) | Végétalise une pente. Fixe la graine, filtre les inclinaisons et protège le chemin selon l’emprise réelle des objets. Compare deux passes. |
| [mapa-materiales](mapa-materiales.zip?raw=true) | Texture un kit urbain. Harmonise les pixels par stud, espace les îlots UV et inspecte le raccord en lumière rasante. |
| [luz-nocturna](luz-nocturna.zip?raw=true) | Éclaire une entrée de nuit. Fige la caméra et l’exposition, puis vérifie la silhouette en niveaux de gris sans halo. |
| [mapa-rendimiento](mapa-rendimiento.zip?raw=true) | Mesure les ralentissements. Refais le même trajet sur le même appareil, modifie une seule couche et compare médiane et 95e centile du temps par image. |
| [roblox-entornos](roblox-entornos.zip?raw=true) | Dispose des MeshParts sur Terrain. Vérifie l’échelle, les normales du sol et le volume occupé. Relance pour repérer les doublons. |
| [blender-props](blender-props.zip?raw=true) | Crée un accessoire. Garde les modificateurs éditables. Réimporte une copie et compare dimensions, pivot et orientation. |

### VFX, animation et GFX

| ZIP ↓ | Demande et vérification |
| --- | --- |
| [vfx-impacto](vfx-impacto.zip?raw=true) | Synchronise un impact. Place le contact à 0 ms, sépare anticipation et dissipation et contrôle la lisibilité de deux attaques simultanées. |
| [vfx-ambiente](vfx-ambiente.zip?raw=true) | Crée de la pluie. Atténue l’émission sous l’auvent, tiens compte des gouttes encore actives et franchis le seuil dans les deux sens. |
| [flipbook-vfx](flipbook-vfx.zip?raw=true) | Anime une planche de fumée. Fixe le repère, les marges et l’ordre des images. Vérifie la boucle à taille réelle et les débordements. |
| [animacion-acciones](animacion-acciones.zip?raw=true) | Ajuste une esquive. Vérifie les appuis dans le repère du monde, le déplacement unique de la racine et la transition depuis la course. |
| [gfx-portadas](gfx-portadas.zip?raw=true) | Compose une miniature. Choisis un point focal et vérifie la silhouette et le titre en petit format et en niveaux de gris. |

### UI, HUD et confort de jeu

| ZIP ↓ | Demande et vérification |
| --- | --- |
| [ui-inventario](ui-inventario.zip?raw=true) | Conçois un inventaire. Compare deux objets et vérifie que l’annulation rend le focus à la case choisie à la manette ou au toucher. |
| [hud-combate](hud-combate.zip?raw=true) | Place la vie et les temps de recharge. Dégage le centre et teste les commandes tactiles en présence d’un adversaire et d’effets. |
| [hud-navegacion](hud-navegacion.zip?raw=true) | Guide le joueur entre deux étages. Indique d’abord l’escalier accessible. Teste un demi-tour, les marges et l’arrivée. |
| [qol-jugador](qol-jugador.zip?raw=true) | Réduis les manipulations répétées. Compte les actions avant et après. Teste annulation, latence, libellés longs et réapparition. |

### Lua et Luau

| ZIP ↓ | Demande et vérification |
| --- | --- |
| [luau-sistemas](luau-sistemas.zip?raw=true) | Révise un système Roblox. Conserve les événements existants. Valide état et prix côté serveur et rejoue un achat pour détecter les doublons. |
| [lua-pruebas](lua-pruebas.zip?raw=true) | Débogue Lua ou Luau. Identifie l’environnement, isole une fonction pure et teste avant, à et après l’échéance avec une horloge simulée. |

[Lua 5.4](https://www.lua.org/manual/5.4/) · [Luau](https://luau.org/types/) · [Roblox · Client / Server](https://create.roblox.com/docs/scripting/security/client-server-boundary)

### Test en combat

Combine `vfx-impacto` et `hud-combate`. Demande une préparation de 180 ms puis une recharge de 4 s à partir du contact. À 320 ms il reste 3,68 s. Annule avant l’impact et identifie l’événement qui déclenche la recharge.

<a name="market"></a>

## Sélection externe · 17

<p align="center"><a href="README.md#market">Español</a> &nbsp; · &nbsp; <a href="EN.md#market">English</a> &nbsp; · &nbsp; <a href="DE.md#market">Deutsch</a> &nbsp; · &nbsp; <strong>Français</strong> &nbsp; · &nbsp; <a href="RU.md#market">Русский</a></p>

Notre sélection privilégie les tâches concrètes, les instructions consultables et les dépendances identifiables. Chaque lien pointe vers la révision examinée chez l’auteur. Les skills externes sont séparées de nos ZIP. Vérifie le dépôt, la licence, les scripts, les autorisations et les coûts. Certaines nécessitent des logiciels locaux ou des services payants.

Ouvre le lien, remonte au dossier de la skill et lis le README de l’auteur. Installe le dossier complet et ses ressources selon cette procédure. Commence en lecture seule sur une copie. Dans Roblox, identifie le lieu ouvert avant toute modification.

| SKILL.md | Source | Quand la choisir |
| --- | --- | --- |
| [roblox-get-started](https://github.com/Roblox/roblox-studio-agent-plugin/blob/57d72048b1d36da3621628dc280baa86e0c6b125/skills/roblox-get-started/SKILL.md) | Roblox | Connecter Studio via MCP et identifier le lieu. |
| [blender-environment-kits](https://github.com/el4cteo/blender-skills/blob/04fbfe6f4e93a9c9df623144e4ba64e43645a58b/skills/blender-environment-kits/SKILL.md) | EL4CTEO | Terrain, masques de biomes et grille modulaire dans Blender. |
| [blender-geometry-nodes](https://github.com/el4cteo/blender-skills/blob/04fbfe6f4e93a9c9df623144e4ba64e43645a58b/skills/blender-geometry-nodes/SKILL.md) | EL4CTEO | Déboguer les attributs et instances de Geometry Nodes. |
| [blender-game-assets](https://github.com/setcodes/gamedev-skills/blob/096c224aa498a789fa99d476583029fcb9f538e1/skills/blender-game-assets/SKILL.md) | setcodes | Reconstruire les maillages et cuire les détails avec Blender MCP. |
| [blender-game-optimization](https://github.com/el4cteo/blender-skills/blob/04fbfe6f4e93a9c9df623144e4ba64e43645a58b/skills/blender-game-optimization/SKILL.md) | EL4CTEO | Comparer les niveaux de détail, les collisions et la mémoire des textures. |
| [roblox-map](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-map/SKILL.md) | SyphoDev | Tester les chemins à partir d’un plan JSON avant les finitions. |
| [roblox-vfx-animation](https://github.com/KanzeroG/roblox-vfx-animation/blob/7a9ef2484e2cbb4d08e8dcc174165cf5513858df/SKILL.md) | KanzeroG | Synchroniser traînées et impacts sur un rig dans Studio. |
| [roblox-vfx](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-vfx/SKILL.md) | SyphoDev | Prévisualiser les couches d’une attaque dans un navigateur. |
| [roblox-ui](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-ui/SKILL.md) | SyphoDev | Prototyper un HUD à partir de JSON pour Rojo et Luau. |
| [figma-generate-design](https://github.com/figma/mcp-server-guide/blob/e72fb1f3551281c6e044c1fc6fcdb7e70317ff1e/skills/figma-generate-design/SKILL.md) | Figma | Créer une vue Figma avec figma-use et MCP. |
| [figma-implement-design](https://github.com/openai/skills/blob/49f948faa9258a0c61caceaf225e179651397431/skills/.curated/figma-implement-design/SKILL.md) | OpenAI | Transposer une interface Figma puis vérifier l’adaptation à Roblox. |
| [frontend-design](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/frontend-design/SKILL.md) | Anthropic | Prototypes de menus web, hiérarchie et typographie. |
| [canvas-design](https://github.com/anthropics/skills/blob/719bc4d770751e89b8937629f83a2f87bcdef070/skills/canvas-design/SKILL.md) | Anthropic | Visuels fixes, affiches et illustrations promotionnelles. |
| [roblox-code](https://github.com/SyphoDev-yt/roblox-ai-skills/blob/cf6891a952c9dff7c6d102fc4fcedac8947bb90c/skills/roblox-code/SKILL.md) | SyphoDev | Vérifier la séparation client-serveur en Luau et les conventions du projet. |
| [systematic-debugging](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/systematic-debugging/SKILL.md) | obra | Isoler la cause d’un défaut reproductible de caméra ou d’interface. |
| [test-driven-development](https://github.com/obra/superpowers/blob/522986dabe61efd8bee711a6ffe30df679cf6195/skills/test-driven-development/SKILL.md) | obra | Tester la logique Lua et Luau avec ton outil de test. |
| [gh-fix-ci](https://github.com/openai/skills/blob/49f948faa9258a0c61caceaf225e179651397431/skills/.curated/gh-fix-ci/SKILL.md) | OpenAI | Analyser un échec de GitHub Actions avec GitHub CLI. |

[↑ GAME-ART-SKILLS](FR.md) · [**Télécharger les 20 ↓**](https://github.com/kelvinbm2009-code/GAME-ART-SKILLS/raw/refs/heads/main/game-art-pack.zip)
