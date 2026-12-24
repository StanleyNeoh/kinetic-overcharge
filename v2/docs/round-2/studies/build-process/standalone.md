# Independent desktop builds

24 December 2026 · [Development decision](../../../../../docs/agents/decisions/0010-v2-development.md) · [Ink build guide](../../../../game/README.md#desktop-builds-and-releases)

## Question

Can Ink build and run its packaged tests with the entire V1 folder absent? Can the archived game still build without V2?

## Evidence

Used two temporary roots on Windows x64 with cached Godot 4.8 Standard tools and templates. Each contained one game only. Excluded the project’s `.godot/` cache and used temporary profiles. To repeat the Ink check, copy `v2/game`, `v2/scripts`, `v2/tooling` and `v2/concepts/round-2` into a fresh root with the same folder layout. Run [setup](../../../../game/README.md#local-editor-setup) there, then run the commands below from that root.

| Host | Command | Result |
| --- | --- | --- |
| Windows PowerShell | `.\v2\scripts\powershell\release.ps1 all` | Windows and Linux ZIPs passed. Windows briefly locked the macOS ZIP while adding notices. |
| Windows PowerShell | `.\v2\scripts\powershell\release.ps1 macos` | Passed after adding a bounded retry for file locks in [package.ps1](../../../../scripts/powershell/package.ps1). |
| Ubuntu 24.04 under WSL | `bash v2/scripts/bash/build.sh linux` | Export, Linux headless launch and ZIP verification passed. |

The initial Windows import could not read the root certificate store in the sandbox. The same import passed with access to the store. The separate V1-only check used the archived Windows setup and release scripts.

## Findings

Ink v2.0.1 passed 4,307 integration checks and 330 pilot hit checks per export. The sound checks found 39 cues and 10 ambience loops. The macOS bundle check found both CPU architectures. The original game produced a v1.8.5 Windows release independently. All five archives contained game data, licences, build details and play instructions. Their SHA-256 checksums matched.

## Limits and next check

This run used cached tools. Fresh downloads and native macOS execution remain unverified. Check signing, launch and voice chat on a Mac before distributing a Mac build.
