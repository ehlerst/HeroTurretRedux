# HeroTurretRedux - Gemini Context

HeroTurretRedux is a Factorio mod (version 2.0+) that introduces a dynamic ranking system for turrets. Turrets earn "experience" through kills and damage dealt, progressing through ranks to gain significant stat buffs and visual insignia.

## Project Overview

- **Purpose:** Enhances turret gameplay by rewarding longevity and combat effectiveness with tiered upgrades (Private 1st Class to Supreme Commander).
- **Core Technology:** Factorio Lua API (v2.0).
- **Architecture:**
  - **Prototype Generation:** Dynamically creates ranked versions of nearly all turrets (Vanilla and Modded) during the data loading stage.
  - **Runtime Logic:** Monitors entity deaths and replaces turrets with their higher-ranked counterparts once kill or damage thresholds are met.
  - **Visuals:** Uses sprite layering to overlay rank badges on top of existing turret graphics.

## Directory Structure & Key Files

- `info.json`: Mod metadata (name, version, dependencies).
- `control.lua`: Runtime entry point. Manages the script registration system and event routing.
- `data.lua`, `data-updates.lua`, `data-final-fixes.lua`: Data stage entry points.
- `prototypes/scripts/`:
  - `types.lua`: The "factory" for ranked turret prototypes. It iterates through `data.raw` to generate ranked entities, items, and recipes.
  - `turrets.lua`: Contains the runtime logic for detecting kills, calculating rank-ups, and performing the turret replacement.
  - `defines.lua`: Centralized constants, default thresholds, and event group definitions.
  - `util.lua`: Library of helper functions for table manipulation, entity validation, and icon generation.
- `settings.lua`: Defines startup and runtime settings for multipliers, custom rank names, and feature toggles.
- `locale/`: Internationalization files for various languages.
- `graphics/`: Contains the rank insignia textures used for overlays.

## Core Mechanisms

### Ranking Logic
Rank ups are triggered by the `on_entity_died` event. When an entity dies, the mod identifies the `cause` (the turret). If the turret's kill count or damage dealt crosses a threshold (defined in `defines.lua` and modified by settings), `local_replace_turret` in `turrets.lua` swaps the entity with its next-rank version while preserving:
- Health (percentage-based or maxed depending on settings).
- Kills and Damage Dealt.
- Inventory (Ammo).
- Fluid levels.
- Circuit connections and Control Behavior.
- Quality.

### Prototype Generation
In `types.lua`, the mod scans `data.raw` for turret types (`ammo-turret`, `fluid-turret`, `electric-turret`, `artillery-turret`). For each valid turret, it generates up to 6 (default) ranked variants. Each variant's stats (health, range, cooldown, etc.) are scaled based on its rank and user settings.

## Development Conventions

- **Script Registration:** Instead of direct `script.on_event` calls in sub-modules, use `heroturrets.register_script(table)` in `control.lua` to maintain a clean event-driven architecture.
- **Prototypes:** Avoid hard-coding turret names. Logic should be generic to support compatibility with other mods (e.g., Rampant Arsenal).
- **Settings:** Prefer `settings.startup` for anything affecting prototype generation and `settings.global` for runtime behavior.
- **Logging:** Use `log()` for critical lifecycle events (init, config change) and prototype generation debugging.

## Usage & Testing

### Installation
1. Place the `HeroTurretRedux` folder into your Factorio `mods` directory.
2. Ensure the folder name matches the `name` in `info.json` (or use the standard `Name_Version` format for zips).

### Testing
- Use the Map Editor (`/editor`) to spawn enemies and turrets.
- Adjust `heroturrets-setting-level-up-modifier` in startup settings to lower thresholds for rapid testing.
- Check the Factorio `factorio-current.log` for any "Missing recipe" or "Mining result mismatch" warnings generated during the data stage.

## TODOs & Known Limitations
- Improve compatibility for turrets with complex multi-layered animations (e.g., specific Rampant Arsenal variants).
- Refine the "Exact" kill counter mode to ensure seamless item-to-entity tag transfer.
- Implement a more robust "ghost rank" system to preserve turret history in blueprints.
