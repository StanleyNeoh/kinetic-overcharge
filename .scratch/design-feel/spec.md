# Kinetic Overcharge · Design and feel audit

The findings below preserve the original audit. Record all remaining field checks in [final playtest #45](../private-playtest/issues/45-final-playtest.md).

18 December 2026 · v1.2.2 · Windows · Godot 4.8 Standard

**Start with aim consistency and trustworthy flight feedback.** A window resize changed turn distance, a lethal boost lost its warning, and the HUD described falling and gliding at the same time. These are moments when a pilot needs to trust the controls at a glance. Keep the movement constants stable while addressing them.

## What already works

The [hangar](frames/home.png) gives each class a recognizable silhouette, a clear primary action and an immediate loadout preview. The [invalid room code](frames/error.png) message is specific and stays beside the field. The [lobby](frames/lobby.png) explains how to launch with a missing opponent. [Practice pause](frames/pause.png) names the current activity and puts Resume first.

The movement system already buffers jump for 100 ms and gives a 160 ms wall kick window. The controller lap cleared eight gates without a death. Boost has peripheral streaks, a cost display and a pulse sound. Reduced shake defaults on. Preserve these choices while testing how quickly new players learn to use them.

## Priorities

High items affect control, survival or access. Medium items affect learning, comfort and readability. Polish covers consistency once the interactions work. Each linked ticket includes evidence, a proposed change and a way to check it.

| Order | Priority | Finding | Capture |
|---|---|---|---|
| 01 | High | [Keep mouse turn distance consistent](issues/01-mouse.md) | [Frame](frames/small.png) |
| 02 | High | [Keep lethal boost risk visible](issues/02-boost.md) | [Frame](frames/risk.png) |
| 03 | High | [Make comfort and sound available before play](issues/03-settings.md) | [Frame](frames/settings.png) |
| 04 | High | [Make Back return one level consistently](issues/04-back.md) | [Frame](frames/bindings.png) |
| 05 | High | [Show one truthful movement state](issues/05-flight.md) | [Frame](frames/fall.png) |
| 06 | Medium | [Protect custom FOV and check camera cadence](issues/06-camera.md) | [Frame](frames/settings.png) |
| 07 | Medium | [Give new pilots a short first flight](issues/07-first-flight.md) | [Frame](frames/practice.png) |
| 08 | Medium | [Reduce reading during combat](issues/08-hud.md) | [Frame](frames/bot.png) |
| 09 | Medium | [Make the next practice destination legible](issues/09-route.md) | [Frame](frames/play.png) |
| 10 | Medium | [Separate voice, ambience and action cues](issues/10-audio.md) | [Frame](frames/comfort.png) |
| 11 | Polish | [Unify menu feedback and typography](issues/11-finish.md) | [Frame](frames/school.png) |

## Three moments to test first

### A boost at 16 HP

Minimal HUD keeps the radar and training count but drops the lethal warning. A single press killed the pilot. Put the warning beside HP and preserve it across display modes.

![Minimal HUD at 16 HP](frames/risk.png)

### Falling with folded wings

Read the lower center panel. Full stamina triggers the extra GLIDING line even when the primary state says FREE FALL.

![Conflicting movement labels](frames/fall.png)

### Entering a match on a small display

In this local bot match, both bottom corners carry reference information throughout play. Let the player retain the weapon, speed and critical warnings while dismissing learned prompts.

![Last team standing at 960 by 540](frames/bot.png)

## Suggested delivery order

1. Fix the mouse conversion, lethal warning, movement labels and FOV toggle. Add the same synthetic checks used here as regressions. [Post-boost frame](frames/boost.png) also shows a zero-second shield.
2. Bring preferences into one place, repair Back and focus, then group controls and standardize menu feedback. Keep the helpful inline room error as the pattern for other failures.
3. Test a short first flight, quieter HUD and clearer route. Compare the same movement route before tuning acceleration, jump windows or boost strength.

## Verification and limits

I used isolated profiles and scripted Godot inputs and state changes. The captured renderer was OpenGL Compatibility on an RTX 2060 at 1280×720 and 960×540. The [small Free World view](frames/small.png) and [standard view](frames/play.png) show the scaling difference. The mouse probe passed a 100 px event through viewport conversion at both sizes. The lethal and free-fall probes set up specific pilot states. These are reproducible scenarios, not estimates of how often players encounter them.

The Windows movement, controls, gamepad and offline suites passed, including 81 movement checks, baseline and Quick routes, simulated loss, a 27.2 s controller lap, 36 offline checks, training and trials. These validate mechanics and automation. They cannot establish subjective feel.

The capture runs used dummy audio. Physical controllers, listening tests, high-refresh frame pacing, ultrawide screens, remote match latency and first-time human reactions remain unverified. The first capture reported six leaked objects at shutdown. The two resize probes each reported two leaked GL textures on exit. Recheck with a normal launch and exit before attributing these diagnostics to gameplay.

## Playtest after fixes

Give five unfamiliar players a clean profile. Ask them to lower sound, find a flight lesson, glide through a ring, explain whether another boost is safe, and start a bot match. Avoid coaching. Record time to first glide, unexpected Back actions, missed warnings and whether they can find the next destination. Repeat with a controller. Compare the same route at two window sizes and ask when aim or movement felt unpredictable.
