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

After accepted damage, the character receives an Isaac-like post-hit invulnerability window, initially targeted at approximately one second and tuned by playtesting. The character flashes during this period. Enemy body contact causes damage and knockback, then respects the same invulnerability window, so remaining inside one enemy cannot drain integrity every physics frame. This familiar behavior will be implemented originally; no external game code or assets are copied.

## Repair stations

Repair stations are the main reliable recovery system. Smaller repair pickups can appear through a controlled random drop approximately once per two cleared combat rooms on average, while still feeling uncommon rather than guaranteed on a strict schedule. A drop director can raise the chance after a dry streak and consider missing integrity without always rescuing the player.

Repair stations appear:

- Once in each shop, charging run currency for repairs.
- Once after every defeated boss, available without a shop payment.
- Potentially in rare secret rooms or as challenge rewards in later balancing.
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

The shop station charges per half-unit or per use; the exact pricing model requires playtesting. The post-boss station is guaranteed and free, with its displayed repair capacity still determining how much it can restore.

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

- Brass Warden's explicitly timed block resolves before integrity is removed, but being melee grants no automatic damage reduction, extra invulnerability, or special defense.
- Boilerhand could regain pressure when repaired.
- A fragile character may gain damage while at one remaining segment.
- An upgrade may cause broken overfix segments to explode into shrapnel.
- An active item may consume integrity as a cost, but only with clear confirmation and safe limits.

## Update 0.1 implementation proposal

- Full and half integrity segments.
- Character-specific maximum values.
- Temporary overfixed integrity.
- Approximately one-second post-hit invulnerability with flashing, applied consistently to contact and other accepted damage.
- No automatic defensive bonus for melee characters.
- Controlled small-repair drops averaging roughly one opportunity per two cleared combat rooms.
- Standard and Overfix station types.
- Station capacities from half to four units.
- Bulbs that turn off as stored repair is consumed.
- One guaranteed free post-boss repair station.
- One paid repair station in the shop.
- Persistent station capacity during backtracking.
- Sparks, hit flash, knockback, break animation, and equipment-failure screen.

Reinforcement and Improvised Patch stations can be included if the foundation is stable; otherwise they remain the first extensions.

## Decisions still open

- Final name for the durability resource: Integrity, Armor, Condition, or another term.
- Starting and maximum integrity for each first character.
- Default damage dealt by common enemies.
- Fine-tuned post-hit invulnerability duration around the initial one-second target.
- Overfix stacking cap.
- Capacity of the guaranteed free post-boss station.
- Whether shop stations charge per half-unit or one price per use.
- Exact controlled-drop odds needed to produce the intended average repair frequency.
- Final station and HUD sprite designs.
