# 12 · Break the mutual flag standoff

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

Both teams can wait at their own base indefinitely with the opposing flag. In 2v2 and 4v4 the carrier should guard home while teammates search for the thief using only public information and recent sightings.

## Comments

18 December · Trace in build/vps/before, first pair mirrored leg. Both teams were still circling home with both flags held at tick 7200.

18 December · Eight failed decisions before and zero after in game/tests/bot_objective.gd. Carriers wait and the other bots search the opposing base until sight or recent radar information gives a better lead. [Matched data](../vps-ctf.csv) shows aggregate simultaneous holds falling from 9,869 to 4,022 ticks in eight legs. The final sample retained five total captures. No rule changes.
