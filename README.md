# MortalGGG57 — Anime Adventure RPG Framework (Roblox)

A modular, open-source anime adventure RPG framework for Roblox built in Luau. Inspired by classic *Rogue Piece / Sailor Piece* mechanics, it provides ready-to-use core systems for multi-anime powers, combat, island progression, data persistence, and audiovisual feedback.

## Features

- **Multi-Anime Power System:** Modular architecture supporting abilities and progression inspired by *Naruto, Bleach, Jujutsu Kaisen, Dragon Ball,* and *One Piece*.
- **Combat & State Management:** Structured hitboxes, cooldown handling, and server-authoritative combat validation.
- **Island World & Progression:** Framework designed for multi-island exploration, PvP battlegrounds (such as Konoha Training Grounds), and quest scaling.
- **DataStore Integration:** Safe player data loading, saving, and session locking to prevent data loss.
- **VFX / SFX Hooks & UI:** Decoupled client-side hooks for visual effects, sound triggers, and responsive HUD elements.

## Tech Stack & Tooling

This project uses a modern external Roblox workflow:

- **[Rojo](https://rojo.space):** Syncs local Luau scripts into Roblox Studio.
- **[Aftman](https://github.com):** Manages toolchain versions (`aftman.toml`).
- **[Selene](https://github.io):** Static analysis and linting for Luau (`selene.toml`).
- **[StyLua](https://github.com):** Automated code formatting (`stylua.toml`).

## Getting Started

### Prerequisites
Make sure you have [Roblox Studio](https://roblox.com) and [Aftman](https://github.com) installed on your machine.
### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com
   cd MortalGGG57




bash
aftman install


bash
rojo serve default.project.json



MortalGGG57/
├── src/                  # Core Luau source code (Server, Client, Shared)
├── aftman.toml           # Toolchain configuration
├── default.project.json  # Rojo project mapping
├── selene.toml           # Linter rules
├── stylua.toml           # Code style configuration
└── README.md             # Project documentation
