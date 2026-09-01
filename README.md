# REFRACTURED

A fast room-based pixel-art action roguelite built with **Godot 4.7**.

REFRACTURED begins in a steampunk world of brass machinery, steam, pressure weapons, and industry. Persistent progression will eventually unlock unstable rifts that pull creatures, equipment, and environments from other eras—but Version 0.1 focuses on the opening floor, **The Factory**.

## Version 0.1 — The First Spark

The first playable vertical slice includes:

- Seeded procedural floor graphs with regular, treasure, shop, challenge, secret, and boss rooms.
- Backtracking with persistent pickups, stations, shop stock, and cleared rooms.
- A secret gray-and-white cat Easter egg that permanently visits the lobby after discovery.
- **Brass Warden**, the free sword-and-riposte starting character.
- **Boilerhand**, a pressure-driven steam character purchased with persistent Gears.
- Delivery Walker, Hammer Robot, and Welder Robot enemies with telegraphed attacks.
- The two-phase augmented **Robot Engineer** boss.
- Faction-neutral steam vents that can damage robots and the player.
- Equipment Integrity instead of biological health, including half segments and Overfix protection.
- Paid shop fixing stations, a free post-boss station, and controlled repair drops.
- 12 unlimited, stacking passive items with character-aware effects.
- Four swappable active items with time-, damage-, kill-, and room-based charging.
- Run Scrap, persistent Gears, character unlocking, results, settings, and save data.
- Keyboard/mouse, controller, and touchscreen input.
- Original code-drawn pixel placeholders that can be replaced by final sprites.

## Requirements

- Godot **4.7 or newer in the 4.7 line** (4.7.2 recommended).

No third-party game assets or copyrighted sprites are included.

## Run the project

### Editor

1. Open Godot 4.7.
2. Import `project.godot`.
3. Press **F6/F5** to run the main scene/project.

### Command line

```bash
godot --path .
```

For a headless import/parser check:

```bash
godot --headless --editor --path . --quit
```

## Controls

| Action | Keyboard/mouse | Controller |
|---|---|---|
| Move | WASD | Left stick |
| Aim | Mouse or arrow keys | Right stick |
| Primary attack | Left mouse | Right trigger |
| Character ability | Space or middle mouse | Left shoulder |
| Active item | Q | Right shoulder |
| Interact / purchase | E | South face button |
| Pause | Escape | Start |

Touchscreen builds display two virtual sticks plus separate ability and active-item buttons. The right touch stick also attacks.

## Basic run guide

- Clear combat rooms to unlock their doors.
- Walk through door openings to move between rooms; previously cleared rooms stay safe.
- Item pedestals are collected with **E**.
- Passive items stack without an inventory limit.
- Swapping an active item leaves the old one on the pedestal.
- Shop repairs cost Scrap per half segment.
- Subtle brass marks on a wall can indicate the secret room. Stand near the marked wall and press **E** to spend the run's Breach Charge.
- Defeat the Robot Engineer, collect the random item, use the free fixing station, then interact with the green exit.
- Wins and equipment failures both award persistent Gears based on progress.

## Automated checks

The topology test validates 10,000 generated floor seeds:

```bash
python3 tests/test_floor_generation.py
```

Optional GDScript formatting/linting uses `gdtoolkit`:

```bash
gdformat --check scripts
gdlint scripts
```

## Project documentation

- [Update 0.1 scope](docs/UPDATE_001_PLAN.md)
- [Character system](docs/CHARACTER_SYSTEM.md)
- [Room and floor generation](docs/ROOM_AND_FLOOR_SYSTEM.md)
- [Integrity and fixing stations](docs/HEALTH_AND_REPAIR_SYSTEM.md)
- [Item system](docs/ITEM_SYSTEM.md)
- [Initial meta-progression](docs/META_PROGRESSION.md)
- [Floor 1: The Factory](docs/FLOOR_01_DESIGN.md)

## Development workflow

1. Suggest and plan.
2. Implement the approved scope.
3. Test, fix, and rework.

Version 0.1 is the first implementation pass. Placeholder balancing, effects, and visuals are expected to improve during Stage 3 and future updates.
