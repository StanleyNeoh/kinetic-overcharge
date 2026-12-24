# Game development skill index

Kinetic Overcharge uses [Godot 4.8 Standard](../../v2/game/project.godot), GDScript and a 3D arena. Use [V2.2 Ink](../../v2/game/README.md) for current work. [DR 0009](decisions/0009-ink-flight-routes.md) covers class loadouts and collision in Ink.

Choose the row that matches the problem and read the linked `SKILL.md`. Add another skill only when it covers a separate part of the task. If the request spans several disciplines and the starting point is unclear, use [router](../../.agents/skills/router/SKILL.md).

## V2.2 Ink

### FPS player experience

Use [fps-game-design](../../.agents/skills/fps-game-design/SKILL.md) to design or audit the journey from Home through lobbies, mode selection, play, results and rematches. It also covers onboarding, settings, accessibility and missing features. Start a full review with the [FPS essentials checklist](../../.agents/skills/fps-game-design/references/fps-essentials-checklist.md).

For first-person combat, weapons or shot timing, use [fps-shooter](../../.agents/skills/fps-shooter/SKILL.md). For a specific menu layout or controller focus problem, use [game-ui-ux](../../.agents/skills/game-ui-ux/SKILL.md).

### Bots

For perception, decision-making, steering or pathfinding, use [game-ai](../../.agents/skills/game-ai/SKILL.md). Start in [practice_bot.gd](../../v2/game/practice_bot.gd) and check [bot_modes.gd](../../v2/game/tests/bot_modes.gd) and [bot_objective.gd](../../v2/game/tests/bot_objective.gd).

### Movement, arena and network play

| When to use | Skill | Start in |
| --- | --- | --- |
| A Wall run misses a surface, a gate fails to trigger or a collision mask is wrong | [godot-physics](../../.agents/skills/godot-physics/SKILL.md) | [pilot.gd](../../v2/game/pilot.gd), [arena.gd](../../v2/game/arena.gd) |
| High speed causes tunnelling or jitter, or a change depends on timestep, damping or interpolation | [physics-tuning](../../.agents/skills/physics-tuning/SKILL.md) | [pilot.gd](../../v2/game/pilot.gd) |
| Adjust first-person look, camera offsets or field of view during a Glide | [camera-systems](../../.agents/skills/camera-systems/SKILL.md) | [main.gd](../../v2/game/main.gd) |
| Configure Camera3D, 3D transforms, lighting, materials or the environment | [godot-3d-essentials](../../.agents/skills/godot-3d-essentials/SKILL.md) | [main.gd](../../v2/game/main.gd), [arena.gd](../../v2/game/arena.gd) |
| Test whether a gate is reachable or a Launch channel creates a useful escape route | [level-design](../../.agents/skills/level-design/SKILL.md) | [arena.gd](../../v2/game/arena.gd), [world.gd](../../v2/game/tests/world.gd) |
| Debug ENet connections, RPC authority or state divergence between host and guest | [godot-multiplayer](../../.agents/skills/godot-multiplayer/SKILL.md) | [main.gd](../../v2/game/main.gd), [movement_stream.gd](../../v2/game/movement_stream.gd) |
| Tune feedback so a Boost or hard landing feels distinct | [game-feel](../../.agents/skills/game-feel/SKILL.md) | [effects.gd](../../v2/game/effects.gd), [main.gd](../../v2/game/main.gd) |

For example, if a Reversal stutters only for the guest, start with multiplayer and compare [network.gd](../../v2/game/tests/network.gd) and [movement_latency.gd](../../v2/game/tests/movement_latency.gd). If solo play reproduces it too, check simulation timing and camera updates before changing movement constants.

### Controls, interface and presentation

| When to use | Skill |
| --- | --- |
| Change action bindings, stick deadzones, input buffering or conflict handling in [controls.gd](../../v2/game/controls.gd) | [input-systems](../../.agents/skills/input-systems/SKILL.md) |
| Fix anchors, containers, themes or focus neighbours in [hud.gd](../../v2/game/hud.gd) or [pad_keyboard.gd](../../v2/game/pad_keyboard.gd) | [godot-ui-control](../../.agents/skills/godot-ui-control/SKILL.md) |
| Improve HUD readability at speed, menu flow or controller accessibility | [game-ui-ux](../../.agents/skills/game-ui-ux/SKILL.md) |
| Choose lighting, particles or material treatments to make Sectors easier to distinguish | [game-visuals](../../.agents/skills/game-visuals/SKILL.md) |
| Create, source and validate art files such as icons or textures using the [field kits](../index.html) as reference | [create-game-assets](../../.agents/skills/create-game-assets/SKILL.md) |
| Fix Godot shader syntax, built-ins or material bindings for [concrete](../../v2/game/concrete.gdshader) or [Sector markings](../../v2/game/sector.gdshader) | [godot-shaders](../../.agents/skills/godot-shaders/SKILL.md) |
| Work out the maths behind an outline, rim light or post-processing effect | [shader-programming](../../.agents/skills/shader-programming/SKILL.md) |
| Animate a HUD transition or configure tweens, AnimationPlayer or AnimationTree | [godot-animation](../../.agents/skills/godot-animation/SKILL.md) |
| Debug playback, audio buses, mute or overlapping sounds in [effects.gd](../../v2/game/effects.gd) | [godot-audio](../../.agents/skills/godot-audio/SKILL.md) |
| Balance loudness, vary repeated cues or keep important sounds audible in a busy mix | [audio-design](../../.agents/skills/audio-design/SKILL.md) |

### Implementation, testing and delivery

| When to use | Skill |
| --- | --- |
| Fix GDScript parsing, type inference, annotations or asynchronous code | [godot-gdscript](../../.agents/skills/godot-gdscript/SKILL.md) |
| Change how [main.tscn](../../v2/game/main.tscn) and [main.gd](../../v2/game/main.gd) instantiate nodes, split out scenes or repair resource paths | [godot-nodes-scenes](../../.agents/skills/godot-nodes-scenes/SKILL.md) |
| Connect signals, handle node groups or debug duplicate event callbacks | [godot-signals-groups](../../.agents/skills/godot-signals-groups/SKILL.md) |
| Move tuning data into custom Resources or diagnose shared mutable data | [godot-resources](../../.agents/skills/godot-resources/SKILL.md) |
| Add a regression to [v2/game/tests](../../v2/game/tests/) or debug [the integration check](../../v2/game/tests/ink.gd) and its exit status | [godot-gdscript-headless-testing](../../.agents/skills/godot-gdscript-headless-testing/SKILL.md) |
| Measure frame drops and isolate CPU or GPU costs before optimizing | [performance-optimization](../../.agents/skills/performance-optimization/SKILL.md) |
| Fix export templates, [presets](../../v2/game/export_presets.cfg) or command-line desktop builds | [godot-export](../../.agents/skills/godot-export/SKILL.md) |

Use [Ink verification](../../v2/game/README.md#verify) for headless tests and [desktop builds and releases](../../v2/game/README.md#desktop-builds-and-releases) for packaging. See [multiplayer checks](../../v2/docs/round-2/studies/multiplayer/README.md#reproduce) for local WebRTC sessions.

### Planning and iteration

| When to use | Skill |
| --- | --- |
| Try one uncertain mechanic in a small playable experiment | [prototype-fast](../../.agents/skills/prototype-fast/SKILL.md) |
| Build a complete playable game or run repeated play, improvement and verification cycles | [game-loop](../../.agents/skills/game-loop/SKILL.md) |
| Write a game design document or update feature notes after a design change or playtest | [game-docs](../../.agents/skills/game-docs/SKILL.md) |

## Conditional skills

Use these when the requested work introduces the corresponding feature or target.

| When to use | Skill |
| --- | --- |
| Persist settings, personal bests or save slots and migrate older data | [save-systems](../../.agents/skills/save-systems/SKILL.md) |
| Implement behaviour tree execution, blackboards or utility scoring for a bot | [ai-behavior-trees-utility-ai](../../.agents/skills/ai-behavior-trees-utility-ai/SKILL.md) |
| Generate seeded arena layouts or validate randomized routes. The existing arena is built from code with a fixed layout. | [procedural-gen](../../.agents/skills/procedural-gen/SKILL.md) |
| Add branching conversations, conditions or localized dialogue | [dialogue-systems](../../.agents/skills/dialogue-systems/SKILL.md) |
| Work on a 2D Godot character or tile map | [godot-2d-movement](../../.agents/skills/godot-2d-movement/SKILL.md) for CharacterBody2D, [godot-tilemap](../../.agents/skills/godot-tilemap/SKILL.md) for TileMapLayer |
| Work on a Godot .NET target with C# scripts | [godot-csharp](../../.agents/skills/godot-csharp/SKILL.md) |
| Test a playable browser build through real inputs and screenshots | [web-game-playtest](../../.agents/skills/web-game-playtest/SKILL.md) |
| Plan a jam submission against a deadline and rules | [game-jam](../../.agents/skills/game-jam/SKILL.md) |
| Prepare a store release or update | [itch-publish](../../.agents/skills/itch-publish/SKILL.md) for Butler channels, [steam-publish](../../.agents/skills/steam-publish/SKILL.md) for SteamPipe depots and branches |

### Other game genres

Use these for a matching mode or separate prototype.

| Design task | Skill |
| --- | --- |
| 2D jumps, checkpoint placement and gap sizing | [platformer](../../.agents/skills/platformer/SKILL.md) |
| Deck zones, card effects and shuffling | [card-game](../../.agents/skills/card-game/SKILL.md) |
| Grid rules, solvability and undo | [puzzle](../../.agents/skills/puzzle/SKILL.md) |
| Seeded runs, permadeath and progression between runs | [roguelike](../../.agents/skills/roguelike/SKILL.md) |
| Stats, equipment and experience curves | [rpg](../../.agents/skills/rpg/SKILL.md) |
| Gathering, recipes and survival needs | [survival-crafting](../../.agents/skills/survival-crafting/SKILL.md) |
| Enemy waves, lanes and tower targeting | [tower-defense](../../.agents/skills/tower-defense/SKILL.md) |
| Story routes, endings and reader controls | [visual-novel](../../.agents/skills/visual-novel/SKILL.md) |

## Other engines

These apply only when the target project uses the named technology. For example, a GLB file in Godot alone does not call for a three.js loader.

| Target | Choose by task |
| --- | --- |
| Unity gameplay | [unity-csharp-scripting](../../.agents/skills/unity-csharp-scripting/SKILL.md) for components, [unity-input-system](../../.agents/skills/unity-input-system/SKILL.md) for actions, [unity-physics](../../.agents/skills/unity-physics/SKILL.md) for collisions, [unity-animation](../../.agents/skills/unity-animation/SKILL.md) for Animator states |
| Unity world and data | [unity-navmesh](../../.agents/skills/unity-navmesh/SKILL.md) for navigation, [unity-tilemap-2d](../../.agents/skills/unity-tilemap-2d/SKILL.md) for tiles, [unity-scriptableobjects](../../.agents/skills/unity-scriptableobjects/SKILL.md) for shared data |
| Unity delivery | [unity-build-pipeline](../../.agents/skills/unity-build-pipeline/SKILL.md) for builds and stripping, [unity-build-size](../../.agents/skills/unity-build-size/SKILL.md) for measuring and reducing package size |
| Unreal Engine | [unreal-blueprints](../../.agents/skills/unreal-blueprints/SKILL.md) for visual scripting, [unreal-cpp-gameplay](../../.agents/skills/unreal-cpp-gameplay/SKILL.md) for native gameplay, [unreal-enhanced-input](../../.agents/skills/unreal-enhanced-input/SKILL.md) for bindings |
| Unreal AI, effects and delivery | [unreal-behavior-trees](../../.agents/skills/unreal-behavior-trees/SKILL.md) for NPC decisions, [unreal-niagara](../../.agents/skills/unreal-niagara/SKILL.md) for effects, [unreal-packaging](../../.agents/skills/unreal-packaging/SKILL.md) for cooking and shipping |
| Roblox development | [roblox-studio-workflow](../../.agents/skills/roblox-studio-workflow/SKILL.md) for Studio or Rojo setup, [roblox-luau](../../.agents/skills/roblox-luau/SKILL.md) for scripts, [roblox-characters](../../.agents/skills/roblox-characters/SKILL.md) for rigs and respawn, [roblox-ui](../../.agents/skills/roblox-ui/SKILL.md) for interfaces |
| Roblox simulation and data | [roblox-physics](../../.agents/skills/roblox-physics/SKILL.md) for assemblies and ownership, [roblox-networking](../../.agents/skills/roblox-networking/SKILL.md) for remotes and authority, [roblox-datastores](../../.agents/skills/roblox-datastores/SKILL.md) for saves, [roblox-simulator-economy](../../.agents/skills/roblox-simulator-economy/SKILL.md) for upgrades and pacing |
| three.js | [threejs-scene-setup](../../.agents/skills/threejs-scene-setup/SKILL.md) for rendering and cameras, [threejs-gltf-loading](../../.agents/skills/threejs-gltf-loading/SKILL.md) for models and animation, [threejs-materials-lighting](../../.agents/skills/threejs-materials-lighting/SKILL.md) for surfaces and lighting |
| Phaser and PixiJS | [phaser-core](../../.agents/skills/phaser-core/SKILL.md) for scenes and loading, [phaser-arcade-physics](../../.agents/skills/phaser-arcade-physics/SKILL.md) for collisions, [pixijs-rendering](../../.agents/skills/pixijs-rendering/SKILL.md) for PixiJS sprites and rendering |
| Rust and Go | [bevy-ecs](../../.agents/skills/bevy-ecs/SKILL.md) for Bevy components and schedules, [ebitengine-game](../../.agents/skills/ebitengine-game/SKILL.md) for Go game loops and packaging |
| Lua and Python | [defold-core](../../.agents/skills/defold-core/SKILL.md) for Defold collections and messaging, [love2d-core](../../.agents/skills/love2d-core/SKILL.md) for LÖVE callbacks, [pygame-core](../../.agents/skills/pygame-core/SKILL.md) for pygame-ce events and drawing |

When adding, renaming or removing a local skill, update its entry here and check the links against [the installed directories](../../.agents/skills/).
