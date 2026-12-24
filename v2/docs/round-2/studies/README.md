# Ink studies · Round 2

[Active art direction](../art-direction/README.md) · [Research workflow](../../../../docs/agents/research.md) · [Schemas](../../../../docs/agents/schemas/README.md)

Use this index for Ink gameplay tests, performance measurements, character studies, rendering comparisons and map explorations. Keep selected designs in [characters](../../../concepts/round-2/characters/README.md) or [maps](../../../concepts/round-2/maps/README.md) and link the evidence here.

| Topic | Question | Main evidence |
| --- | --- | --- |
| [Independent desktop builds](build-process/standalone.md) | Can each game build with the other version absent? | [Isolated exports](build-process/standalone.md#evidence) · [Ink build scripts](../../../scripts/) |
| [Multiplayer movement](multiplayer/README.md) | Can a host stall leave a guest stuck at spawn? | [WebRTC rooms](multiplayer/2026-12-21/rooms.txt) · [Simulated delays](multiplayer/2026-12-21/routes.txt) · [Schema](multiplayer/schema.md) |
| Smoke decoy | Does the decoy show the pilot’s name while the pilot stays hidden? | [Opponent’s view in Overcharge](multiplayer/2026-12-21/smoke-decoy.png) · [Visibility checks](../../../game/tests/practice.gd) |
| [First-person legs](first-person/leg-clearance.md) | Why did part of the suit appear overhead? | [Before](first-person/up-before.png) · [After](first-person/up-after.png) |
| [Windows performance](performance/README.md) | How much faster are arena changes, flight and 40-pilot training? | [Arena boundary comparison](performance/boundaries/README.md) · [Release measurements](performance/2026-12-21/) · [Data schema](performance/schema.md) |
| [Free World hitboxes](pilot-hitboxes/README.md) | Do shots line up with the three pilots’ faces? | [Spawn lineup](pilot-hitboxes/free-world.png) · [Operator headshots](pilot-hitboxes/Operator-hitbox.png) |
| [Arena plans](arena-plans/README.md) | Where do players meet and which flight lanes stay open? | [Ten playable maps](arena-plans/index.html) · [50 flight courses](arena-plans/index.html#flights) · [PDF](arena-plans/atlas.pdf) |
| [Arena graphics](arenas/README.md) | How do the selected streets and flight routes read at pilot height? | [Godot views and models](arenas/index.html) · [Controls and checks](arenas/README.md) |
| [Ink 02 team colours](ink-02/README.md#team-colours) | Can the same pilots wear red and blue while keeping their individual costume details? | [Front and rear](ink-02/teams.png) · [Wings](ink-02/team-flight.png) · [Six GLBs](../../../concepts/round-2/characters/README.md#team-uniforms) |
| [Ink equipment](equipment/README.md) | How do the weapons point forward in play and turn for inspection? | [Hand poses](../field-kit/gallery.html#hands) · [Models and rotations](../field-kit/gallery.html#equipment) · [Camera checks](equipment/cameras.png) |
| [Build process](build-process/README.md) | Which inputs, scripts and comparisons survive a clean checkout? | [Comparison gallery](build-process/index.html) · [Review script](build-process/compare.ps1) |
| [Ink 02 bodies](ink-02/README.md#body-proportions) | Can we distinguish the trio by build, height and stance? | [Field kit](../field-kit/index.html) · [Earlier builds](ink-02/body-before.png) · [Poses](ink-02/body-poses.png) · [Blender rigs](../../../concepts/round-2/characters/README.md) |
| [Ink 02 faces](ink-02/README.md#eyelids-and-the-base-of-the-skull) | Do the eyelids match the drawings and does Operator’s neck follow the head turn? | [Eyes](ink-02/eye-comparison.png) · [Bare neck](ink-02/operator-nape.png) · [Reference comparisons](../field-kit/gallery.html#models) |
| [Earlier Rogue Ink 01](rogue-ink-01/README.md) | Can painted detail bring the head and jacket closer to the concept? | [Matched Godot views](rogue-ink-01/compare.png) · [Turntable](../../../concepts/round-2/characters/rogue/ink-01/turn.webp) |
| [Archived Flight 01](../../round-1/studies/flight-01/README.md) | Do the three pilots retain their identities and joint motion after export? | [Blender lineup](../../../concepts/round-1/characters/trio/flight-01.png) · [Godot deployment](../../round-1/studies/flight-01/captures/deployed.png) |
| [First-person timing proposal](first-person/README.md) | Can held hand poses preserve responsive aiming? | [Current recovery pose](../../../../v1/docs/v1.0/field-kit/captures/coin-reload.png) · [Proposed timing](first-person/README.md#timing-proposal) |
| [Ink concepts and first-person tests](../art-direction/README.md) | How should the trio, weapons and arenas read in a 3D anime style? | [Godot toss preview](../../../concepts/round-1/characters/rogue/studio-02-toss.webp) · [Concept gallery](../field-kit/gallery.html) |
| [Early Start](../storyboard/README.md) | Can we follow Rogue from the trio into first person? | [Four keyframes](../../../concepts/round-2/storyboard/early-start-01.png) |
