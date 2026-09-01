# REFRACTURED — Item System

**Status:** Stage 1 core rules approved; exact item balance remains adjustable.

## Approved foundation

- Important rewards use physical item pedestals rather than automatic three-choice screens.
- Passive item capacity is unlimited.
- Duplicate passive items are allowed and stack.
- Every active item defines its own charging rule.
- Every item receives a meaningful alternate effect when its normal behavior is incompatible with a character.
- Update 0.1 targets approximately 12 passive items and 4 active items.

## Reward delivery

### Treasure room

- Contains one random item pedestal in Update 0.1.
- Draws from the treasure-eligible pool.
- The item is free when the room is accessible.
- Later effects may add choices or extra pedestals, but that is not the default.

### Boss reward

- Defeating the Robot Engineer creates one random eligible item pedestal.
- The reward is seeded and reproducible for debugging.
- It does not guarantee a unique Robot Engineer item.
- Boss-pool weighting or minimum-quality protection can be added later if fully random results feel disappointing.

### Shop

- Displays visible purchasable pedestals with prices.
- Buying an item removes that shop offer.
- The shop also contains its paid fixing station.
- Shop stock persists when leaving and returning to the room.

### Challenge room

- Reveals or unlocks one item pedestal after the challenge is completed.
- The item cannot be collected before accepting and clearing the challenge.
- Challenge rewards can use a filtered pool later.

### Regular rooms

- Do not present an upgrade choice after every encounter.
- Primarily reward run currency, small repair opportunities, consumables, or nothing.
- Rare item drops can be introduced only with controlled odds or special effects.

## Passive-item rules

- Passive items are collected immediately from their pedestal.
- They remain for the rest of the current run.
- There is no passive inventory limit.
- Collecting a duplicate increases that item's stack count.
- Each definition explicitly describes its first-copy effect and additional-stack behavior.
- Stacking can be linear, diminishing, capped, or transformational, but cannot silently do nothing.
- A capped effect must provide a useful fallback after reaching its cap.
- Passive items reset when the run ends unless a future mechanic explicitly says otherwise.

## Active-item rules

- Characters carry one active item by default.
- Innate character abilities use a separate input and slot.
- Picking up a new active item swaps it with the held item.
- The old active item remains on the pedestal so the player can reconsider.
- Charge state, activation readiness, and charge source are displayed clearly.
- An active item cannot consume charge when activation has no valid effect.

### Supported charge strategies

The shared active-item system supports multiple strategies rather than forcing every item to use room clears:

- Time-based cooldown.
- Regenerating charges.
- Combat-room clears.
- Damage dealt.
- Enemies defeated.
- Run currency or another explicit resource.
- Conditional charging unique to the item.

Charge behavior is data-driven and composed from reusable charge components.

## Compatibility and alternate effects

Items interact with capabilities/tags rather than checking character names.

Example attack tags:

- `projectile`
- `continuous`
- `melee`
- `orbiting`
- `physics_impulse`
- `tethered`
- `movement`
- `status_buildup`
- `active_item`

An item can define:

1. Its default effect.
2. Specialized transformations for compatible attack tags.
3. A meaningful universal fallback if the original mechanic does not exist.
4. Stack behavior for each transformation.

The HUD description resolves to the effect the current character will actually receive. It must not promise bullets when the character has no bullets.

## Proposed 0.1 passive pool

These are working item concepts, not final names or numbers.

### 1. Split Lens

Transforms attacks into additional paths.

- Boilerhand: divides the steam cone into narrower angled jets.
- Brass Warden: the combo finisher produces two crossing arcs.
- Gyreblade: adds a smaller secondary orbiting blade.
- Ballast: high-speed ball impacts release damaging fragments.
- Additional stacks add fragments/coverage with diminishing damage where needed.

### 2. Overwound Spring

Increases attack tempo while slightly reducing precision or control.

- Continuous attacks consume their resource faster.
- Melee combos recover faster with a slightly narrower timing window.
- Orbiting attacks gain angular acceleration but become harder to stabilize.

### 3. Piercing Needle

Allows attacks to continue through targets.

- Projectiles gain penetration.
- Steam loses less intensity after crossing an enemy.
- Melee finishers extend through the first target and produce a thrust-like line.
- Physics impacts transfer part of their force through the struck enemy.

### 4. Compressed Aether

Increases impact damage while making attacks slower, heavier, or more expensive.

- Projectiles travel more slowly.
- Steam pressure drains faster.
- Melee attacks gain a longer wind-up and stronger hit.
- Physics weapons gain effective impact mass with a controlled speed penalty.

### 5. Mercury Boots

Increases movement speed and improves character-specific mobility behavior.

- Uses diminishing returns across stacks to prevent uncontrollable movement.
- Does not automatically grant a dash.

### 6. Reinforced Plating

Adds maximum normal integrity and fills the new segment.

- Additional stacks continue adding integrity up to a balance cap.
- After the cap, stacks grant overfix protection or another visible fallback.

### 7. Boiler's Echo

A primary attack leaves a weaker delayed repeat or after-effect.

- Steam leaves a brief cloud.
- Sword finishers leave a delayed arc.
- Orbiting blades leave a short damaging trail.
- Ball impacts create a delayed shock ring.

### 8. Magnetized Nails

Successful attacks mark enemies with metal fragments. Additional hits pull marked enemies slightly toward the attack center or each other.

- Boss displacement is heavily reduced, but marks still contribute damage.
- Stacks increase the mark limit or trigger strength.

### 9. Faulty Regulator

Damage output rises as normal integrity becomes low, with clear HUD feedback.

- Does not count temporary overfix as normal integrity.
- Stacks improve the bonus but use a cap.

### 10. Double Shift

Improves the innate character ability.

- Abilities with cooldowns gain a second charge or reduced cooldown.
- Resource-driven abilities gain capacity or efficiency.
- Passive-only characters receive a defined alternate triggered effect rather than a useless item.

### 11. Heat Shielding

Reduces damage from floor hazards or lengthens their warning time for the holder.

- It does not give melee characters a hidden class bonus.
- Additional stacks can add a retaliatory heat effect after surviving a hazard.

### 12. Scrap Dividend

Increases run-currency income from meaningful room rewards.

- Cannot generate infinite value through leaving and re-entering rooms.
- Additional stacks use diminishing returns.
- Has no effect on persistent end-of-run currency.

## Proposed 0.1 active pool

### 1. Pneumatic Harness

- Dashes in movement direction, or aim direction while stationary.
- Uses time-based regenerating charges.
- Passes through light enemies and hostile projectiles but not walls.

### 2. Emergency Boiler

- Releases a damaging steam burst and grants brief movement speed.
- Charges from damage dealt, with anti-farming limits per target/attack.

### 3. Pocket Magneto

- Pulls nearby pickups and light enemies, then repels them.
- Charges from defeated enemies.
- Bosses resist displacement but can still receive a secondary effect.

### 4. Chronometer Prototype

- Briefly slows enemies and hostile projectiles while the player stays at normal speed.
- Charges from combat-room clears.
- Foreshadows temporal instability without opening an actual rift.

## Random selection rules

- Item draws use the run's seeded random generator.
- Each item lists eligible source pools and a selection weight.
- Duplicate items remain eligible because stacking is approved.
- A short anti-repeat memory may reduce—not eliminate—the chance of seeing the same item several pedestals in a row.
- Locked content is removed before drawing.
- Active-item pedestals remain valid even when the player already carries an active item because swapping is allowed.
- If no eligible item exists, generation uses a safe fallback reward rather than failing.

## Technical structure

Suggested data and runtime split:

```text
ItemDefinition
├── id, name, icon, description
├── passive_or_active
├── source_pools and weight
├── compatibility tags
├── stack policy
├── effect components
└── charge strategy (active only)

Player
├── PassiveInventory (unlimited definitions + stack counts)
├── ActiveItemHolder (one carried item)
├── CharacterKit
└── UpgradeRuntime / EffectRouter
```

Effects subscribe to gameplay signals and capability tags. The player controller does not contain a growing list of item-name conditionals.

## Testing requirements

- Every passive can be collected twice and produces a documented stack result.
- Every item is tested with every available 0.1 character/prototype.
- Active swapping preserves both items and correct charge state.
- An active item never loses charge on an invalid activation.
- Seeded reward draws reproduce exactly.
- Shop purchases cannot duplicate currency deductions.
- Leaving and re-entering cannot duplicate a pedestal reward.
- Item effects disconnect cleanly when a run ends.
- Extreme stack debug tests do not crash or create unbounded projectiles/physics bodies.

## Decisions still open

- Official item names and sprites.
- Exact numeric effects and stack curves.
- Shop stock count and prices.
- Whether random boss rewards receive minimum-quality protection.
- Whether treasure and challenge pools differ in Update 0.1.
- Item pickup presentation and short description layout.
