# 06 · Protect custom FOV and check camera cadence

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

## Player impact and evidence

With FOV set to 87°, pressing F9 twice produced 78° then 95°. Each press persists the preset. Separately, camera position and rotation are assigned during physics updates. High-refresh judder is a risk to measure. The captures do not establish judder.

[Reference frame](../frames/settings.png) · [team_view.gd:97](../../../game/team_view.gd#L97) · [main.gd:521](../../../game/main.gd#L521) · [main.gd:593](../../../game/main.gd#L593) · [project.godot:16](../../../game/project.godot#L16)

## Proposed change

Make F9 a reversible wide-view preview or let players choose both presets. Keep their saved baseline. Before changing camera timing, compare a constant pan and sideways strafe at 60, 120 and 144 Hz. If steps repeat, interpolate translation and apply latest look at render time. Reset interpolation on respawn.

## Acceptance check

A second toggle and relaunch restore 87°. Check zoom exit, teleport and correction during a turn. Record frame spacing and visible steps separately from input latency.

## Comments

2026-12-18 · F9 restores 87 degrees and the saved preference survives preview. At 60, 120 and 144 simulated Hz repeated positions dropped from 0, 60 and 70 per 120 samples to zero. A 50 m correction snaps. Physical latency remains unmeasured. See [follow-up evidence](../../overnight/followup.md).
