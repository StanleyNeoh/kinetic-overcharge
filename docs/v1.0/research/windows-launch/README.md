# Windows launch and publisher verification

## Question

Which V1 packages could players launch, and what does the evidence establish about publisher trust?

## Evidence

### Verify Windows publisher trust on the affected PC

The player reported that 1.2.1 launched and 1.7.3 failed. The supplied Smart App Control alert and Code Integrity events identify `v1.7.2\KineticOvercharge.exe`. The displayed size and time match the stock package. The exact working 1.2.1 archive and a confirmed 1.7.3 event are unavailable.

Compare the SHA-256 and Authenticode status of the working and blocked executables from the affected PC. For a signed release, verify the publisher on both the EXE and WebRTC DLL, then test launch and a room connection with Smart App Control on.

#### Observations

- Re-exporting tag `v1.2.1` with Godot 4.8 produced the same unsigned EXE as the archived 1.7.2 stock build (SHA-256 `582330ed96d4981bc408e6db5cf2c46033c5e46c43254f229a6ab1ee1711f9eb`). The separate 1.1.3 ZIP contains a signed Godot editor. Its signature covers that executable.
- The default Windows export started changing the icon and version resources in 1.2.2. Restoring the stock EXE for 1.7.3 preserved all 13 other files and passed local headless launch checks. This does not establish publisher trust.
- The [local browser package](../../../../SETUP.md#browser-build-on-windows) opened from disk and started a Last Team Standing bot match in Chrome with page networking disabled. Remote play and native acceptance remain unverified.

### Default to a browser ZIP for local play and itch.io

Make the default Windows web build playable from disk and package `index.html` at the ZIP root for itch.io. Keep the separate asset export available.

#### Observations

With Godot 4.8, the default 1.7.4 build produced the local ZIP and checksum. The archive contained only `index.html` and `Godot-Licenses.txt`, both matching the unpacked preview. Running `-Hosted` produced the separate assets and preserved the local ZIP.

Chrome loaded the same page from disk with networking disabled and from a nested path in a cross-origin local iframe. Both tests reached a Last Team Standing bot match and showed movement and firing. Live itch.io hosting and online play remain untested.

## Findings

The browser ZIP worked offline in Chrome. A local headless launch establishes that the native build starts on the test machine. The affected PC may still block it.

## Limits and next check

Compare the original working and blocked files on the affected PC and collect the exact publisher events. Verify room connectivity separately.
