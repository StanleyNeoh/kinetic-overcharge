# Sonniss feedback format

The [review page](README.md) exports one UTF-8 JSON object per review snapshot. Each export is a complete snapshot. Do not append older snapshots since that would restore removed choices.

| Property | Meaning |
| --- | --- |
| `version` | Integer `1` |
| `collection` | String `Sonniss GDC 2026 Part 9` |
| `exportedAt` | UTC ISO 8601 timestamp of the export |
| `general` | String containing notes about the whole collection |
| `clips` | Array of reviewed or starred clips, each included once |

| Clip property | Meaning |
| --- | --- |
| `source` | Unique path relative to the extracted collection for originals, or `previews/<id>.wav` and `game/<id>.wav` relative to the player for proposals and game mixes |
| `replaces` | Optional original recording path for the proposal's comparison button |
| `sources` | Optional array of original recording paths used in a proposal |
| `proposedUse`, `section` | Original suggestion and group strings, empty for clips outside the shortlist |
| `starred` | Boolean bookmark independent of approval |
| `decision` | `Keep`, `Edit`, `Repurpose`, `Reject`, `Unsure` or an empty string |
| `use` | Reviewer’s suggested placement as free text |
| `comments` | Reviewer’s notes, optionally including playback positions in `[minutes:ss.hh]` with hundredths of a second |

Missing clips have no feedback or star. Empty strings indicate no entry. Use `source` to identify a recording even when the proposed use changes.

The Alternatives tab adds the two optional fields to version 1. A review of a proposal is independent of any review for its original or source layers. Rebuild with `-RenderAlternatives` before importing reviews that include previews.
