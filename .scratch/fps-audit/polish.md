# Screen-by-screen polish review

[Report and priorities](spec.md) · [Earlier UI frames](../design-feel/spec.md)

These are proposed refinements informed by the linked screens and code. Acceptance targets are design goals. Test with first-time and returning players before changing the hierarchy.

## First visit

| Surface | Friction | Proposed detail |
|---|---|---|
| [Home](../design-feel/frames/home.png) | The default row and primary button both say Create lobby. The first activation can feel ignored. | Treat the left rail as navigation. Activate to enter the selected destination or make the preview and launch relationship unmistakable. |
| Home | Section 01 contains rows 01–03 alongside sections 02 and 03. These numbers look like hotkeys or a setup sequence. | Drop the decorative numbering where it conflicts with actual bindings. |
| Class preview | “Saved for Hacker” occupies permanent space and fires on Home refresh. | Keep selected state persistent. Confirm a changed default briefly. Keep failures visible until addressed. |
| [Rogue](frames/rogue.png) | A new player sees “Dash through enemies” without knowing what using smoke costs. | Try “Smoke spends all remaining charges. Dash first if you need to escape.” Pair it with a shared charge icon. |
| [Operator](frames/operator.png) | HP sacrifice reads as a trap to newcomers. | Show the benefit, downside and exit together. “Trade HP for close-range blue flame and control resistance. Vent to reload.” Put exact math one step deeper. |
| [Join](../design-feel/frames/error.png) | The inline format error is strong. Connection failures and waiting need equally clear recovery. | Keep paste, selected text and focus. Distinguish invalid code, unavailable host, full room and retry. |
| [Practice](../design-feel/frames/practice.png) | Fifteen setup and behavior options compete with the first launch. | Keep Start training and one useful preset visible. Put advanced population and target patterns behind Customize. Remember the last setup. |
| [School](../design-feel/frames/school.png) | The first drill is crouch, with 48 drills ahead. The speed unit wraps mid-unit. | Offer a 45–60 second optional first flight ending in a landing. Keep the full curriculum. Use nonbreaking units and show Continue at the last incomplete drill. |
| [Free World](../design-feel/frames/play.png) | Warm-up targets lead the eye forward. The next destination is behind the player. | Trigger a turn cue after the second target. Fade once the field enters view. Add a contrast backing clear of the radar. |

## Room and match

| Surface | Friction | Proposed detail |
|---|---|---|
| [Pursuit room](frames/chase.png) | “Playing” appears twice in a one-seat warm-up. “Launch game” implies a contest. | Use Start warm-up for one pilot. Show one open seat and Invite beside it. Explain the unarmed kit. |
| [Lobby](frames/uneven.png) | Pilot count combines people and bots. “Level” contains You. Ellipses hide bot editing. | Say “1 player · 3 bots”, put You beside the name, title the column Difficulty and expose a focused Edit bot tooltip. |
| Lobby | Rules and team population are far apart. | Pair the Start button with the actual win condition, life projection and unmet requirement. Show changed rules to guests before launch. |
| Lobby | Room changes can rebuild bot rows while someone is editing. | Restore focus by stable player identity and the same action. If a pilot leaves, pick the nearest valid row. Test this while a popup is open. |
| [Spawn](frames/spawn.png) | LTS is abbreviated. The clock immediately reads 10:00 and the view already marks opponents. | Before unlocking weapons show a short goal and countdown. Teach “Last team standing · shared lives” once. Keep movement-ready feedback distinct from loading. |
| Spawn | The center shows “3 enemies” as a flat tag, while their location and altitude matter. | Give the grouped marker direction or depth. Suppress it behind critical alerts. Split the group smoothly when silhouettes separate. |
| Lives | “1 team lives”, “reserved” and “available” require interpretation. | Use “1 life left” and “1 returning · 4 left in reserve”. Preserve the sum of active, returning and unused lives. |
| [CTF](frames/ctf.png) | Radar and flags convey positions. Both cards can read Flag stolen. | Add a local instruction, carrier identity and a distinct home shape. Keep it readable under smoke without revealing unauthorized enemy positions. |
| [Pause](frames/pause.png) | LOCAL / PAUSED is a useful status. Mode and map are legible. Teams / Tab hides personal comfort settings. | Keep the local versus live distinction. Open settings directly. Put rematch and rules under room control. Make the cost of ending a shared session clear. |
| [Rematch](frames/rematch.png) | The header says RESULT, a hint asks the player to pick a team, team buttons are disabled, and a match capacity reads like actual occupancy. | Change the hint to the next valid action. Hide unavailable setup actions. Keep personal settings separate from match authority. |
| [Death](frames/sniped_late.png) | Normal team colors, lime winner text and a large old combat legend remain after defeat. | Show the viewer's result first, then deciding event and next action. Keep team colors for identity and use words or icons for victory and defeat. |

## Details that need interaction testing

- **Focus and selection.** Orange on Home, cyan in the lobby and lime in Comfort serve competing roles. Use one high-contrast focus ring plus a shape change. Reserve filled class color for selection. Show hover, pressed, disabled and controller focus during a real transition.
- **Settings.** Replace forward-only sensitivity cycling with fine and coarse steps. Support direct entry and preview. Distinguish Display, Controls, Audio and Accessibility. Explain stored changes versus staged edits, especially when Escape is pressed. Preview screen changes with timed recovery. Keep callsign independent of graphics.
- **Combat text.** Check 16-character names, duplicate prefixes, three long remaps, overlapping damage popups, full roster and translated-length labels. Keep the identifying suffix when abbreviating. Test headshot, shield, burning, beacon scan and incoming missile together.
- **Comfort.** A pilot reducing sensory effects should understand any lost tactical information. Preview shake, brightness, outlines, text scale and reticle separately. Include muted play and color-independent markers. Test keyboard-only, pad-only and mixed input.
- **Motion.** Respond on the input frame. Try brief visual settling on selection and a quiet confirmation on accept. Never delay Back or aim while waiting for a tween. Disable decorative movement in reduced mode. Clear shake, zoom, hit markers and sound loops on retry.
- **Audio.** Listen to wind at cruising and dive speed with footsteps or movement cues, a missile, teammate voice, enemy fire and a nearby impact. Verify foreground threats survive without fatiguing peaks. The FX suite measures individual clips. It cannot answer the listening question.
- **Feedback after failure.** Test a depleted charge, obstructed lock, empty magazine, invalid grapple surface and failed ability during recovery. Use one short reason near the relevant control. Avoid red error spam while a button is held.
- **Return visit.** Compare time to movement on visit one and five. Look for repeated setup, stale class choices, stale role labels, missing device prompts and prompts for a tutorial already mastered.

## Product decisions

Preserve direct room-code access. A bot skirmish preset could remove the need to learn lobby setup just to start shooting. First try it as a shortcut into existing rules. Consider a separate scored respawn mode only if repeated play shows the need for rapid re-entry. Public queues, account progression, a store and ranked divisions remain outside this private-playtest review.

Measure whether a newcomer can launch a flight lesson, explain the cost of a Boost, change one preference, set up a fair bot match and start a second round without advice. Record uncertain pauses and wrong turns alongside completion. A fast success achieved by guessing at an unlabeled control is a usability finding.
