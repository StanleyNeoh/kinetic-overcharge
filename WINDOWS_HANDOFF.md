# Windows friends build

**Send each friend the same complete Windows ZIP and its SHA-256 checksum privately.** Keep a copy of that ZIP for reproduction. Anyone hosting a Linux server needs the matching Linux archive. No editor, account or controller required.

## Verify and launch

1. Save `KineticOvercharge-windows.zip` to a fresh folder. Open PowerShell there and compare the following hash with the organiser's checksum for this exact archive.

   ```powershell
   (Get-FileHash .\KineticOvercharge-windows.zip -Algorithm SHA256).Hash
   ```

2. If it differs, stop and request a fresh copy. Otherwise use **Extract All** to a new folder. Keep the EXE, PCK, WebRTC DLL and notices together. Open `BUILD.txt` to compare revisions.
3. Run `KineticOvercharge.exe`. If Windows blocks startup, record the message and leave security settings unchanged. Select **Choose arena → Overcharge**, then **Time trial → Hub Circuit**. Select **Start trial** and check the flight brief before choosing **Enter arena**. On the runway, sprint with **W + Shift**, jump with **Space** and release both Shift and Space. Look slightly up, press **Q** to boost and tap **Shift** in the air to open your wings. Check **Esc → Controls** for saved bindings.
4. Open the included [player guide](PLAY.md). On different networks choose **Internet invites / WebRTC** at home, then use **Internet / Private invite → Create invite** and exchange one private invite and reply per guest. Allow 120 seconds per exchange. On the same network use **Host room** and **Join room**. For more than two pilots, host a team mode at home or open **Tab → Team sandbox** before pilot three joins.

Internet invitations contact Cloudflare STUN by default and reveal network addresses to the recipient. No relay is included. Direct connectivity depends on both networks. The group still needs to test live Internet play, full 4v4 matches and physical controllers.

## What to try

- **Arena selection** — Switch maps from home and check the preview, course list and saved selection after relaunch. Try Orbit with Standard and Low gravity. Check that both feel the same. Join a friend on another map and check that leaving restores your own choice.
- **Room rules** — Compare **Esc** on host and guest. Test free boosts, forced wings and both slot 3 restrictions in separate rooms.
- **Feedback** — Try Rogue slot 1 with **E** from rest and at speed. Compare trails and flashes with **Tab → Comfort → Less intel** and **Reduced flashes**. Check Wind and Cues separately.
- **Solo training** — Try both weapon abilities against the two passive targets. Change class through **Esc**, check the saved slot and tool, then resume. Repeat for each class, including Operator lightning. Verify eliminated targets return.
- **Bot match** — Check that a teammate and two opponents move and fight. Pause with **Esc**, resume and finish the match. Check **Rematch** resets the clock and shared respawns.
- **Time trial** — Look down while moving and check that your legs follow your stride. Listen for the explosion when you boost. Boost into a climb and keep steering up until you stall. Dive to recover speed and land without losing health. Compare held **Space** with a **Ctrl** slide at touchdown. Finish Hub Circuit, Underpass and Sky Dive. Check each personal best after relaunch. Confirm an assisted finish leaves the record unchanged. Restart with **Backspace**. Press **3**, jump and left-click the ground behind you. Compare the launch with and without **Ctrl** held at impact. Record your time, missed gates and any visual issues.
- **Two pilots** — In **Esc → Controls**, enable **Slot 3 / Grapple instead of launcher** and save. Press **3** and hold left-click to hook a moving pilot. Hold right-click to reel in. Check that both move together with a little give in the line. Open wings perpendicular to the line should resist more than folded or aligned wings. Release left-click to detach. Swap roles with **X**, disconnect and rejoin. For the unarmed trial, play free Pursuit and tag for 15 minutes. Record genuine Reversals and each player's independent answer to “Would you play another 15 minutes?” in `trial.md`.
- **Melee in teams** — With each tool in **3**, face an unprotected opponent within 2.5 m and tap **E**. Confirm the elimination on both screens. Repeat while reeling in and boosting.
- **Teams** — Use **Esc → Pilot class** in the sandbox and check for an immediate switch. Repeat during both modes and verify the new class appears at your next spawn or round. Press **E** with slot **1** selected, then repeat with **2** to compare abilities. Note unsafe spawns, hard-to-read cues, unexpected returns and any differences between screens. Record what happened when a guest rejoined.

## Report a problem privately

Send the organiser the revision, ZIP checksum, Windows version, CPU/GPU, resolution, connection type, player count, mode, elapsed time, last steps, expected result and actual result. Include whether the issue repeats. Leave skipped tests marked pending.

For a crash, include the failure time, last visible screen and any error code. If available, inspect the end of `%APPDATA%\Godot\app_userdata\Kinetic Overcharge\logs\godot.log` before relaunching. Share only reviewed excerpts. Remove names, user paths, addresses, room codes and exchange text. Keep raw logs, dumps and `pilots.cfg` private.

## Roll back together

Close all clients and stop the host. Extract the last known-good ZIP pair into fresh folders, verify the corresponding checksums and restart everyone on that revision. Never combine files across builds. Saved controls can carry over. Check bindings before flying.

The original and locally rebuilt `4a007db` archives have different hashes. See the [historical handoff](docs/history/WINDOWS_HANDOFF-4a007db.md) only for those unarmed ENet builds.
