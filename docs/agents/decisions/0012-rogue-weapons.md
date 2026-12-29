# DR 0012 · Twin Fang and Frontier

**Scope and standing** — V2 Rogue weapons. The owner selected Vaulting Cut and the 35-damage Frontier fan redirect on 28 December 2026. [DR 0013](0013-guards-and-weapon-charges.md) supersedes the coin angle requirement and updates guarding and vault charges.

## Context

Twin Fang needs a mobile attack with a different path from the katana’s straight Dash slash. Frontier should reward aiming at a moving coin. A vertical toss let a stationary pilot hold the crosshair overhead and collect easy crits. A kick on every fan hit also made it difficult to land the rest of a burst.

## Decision

Use Vaulting Cut with paired blades and keep the shared Grapple in slot 3. Keep the coin. Require the shooter to track it away from overhead. Redirected fan rounds deal 35 damage each, with no crit or kick. Direct fan headshots keep their critical damage.

## Consequences and evidence

A player can follow one moving coin through the fan. Each round still needs a hit. Single redirects keep their kick and 90-damage crit. The [current controls](../../../v2/game/README.md#rogue-practice) describe the vault, guard meter and coin marker. Treat timing and vault damage values as playtest settings.

[Combat tests](../../../v2/game/tests/team_rules.gd) cover aim, hit history, fan damage, vault collision and catching a shot. [Two-peer tests](../../../v2/docs/studies/multiplayer/README.md) exercise these controls over local connections.
