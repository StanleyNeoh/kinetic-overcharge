# 02 · Default to a browser ZIP for local play and itch.io

Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

Make the default Windows web build playable from disk and package `index.html` at the ZIP root for itch.io. Keep the separate asset export available.

## Comments

With Godot 4.8, the default 1.7.4 build produced the local ZIP and checksum. The archive contained only `index.html` and `Godot-Licenses.txt`, both matching the unpacked preview. Running `-Hosted` produced the separate assets and preserved the local ZIP.

Chrome loaded the same page from disk with networking disabled and from a nested path in a cross-origin local iframe. Both tests reached a Last Team Standing bot match and showed movement and firing. Live itch.io hosting and online play remain untested.
