# Kinetic Overcharge V2

Extract the entire ZIP into a new folder. Keep the game files together.

- **Windows** — Run `KineticOverchargeV2.exe`.
- **Linux** — Run `./KineticOverchargeV2.x86_64` in the extracted folder.
- **macOS** — Extract with Finder and open `Kinetic Overcharge V2.app`. This playtest build uses ad hoc signing.

Choose **Practice → First flight** for a guided start, or **Explore → Choose arena** to fly solo. Press **Esc** to see controls, change settings or return home. In Explore, choose **Show a clue** to find a hidden detail.

Choose **Create lobby → Time trial** to race a course. In team modes you can add bots to play locally. Use **1** and **2** for class equipment. Every pilot can use Wings and Grapple together. Hold **Space** to glide, press **3** to draw Grapple, hold **left click** to hook and hold **right click** to reel. The forecast shows your swing if you stop reeling now. Release **left click** to detach and keep gliding.

Press **C** during play, then **1–3** for team radio or **4–7** for match emotes. **Esc** cancels. In solo play you hear your own calls. Hold **V** to speak to your team or **B** for the match. Adjust music, ambience, effects, recorded lines and incoming voice chat separately under **Settings → Audio**.

The Mac app leaves the microphone off by default. You can still hear teammates and use radio and emotes. To speak in game, select **Settings → Audio → Microphone → Push to talk**. Restart the app after changing this setting.

For multiple displays or Discord calls on Mac, start in a window on the display you want. Press **F11** or choose **Settings → Graphics → Display → Borderless fullscreen**. With multiple displays, the game fills the available desktop and stays visible when you use the other display. The menu bar and Dock may remain visible. Press **F11** again to restore the window. The green window button uses native macOS full screen.

For multiplayer, match the version and revision in `BUILD.txt` on every machine. Share room codes privately. Start a new room with fresh invites after updating. Direct hosts use UDP 39126 and local WebRTC signaling uses TCP 9081.

## Release notes · 2.2.3

- The Grapple forecast now shows where your swing will go if you stop reeling. Use it to line up your next gate or landing.

- Open **Character select** in the lobby, Practice or the **Esc** menu. Each pilot has two primary and two secondary weapons. Changes apply immediately in Free World and other practice modes. In competitive matches, they apply on your next spawn, round or rematch.
- **Iris Vale · Hacker** can mark a bracketed target for 20 seconds. Mark another after 8 seconds. Each marked death halves the remaining cooldown. Mirage deploys a moving double with your callsign every 22 seconds.
- **Bram Ward · Operator** can fire all five **Demolisher** grenades as quickly as you click. An empty drum reloads in 1.9 seconds. Tap **E** to launch a Proximity Mine. Five lights on the launcher show how many are out. A sixth detonates the oldest. Hold **E** for 0.4 seconds to detonate all. Shoot enemy mines to disarm them. His Autocannon deploys one 250 HP dome. After 10 seconds, press **E** to recall it for repairs at 12.5 HP per second. A destroyed dome takes 30 seconds to rebuild.
- **Ren Calder · Rogue** strikes for 55 with the **katana** or 110 after charging for half a second. Hold left-click with **Twin Fang** to alternate faster 45-damage strikes. Press **E** for Dash slash or Vaulting Cut. Each holds three charges. One returns every three seconds for Dash slash or two seconds for Vaulting Cut. Hold left or right to steer the vault.
- **Hold right-click to guard** with either blade. The katana reflects frontal shots and Twin Fang catches them. The meter lasts one second. Keep guarding to halve frontal damage, or release to refill. You can raise guard again immediately. After a catch, gold blades raise the next vault’s damage from 60 to 105. Try **Practice → School → Interception**.
- **Frontier** fires once on left-click. Hold right-click and release to fan. Press **E** to toss a coin. The blue ring appears after 0.2 seconds and stays on during flight. Each hit refunds a round. A single redirect deals 90 damage and kicks the coin. Keep tracking the ring through a fan. Each redirect deals 35 and leaves the coin on course. Direct fan headshots deal 105.
- **Flashpoint** uses **E** for Flash Pulse and **right-click** for Afterimage. Flash Pulse blinds facing enemies within 15 m. Afterimage lets you dash up to 9 m in 0.15 seconds once per second. Dash within one second of a pulse to leave an image for flashed enemies.
- Try the new weapons in **Practice → School**. Each drill lends you the gear it needs and keeps your saved loadout.
- Everyone in a multiplayer room needs the new build.
