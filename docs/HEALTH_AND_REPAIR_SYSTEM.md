# REFRACTURED — Equipment Integrity and Repair System

**Status:** Stage 1 approved direction; exact balance values and names remain adjustable.

## Core fiction

Playable characters do not lose biological health. Enemy attacks damage the character's protective **equipment integrity**: armor, mechanical harnesses, shields, protective devices, or era-appropriate defensive gear.

When integrity reaches zero, the equipment fails and the run ends through incapacitation, emergency extraction, or another character-appropriate defeat presentation. Damage feedback should emphasize dents, sparks, loose parts, leaking pressure, torn material, and magical cracks rather than blood.

This rule can extend to later-era characters without forcing every character to wear steel armor:

- Steampunk characters: armor plating, pressure harnesses, shields.
- Medieval characters: plate, chainmail, shields.
- Magical characters: wards, charms, enchanted clothing.
- Cowboy characters: protective gear or a luck-based defensive device.
- Ice Age/Neanderthal characters: hide armor, bone protection, or ritual charms.

The HUD can use a common integrity language while each character receives thematic visuals.

## Internal durability units

Use integer **half-units** internally instead of floating-point health:

- 1 integrity unit in the HUD = 2 internal points.
- Half integrity = 1 internal point.
- Four integrity = 8 internal points.

This supports half-unit repairs and damage without floating-point rounding errors.

Each character definition provides:

- Maximum base integrity.
- Starting current integrity.
- Any starting temporary/overfixed integrity.
- Character-specific reactions to armor loss or repair.

Characters can have different maximum integrity values as part of their kit, but durability differences should support—not replace—their unique gameplay.

## Damage order

Recommended order when a hit is accepted:

1. Character-specific block/parry or immunity.
2. Temporary overfixed integrity.
3. Normal equipment integrity.
4. Equipment failure when no integrity remains.

A short post-hit invulnerability window prevents one overlapping attack from removing several segments in a single physics frame. Multi-hit hazards can explicitly override or limit this protection when clearly telegraphed.

## Repair stations

Repair stations replace ordinary healing pickups as the main recovery system. They can appear:

- In shops.
- After boss fights.
- In rare regular or secret rooms.
- As rewards from challenges.
- In future hub or floor-transition spaces where appropriate.

### Stored repair capacity

A station contains a fixed amount of repair capacity, from half an integrity unit up to four or more depending on its class.

- Each full illuminated bulb represents 1 available integrity.
- A half-filled, weak, flickering, or split bulb represents half an integrity.
- Four illuminated bulbs represent 4 available integrity.
- Using the station darkens bulbs as repair capacity is consumed.
- The station repairs only missing integrity; unused capacity remains available if the player returns later during the run.
- The station's remaining capacity is part of persistent room state.

This makes the bulbs both decoration and readable gameplay UI.

### Interaction flow

1. Enter interaction range.
2. The station previews its type, remaining capacity, cost, and what layer it affects.
3. Hold or press interact to repair.
4. Repair arms, pressure sounds, sparks, and bulbs communicate the transfer.
5. The HUD updates segment by segment.
6. The station stops automatically when the player is full, cannot pay, or the station is empty.

Shop stations may charge per half-unit or per use. Boss-reward stations can be free. Exact prices and guaranteed capacities require playtesting.

## Station families

### 1. Standard Repair Station

- Restores missing normal equipment integrity up to its displayed capacity.
- Cannot exceed maximum integrity.
- Uses warm amber/yellow bulbs.
- Common in shops and after bosses.

### 2. Overfix Station

- Adds disposable integrity beyond the normal maximum.
- Overfixed segments absorb damage before normal equipment.
- Lost overfixed integrity cannot be restored by a Standard Repair Station.
- Uses a clearly different bulb color and HUD material so it cannot be mistaken for normal integrity.
- Exact stacking cap remains a balance decision.

This is the equipment equivalent of one-time temporary protection, but should use original presentation and terminology.

### 3. Reinforcement Station

Proposed additional family:

- Permanently increases maximum integrity for the current run, usually by half or one unit.
- May also fill the newly created segment.
- Rare, expensive, or tied to treasure/challenge rewards.
- Uses heavy plate-shaped bulbs or another unmistakable indicator.

### 4. Improvised Patch Station

Proposed additional family:

- Provides a small, cheap repair such as half an integrity unit.
- Can appear more often than full repair machinery.
- May look unstable or assembled from scrap, but its result is predictable.

More station families can be added later, including risk/reward or era-specific stations, after the normal and overfix rules are proven.

## Original visual direction

The attached GENT upgrade-station image is useful mood reference for a tall industrial machine, warm lighting, and readable central instrumentation. REFRACTURED should not directly reproduce Bendy's protected design, branding, shape, labels, or exact arrangement.

Proposed original station identity:

- Broad brass pressure cabinet with an asymmetrical silhouette.
- A mechanical repair arm or rotating tool head rather than the same central tube layout.
- Visible pipes feeding replaceable armor plates.
- A pressure gauge shaped around REFRACTURED's own emblem.
- One to four exposed bulb sockets used as the capacity display.
- Distinct colors, silhouettes, tool heads, and sounds for each station family.
- No GENT name, logo, text, or copied decorative pattern.

Final pixel sprites can be replaced by the artist's versions without changing station logic.

## HUD representation

Recommended integrity display:

- A row of armor plates, riveted bulbs, or mechanical segments rather than anatomical hearts.
- Full, half, empty, and broken states.
- Temporary overfix segments appended in a different material/color.
- Maximum-integrity reinforcement visibly adds a slot.
- Damage animates the relevant layer breaking.
- Repairs animate from the station toward the integrity display.

The display must remain readable at 480×270 and on mobile screens. Color cannot be the only differentiator; segment shape and animation must also communicate type for accessibility.

## Character and item interactions

The shared system should expose hooks without checking character names:

- `before_integrity_damage`
- `integrity_damaged`
- `segment_broken`
- `integrity_repaired`
- `overfix_added`
- `equipment_failed`

Examples:

- Brass Warden blocks before integrity is removed.
- Boilerhand could regain pressure when repaired.
- A fragile character may gain damage while at one remaining segment.
- An upgrade may cause broken overfix segments to explode into shrapnel.
- An active item may consume integrity as a cost, but only with clear confirmation and safe limits.

## Update 0.1 implementation proposal

- Full and half integrity segments.
- Character-specific maximum values.
- Temporary overfixed integrity.
- Short post-hit invulnerability.
- Standard and Overfix station types.
- Station capacities from half to four units.
- Bulbs that turn off as stored repair is consumed.
- Free boss-exit repair station.
- Purchasable shop repair station.
- Persistent station capacity during backtracking.
- Sparks, hit flash, knockback, break animation, and equipment-failure screen.

Reinforcement and Improvised Patch stations can be included if the foundation is stable; otherwise they remain the first extensions.

## Decisions still open

- Final name for the durability resource: Integrity, Armor, Condition, or another term.
- Starting and maximum integrity for each first character.
- Default damage dealt by common enemies.
- Exact post-hit invulnerability duration.
- Overfix stacking cap.
- Whether free post-boss repair is guaranteed and how much it restores.
- Whether shop stations charge per half-unit or one price per use.
- Final station and HUD sprite designs.
