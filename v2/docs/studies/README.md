# V2 verification guides

[V2 documentation](../README.md) · [Run the game tests](../../game/README.md#verify)

| Topic | Question | Main evidence |
| --- | --- | --- |
| [Standalone operation](standalone/README.md) | Can each game run and build alone? | [Isolation check](../../tooling/check_isolation.py) · [Export scripts](../../scripts/) |
| [Multiplayer](multiplayer/README.md) | Can guests move and recover from a host stall? | [Room fixture](../../game/tests/link_latency.gd) · [Log fields](multiplayer/schema.md) |
| [Performance](performance/README.md) | How long do arena entry, frame intervals and [weapon updates](performance/weapons.md) take? | [Windows arenas](../../tooling/benchmark-windows.ps1) · [Linux combat](../../tooling/benchmark-weapons.sh) · [Log fields](performance/schema.md) |
| [Playable arenas](arena-plans/README.md) | Where are the routes, collision checks and hidden rooms? | [Atlas](arena-plans/index.html) · [Survey format](arena-plans/schema.md) |
| [Bot tactics](bot-tactics/README.md) | How do positioning, flight and teamwork change with the same aim skill? | [Controller](../bot-tactics.md) · [Tactical states](bot-tactics/playbooks.md) · [Coordination checks](bot-tactics/README.md#team-coordination) · [Hill example](bot-tactics/hill.html) |
| [Pilot hitboxes](pilot-hitboxes/README.md) | Do shots align with faces in Free World? | [Lineup](../field-kit/pilots.html#trio/hitbox) · [Model test](../../game/tests/pilot_hits.gd) |
| [Pilot rigs](pilots/README.md) | How do we reproduce team uniforms, facial detail and poses? | [Models](../../concepts/round-2/characters/README.md) · [Team views](../field-kit/pilots.html#trio/teams) |
| [Equipment](equipment/README.md) | Do the grips and sights line up? | [Rotations](../field-kit/gallery.html#equipment) · [Camera checks](equipment/cameras.png) |
