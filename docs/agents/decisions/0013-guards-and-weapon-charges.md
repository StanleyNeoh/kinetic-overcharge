# DR 0013 · Guards, weapon charges and movement cues

**Scope and standing** — V2 gameplay. Accepted from the owner’s direction on 29 December 2026. This updates [DR 0012](0012-rogue-weapons.md).

## Context

The gold ring could disappear during Fan Shot as the coin crossed an angle limit. Catch and Reflect required separate timing rules. Twin Fang also struck faster than the katana for the same damage per cut.

## Decision

- Use the blue ring to mark a shootable coin throughout its armed flight. Allow hits from any angle. Keep the existing damage, refund and kick rules.
- Let both blades hold guard. Reflect and Catch consume a meter that refills with guard lowered. Give the slower katana more damage per strike.
- Give Vaulting Cut three rechargeable uses. Let Demolisher fire five grenades as fast as the player taps Fire.
- Show the Grapple swing that would follow if the player stopped reeling now.

## Consequences and evidence

The [player guide](../../../v2/game/README.md#rogue-practice) lists current tuning. The one-second meter, two seconds per vault charge and 55 vs 45 strike damage are playtest settings.

[Combat checks](../../../v2/game/tests/team_rules.gd), [swing checks](../../../v2/game/tests/swing_forecast.gd) and [two-peer checks](../../../v2/docs/studies/multiplayer/README.md) cover the changes. [Equipment frames](../../../v2/docs/studies/equipment/README.md) show the indicators.
