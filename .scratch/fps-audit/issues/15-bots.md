# 15 · Teach bots to exercise both halves of a kit

Status: needs-triage
Claimed by: Unclaimed
Resolution: Open

P1 · Measured and source

## Evidence and player impact

Normal Ember won every Overcharge pairing. In eight arenas Volt won six of nine with the same matchup pattern. The practice bot starts with slot 1 and never selects a secondary, so normal encounters omit Stall, blue flame and the blade. Its 90 m perception also excludes spawn sniping. Easy had no decision within 30 seconds in nine Overcharge runs.

[Evidence](../matchups.csv) · [practice_bot.gd:21](../../../game/practice_bot.gd#L21) · [practice_bot.gd:42](../../../game/practice_bot.gd#L42) · [team_combat.gd:145](../../../game/team_combat.gd#L145)

## Proposed change

Add scripted situations for each class to choose a secondary, escape, take cover and pursue the objective. Mirror paths, initial facing and bot identifiers. Vary spawn side separately from skill. Keep reaction limits and deliberate misses.

## Acceptance test

Record selection, ability use, time to contact, stuck time and engagement distance across sides. Require evidence each kit can execute its signature response. Repeat with human opponents before changing competitive damage.

## Comments
