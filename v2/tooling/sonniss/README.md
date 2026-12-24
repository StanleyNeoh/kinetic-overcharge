# Reviewing Sonniss GDC 2026 Part 9

Run the [builder](build.ps1) from the repository root in PowerShell. Supply the extracted bundle on first use or when the WAVs move.

```powershell
.\v2\tooling\sonniss\build.ps1 -Library 'D:\_x' -RenderAlternatives
```

After editing the HTML, CSS or JavaScript, run `.\v2\tooling\sonniss\build.ps1` without arguments to reuse the local catalog. Open `v2/concepts/round-2/audio/private/listen.html` in the same browser and profile to resume. The player reads the original WAVs in place. When switching to a new page location, export any browser-only edits from the old page and import them on the new one.

The [alternative edits](../../concepts/round-2/tools/audio/alternatives.ps1) use only recordings from this bundle. The switch `-RenderAlternatives` renders mono previews at 48 kHz into `previews/` beside the page and rebuilds it. Without the switch, the builder reuses previews if present. Use a fresh PowerShell session after editing the [renderer](../../concepts/round-2/tools/audio/SonnissPreview.cs).

In **Alternatives**, select **Unreviewed** to see outstanding proposals. Switch between **Play proposal** and **Play original**. Decisions and comments always apply to the proposal. Timestamps are available during proposal playback. Expand the sources to hear each unedited recording. The progress bar tracks the edits on this tab and the original 44 shortlisted clips elsewhere. The overall count includes all reviews.

Click a title to review it silently or the play icon to listen. Choices are optional. Click the selected choice again to remove it. A use or comment on its own counts as a review. A star on its own is a bookmark.

**Export feedback** downloads [sonniss-feedback.json](schema.md). Export again after changes. The browser draft stays local. **Import feedback** can restore a saved file on another browser or after a cleanup. It prompts before replacing an existing draft.

After [building the game audio](../../concepts/README.md#game-audio), **Game mix** contains the ten arena previews, music, new effects and any supplied Godot capture. The Reactor capture plays walking, repeated boosts, gliding, grappling and weapon fire in sequence. Each 17-second arena preview begins with the background alone. The nearby sound fades in from four to seven seconds. The music preview plays the full loop separately. Keep `game/` beside the page when resuming reviews or importing feedback on these mixes.

The builder embeds the optional `reviewed.json` snapshot beside the local page. Keep this page private. A new browser starts with its reviews. An existing draft receives missing reviews and empty use suggestions for matching decisions once per snapshot timestamp. Clearing or editing those entries still works after a refresh.
