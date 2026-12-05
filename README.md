# AFK Survivor (WoW Forever Addon)

**Author:** Arroot
A **WoW Classic–themed Vampire Survivors** minigame built for **World of Warcraft Forever** (`Interface: 16001`) so you have something fun to play during long flight paths or AFK breaks.

## Installation
1. Copy the `AFKSurvivors` folder into your WoW Forever AddOns directory:
   `World of Warcraft/_forever_/Interface/AddOns/AFKSurvivors`
2. Reload UI (`/reload`) or restart the game client.

## Commands & Controls
- **Open / Toggle Game:** Click the **Minimap Sword Button** or type `/afs` (or `/afksurvivors`)
- **Addon Sound:** The **Sound On / Sound Off** button toggles addon sound effects. Gameplay cues include class ability casts, spell impacts, enemy attacks, level-ups, loot, and run results. The addon plays WoW sound kits or game sound file IDs through the Master channel; your WoW Master volume and the addon toggle still control them.
- **SharedMedia Sounds (optional):** Install LibSharedMedia-3.0, then use `/afs sound list`, `/afs sound set <event> <media name>`, or `/afs sound reset <event>`. Events: `levelup`, `loot`, `click`, `clickoff`, `victory`, `fail`, `boss`, `damage`, `equip`, `item`, `cast`, `impact`, `support`, and `melee`
- **Reset Window Position:** `/afs reset`
- **Print Stats:** `/afs stats`
- **Move:** `WASD` / `Q` (up-left) / `E` (up-right) / Arrow Keys, **Hold Left Mouse** inside the arena, or press `M` (or click **Mouse: Hold**) to toggle hands-free **Mouse Follow**
- **Racial Ability:** Press `R` or click the **Racial Icon** in the footer (Right-Click it to toggle Auto-Cast)
- **Character Panel:** Click **Character** or press `C` during a run to inspect your armor and live stats. Opening it pauses the run; closing it resumes if the panel paused it
- **Spell Upgrade Selection:** Choose one spell/passive upgrade each level-up by clicking a card or pressing `1`, `2`, `3`. Close the popup to bank the choices and claim them later from the bag icon during the run
- **Gear Rewards:** After the spell choice at each even-numbered run level, a separate popup offers up to three gear upgrades when available. Choosing a card equips it immediately; close the popup to bank it for later. Random gear drops open a separate equip/scrap decision.
- **Reroll Upgrades:** Press `R` or click **Reroll** on the level-up dialog. Rerolls are unlimited while you can pay; each reroll costs 5g more than the previous one in that run.
- **Loot Chests:** Chest rewards upgrade spells already in your run; they do not add a new spell or passive. When no spell upgrade is available, the reward converts to gold.
- **Block Upgrade:** Click **Block** on an upgrade card to stop that spell, evolution, or tome from appearing again for the rest of the run (2 per run)
- **Zone Levels:** Each class has its own area unlock track. Choose an area unlocked for the selected class, survive for five minutes, then defeat that area's boss to unlock the next area for that class. Failed runs do not unlock areas. Each area is a fresh run; run gear and run spells reset between levels, while other account-wide progress stays saved. After a boss clear, choose **Next Area** for a fresh run or **Endless** to keep the current build and continue until you die or end the run. Endless mode keeps increasing difficulty and saves additional rewards as you level
- **Pause / Resume:** `P` or `Space`
- **Resize Window:** Drag the grip in the bottom-right corner; right-click it to return to automatic screen fit
- **Zone Map ID (for debugging):** `/afs mapid`

## Features
- **All 9 Classic Classes:** Warrior, Mage, Hunter, Paladin, Rogue, Priest, Warlock, Shaman, and Druid
- **Talent-Driven Run Focus:** Each class has three seven-tier talent trees. Your most invested tree automatically sets your run focus; ties remain balanced. Purchased spell-granting talents add their spell to that run's upgrade pool.
- **51 Talent Points per Class:** Legacy Levels are shared, while points and talent trees belong to the class played. Trees use passive stat talents, tier requirements, connected prerequisites, and a spell-feature capstone
- **All 8 Classic Races + Racials:** Human (*Perception*), Dwarf (*Stoneform*), Night Elf (*Shadowmeld*), Gnome (*Escape Artist*), Orc (*Blood Fury*), Undead (*Will of the Forsaken* + *Cannibalize*), Tauren (*War Stomp*), and Troll (*Berserking*)
- **Legacy Progression:** Legacy Level and XP are shared. Runs grant 12 Legacy XP per run level above 1, 25 per boss defeated, and 50 for a win. Level 2 costs 100 XP; each later level costs 25 more XP. Every Legacy Level grants one Talent Point to the class played in that run, up to that class's 51-point cap; each class keeps its own tree and unspent points
- **Talent Resets:** Reset the selected class's talent tree for free
- **Class Weapon Kits & Legendary Evolutions:** Class-specific abilities can evolve into weapons named after Classic WoW items
- **Run-Only Loot Gear:** Each class starts with one plain gray weapon with no stats; the remaining gear slots are empty. Poor, Common, and Uncommon Classic-style items can drop from enemies or appear in gear-choice rewards; each class's full blue T0 set and epic T1 set can also drop during that run. Better items replace the same-slot item, and class set bonuses activate as pieces are equipped
- **10 Classic Area Levels & Bosses:** Each class unlocks its own route. Alliance starts in Elwynn Forest (**Hogger**) and Horde in Durotar (**Gazz'uz**); then The Deadmines (**Edwin VanCleef**) → The Barrens (**Warlord Krom'zar**) → Duskwood (**Mor'Ladim**) → Stranglethorn Vale (**King Bangalash**) → Upper Blackrock Spire (**General Drakkisath**) → Onyxia's Lair (**Onyxia**) → Molten Core (**Ragnaros**) → Temple of Ahn'Qiraj (**C'Thun**) → Naxxramas (**Kel'Thuzad**). Every level lasts five minutes before its boss arrives. Outdoor maps use bundled zone art; instance maps use client map data when available and a configured region fallback otherwise.
- **Community Leaderboards:** Best records are saved locally and can be shared with addon users connected to the same chat channel. They are peer-synced and are not server-hosted global rankings.
- **Flight Path & Combat Friendly:** Optional quick-play prompt when boarding a flight path, and auto-pauses immediately if you enter real WoW combat

## Class Data
Each class's profile, talents, spells, and gear are split into `Classes/<Class>/Profile.lua`, `Talents.lua`, `SpellData.lua`, and `Gear.lua`. Shared world-drop gear, slot rules, enemies, and zones stay in `Data.lua`. Gear is run-only and clears when a new run starts. Each class can hold up to 51 Talent Points across its talent tree; resetting a class tree is free.

## Included Libraries
The addon bundles the Ace3 components it uses (AceAddon, AceDB, AceEvent, AceTimer, AceComm, CallbackHandler, LibStub, and ChatThrottleLib), plus LibSerialize and LibDeflate for leaderboard message encoding. Their upstream license and attribution notices are kept with the library files under `Libs/`.

## License
The original AFK Survivor addon code is licensed under the GNU General Public License version 3 only (GPL-3.0-only). See [`LICENSE`](LICENSE) for the full license text. This license notice does not replace the separate license terms for bundled libraries or third-party assets.

Saved progress remains account-wide in AceDB's global data section. The unlocked zone and selected level are saved separately for each class. The previous flat `AFKSurvivorsDB` data is moved into that section so gold, class talent trees, settings, and run records carry over.
