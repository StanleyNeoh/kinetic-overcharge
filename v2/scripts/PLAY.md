# Kinetic Overcharge V2

Extract the entire ZIP into a new folder. Keep the game files together.

- **Windows** — Run `KineticOverchargeV2.exe`.
- **Linux** — Run `./KineticOverchargeV2.x86_64` in the extracted folder.
- **macOS** — Extract with Finder and open `Kinetic Overcharge V2.app`. This playtest build uses ad hoc signing.

Choose **Practice → First flight** for a guided start, or **Explore → Choose arena** to fly solo. Press **Esc** to see controls, change settings or return home. In Explore, choose **Show a clue** to find a hidden detail.

Choose **Create lobby → Time trial** to race a course. In team modes you can add bots to play locally. Use **1** and **2** for class equipment and **3** for the grapple.

Press **C** during play, then **1–3** for team radio or **4–7** for match emotes. **Esc** cancels. In solo play you hear your own calls. Hold **V** to speak to your team or **B** for the match. Adjust music, ambience, effects, recorded lines and incoming voice chat separately under **Settings → Audio**.

The Mac app leaves the microphone off by default. You can still hear teammates and use radio and emotes. To speak in game, select **Settings → Audio → Microphone → Push to talk**. Restart the app after changing this setting.

For multiplayer, match the version and revision in `BUILD.txt` on every machine. Share room codes privately. Start a new room with fresh invites after updating. Direct hosts use UDP 39126 and local WebRTC signaling uses TCP 9081.

## Release notes · 2.1.2

- Bots can now use the maintenance incline to leave Overcharge’s wind tunnel, even while carrying the hammer.
- Bots are less likely to get stuck under ramps or pace back and forth around cover across the arenas.
- Rogue’s revolver deals 40 damage per shot or 30 during fan fire. Direct headshots triple those values to 120 and 90.
- The Ricochet Coin keeps your velocity at release. Shoot it to deal double damage (80 per single shot or 60 per fan round). Two hits take down a 100 HP pilot.
- On Windows, the game now uses the standard Godot executable to help with launch issues on PCs with Smart App Control enabled.
