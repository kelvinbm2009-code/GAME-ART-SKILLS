# Steal a Boss — Roblox Tycoon Game

A "Steal a Brainrot"-style tycoon-meets-thievery game for Roblox, built in pure Luau on Rojo. Each player gets a plot with a conveyor belt that spits out epic bosses (slimes, dragons, gods, secret tier). Bosses generate $/sec when placed on your plot. Other players can stand on your plot, hold E, and **steal them**. Rebirth for permanent income bonuses. Buy gamepasses for x2/x3/x6 cash, faster spawns, more slots, etc. Limited-time events (Blood Moon, Golden Hour, Boss Rush, Void Incursion) buff the whole server.

> **What this repo is**: the full **gameplay framework + procedural world**. The server builds the lobby, plots, conveyors, and procedural placeholder boss models on boot, so the game runs end-to-end the moment you press F5. Drop in real models / icons / sounds when you have them.

> **What this repo is NOT**: a guarantee of "top 1 on Roblox". That depends on your launch, marketing, TikTok, social loop, and iteration. The code gives you a strong, polished base to start from.

---

## Stack

- **Rojo 7** for filesystem ↔ Studio sync ([rojo.space](https://rojo.space))
- **Aftman** for tooling version pinning
- **Selene** + **StyLua** for linting / formatting
- 100% pure Luau — no external runtime dependencies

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

- A central spawn pad and 8 plots laid out in a row.
- Top bar HUD: Cash · Gems · $/Sec · Rebirth count.
- Bottom-left buttons: Inventory, Shop, Rebirth, Codes, Leaderboard.
- Walk to your plot (you're auto-assigned plot 1 the first time). Bosses spawn on the conveyor every ~6 seconds. Step onto the yellow strip and press **E** to claim. Each placed boss generates $/sec.
- Walk to *another* player's plot and **hold E** on one of their placed bosses to steal it (3-second hold).
- Press **B** for inventory · **P** for shop · **R** to rebirth · **C** for codes · **L** for leaderboard.

### 5. Build a place file (optional)

```bash
rojo build default.project.json --output StealABoss.rbxlx
```

Open the resulting `.rbxlx` in Studio.

---

## Project structure

```
src/
├── shared/                     → ReplicatedStorage.Shared
│   ├── Constants.lua           Game-wide tunables (plot size, conveyor speed, economy, anti-exploit)
│   ├── Remotes.lua             Defines all RemoteEvents/Functions (created on first require)
│   ├── Net.lua                 Lightweight net wrapper with rate limiting
│   ├── Signal.lua              BindableEvent-style signal class
│   ├── Maid.lua                Cleanup helper
│   ├── Util.lua                Misc helpers (formatNumber w/ K/M/B/T/Qa, weightedRandom, etc.)
│   └── Configs/
│       ├── Bosses.lua          ~25 boss definitions across all rarities
│       ├── Rarities.lua        Common → Uncommon → Rare → Epic → Legendary → Mythic → Godly → Secret
│       ├── Mutations.lua       None / Shiny / Gold / Cursed / Rainbow / Void / Ascended
│       ├── Gamepasses.lua      VIP, x2/x3 Cash, Fast Spawn, Bigger Plot, Speedy Thief, Lucky Roll
│       ├── DevProducts.lua     $10K/$100K/$1M cash packs, gem packs, timed boosts, free rebirth
│       ├── Codes.lua           RELEASE, WELCOME, BOSS, LUCKY, GEMS100, 1KLIKES
│       └── Events.lua          Blood Moon, Golden Hour, Boss Rush, Void Incursion
├── server/                     → ServerScriptService.Server
│   ├── init.server.lua         Bootstrap: loads services in correct order
│   └── Services/
│       ├── DataService.lua     ProfileTemplate-style DataStore w/ session-locking, retries, BindToClose
│       ├── WorldService.lua    Procedurally builds lobby, plots, conveyors on boot
│       ├── PlotService.lua     Owns player↔plot mapping + placed bosses on each plot
│       ├── BossSpawner.lua     Rolls boss/rarity/mutation, builds placeholder models w/ aura
│       ├── ConveyorService.lua Spawn loop on each plot's belt + claim logic
│       ├── EconomyService.lua  $/sec tick + sell + offline-income reconciliation (capped 8h)
│       ├── StealService.lua    Hold-E steal flow w/ range checks, cooldowns, anti-grief grace
│       ├── RebirthService.lua  Rebirth cost (10K * 4.2^n), wipe bosses, +15% income/rebirth permanent
│       ├── GamepassService.lua Ownership cache + ProcessReceipt for DevProducts
│       ├── EventService.lua    Server-wide event rotation (composes on top of Gamepass multipliers)
│       ├── CodesService.lua    Single-use redemption per player
│       ├── LeaderboardService.lua  In-memory top-N broadcast every 30s
│       ├── AntiExploit.lua     WalkSpeed/JumpPower clamp + teleport detection
│       └── PlayerService.lua   leaderstats + GetProfile RemoteFunction
└── client/                     → StarterPlayerScripts.Client
    ├── init.client.lua         Boots controllers in dependency order, then pulls profile
    ├── UI/
    │   └── UIKit.lua           Tiny shared helpers for modals, buttons, lists, strokes, colors
    └── Controllers/
        ├── ProfileController.lua    Local cache, `Changed` signal
        ├── NotificationController.lua  Toast queue + broadcast feed (steals, rebirths)
        ├── HudController.lua    Top stats bar + bottom button row
        ├── InteractController.lua    Polls for nearest boss, decides claim/steal action on E
        ├── StealVisualController.lua  Hold-progress bar + screen-edge red flash for victim
        ├── InventoryController.lua    Owned bosses list with Sell button
        ├── ShopController.lua    Gamepasses + DevProducts UI
        ├── RebirthController.lua    Confirmation modal
        ├── CodesController.lua    Code redemption text input
        ├── LeaderboardController.lua  3-tab top-N leaderboard
        ├── EventController.lua    Top banner with active event + countdown
        └── InputController.lua    Hotkey routing (B/P/R/C/L/Escape)
```

## Key systems

### Spawn → Claim → Place → Earn

`ConveyorService` runs a loop per plot: every `Constants.Conveyor.SPAWN_INTERVAL_BASE / spawnRateBonus` seconds (capped at `SPAWN_INTERVAL_MIN`), if there are fewer than `MAX_BOSSES_ON_BELT` (4) on the belt, it calls `BossSpawner.roll(luck)` to pick a rarity (weighted by `Rarities.weightedList()`) and a boss def of that rarity, plus a mutation. The model is built procedurally in `BossSpawner.buildModel` (or cloned from `ReplicatedStorage.Models.Bosses[bossId]` if you've added one) and tweened from `BeltSpawn` to `BeltExit`. Pressing **E** while on the yellow claim strip fires `RequestClaimBoss(instanceId)`, which `PlotService:PlaceBoss` puts on the first free podium slot.

### Stealing

`StealService:_handleStart(player, instanceId)`:
1. Validates: instance is placed (not on belt), thief ≠ owner, in range, no cooldown, past anti-grief grace window.
2. Slows thief's walkspeed to `STEAL_WALK_SPEED_WHILE_CARRYING` (12).
3. Notifies victim with a flashing red screen edge + toast.
4. Polls every 0.1s: distance check, target still placed, thief still holding E.
5. On completion, transfers ownership: `PlotService:_stealMove` removes from victim's plot data, then `PlaceBoss` places it on thief's plot (or sends to inventory if their plot is full).
6. Cooldowns applied. `BossStolen` + `BroadcastFeed` fire to all clients.

### Income tick

`EconomyService` ticks every `CASH_TICK_INTERVAL` (1s). For each player, sums up `$/sec` across all placed bosses, multiplied by:
- the player's gamepass income aggregate (VIP × x2 × x3 stacks),
- their active timed boost (if any),
- the active server event multiplier,
- their rebirth bonus (already baked into the per-boss income).

Cash is added to `profile.cash` and a partial `ProfileUpdated` is replicated to the owner only.

### Offline income

On profile load, `EconomyService.applyOfflineIncome(player)` computes `(rate × elapsedSec × OFFLINE_INCOME_RATIO)` capped at 8 hours and grants it as a welcome-back bonus.

### Rebirth

Cost = `REBIRTH_REQUIREMENT_BASE × REBIRTH_REQUIREMENT_GROWTH ^ rebirths` (e.g. 10K, 42K, 176K, 740K, …). Wipes placed + inventory bosses, sets cash to 0, +1 rebirth, +5 gems, broadcasts to feed. The +15%/rebirth income bonus is applied via `BossSpawner.computeIncome`'s `rebirthMult = 1 + rebirths * 0.15`.

### DataStore

`DataService` uses `Constants.Data.PROFILE_STORE` ("StealABossProfileV1"). Profiles auto-save every 60s, on `PlayerRemoving`, on `BindToClose`, with retry-on-fail. `Util.attempt(retries, delay, fn)` is used for retries.

## Where to extend

### Add a new boss
Append to `src/shared/Configs/Bosses.lua`. Set `id`, `rarity`, `baseIncome`, etc. The spawner picks it up automatically. To use a real model instead of the procedural placeholder, drop a Model named `<id>` (with `PrimaryPart` set) into `ReplicatedStorage.Models.Bosses`.

### Add a new rarity
Add an entry to `src/shared/Configs/Rarities.lua` with weight + multipliers, and append the key to `Order`. Then add bosses of that rarity.

### Add a new gamepass
1. Create the gamepass on Roblox Creator Hub. Note its `assetId`.
2. Add an entry to `src/shared/Configs/Gamepasses.lua`. Set `assetId`, `priceRobux`, and `effects`.
3. `GamepassService:_aggregateEffect` already aggregates known effects. If you add a new effect type, also wire it in `GamepassService:Start`.

### Add a new dev product
1. Create on Creator Hub. Note `productId`.
2. Add entry to `src/shared/Configs/DevProducts.lua`. Set `assetId = productId` and one of `grantCash` / `grantGems` / `grantRebirths` / `grantTimedBoost`.
3. `GamepassService.processReceipt` will handle it via `MarketplaceService.ProcessReceipt`.

### Add a new code
Append to `src/shared/Configs/Codes.lua`. Single-use is automatic.

### Add a new event
Append to `src/shared/Configs/Events.lua` and add the key to `Rotation`. The rotation loop in `EventService` will pick it.

### Tune the economy
All numeric constants live in `src/shared/Constants.lua` — `Plot`, `Economy`, `Conveyor`, `Steal`. Change one number, rerun.

## Things you should set up before launching

1. **Create the gamepasses on Roblox** and replace each `assetId = 0` in `Gamepasses.lua` with the real ID.
2. **Create the dev products** and replace each `assetId = 0` in `DevProducts.lua`.
3. **Replace the placeholder boss models** by dropping real Models into `ReplicatedStorage.Models.Bosses` (Roblox Studio side, not the repo). The spawner clones them automatically.
4. **Replace placeholder icons / sounds** in Bosses.lua / Rarities.lua (`iconAssetId`, `chime`).
5. **Tune** `Constants.Conveyor.SPAWN_INTERVAL_BASE` and `Constants.Economy.REBIRTH_REQUIREMENT_*` based on playtests.

## License

Proprietary / your project. Modify and ship freely under your Roblox experience.
