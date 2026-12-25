# Kinetic Overcharge V2

Extract the entire ZIP into a new folder. Keep the game files together.

- **Windows** — Run `KineticOverchargeV2.exe`.
- **Linux** — Run `./KineticOverchargeV2.x86_64` in the extracted folder.
- **macOS** — Extract with Finder and open `Kinetic Overcharge V2.app`. This playtest build uses ad hoc signing.

Choose **Practice → First flight** for a guided start, or **Explore → Choose arena** to fly solo. Press **Esc** to see controls, change settings or return home. In Explore, choose **Show a clue** to find a hidden detail.

Choose **Create lobby → Time trial** to race a course. In team modes you can add bots to play locally. Use **1** and **2** for class equipment and choose Wings or Grapple in the mobility slot. Hold Jump to fly with Wings. Draw Grapple with **3**.

Press **C** during play, then **1–3** for team radio or **4–7** for match emotes. **Esc** cancels. In solo play you hear your own calls. Hold **V** to speak to your team or **B** for the match. Adjust music, ambience, effects, recorded lines and incoming voice chat separately under **Settings → Audio**.

The Mac app leaves the microphone off by default. You can still hear teammates and use radio and emotes. To speak in game, select **Settings → Audio → Microphone → Push to talk**. Restart the app after changing this setting.

If Discord loses your voice on Mac, leave native full screen using the green window button. From a window, press **F11** or choose **Settings → Graphics → Display → Borderless fullscreen** to fill the screen while staying in windowed mode.

For multiplayer, match the version and revision in `BUILD.txt` on every machine. Share room codes privately. Start a new room with fresh invites after updating. Direct hosts use UDP 39126 and local WebRTC signaling uses TCP 9081.

## Release notes · 2.2.1

- Open **Character select** in the lobby, Practice or the **Esc** menu. Each pilot has two primary and two secondary weapons. Changes apply immediately in Free World and other practice modes. In competitive matches, they apply on your next spawn, round or rematch.
- **Iris Vale · Hacker** can mark a bracketed target for the team. A kill during the mark halves the remaining cooldown. Mirage deploys a moving double with your callsign every 22 seconds.
- **Bram Ward · Operator** can load a Web Grenade with **E**, fire, then press **E** to burst it in flight. His Autocannon deploys one 250 HP dome. After 10 seconds, press **E** to recall it for repairs at 12.5 HP per second. A destroyed dome takes 30 seconds to rebuild.
- **Ren Calder · Rogue** can reflect, guard and Dash slash with the katana. Equip **Plasma Whip** in slot 1 to keep your choice of Wings or Grapple. Hold **left click** to lash and release to detach, or tap **E** to grab a bracketed enemy. Grab recharges in 3 seconds. Tap **E** again anytime to release. Hold **right click** to reel. With the lash in, tap **right click** to sweep. Listen for the crack as the sweep lands and a rising hum as the line reels in. Try **Practice → School → Interception**.
- **Frontier** fires once on left-click. Hold right-click and release to fan. Press **E** to toss a coin. Shoot it when the gold ring appears for a guaranteed ricochet crit and a round back.
- **Flashpoint** uses **E** for Flash Pulse and **right-click** for Afterimage. Flash Pulse blinds facing enemies within 15 m. Afterimage lets you dash up to 9 m in 0.15 seconds once per second. Dash within one second of a pulse to leave an image for flashed enemies.
- Try the new weapons in **Practice → School**. Each drill lends you the gear it needs and keeps your saved loadout.
- Everyone in a multiplayer room needs the new build.
