---
name: fps-game-design
description: Design or audit the multiplayer FPS player experience from first launch to rematch. Use for shooter essentials, home menus, lobbies, game modes, match flow, onboarding, settings, HUD, feature gaps and polish. Route isolated weapon mechanics and damage tuning to fps-shooter.
---

# FPS game design

Start with the player decision. For Kinetic Overcharge, a pilot can look backwards while gliding forward, spend health to Boost, or reverse a pursuit. A design that assumes aim direction equals travel direction, health is purely defensive, or roles are fixed will mislead players. Check [the glossary](../../../docs/GLOSSARY.md) and the current mode rules before specifying UI.

## Choose the scope

- **Design** the requested flow. Show the shortest successful path, the main decision on each screen, what survives Back or failure, and a recovery path. For a new feature, state what existing flow it replaces or extends and the cost of keeping both.
- **Audit** current behavior and missing experiences. For a broad request, start with the [essentials checklist](references/fps-essentials-checklist.md). For a focused review, inspect the requested surface and its entry and exit. Use the [audit rubric and playtests](references/polish-and-playtesting.md) for evidence and priorities.
- **Implement** only the requested changes. Trace the state owner and consumers before editing. Validate the player-visible result including a repeat attempt and a canceled attempt. Follow the repository's platform guide for Godot checks.

Use current build behavior to establish what ships. Distinguish it from design intent in [decision records](../../../docs/agents/decisions/README.md), future ideas and prior audit findings. Preserve direct room-code play, local practice and the project's terminology where relevant. Treat public matchmaking, ranked ladders, cosmetics and additional modes as product choices.

## Read the relevant guides

| Player question | Guide | Start in game/ |
|---|---|---|
| How do I get playing or learn to fly? | [Home and navigation](references/home-menu-and-navigation.md) | hangar.gd, practice_menu.gd, training_range.gd |
| Who is playing and why can't we start? | [Lobby and social design](references/lobby-and-social-design.md) | session_menu.gd, main.gd |
| How do we win and why play this mode? | [Game modes](references/game-mode-design.md) | team_match.gd, main.gd, training_run.gd |
| What happens before and after a round? | [Match lifecycle](references/match-lifecycle.md) | main.gd, team_match.gd |
| Where should I look at speed? | [HUD and combat readability](references/hud-and-combat-readability.md) | hud.gd, minimap.gd |
| Can I configure the game before playing? | [Settings and accessibility](references/settings-and-accessibility.md) | settings.gd, controls.gd, flight_panel.gd |
| Why did that action feel wrong? | [Movement and combat feel](references/movement-and-combat-feel.md) | pilot.gd, team_view.gd |
| Why did I die and when do I return? | [Death and spectating](references/death-and-spectating.md) | team_combat.gd, team_view.gd |
| Which cues should I hear or see? | [Audio and presentation](references/audio-and-presentation.md) | effects.gd, flight_fx.gd |
| Can our group recover from a failure? | [Multiplayer quality of life](references/multiplayer-quality-of-life.md) | rtc_room.gd, communications.gd |
| What makes another run worthwhile? | [Progression and retention](references/progression-and-retention.md) | training_run.gd, main.gd |

Use the [skill index](../../../docs/agents/skill-index.md) for specialist work. Choose fps-shooter for shot behavior and time-to-kill, game-ui-ux for navigation and layout, game-feel for cue timing, input-systems for bindings, camera-systems for look, and godot-multiplayer for replication. Add specialists only where they change the decision.

## Deliver a decision

Lead with the most consequential player problem. Explain what to keep, what to change first and how to tell whether it worked. For a proposal, include the key tradeoff and a concrete acceptance scenario. For an audit, keep observed defects, hypotheses and optional opportunities distinct. Report untested devices, roles and conditions. Use the local issue tracker when recording tickets.
