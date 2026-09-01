# REFRACTURED — Character and Active Item Design

**Status:** Stage 1 proposal; names and exact numbers are not final.

## Core rule

A character must change **how the player thinks and plays**, not merely start with different statistics.

A new character should significantly alter at least two of these areas:

- Movement or positioning.
- Primary attack or aiming.
- Resource management.
- Risk and reward.
- Room interaction.
- Upgrade priorities and item combinations.

Small integrity, speed, or damage differences can support an identity, but cannot be the identity by themselves.

## Every character's kit

Each character can have:

1. **A unique combat or movement model** — their fundamental way of playing.
2. **An innate passive ability** — always operating when applicable.
3. **An innate active ability** — activated directly and governed by a cooldown, resource, or condition.
4. **One separate active-item slot** — used for collectible active items found during runs.

A character may have only an innate passive, only an innate active, or both. The active-item slot remains separate from innate abilities, so picking up an item never deletes the character's identity.

### Recommended gameplay inputs

- Move.
- Aim.
- Primary attack.
- Character ability.
- Active item.
- Interact/pause.

A dash is not built into the universal player controller, but it is available through a collectible active item and may also belong to particular characters. Other characters can receive movement mechanics that suit their identities. This prevents every character from feeling like the same controller with another weapon while still letting players find and build around a familiar dash.

## Physics-character principles

Physics-driven characters are a major part of REFRACTURED's identity, but their controls must remain intentional rather than random.

- The player should understand why an object moved.
- Momentum should be preserved consistently.
- Dangerous high-speed attacks need clear trails and impact feedback.
- Maximum velocity and angular velocity should be controlled to prevent simulation explosions.
- Important physics outcomes should be calculated in fixed physics ticks.
- Tethers need stable length limits and recovery behavior if an object becomes trapped.
- Keyboard/mouse, controller, and mobile controls must all remain practical.
- Debug overlays should display velocity, force, tether length, and collision state during development.

## Initial character concepts

The roster needs approachable characters alongside its highly experimental ones. A conventional character should be easy to understand, but still possess a recognizable personal mechanic.

### The Brass Warden — starting sword knight

**Purpose:** The starting character, providing direct melee combat with familiar movement and attacks before players unlock alternative and stranger physics-driven kits.

- **Visual identity:** A steampunk knight using riveted armor, a piston-assisted sword, and a compact mechanical guard or shield.
- **Primary:** A deliberate three-strike sword sequence. The first two attacks reposition slightly; the third produces a wider, heavier finishing arc.
- **Passive — Boiler Plate:** Facing incoming damage while not attacking raises the guard and reduces frontal damage. Successful guarding builds a small amount of counter pressure.
- **Active — Piston Riposte:** Enter a brief defensive stance. Blocking an attack triggers a powerful lunging counter; if nothing hits, the ability ends without the counter.
- **Playstyle:** Simple directional melee, careful spacing, facing, and timing.
- **Upgrade interests:** Sword reach, combo finishers, guard arc, counter effects, armor, and effects triggered by close-range kills.

This is the starting steampunk character and is available without purchase. A true historical medieval knight can later arrive through a meta-progression rift and use a different mechanic, preventing the two characters from becoming palette swaps. **Brass Warden** is only a working name.

### The Boilerhand — approachable steam shooter

**Purpose:** The first character purchased with persistent currency, offering an immediately readable ranged alternative to the starting melee character.

- **Primary:** A short-to-medium-range Steamcaster that emits a continuous cone of pressurized steam.
- **Pressure resource:** Firing consumes pressure; pressure rebuilds when the trigger is released. The player learns a simple fire-and-recover rhythm instead of constantly holding the button.
- **Passive — Scalding Point:** Enemies continuously exposed to steam become scalded and take a burst of damage. The buildup is clearly displayed on the target.
- **Active — Overpressure:** Immediately consume all stored pressure in a circular blast that damages enemies, destroys or redirects light projectiles, and pushes the character slightly backward.
- **Playstyle:** Approachable aiming and movement, close-range risk, crowd control, and resource timing.
- **Upgrade interests:** Cone width, range, pressure capacity, recharge speed, scald effects, knockback, and steam clouds.

The steam must remain visually readable and cannot hide enemy attacks. This is the only currency-purchased character planned for the initial version. **Boilerhand** is only a working name.

### The Gyreblade — velocity-driven sword fighter

**Core mechanic:** A sword orbits/spins according to the character's movement speed and direction.

- Moving faster increases angular momentum and damage.
- Circling enemies keeps the blade rotating and creates safer attack paths.
- Sudden direction changes affect the sword's orbit instead of instantly resetting it.
- Standing still leaves the character vulnerable because the weapon loses momentum.
- **Passive:** Momentum increases blade reach, impact, and possibly projectile deflection.
- **Active:** Lock the current momentum briefly, allowing the character to reposition without losing spin.
- **Upgrade interests:** Movement speed, orbit radius, additional blades, impact effects, and effects triggered by complete rotations.

The sword must use controlled physics rather than a purely decorative animation. However, its orbit may use a custom deterministic simulation instead of unrestricted `RigidBody2D` behavior to keep it fair and stable.

### The Ballast — tethered-ball movement character

**Core mechanic:** A heavy ball is physically attached to the character. The ball affects movement and acts as both a weapon and a positional tool.

Possible final control interpretation to choose later:

- **Flail movement:** The player swings or throws the ball, and its momentum pulls the body.
- **Anchor movement:** The player places/launches the ball, then pulls or slingshots the body around it.

- High-speed ball impacts deal damage and knockback.
- The tether can wrap only if wrapping is deliberately supported; otherwise level geometry must prevent unstable tangles.
- **Passive:** The character cannot attack normally; all meaningful damage comes from ball momentum.
- **Active:** Retract or release the tether to convert distance into a burst of movement.
- **Upgrade interests:** Ball mass, tether length, elemental impact trails, multiple smaller weights, rebounds, and slam effects.

This is a stronger technical challenge than the Gyreblade and should be prototyped in a dedicated physics test room before being added to normal runs.

## Active items

Active items are collectible run items shared by the roster. They are independent of innate character abilities.

### Rules

- One active item can be carried at a time by default.
- Picking up another active item allows a clear swap instead of destroying it immediately.
- Items recharge through room clears, combat actions, time, a resource, or special conditions.
- The HUD displays the item icon, charge state, and activation prompt.
- Character passives may interact with active items, but every item must remain usable by every character unless an explicit and understandable exception exists.
- Activation logic and charge logic are reusable components, not character-specific conditionals.

### First active-item concepts

1. **Pneumatic Harness** — dashes in the current movement direction, or the aim direction while standing still. It has a short cooldown or multiple regenerating charges so it functions as dependable mobility rather than a once-per-room escape. The dash can pass through light enemies and hostile projectiles, but not walls.
2. **Emergency Boiler** — releases a damaging steam burst and grants brief movement speed.
3. **Pocket Magneto** — pulls nearby pickups and lighter enemies, then violently repels them.
4. **Chronometer Prototype** — briefly slows enemies and hostile projectiles while the player remains at normal speed. It foreshadows later temporal fractures without opening a rift.

## Upgrade compatibility

Upgrades require tags and character hooks because radically different characters cannot use every effect in exactly the same way.

Example tags:

- `projectile`
- `melee`
- `orbiting`
- `physics_impulse`
- `tethered`
- `movement`
- `active_item`
- `on_hit`
- `on_room_clear`

An upgrade can provide:

- A universal effect for all characters.
- A specialized transformation for compatible attack tags.
- A fallback effect when its usual mechanic does not exist.

Example: an attack-splitting relic could divide the Boilerhand's steam cone, extend the Brass Warden's finisher into two arcs, create a smaller second blade for the Gyreblade, and split the Ballast's impact into flying fragments. This prevents exciting items from becoming useless on unusual characters.

## Technical architecture

Avoid one giant player script containing checks for every character.

Suggested composition:

```text
PlayerShell
├── CharacterMotor or custom physics motor
├── IntegrityComponent
├── CharacterKit
│   ├── PrimaryAction
│   ├── PassiveAbility (optional)
│   └── ActiveAbility (optional)
├── ActiveItemHolder
└── ItemEffectRuntime
```

- `CharacterDefinition` resources describe scenes, base attributes, UI information, and unlock requirements.
- Each unusual mechanic is its own node/component implementing a small shared interface.
- `ActiveItemDefinition` resources hold charge rules, icon, description, and effect scene/script.
- Upgrade effects react to tags and signals rather than character names.
- Unlock state belongs to persistent profile/meta-progression data, not run data.

## Unlock philosophy

- Begin with the Brass Warden available for free to teach the core room loop.
- Make the Boilerhand the first and initially only character purchased with persistent currency.
- Award persistent currency after both failed and successful runs, with rewards based on progress and a victory bonus.
- More complex physics characters can require achievements or boss victories.
- Unlock requirements should encourage discovery, not repetitive grinding.
- Later rift-era characters remain inaccessible until their corresponding meta-progression phase has been reached.

## Proposal for Update 0.1

To prove the system without building an unmanageable roster:

- Fully playable Brass Warden starter.
- Fully playable Boilerhand as the first persistent-currency character unlock, if the first character framework is stable.
- A polished Gyreblade physics prototype, promoted to playable if controls pass testing.
- A separate Ballast mechanics test room; full integration can follow after tether behavior is stable.
- Character ability and active-item inputs implemented separately.
- Four active items, including the Pneumatic Harness dash item.
- Upgrade tags and at least one character-specific fallback/transformation.

This creates the architecture for many original characters while preventing the first update from becoming a collection of unfinished experiments.
