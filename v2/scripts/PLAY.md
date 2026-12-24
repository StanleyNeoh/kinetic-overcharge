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

## Release notes · 2.1.4

- Rogue’s revolver deals 45 damage per shot or 35 during fan fire. Direct headshots triple those values to 135 and 105.
- All three Ricochet Coins now launch directly below the crosshair and follow the same arc. The hitbox matches the coin’s 12 cm radius. Wait 0.2 seconds for the marker before shooting it.
- Ricochets deal normal damage until the coin has spent two seconds in the air. A gold ring signals double damage (90 per single shot or 70 per fan round).
- Coins expire after three seconds or stop moving when they land. Shooting a coin resets the three-second timer and preserves its airtime. Successive shots kick it right, left, then up.
