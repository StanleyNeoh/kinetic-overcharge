# Rendered session reports six objects alive at exit

Status: needs-triage

Claimed by: Codex

Resolution: Closed

Priority: Investigate

## Observation

The capture script exited directly from the trial after changing scenes several times. Godot reported six ObjectDB instances at shutdown. This is distinct from the network warnings.

[Screen reference](../evidence/trial.png)

## Suggested check

Compare a normal Quit with the scripted exit using verbose logging. Let outstanding audio and queued frees finish first. A persistent memory leak has not been established.

## Comments

17 December 2026, ko-23. The capture script frees the scene and gives audio half a second to retire. The verbose render completed without leaked objects.
