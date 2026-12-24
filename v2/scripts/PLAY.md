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

## Release notes · 2.1.1

- Players and spectators can see who killed whom and which weapon they used. The upper-right death feed shows up to four entries for five seconds each.
- Rogue’s HUD shows the time until the next Dash slash charge. The katana can reflect shots for one second after you start guarding.
- Ricochet Coins can target enemies within 28 m. A ricochet can deal 100 damage on a critical hit, even during Fan fire.
- The minigun keeps spinning when a guest’s inputs arrive in batches.
- Bots can now find their way around Overcharge’s launch deck supports when they lose sight of an opponent in Last Team Standing or Elimination.
- On macOS, microphone access is now opt-in. You can still hear teammates with the microphone off.
- If a multiplayer connection fails, the game log now shows which step failed and why.
