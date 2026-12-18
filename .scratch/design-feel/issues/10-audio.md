# 10 · Separate voice, ambience and action cues

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed as consolidated. Outstanding checks moved to [final playtest #45](../../private-playtest/issues/45-final-playtest.md).

## Player impact and evidence

The Wind control also drives ambience and gliding. Cues affects action sounds. Incoming chat creates players on the default output. Neither visible slider provides independent voice control. The synthesis list and menu handlers show no dedicated menu confirmation or error sound. This is a routing review only.

[Reference frame](../frames/comfort.png) · [effects.gd:22](../../../game/effects.gd#L22) · [effects.gd:104](../../../game/effects.gd#L104) · [communications.gd:244](../../../game/communications.gd#L244) · [team_view.gd:87](../../../game/team_view.gd#L87)

## Proposed change

Provide master, effects, ambience and incoming voice controls with mute, preview and saved values. Add quiet, distinct accept, back and invalid cues with visual equivalents. Rate-limit navigation sounds. Preserve the existing landing, wing and speed layers.

## Acceptance check

Listen during fast traversal with voice and incoming missile cues. Verify each mute in isolation, complete silence at master zero, no mic monitoring and no repeated preview on held input. Test headphones and speakers.

## Comments

2026-12-18 · Master, wind, effects and incoming voice have independent controls. Dummy audio checks gains and trigger counts only. Speaker and headphone listening pending. See [follow-up evidence](../../overnight/followup.md).

- 2026-12-18. [Windows ko-27 test record](../../overnight/windows-acceptance.md). Windows automated voice controls and hit cues passed. No listening judgment or physical microphone test was made.
