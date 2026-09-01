# REFRACTURED — Update 0.1 Plan

**Working title:** The First Spark  
**Stage:** 2 implemented — ready for Stage 3 playtesting, balancing, and visual replacement

**Engine:** Godot 4.7  
**Targets:** Windows/Linux initially, with mobile-ready controls and UI

## 1. The game identity

REFRACTURED is a fast room-based action roguelite that begins in a clearly steampunk world. Unstable rifts eventually tear open and pull people, creatures, weapons, and pieces of environments out of other eras.

The rifts belong to **persistent meta-progression across many runs**, not to the normal early-to-late structure of one run. A new player cannot reach rift content during their first part of the game. The steampunk phase can last for many attempts while the player defeats bosses, unlocks characters and systems, and advances their profile. Only after later milestones are met will rifts and their eras become available in future runs.

Those later intrusions can include medieval societies, magical worlds, the cowboy era, the Ice Age, and the Neanderthal era. This lets players understand the original steampunk world before persistent progression begins to fracture it.

During each run, the player enters a changing dungeon, fights enemies in sealed rooms, collects strange relics, creates powerful item combinations, defeats a boss, and either escapes stronger or dies and begins a new run.

### Design pillars

1. **Responsive combat** — movement, aiming, shooting, dodging, and taking damage must feel immediate.
2. **Build-changing relics** — upgrades should alter how attacks behave, not merely add small percentages.
3. **Short, replayable runs** — minimal downtime and quick restarts.
4. **Readable pixel art** — clear silhouettes and effects even during chaotic fights.
5. **A distinct identity** — inspiration from room-based roguelites without copying their characters, rooms, items, or story.

## 2. Signature concept: temporal rifts

The world's defining idea is **temporal fracture unlocked through meta-progression**. The player's first phase of the game contains steam engines, brass machinery, soot, pressure weapons, and industrial cities. After sufficient persistent progress across multiple runs, rifts make future runs increasingly unpredictable by bringing in fragments from other times or realities:

- Medieval warriors, castles, and weapons.
- Magical creatures, artifacts, and impossible environments.
- Cowboys, frontier technology, and desert settlements.
- Ice Age animals and frozen terrain.
- Neanderthal-era hunters, tools, and wilderness.

Rifts should do more than change decoration. Once permanently unlocked, they can alter rooms, introduce enemies with unfamiliar behavior, and allow cross-era item combinations—for example, a revolver modified by a magical rune or a steam weapon that launches Ice Age shards.

Update 0.1 will focus entirely on making the steampunk foundation fun. It will not contain a reachable rift. Environmental details may eventually foreshadow that something is wrong, but players must earn access to actual rifts through later meta-progression.

### Two separate progression layers

- **Run progression:** temporary rooms, items, upgrades, and power gained between starting and ending one attempt.
- **Meta-progression:** persistent boss victories, characters, systems, and world phases unlocked across many attempts.

Rift access belongs only to meta-progression. The exact requirement is not locked yet; a later planning stage can choose boss milestones, broader unlock requirements, accumulated play, or a combination. Boss milestones are recommended because they make the first rift feel earned, while an optional fallback can prevent players from becoming permanently stuck.

An optional supporting combat idea is **Refraction**, where some projectiles split, reflect, or transform. This is not yet locked in as the game's main mechanic; the temporal rifts are the core identity.

## 3. Update 0.1 scope — playable vertical slice

The first build should prove that the basic gameplay is fun before adding a large amount of content. The finished game is intended to grow toward many floors and approximately 40-minute runs, but Update 0.1 builds and validates only the first short steampunk floor.

### Player and character identity

- Eight-direction input, with the actual movement model determined by the selected character.
- Aim independently using mouse, controller right stick, or mobile aiming control when the character supports free aiming.
- Separate inputs for primary attack, innate character ability, and carried active item.
- Character-specific equipment integrity, armor-damage response, knockback, equipment failure, and restart.
- One starting sword knight available immediately: temporary name **The Brass Warden**.
- One steam-shooting character purchased with persistent currency: temporary name **The Boilerhand**.
- One velocity-driven sword prototype: temporary name **The Gyreblade**.
- One isolated tethered-ball physics test, promoted to normal gameplay only after it is stable.
- A dash is not part of the universal controller, but a collectible active item provides a dependable dash; unusual characters may also have their own mobility mechanics.

See [Character and Active Item Design](CHARACTER_SYSTEM.md) for the detailed proposal.

### Combat

- Reusable projectile, melee-hit, continuous-area, and status-buildup systems.
- Fire rate, projectile speed, damage, lifetime, spread, piercing, ricochet, split-projectile, melee arc, and damage-over-time properties.
- Isaac-like contact damage and approximately one-second post-hit invulnerability, implemented originally and applied consistently to accepted hits.
- No automatic defense, damage reduction, or extra invulnerability for melee characters as a class.
- Hit flash, impact particles, camera shake, and short hit-stop where appropriate.
- Collision layers configured consistently from the beginning. Factory steam hazards use faction-neutral damage and can hurt enemies as well as the player.

### Floor 1 theme, enemies, and boss

A brass-and-iron factory has become lethal after its augmented Robot Engineer deliberately turned the robots violent as part of a plan to seize the city. Warm yellow/orange industrial lighting, abandoned materials and tools, exposed machinery, and telegraphed hot-steam vents define the floor.

Three enemies teach the boss's major attack families:

1. **Delivery Walker** — a half-bodied pipe-and-steam delivery robot that pursues, telegraphs a pressure dash, and has a punishable recovery.
2. **Hammer Robot** — a hammer head with legs that winds up like a baseball batter and launches oversized nails.
3. **Welder Robot** — a slow heavy machine that lowers its mask and commits to a welding-flame sweep or burning lane.

The **Robot Engineer** boss fights in a cluttered workshop using readable versions of all three attack families. In the second phase, the engineer summons a controlled number of robots. On defeat, the engineer surrenders before the malfunctioning creations turn on their maker. The run awards a seeded random eligible item, and the first victory permanently adds a framed display of the engineer's main hammer to the lobby.

See [Floor 1: The Factory](FLOOR_01_DESIGN.md) for visuals, encounter teaching order, telegraph rules, boss phases, and art requirements.

### Room and run loop

- A seeded procedural floor graph assembled from authored room templates.
- Approximately 8–10 possible rooms with a short critical path: start, 3–4 regular rooms, treasure, shop, optional challenge, 0–1 secret, and boss.
- Boss placed near the greatest graph distance from the start.
- Secret-room candidates must touch at least two existing non-secret rooms.
- Doors lock when combat begins and open after all enemies are defeated.
- Cleared rooms remain cleared, and players can backtrack through visited rooms.
- Persistent per-run state for pickups, shop purchases, challenges, and revealed secrets.
- A minimap showing discovered rooms while preserving secret-room concealment.
- A simple run timer and room counter.
- Equipment-failure/results screen and immediate restart.
- Direct successful runs target roughly 1–2 minutes; thorough exploration can approach 5 minutes.

See [Room and Floor System](ROOM_AND_FLOOR_SYSTEM.md) for generation rules, room contracts, backtracking behavior, and testing requirements.

### Passive and active items

Important rewards use physical item pedestals:

- Treasure room: one free random treasure-eligible item.
- Boss: one seeded random eligible item.
- Shop: visible purchasable items.
- Challenge room: one item revealed after completion.
- Regular rooms: primarily currency, repairs, consumables, or no reward rather than an upgrade screen after every encounter.

Passive item capacity is unlimited, duplicate passives stack, and every stack has a documented effect. Update 0.1 targets 12 passive items.

Every character also has one carried active-item slot separate from innate character abilities. Active items can be swapped on their pedestals and each uses its own charging strategy. Update 0.1 targets four active items: **Pneumatic Harness**, **Emergency Boiler**, **Pocket Magneto**, and **Chronometer Prototype**.

Items are data-driven and use capability tags with meaningful alternate effects for incompatible characters. See [Item System](ITEM_SYSTEM.md) for the initial pool, stacking rules, active charging, random selection, and testing requirements.

### Equipment integrity and repair

- Characters lose equipment integrity rather than biological health.
- Full and half integrity segments, character-specific maximums, and temporary overfixed protection.
- Original industrial repair stations with half-to-four-unit capacity shown by illuminated bulbs.
- Standard stations restore normal integrity; Overfix stations add disposable protection beyond the normal maximum.
- One paid fixing station in the shop and one guaranteed free fixing station after the boss, with remaining capacity preserved during backtracking.
- Controlled small-repair drops averaging approximately one opportunity per two cleared combat rooms without a strict guarantee.
- Original machine silhouettes and branding rather than copying the referenced GENT station design.

See [Equipment Integrity and Repair System](HEALTH_AND_REPAIR_SYSTEM.md) for the complete proposal.

### Interface

- Main menu with Play, Settings, and Quit.
- Equipment-integrity display with full, half, and temporary overfixed segments.
- Innate character-ability state indicator.
- Separate carried active-item icon, charge method, and readiness indicator.
- Current scrap and room count.
- Pause menu.
- Item-pickup name and character-resolved description.
- Equipment-failure/results screen.
- Keyboard/mouse and controller button prompts.
- Mobile controls designed to be enabled by platform or setting.

### Audio and visuals

- Original generated placeholder pixel graphics with consistent proportions and palette.
- Placeholder sound effects only if suitable assets can be legally created or included.
- Warm yellow/orange factory lighting, brass materials, cool readable shadows, steam, sparks, welding effects, impact particles, and screen transitions.
- No external copyrighted game assets.

## 4. Recommended technical foundation

### Display

- Internal gameplay resolution: **480 × 270** (16:9).
- Integer-friendly scaling and nearest-neighbor texture filtering.
- UI anchors and safe margins suitable for desktop and mobile screens.

### Input actions

- `move_left`, `move_right`, `move_up`, `move_down`
- `aim_left`, `aim_right`, `aim_up`, `aim_down`
- `primary_attack`, `character_ability`, `active_item`, `interact`, `pause`

### Proposed structure

```text
project.godot
assets/
  art/
  audio/
  fonts/
data/
  enemies/
  items/
scenes/
  actors/
  combat/
  rooms/
  ui/
scripts/
  actors/
  combat/
  systems/
  ui/
tests/
docs/
```

### Core systems

- `GameManager` — run state and scene transitions.
- `RunManager` — run seed, room progression, collected upgrades, and statistics.
- `AudioManager` — music and sound buses.
- `SettingsManager` — volume, display, accessibility, and saved options.
- Resource-based character, enemy, passive-item, and active-item definitions.
- Versioned persistent profile containing meta currency and character unlocks.
- Separate run and persistent currencies.
- Signals/groups for loose coupling between gameplay systems.
- Seeded random number generation where practical.

## 5. Initial meta-progression

- Brass Warden is the free starting character.
- Boilerhand is the first and initially only character purchased with persistent currency.
- Both failed and victorious runs award persistent currency, primarily based on meaningful progress and with a victory bonus.
- Run-shop currency and persistent unlock currency remain separate.
- Character purchases and currency are stored safely in a versioned profile.

See [Initial Meta-Progression](META_PROGRESSION.md) for award and save rules.

## 6. Quality requirements

Update 0.1 is complete when:

- The project opens without missing-resource or parser errors in Godot 4.7.
- A complete loop from menu to gameplay to equipment failure/restart works.
- Movement, aiming, primary attacks, innate abilities, and active items work with keyboard/mouse and controller.
- The player can fight all three enemy types, read every telegraph, avoid steam hazards, defeat the Robot Engineer's two phases, and collect the boss item pedestal.
- The first boss victory permanently adds the framed hammer trophy to the lobby.
- Generated floors are connected, reproducible by seed, obey mandatory special-room rules, and support backtracking without resetting cleared rooms.
- Failed and victorious runs award and safely save persistent currency; the Boilerhand can be purchased permanently while the Brass Warden is always available.
- Automated generation checks pass across thousands of seeds without an unreachable room or unbounded retry.
- At least one upgrade visibly changes projectile behavior rather than only changing a number.
- UI remains usable at common 16:9 desktop sizes and on a simulated mobile viewport.
- No known crash or progression-blocking bug remains.
- Scripts use static typing where it improves safety.
- The project includes controls and test instructions in the README.
- A distributable project ZIP is created after Stage 3.

## 7. Explicitly postponed

These are good future features, but including them now would delay the first playable build:

- Procedurally generated multi-floor dungeon.
- Shops, treasure rooms, secrets, and NPCs.
- A large character and weapon roster beyond the initial character and physics prototypes.
- Meta-progression beyond the initial persistent currency and Boilerhand purchase.
- Saving an active run.
- Full soundtrack and final sound design.
- Online or local multiplayer.
- Large boss roster.
- Localization.

## 8. Development order for Stage 2

1. Create and configure the Godot project.
2. Build the composed player shell, Brass Warden kit, aiming, and camera.
3. Build reusable integrity, hurtbox, hitbox, projectile, melee, status, innate-ability, and active-item components.
4. Add the Boilerhand using the shared shell and continuous-area/status components.
5. Prototype the Gyreblade and tethered-ball physics in isolated test rooms.
6. Build the three enemy behaviors.
7. Add seeded floor-graph generation, room persistence, backtracking, combat flow, spawning, special-room rules, and minimap.
8. Add item pedestals, unlimited stacking passives, active-item swapping/charging, source pools, and compatibility transformations.
9. Add menus, HUD, settings, and mobile controls.
10. Add placeholder art, feedback effects, and audio.
11. Run automated/static checks and manual gameplay tests.

## 9. Decisions to confirm

Before Stage 2, confirm or change these defaults:

- **Perspective:** top-down, with free 360-degree aiming.
- **Primary controls:** WASD + mouse, twin-stick controller, and optional twin-stick mobile controls.
- **First characters:** The Brass Warden as the free sword-based starter and the Boilerhand as the first persistent-currency purchase.
- **First build:** one polished combat room and upgrade loop rather than a broad but unfinished dungeon.
- **Visual tone:** a strong brass-and-steel industrial opening; later eras receive distinct palettes and silhouettes when rifts are introduced.
- **Difficulty:** challenging but forgiving enough to learn; quick restart after equipment failure.
