# Local Markdown issue tracker

Use one directory per feature under `.scratch/<feature-slug>/`.

- Store the spec in `spec.md`.
- Give each ticket its own `issues/NN-<slug>.md` file, starting at `01`.
- Put `Status:` near the top using one of the [five triage labels](triage-labels.md).
- Track ownership in `Claimed by:` and closure in `Resolution:`. Keep the triage label when closing a ticket. Keep the [active list](../../.scratch/README.md) in sync and run [audit.ps1](../../.scratch/private-playtest/audit.ps1) to verify it.
- Append discussion under `## Comments`.

To publish, create the appropriate file and any missing directories.
To fetch a ticket, use its path or number within the feature.

## Wayfinding

For `/wayfinder`, use `.scratch/<effort>/map.md` with sections for
Notes, Decisions-so-far, and Fog. Use the same numbered issue paths.

- Put the question in the ticket body. Set `Type:` to `research`,
  `prototype`, `grilling`, or `task`.
- List dependencies as `Blocked by: 01, 02`. All must be resolved
  before work begins.
- Pick the lowest-numbered open, unblocked, unclaimed ticket marked `ready-for-agent`.
  Save `Claimed by: <agent>` before starting.
- Append the result under `## Answer`, record `Resolution: Closed` with the evidence, and
  add a summary and link to Decisions-so-far in `map.md`.
