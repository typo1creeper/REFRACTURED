# REFRACTURED — Floor 1: The Factory

**Status:** Stage 1 concept approved; numeric balance remains adjustable.

## Premise

The first floor begins in what appears to be a normal brass factory. Delivery machines, tool robots, and industrial systems have gone insane and are attacking everyone.

The factory establishes the ordinary steampunk world before any rift content is reachable. The augmented Robot Engineer deliberately turned the robots against the city as part of a plan to seize control of it. The Factory is the starting point of that attempted takeover.

## Visual direction

### Palette and materials

- Brass yellow and tarnished gold.
- Warm orange furnace light.
- Dark iron and soot for contrast.
- Small red warning accents.
- Pale hot steam that never hides enemy attacks completely.
- Cooler shadows to separate walkable space from walls.

### Environment

- Factory walls and riveted floor plates.
- Conveyor pieces, grates, pipes, boilers, and pressure gauges.
- Abandoned material crates and unfinished robot parts.
- Tools, nails, scrap piles, worktables, and hanging chains.
- Work markings and warning stripes using original REFRACTURED symbols.
- Clutter kept outside essential combat-reading space or given clear collision silhouettes.

The environment should look occupied and recently abandoned, not like an empty generic metal dungeon.

## Floor hazard: steam vents

Hot steam periodically erupts from floor grates or wall pipes.

### Fairness rules

1. A vent hisses, shakes, glows, or changes its pressure gauge before firing.
2. The warning remains visible beneath combat effects.
3. Floor vents use a clearly marked danger area.
4. Wall vents show a directional cone or lane.
5. Steam becomes damaging only after the telegraph.
6. A single vent cannot repeatedly damage the player through post-hit invulnerability.
7. Entry doors and player spawn zones never begin inside an active vent.
8. Steam damages enemies as well as the player; the hazard uses faction-neutral damage.
9. Enemy navigation and spawn logic cannot place enemies into unavoidable repeated vent damage.
10. Boss-arena vents, if present, cannot trivialize the fight and must be usable deliberately rather than winning accidentally.

Early rooms introduce one inactive or slow vent before combining hazards with harder encounters. Players can intentionally lure or knock robots into a vent, turning positioning into an offensive tool.

## Enemy 1: Delivery Walker

**Role:** Fast pursuer.  
**Art concept:** A half-bodied humanoid delivery robot with exposed pipes and escaping steam.

### Behavior

- Walks toward the player at ordinary speed.
- Stops briefly and builds pressure before a dash.
- A loud hiss, compressed pose, and directional indicator telegraph the dash.
- Dashes in a committed line toward the player's predicted position.
- Has a short recovery after missing or hitting a wall.
- Can be punished during recovery.

### Difficulty extensions

Later variants could carry explosive parcels, leave a steam trail, chain two dashes, or drop cargo as an obstacle. Floor 1 begins with the readable basic version.

## Enemy 2: Hammer Robot

**Role:** Ranged attacker.  
**Art concept:** A large industrial hammer head with mechanical legs.

### Behavior

- Tries to maintain useful throwing distance.
- Produces or collects an oversized nail.
- Winds up like a baseball batter.
- Strikes the nail toward the player's current or lightly predicted position.
- The hammer swing and nail direction are visible before release.
- The nail travels as a fast projectile and can embed briefly in walls or the floor for impact feedback.
- Has a vulnerable recovery period after swinging.

### Personality

The visual joke—a hammer playing baseball with nails—should remain obvious in its animation and sound design without making the attack difficult to read.

## Enemy 3: Welder Robot

**Role:** Slow heavy attacker and area denial.  
**Art concept:** A broad, heavy industrial body with a welding mask and mounted welding equipment.

### Behavior

- Moves slowly and has higher integrity than the other basic robots.
- Stops, lowers its welding mask, and ignites a visible pilot spark.
- Projects a short-range welding flame or cutting arc.
- Sweeps the damaging area slowly or burns a clearly marked lane.
- May leave the floor hot for a short time in later difficulty variants.
- Cannot instantly rotate the attack toward the player after committing.
- Raising the mask creates a recovery window.

The correct term in game documentation is **Welder Robot**, while a humorous in-world nickname can be used later if desired.

## Encounter teaching order

1. Delivery Walker alone: teaches dash telegraph and recovery.
2. Hammer Robot alone: teaches ranged nail timing.
3. Welder Robot alone: teaches committed area denial.
4. One enemy plus a slow steam vent.
5. Mixed pairs with safe space maintained.
6. A final mixed encounter before the boss.

This structure teaches every major boss attack before the boss combines them.

## Boss: Robot Engineer

**Role:** Floor 1 boss, an augmented person who deliberately made the robots violent to take control of the entire city.

**Arena:** The engineer's cluttered workplace.

### Arena

- Engineer's chair and central workbench.
- Tools, robot parts, discarded prototypes, nails, and trash around the edges.
- Clear central combat space.
- A few pieces of solid cover, placed so no attack becomes unavoidable.
- Background machinery used for animation and atmosphere rather than visual noise.
- Entrance and defeat framing that keeps the chair visible.

### Intro

- The player enters and the doors lock.
- Machinery quiets or the music pauses briefly.
- The Robot Engineer gets up from the chair.
- The chair rolls or scrapes backward as the boss takes a tool-assisted combat stance.
- The boss title appears and combat begins.

### Phase 1: The Engineer's Tools

The engineer combines attacks taught by the three robots:

1. **Pressure Dash:** Builds steam, shows direction, then commits to a dash with a punishable recovery.
2. **Nail Batter:** Uses a hammer mechanism to launch nails in aimed patterns.
3. **Welding Sweep:** Lowers a mask and sweeps a short-range burning arc across part of the arena.

The boss should not execute these as unconnected random moves. A readable state machine selects attacks using distance, cooldowns, and anti-repetition rules.

### Phase 2: Recalled Workforce

At a low-integrity threshold:

- The engineer calls malfunctioning robots into the workshop.
- Summons are limited so the arena does not become unreadable.
- The boss continues using the Phase 1 toolkit with adjusted timing.
- Prefer one support enemy or a small controlled pair rather than unlimited waves.
- Summoning has a visible animation and leaves the engineer vulnerable briefly.

A possible initial threshold is 50% boss integrity, to be changed during testing.

### Defeat sequence

- At very low integrity, the boss stops and admits defeat.
- The engineer claims that they will "work on" or modify the player.
- The malfunctioning robots interrupt and demolish, drag away, or bury their creator in a comedic pile of machinery.
- The presentation can use silhouettes, shaking scrap, and mechanical effects rather than graphic violence.
- The boss reward appears after the sequence.

Exact dialogue should be written later and kept short enough not to slow repeated runs.

## Boss reward and persistent trophy

- The immediate run reward is a random item selected from the currently available eligible item pool.
- The reward roll uses the run's seeded random generator so it is reproducible during debugging.
- The first victory permanently adds a framed display of the Robot Engineer's main hammer to the lobby.
- The frame acts as a visible boss trophy and persistent record of progress.
- Interacting with it can show the boss name, best clear time, or a short description later.
- This trophy is separate from persistent currency awarded on the results screen.

The boss does not guarantee one unique signature item; it awards a random eligible item. Separate eligibility or quality rules can be added later if the general item pool creates unfair rewards.

## Audio direction

- Percussive machinery and rhythmic factory ambience.
- Steam hisses double as gameplay warnings.
- Delivery Walker: rising pressure whistle and metal impact.
- Hammer Robot: comedic but heavy wind-up, metallic crack, and nail ricochet.
- Welder Robot: mask clank, pilot spark, sustained cutting sound.
- Robot Engineer: combines these motifs without making warning sounds indistinguishable.

Audio telegraphs require separate pitch/rhythm identities so players can react without seeing every enemy.

## Technical requirements

- Enemy attacks use explicit telegraph, active, and recovery states.
- Boss logic shares attack components where appropriate but can tune them independently.
- Spawn budgets limit dangerous enemy/hazard combinations.
- Steam effects use pooled particles and damage areas for performance.
- Nail projectiles use pooling once encounter counts require it.
- All hazards and attacks respect the shared integrity and post-hit invulnerability system.
- Debug overlays display attack state, targeting direction, active hit areas, cooldowns, and boss phase.

## Art handoff checklist

Before final sprites are integrated, define for each actor:

- Base pixel dimensions.
- Directional views required.
- Idle, movement, telegraph, attack, recovery, hit, and defeat frames.
- Separate weapon/tool layers where upgrades may alter them.
- Effect anchor points for steam, nails, welding, and sparks.
- Collision silhouette reference.
- Palette swatches.

Rough sprites or placeholders are enough for initial programming; final animation can replace them without changing the behavior code.

## Confirmed narrative and reward decisions

- Official floor name: **The Factory**.
- The Robot Engineer is augmented.
- The engineer deliberately made the robots violent to take control of the whole city.
- The boss drops a random eligible item.
- Steam vents damage enemies as well as the player.

## Decisions still open

- Exact phase threshold and summon limits.
- Item-pool eligibility or minimum-quality rules for the random boss reward.
- Final boss dialogue.
