# REFRACTURED — Room and Floor System

**Status:** Stage 1 approved direction with implementation details still open to balancing.

## Long-term run target

The completed game should support many floors and make runs of roughly **40 minutes** easy to reach. Floors will be developed one at a time: first make Floor 1 polished and replayable, then use its stable systems to create Floor 2, and continue expanding.

Update 0.1 is intentionally much shorter and uses the first **Factory Uprising** concept: a warm brass factory filled with insane robots and telegraphed steam hazards. Detailed theme, enemy, and boss behavior is defined in [Floor 1: Factory Uprising](FLOOR_01_DESIGN.md).

- Normal successful run: approximately **1–2 minutes** for a direct, skilled clear.
- Thorough run: up to approximately **5 minutes** when checking branches, searching for a secret, shopping, and attempting the challenge room.
- Only the first steampunk floor/theme is available.

Timing is a playtest target rather than a reason to rush players artificially. If the boss and rooms need more time to feel good, the target can be adjusted after testing.

## Procedural approach

The first system will procedurally generate the **floor graph and room sequence**, while using carefully authored room templates and spawn layouts inside each node.

This provides:

- Reliable combat spaces designed for real character mechanics.
- Procedural connections and branching routes.
- Enforceable placement rules for special rooms.
- Easier testing than completely random walls and obstacles.
- A path toward procedural room interiors later if they are proven to improve the game.

### Variety promise

Literal lifetime non-repetition is impossible with a finite set of room templates. Instead, the generator should:

- Never reuse a room template on the same floor when enough compatible templates exist.
- Randomize the graph, room templates, enemy encounters, obstacles, and rewards separately.
- Use shuffled template bags before allowing repetition.
- Avoid recently generated floor fingerprints when practical.
- Use a seeded random number generator so a broken floor can be reproduced during debugging.

With enough templates and independent variations, exact repetition should be extremely rare.

## Update 0.1 floor size

Proposed small Floor 1 structure:

- 1 starting room.
- 3–4 regular combat rooms.
- 1 treasure room.
- 1 shop.
- 1 optional challenge room.
- 0–1 secret room.
- 1 boss room.

This gives roughly 8–10 possible rooms, but the critical route to the boss remains short. Exact counts will be adjusted using measured playtest times.

## Room types

### Starting room

- Safe arrival point.
- Introduces controls or displays a short control reminder.
- Never contains immediate unavoidable damage.
- Can connect to more than one route.

### Regular room

- Contains enemies, hazards, traversal, or a combination.
- Doors lock while an encounter is active.
- Once cleared, the room remains cleared when revisited.
- Revisited rooms should not waste the player's time.

### Treasure room

- Contains a meaningful passive upgrade, active item, or choice.
- Floor 1 guarantees exactly one in Update 0.1.
- Later floors or meta-progression may permit a rare second treasure room.
- Normally appears on a branch rather than directly before the boss.

### Shop

- Contains items, utilities, and one fixing station that charges run currency for repairs.
- Normally appears once per floor.
- Must be reachable before the boss.
- Floor 1 should provide enough run-currency opportunities for at least one realistic purchase or repair.

### Challenge room

- Optional and normally placed at a dead end.
- Clearly communicates the risk before activation.
- Locks after activation and contains waves or a special combat rule.
- Gives a better-than-normal reward.
- Can have an entry condition in later versions, but Update 0.1 should keep entry simple so it can be tested frequently.

### Secret room

- Update 0.1 contains zero or one secret room depending on valid placement and generation rules.
- Must occupy an empty grid position adjacent to at least **two existing non-secret rooms**.
- Should not be adjacent only to the boss room.
- Does not appear on the normal map until discovered.
- Its entrances are hidden, but nearby rooms provide subtle, learnable clues.
- The exact wall-opening mechanic still needs confirmation; it should not require one specific character.

### Boss room

- Exactly one per floor.
- Placed at or near the greatest graph distance from the starting room.
- Reached through a regular room rather than directly from a shop, treasure, challenge, or secret room.
- Cannot be entered from the secret room in Update 0.1.
- Defeating the boss reveals one guaranteed free fixing station and completes the short 0.1 run; later versions open the route to the next floor.

## Proposed graph rules

1. Generate a connected main path from start to boss.
2. Add branches for special rooms and optional regular rooms.
3. Keep the boss at the end of the deepest suitable path.
4. Place treasure, shop, and challenge rooms on distinct nodes.
5. Prefer treasure and challenge rooms at dead ends.
6. Ensure the shop is available before the boss and not hidden behind the challenge.
7. Search empty cells adjacent to two or more generated rooms for secret-room candidates.
8. Validate all mandatory rooms and routes.
9. Retry generation a limited number of times if validation fails.
10. Use a known safe fallback graph if all retries fail, so a run can never become impossible to start.

## Backtracking and room persistence

Players can return to previously visited rooms.

For the current run, each room tracks:

- Discovered and visited state.
- Encounter started and cleared state.
- Living/dead enemies if leaving during combat is permitted.
- Collected and uncollected pickups.
- Opened containers.
- Purchased shop stock.
- Challenge state.
- Secret entrances revealed.
- Door lock state.

Recommended initial rule: once combat begins, doors remain locked until the encounter is cleared. After clearing, enemies do not respawn during that run. This makes backtracking useful rather than punishing.

## Map behavior

- Visited ordinary rooms appear on the map.
- Adjacent rooms may appear only as unexplored connections, depending on the final exploration style.
- Special room icons can appear after entry or through an item/passive.
- Secret rooms remain hidden until discovered.
- The map shows the player's current room and valid known connections.
- The UI must remain readable on PC and mobile.

## Room template contract

Each authored room scene should declare:

- Room type tags.
- Valid north/east/south/west door sockets.
- Floor/theme compatibility.
- Allowed encounter difficulty range.
- Player entry and safe-spawn zones.
- Enemy spawn markers.
- Obstacle/hazard markers.
- Reward and interactable markers.
- Whether the template permits secret entrances on each wall.

The graph generator chooses a room template that supports the required connection mask. Templates should not decide global progression themselves.

## Generation testing

The generator requires automated tests over thousands of seeds. Tests should verify:

- Every generated room is reachable from the start.
- Exactly one start and boss exist.
- All mandatory special rooms exist.
- The boss placement rules hold.
- Secret rooms, when present, have at least two valid adjacent rooms.
- No door opens into empty space unless it is an intentionally hidden secret entrance.
- No special room blocks the only route to another mandatory room.
- Generation terminates within a bounded number of attempts.
- The same seed reproduces the same floor.

A debug view should display the seed, abstract graph, room coordinates, room types, template IDs, and validation errors.

## Later expansion

Each later floor can add:

- A larger graph and longer critical path.
- New room templates and encounter sets.
- A distinct steampunk sub-theme before rifts unlock.
- Floor-specific hazards and traversal rules.
- Alternative bosses.
- Rare room types.
- Meta-progression-controlled rift rooms and era content.

Rift-era rooms must remain gated by persistent profile progression; procedural generation cannot bypass those unlock rules.

## Decisions still open

- How hidden walls are opened to enter secret rooms.
- Whether players can leave a regular room before its combat encounter is complete.
- Whether unexplored adjacent rooms are visible on the map.
- Exact Floor 1 room counts after timing tests.
- Whether shops and challenge rooms are guaranteed on every later floor or use controlled probabilities.
