# Changelog

## 0.1.0 — The First Spark

### Playable foundation

- Created the Godot 4.7 project at a 480×270 pixel-art-friendly internal resolution.
- Added main menu, settings, character selection, run results, pause, and lobby trophy display.
- Added keyboard/mouse, controller, and touchscreen input paths.

### Characters

- Added the Brass Warden as the free starting character with sword combo, frontal Boiler Plate, and timed Piston Riposte.
- Added the Boilerhand as a permanent 12-Gear unlock with Steamcaster pressure, scald-style continuous damage, and Overpressure blast.
- Kept innate character abilities separate from carried active items.

### The Factory

- Added seeded connected floor generation with regular, treasure, shop, challenge, secret, boss, and starting rooms.
- Added backtracking and persistent room/object states.
- Added hidden secret walls and one Breach Charge per run.
- Added Egor's gray-and-white cat as an invulnerable secret-room Easter egg that permanently visits the lobby after being found.
- Added faction-neutral, telegraphed steam vents.
- Added Delivery Walker, Hammer Robot, and Welder Robot enemies.
- Added the augmented Robot Engineer with dash, nail, welding, summon, intro, and defeat states.
- Added random boss item, free post-boss fixing station, run exit, and permanent framed-hammer trophy.

### Equipment and economy

- Added half-unit Equipment Integrity, Overfix protection, Isaac-like post-hit invulnerability, knockback, and equipment failure.
- Added paid shop fixing and controlled small repair opportunities.
- Added temporary run Scrap and persistent end-of-run Gears.
- Added versioned profile saving, progress-based awards, wins, run count, settings, unlocks, and best time.

### Items

- Added unlimited stacking for 12 passive item definitions with implemented runtime effects.
- Added pedestal collection and source-specific placement.
- Added active-item swapping that leaves the previous item behind.
- Added Pneumatic Harness, Emergency Boiler, Pocket Magneto, and Chronometer Prototype with different charging rules.

### Quality

- Added original code-drawn placeholder visuals with no external copyrighted assets.
- Added a 10,000-seed floor topology test.
- Added static content-integrity checks and a Godot headless smoke-test script.
- Formatted and linted all GDScript with gdtoolkit.
