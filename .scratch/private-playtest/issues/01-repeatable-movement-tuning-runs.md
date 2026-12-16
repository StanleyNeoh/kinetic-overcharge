# 01: Repeatable movement tuning runs

**What to build:** As a pilot, I want to replay a fixed route under named tuning settings, so that I can compare movement changes fairly.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

**Resolution:** Closed after verification on `4a007db`.

**Parent:** [Private playtest spec](../spec.md) · Story 1

## Acceptance criteria

- [x] Run the same input sequence twice from the same spawn and report travel time, speed and endpoint within a declared tolerance.
- [x] Keep the current baseline selectable. Record build and settings with results and check existing movement tests stay green.
- [x] Show the chosen settings in practice and prevent guests from diverging from host settings.

## Comments

- Build `3bedf66`, Godot 4.8 Linux headless, `scripts/test.sh`. All 23 existing movement checks passed. The fixed route in [PLAY.md](../../../PLAY.md) returned identical results twice per preset, within 1 tick, 0.01 m/s and 0.01 m.
- Baseline (16 m/s rear blast) reached the finish in 1.00 s at 26.2394 m/s at (0, 15.02711, 76.65163). Quick (18 m/s) took 0.95 s at 28.2443 m/s at (0, 14.99534, 76.77374).
- The initial quick run reproduced baseline speed before tuning was wired up. The initial loopback test caught the guest retaining baseline. After the host supplied its preset, the guest used quick and both peers saw motion and one catch over 100 frames. Practice displays the active preset and strength. HUD layout was not visually inspected.
