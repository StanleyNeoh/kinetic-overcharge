# Kinetic Overcharge V2

[Field kit](field-kit/index.html) · [Play](../scripts/PLAY.md) · [Set up the editor](../game/README.md#local-editor-setup) · [Verify](../game/README.md#verify) · [Desktop releases](../game/README.md#desktop-builds-and-releases) · [Web export](../game/README.md#web-export)

## Find your way around

| Task | Start here |
| --- | --- |
| Fly a course or explore a world | [Arena atlas](studies/arena-plans/index.html) · [Flight courses](studies/arena-plans/index.html#flights) · [Map notes and clues](studies/arena-plans/README.md) |
| Inspect a pilot, weapon or team uniform | [Pilot viewer](field-kit/pilots.html) · [Gallery](field-kit/gallery.html) · [Art direction](art-direction.md) |
| Edit an asset | [Sources and generators](../concepts/README.md) · [Rebuild rigs](studies/pilots/README.md#rebuild-and-verify) · [Rebuild equipment](studies/equipment/README.md) |
| Maintain the game website | [Landing page, downloads and recording](landing.md) · [Promotional art](../concepts/landing/README.md) |
| Check a change | [Verification guides](studies/README.md) · [Test scripts](../game/tests/) · [Field kit maintenance](field-kit/README.md) |
| Understand the bots | [Tactics and flight](bot-tactics.md) · [Team coordination](team-coordination.md) · [Mode playbooks](studies/bot-tactics/playbooks.md) · [Push and retreat walkthrough](studies/bot-tactics/teamwork.html) · [Hill example](studies/bot-tactics/hill.html) |
| Understand bot abilities | [Class tactics, placement, combinations and tests](bot-skills.md) |

## Code map

Open [project.godot](../game/project.godot) in Godot 4.8 Standard. The [main scene](../game/main.tscn) starts [main.gd](../game/main.gd), which runs the session and connects input, simulation, networking and presentation.

| System | Implementation | Check |
| --- | --- | --- |
| Movement and prediction | [Pilot](../game/pilot.gd) · [Movement stream](../game/movement_stream.gd) | [Latency](studies/multiplayer/README.md) |
| Matches and equipment | [Match](../game/team_match.gd) · [Combat](../game/team_combat.gd) · [First person](../game/flight_emitter.gd) | [Rules](../game/tests/team_rules.gd) · [Loadouts](../game/tests/free_loadouts.gd) |
| Bots and training | [Pilot](../game/practice_bot.gd) · [Team plans](../game/bot_coordinator.gd) · [Training range](../game/training_range.gd) | [Flight, tactics and teamwork](studies/bot-tactics/README.md) · [Modes](../game/tests/bot_modes.gd) · [Objectives](../game/tests/bot_objective.gd) |
| Arenas | [Arena](../game/arena.gd) · [World scripts](../game/district/worlds/) · [Geometry](../game/district/site.gd) | [Survey format](studies/arena-plans/schema.md) · [Access](../game/tests/access.gd) |
| Menus and input | [Session menu](../game/session_menu.gd) · [Controls](../game/controls.gd) · [HUD](../game/hud.gd) | [Bindings](../game/tests/controls.gd) |
| Assets and audio | [Loader](../game/assets.gd) · [Effects](../game/effects.gd) · [Export plugin](../game/addons/v2_assets/plugin.gd) | [Packed assets](../game/tests/integration.gd) · [Audio](../game/tests/sound_bank.gd) |

The V2 release number comes from `config/version` in the project. Match the version and revision in `BUILD.txt` before joining another player. See [standalone checks](studies/standalone/README.md) for the files required outside the Godot project.
