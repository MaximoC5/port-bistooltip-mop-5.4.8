# BiS-Tooltip — Mists of Pandaria 5.4.8

A port of the **BiS-Tooltip** addon (originally backported for 3.3.5a) adapted for **World of Warcraft: Mists of Pandaria 5.4.8** (`Interface: 50400`), featuring Best-in-Slot lists from **WoWSims MoP**, **Wowhead MoP**, and **WoWTBC MoP**, plus an integrated **Stat Priority & Caps** live tracker.

## Installation

1. Download the latest release `.zip` from the [Releases](../../releases) page (or clone this repository).
2. Extract/copy the `Bistooltip` folder into your WoW 5.4.8 AddOns directory:

```text
Interface\AddOns\Bistooltip
```

3. Restart WoW or type `/reload` in-game.

## In-Game Usage

- **Left-click** the minimap icon (or type `/bistooltip`): opens the BiS list window by class, spec, and phase, alongside the **Stat Priority & Caps** side panel (collapsible via the `Stats <<` / `Stats >>` button).
- **Right-click** the minimap icon: opens addon settings (filter specs, highlight your spec in green, require Ctrl for tooltips, switch data source).
- **Hold Alt** while hovering over an item: temporarily displays all hidden specs in the tooltip.
- Use the footer dropdown to switch between data sources and click **Reload**:
  - **WoWSims MoP** (`PR / T14 / T15 / T16`): simulated Top 1 BiS from WoWSims + Top 2–6 alternatives (secondary presets + WoWTBC in PR/T14/T15 and Wowhead MoP in T16, covering all 34 specs including all 6 healers).
  - **Wowhead MoP** (`PR / T14 / T15 / T16`): full Top 1–6 BiS lists and alternatives for all 34 specs.
  - **WoWTBC MoP** (`PR / T14 / T15`): Top 1–6 BiS lists and alternatives from wowtbc.gg.

## Features

- **11 classes / 34 specs** for MoP (including **Monk**: Brewmaster, Mistweaver, Windwalker; **Druid** split into Feral and Guardian).
- **16 MoP equipment slots** (no legacy Relic/Ranged slot).
- **Right-side Stat Priority & Caps panel (WoWTBC MoP)** for all 34 specs: ordered priority list from highest to lowest, live progress bars comparing your current character stats against caps and breakpoints (Haste rating, Spell/Melee/Ranged Hit %, Expertise %, Spirit, Crit %), multi-breakpoint tracking, and a compact summary of your other stats.
- **Automatic Alliance/Horde mirroring** (`Bistooltip_faction.lua` + `Bistooltip_horde_to_ali.lua`, 1,097 pairs) based on your character's faction.
- **Enchants and gems** mapped to authentic 5.4.8 `spellId` / `itemId` entries.
- **8,955 item loot sources** (raids, dungeons, Valor/Reputation vendors, professions, Darkmoon Faire, Legendary Cloak questline).
- All Item IDs validated for **5.4.8** (`76600–105692` range; no invalid MoP Classic IDs or WotLK/Cataclysm placeholders).
