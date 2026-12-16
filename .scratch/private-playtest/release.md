# Private friends build · 17 December 2026

**Prepared for private testing. Acceptance remains open.** The owner controls distribution. Share the complete ZIP and matching checksum privately with invited testers. Keep the original pair for reproduction.

## Build identity

Use [protocol `ko-12`](../../game/main.gd#L7) and the same revision on every peer. The previous `ko-11` build is incompatible.

Both archives in `build/friends/` identify Godot 4.8.stable x86-64 and revision `c7a053ad9b7d6514055db058554c9443bc9f2329` in `BUILD.txt`.

| Archive | Bytes | SHA-256 |
| --- | ---: | --- |
| `KineticOvercharge-windows.zip` | 42,188,548 | `d994e71486a5fcf6a4239c21d428e9016efb9305e47ac0bc26dac19e0cf0e3bb` |
| `KineticOvercharge-linux.zip` | 35,181,122 | `3e0b8406b93b2de5a8949ba0c275c9ea57dbb0aba65e6b005e5f17bea3184b12` |

Both SHA-256 hashes match their sidecars. Both ZIPs passed CRC checks with 14 files each. The common PCK has SHA-256 `b8980368d3c0601e1c915ec290e72df2ded82de6b7ff36cf1f0e837ecd59b1b5`. The Linux executable retains execute permission. The packaged player guide and trial sheet link to each other correctly.

The game generates arena geometry, suits, audio and effects in code. The [preview renderer](../../game/tests/render_gallery.gd) captures the arena images. Both archives include Godot notices, the platform library matching the [WebRTC 1.2.2 digest](../../game/addons/webrtc_native/README.md) and seven matching licence files.

## Local results

The full Windows headless regression run used `e1b4c5b`. The rendered gallery and audio checks ran on `0a97b07`. On `c7a053a`, the arena, modifier, effects, guest synchronisation, team rules and practice suites passed again, along with both gallery checks and all four eight-pilot configurations.

- **Extracted packages** — Windows and Linux each completed 300 headless frames. Windows completed 300 rendered frames on startup and another 300 in Neon District. Both platform PCKs passed checks for all ten previews, all ten arenas and command-line selection of Neon District. Windows WebRTC and the dedicated Linux server passed loopback tests. Both Linux guests reported zero corrections through tick 240.
- **Flight effects** — Duplicate and out-of-order snapshots produced exactly two lightning bursts for two detonations. A synthetic eight-pilot snapshot with full effect queues compressed to 1,519 bytes.

- **Arenas and records** — The [nine new routes](../../game/tests/worlds.gd) and [three Overcharge courses](../../game/tests/trials.gd) covered 101 gates across ten arenas. Automated runs checked restarts, launch channels and saved records. An assisted 12.33 s Underpass run left the clean 21.42 s best intact.
- **Room rules** — [Modifier checks](../../game/tests/modifiers.gd) covered all six settings, including half gravity on Orbit without stacking. A [loopback guest](../../game/tests/world_network.gd) loaded the host’s Avalanche map and Low gravity rule, used Rogue Redirect and recovered its original Velocity map and Launcher only setting on exit.
- **Gallery and audio** — Gallery navigation passed at 1280×720 and 1280×800. The [rendered 720p check](../../game/tests/gallery.gd) switched between ten distinct looping soundscapes. Each stayed muted in the brief, played after entry and muted again with Wind at zero.
- **Windows regression tests** — The [base suite](../../game/tests/run.gd) passed 72 checks, [team rules](../../game/tests/team_rules.gd) passed 117 and [practice](../../game/tests/practice.gd) passed 21. Both movement presets, boost, hopping, arena, loss, tools, pilot replication, menus, controls, feedback and [flight effects](../../game/tests/flight_fx.gd) passed.
- **Source networking** — Direct and dedicated ENet recovery, WebRTC sessions and private invitations passed on loopback. Eight-pilot sessions passed on ENet and WebRTC with playing and dedicated hosts. On `e1b4c5b` the WebRTC host and invitation logs recorded SCTP stream reset warnings after reporting success.

## What to try

- **Choose arena** — Try [Time trial](../../PLAY.md#time-trial) on Orbit, then change to Reactor. Compare gravity and the turning space in the containment shaft. Check your course records after relaunch.
- **Private rooms** — Pick a [modifier](../../PLAY.md#private-room-modifiers) before hosting. Compare the arena and rule under **Esc** on both machines. After disconnecting, check that the guest’s original map returns.
- **Flight feedback** — In Solo training, try Rogue **1** then **E** from a standstill and at speed. Compare trails and flashes with **Tab → Comfort → Less intel** and **Reduced flashes**. Adjust **Wind** for ambience and flight noise and **Cues** for boosts and hits.

## Remaining checks

| Ticket | Evidence still needed |
| --- | --- |
| [07](issues/07-fly-the-course-with-a-controller.md) | Physical controller navigation and flight remain on hold. Plan for keyboard and mouse. |
| [10](issues/10-join-a-private-session-across-networks.md) | Two Windows clients on separate networks must join a reachable host, move, swap and reconnect. No WAN test was run. |
| [14](issues/14-prove-unarmed-pursuit-with-friends.md) | Record a 15-minute human chase, two genuine Reversals each and both independent decisions about another run in the [trial sheet](trial.md). |
| [31](issues/31-exercise-all-six-equipment-roles-online.md) | Compare all six roles on foot and in flight under delay, including both healing settings and disagreements between players. |
| [42](issues/42-validate-an-experienced-4v4-session.md) | Experienced players must complete both 4v4 modes and report spawn safety, routes, comfort, performance and network behaviour. |
| [44](issues/44-prepare-a-private-release-candidate.md) | Verify incompatible-version rejection and reconnect with the packaged Linux server and Windows clients, review redacted field diagnostics and assess the open trials before acceptance. |

Direct WebRTC invites use Cloudflare STUN by default. Some networks may prevent a direct connection. There is no built-in relay. Use a trusted LAN or a reachable dedicated server if needed. Keep invites, replies and codes private.

Follow the [Windows handoff](../../WINDOWS_HANDOFF.md#report-a-problem-privately) for redaction and crash reporting. Keep raw logs and dumps private. To [roll back](../../WINDOWS_HANDOFF.md#roll-back-together), stop every client and host, verify the previous pair's checksums and extract to fresh folders. Restart everyone on the same revision. The earlier `c488ce2` pair is in `build/archive-c488ce2/` with both original checksums verified. Its local results are preserved in commit `05e6321`.
