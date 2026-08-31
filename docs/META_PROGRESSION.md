# REFRACTURED — Initial Meta-Progression

**Status:** Stage 1 approved foundation; currency name and exact prices remain open.

## Separate currencies

REFRACTURED uses two clearly separated economies:

- **Run currency:** Found and spent in shops during the current run; lost when that run ends.
- **Persistent currency:** Awarded when a run ends in either equipment failure or victory; saved to the player's profile and used for selected meta unlocks.

The currencies must use distinct names, icons, colors, and inventory positions so players never confuse them.

## End-of-run award

Persistent currency is granted after every completed attempt, whether the player loses or wins.

Recommended calculation:

- Base participation amount.
- Additional amount for rooms cleared and meaningful progress.
- Boss progress or boss-defeat reward.
- Victory bonus.
- Optional first-time milestone bonuses.

The system should not reward immediately dying and restarting faster than playing. A tiny base award can respect the player's time, but most currency should come from actual progress. The results screen explains exactly where the award came from.

## Initial character availability

- **Brass Warden:** Starting character, available immediately and free.
- **Boilerhand:** The first and initially only character purchased with persistent currency.
- **Gyreblade and Ballast:** Their eventual unlock methods are not decided; unusual characters may be tied to bosses, achievements, discoveries, or later progression instead of ordinary purchase.

Purchasing the Boilerhand permanently unlocks that character for future runs. The player should be able to preview the Boilerhand's attack style, innate ability, integrity, difficulty, and price before buying.

## Unlock design rules

- Persistent purchases must be saved immediately and atomically.
- A failed save cannot consume currency without granting the unlock.
- Unlock prices should encourage several meaningful attempts, not repetitive grinding.
- Winning should accelerate an unlock but losing after genuine progress should still advance it.
- Purchased characters are gameplay choices, not stronger paid tiers.
- No real-money purchase is part of this system.
- Rift-era characters and content remain gated by later world/meta milestones; currency alone cannot bypass those gates unless explicitly designed later.

## Update 0.1 implementation proposal

- Persistent profile save with schema versioning.
- Run currency for the shop.
- Persistent end-of-run currency.
- Results-screen award breakdown after failure and victory.
- Character-selection screen.
- Brass Warden available from the start.
- Boilerhand preview and permanent purchase.
- Safe handling for a missing, old, or corrupted profile.
- Debug controls for resetting and testing unlock state in development builds only.

## Decisions still open

- Names and visual icons for both currencies.
- Boilerhand's purchase price.
- Approximate number of average failed runs needed to afford the Boilerhand.
- Exact award formula and anti-farming limits.
- Whether unused run currency contributes a small amount to the end-of-run award.
