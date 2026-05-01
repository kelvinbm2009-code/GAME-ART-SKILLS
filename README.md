# MortalGGG57 — Anime Adventure RPG (Roblox)

A "Rogue Piece / Sailor Piece"-style anime adventure RPG framework for Roblox, with a multi-anime power system (Naruto, Bleach, Jujutsu Kaisen, Dragon Ball, One Piece), island world, combat, datastore, UI, VFX/SFX hooks, and QoL systems.

> **Scope note**: This repo ships the full **gameplay framework** (server logic, client controllers, UI, configs, VFX/SFX hooks). It does **not** ship custom 3D models, hand-keyed animations, or original music — those require artist tools (Blender/Moon Animator/DAWs). Placeholder asset IDs from the Roblox public library are used so everything is functional out of the box; swap them with your own assets as you produce them.

---

## Stack

- **Rojo 7** for filesystem ↔ Studio sync ([rojo.space](https://rojo.space))
- **Aftman** for tooling version pinning
- **Selene** + **StyLua** for linting / formatting
- 100% pure Luau — no external runtime dependencies (no Wally needed for the core)

## Quick start

### 1. Install tooling

Install [Aftman](https://github.com/LPGhatguy/aftman/releases), then:

```bash
aftman install
```

This will install pinned versions of `rojo`, `selene`, and `stylua` from `aftman.toml`.

### 2. Install the Rojo Studio plugin

In Studio: **Plugins → Manage Plugins → Find "Rojo"** (by LPGhatguy / rojo-rbx). Or build it locally with `rojo plugin install`.

### 3. Sync to Studio

From the repo root:

```bash
rojo serve
```

In Studio, open the Rojo plugin panel (top bar) and click **Connect**. Now every save in your editor live-syncs to your Studio session.

### 4. Test

Press **Play (F5)** in Studio. You should see:

- Main menu fade-in
- HUD with health/energy/level/beli
- Skills bar (Q/E/R/F/T/Z bindings)
- Press **B** to open inventory, **Esc** for settings, **N** to set a fruit
- Walking around triggers a CharacterAdded flow that auto-saves your profile

### 5. Build a place file (optional)

```bash
rojo build default.project.json --output MortalGGG57.rbxlx
```

Open the resulting `.rbxlx` in Studio.

---

## Project structure

```
src/
├── shared/                 → ReplicatedStorage.Shared (Folder)
│   ├── Constants.lua       Game-wide tunables (combat numbers, cooldowns, etc.)
│   ├── Remotes.lua         Defines all RemoteEvents/Functions (created on require)
│   ├── Net.lua             Lightweight net wrapper with rate limiting
│   ├── Signal.lua          BindableEvent-style signal class
│   ├── Maid.lua            Cleanup helper
│   ├── Util.lua            Misc helpers (lerp, clamp, format, etc.)
│   ├── Configs/
│   │   ├── Animes.lua      All anime power sets (Naruto/Bleach/JJK/DBZ/OP)
│   │   ├── Mobs.lua        Mob templates with stats and loot tables
│   │   ├── Items.lua       Items, weapons, consumables
│   │   ├── Quests.lua      Quest definitions
│   │   ├── Islands.lua     Island metadata for the WorldService
│   │   └── Battlegrounds.lua  PvP battleground metadata (size, spawns, theme)
│   └── VFX/
│       └── Presets.lua     Element-based ParticleEmitter/Beam/Trail presets
├── server/                 → ServerScriptService.Server (Script with init.server.lua)
│   ├── init.server.lua     Server bootstrap, requires & starts all services
│   └── Services/
│       ├── DataService.lua DataStore profile load/save with autosave & retries
│       ├── PlayerService.lua  Character spawn, leaderstats, profile binding
│       ├── CombatService.lua  Damage, hit registration, knockback, ragdoll
│       ├── FruitService.lua   Anime power activation, cooldowns, mastery XP
│       ├── MobService.lua     Mob spawning + simple FSM AI
│       ├── QuestService.lua   Quest progression and rewards
│       ├── EconomyService.lua Beli (currency) and shop transactions
│       ├── WorldService.lua   Island management, spawn points
│       ├── BattlegroundService.lua  Procedural PvP arena builder (Konoha map, etc.)
│       └── AntiExploit.lua    Speed/teleport detection, rate-limit hooks
├── client/                 → StarterPlayerScripts.Client (LocalScript with init.client.lua)
│   ├── init.client.lua     Client bootstrap
│   └── Controllers/
│       ├── InputController.lua    Keybinds + UserInputService routing
│       ├── CombatController.lua   M1 chain, skill activation, target lock
│       ├── CameraController.lua   Custom camera shake / focus / cinematic
│       ├── AnimationController.lua Animation track manager with crossfading
│       ├── VFXController.lua      Spawns presets from VFX.Presets at runtime
│       ├── SFXController.lua      Sound pool, spatial sounds, music ducking
│       └── NotificationController.lua  Toast notifications with queue
└── client/UI/              → Built procedurally inside UIController
    ├── MainMenu.lua        Fullscreen play/settings/credits
    ├── Hud.lua             Health/energy bars, level, beli, minimap stub
    ├── SkillsBar.lua       Q/E/R/F/T/Z slots with cooldown radial sweeps
    ├── Inventory.lua       Grid inventory with item tooltips
    ├── Shop.lua            Vendor UI with categories
    ├── Settings.lua        Graphics/audio/keybind tabs (with rebind)
    └── DamageNumbers.lua   Floating damage indicators with crit colors
```

## Key systems

### Multi-anime power system

`src/shared/Configs/Animes.lua` defines each anime as a "fruit/spirit" set. Each entry has:

- `name`, `rarity`, `element`
- `passive` (always-on stat or hook)
- `skills` (array of skill defs with `name`, `cooldown`, `energyCost`, `damage`, `range`, `vfxPreset`, `sfxId`, `animationId`)

Adding a new anime is one entry — `FruitService` and `CombatController` consume the table directly.

### Combat

Server-authoritative damage. The client requests a skill via the `RequestSkill` remote, the server validates cooldown/energy/range, applies damage with knockback/ragdoll, and broadcasts a `SkillFired` event for VFX replication.

### DataStore

`DataService` uses `ProfileTemplate` schema with versioning. Profiles auto-save every 60s, on `PlayerRemoving`, on `BindToClose`, with retry-on-fail. Includes session locking via `UpdateAsync`.

### UI / QoL

All UI is built procedurally in code (no `.rbxm` blobs to maintain). Tweens use `TweenService` with smoothed easing. Includes settings persistence (graphics quality, master volume, custom keybinds) via the same DataStore profile.

## Where to extend

- **Add an anime**: append to `src/shared/Configs/Animes.lua`. Define skills, point them at VFX presets in `src/shared/VFX/Presets.lua`.
- **Add an island**: add an entry in `src/shared/Configs/Islands.lua` and a model in `Workspace.Islands`. `WorldService` will register spawn points and mob spawners.
- **Add a PvP battleground**: append a definition to `src/shared/Configs/Battlegrounds.lua`. `BattlegroundService` will build it procedurally under `Workspace.Battlegrounds.<id>`. Two prototype maps ship today:
  - **Konoha Training Grounds** — a compact 4–8 player Naruto-styled arena with a central sand pit, four corner huts, scattered trees and rocks, and two low rooftops for vertical play.
  - **Culled Colony Arena** — a Jujutsu Kaisen / Ryu Ishigori-themed 4–8 player ruined-city arena with a central Granite Blast crater, four broken concrete towers on the diagonals, six rusted shipping containers as low cover, two metal catwalks for vertical play, and glowing cursed-energy fissures radiating from the crater. Pairs with the `ryuIshigori` moveset (Cursed Energy Discharge, Granite Blast, Hollow Wicker Basket, Maximum Output: Body Spike, Cursed Charge Stance, Maximum Cursed Energy Output ult).
- **Add a mob**: append to `src/shared/Configs/Mobs.lua`.
- **Custom VFX**: drop a function returning a configured ParticleEmitter/Trail/Beam in `Presets.lua` and reference its key from a skill.
- **Custom animations**: replace placeholder asset IDs in `Animes.lua` skills with your own animation IDs (uploaded through Studio's Animation Editor / Moon Animator).

## License

Proprietary / your project. Modify and ship freely under your Roblox experience.
