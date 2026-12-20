# Research and findings

Use `docs/<version>/research/<topic>/README.md` for a study. Pick the version of the game or design being evaluated. For comparisons, file under the version being evaluated and link to the baseline. Add a short entry to that version’s research index.

For early exploration, a dated note with a title and context in the topic folder is enough. Link it from the topic README. Use the following steps for a study or a series of comparable observations.

1. Start with a question. Select the [schema](schemas/README.md) that matches the work. Append a short follow-up to the same topic if the question has not changed.
2. Keep the summary readable. Link measurements, screenshots and supporting files beside it. Preserve raw formats. For repeated runs, use a dated subfolder or unique run name and record the build.
3. Separate measured behaviour, interpretation and outstanding checks. Mark unrecorded conditions as unknown. Keep failed runs. Remove credentials, addresses, identifying details and private session data before sharing.
4. Record a settled project choice in [decisions](decisions/README.md) and an explicit recurring owner preference in [preferences](preferences.md). Link to the evidence instead of copying it.

Examples include the [V1.0 class balance study](../v1.0/research/bot-play/README.md) and [private playtest](../v1.0/research/private-playtest/README.md).

## Research index schema

Each version keeps a single research index with one row per topic. Link to the report from the topic name. Put the most useful evidence first and keep later runs on the topic page.

| Topic | Question | Main evidence |
| --- | --- | --- |
| [Web performance](../v1.0/research/web-audit/README.md) | How did rendering changes affect browser timing? | [Samples](../v1.0/research/web-audit/browser.json) · [Data schema](../v1.0/research/web-audit/schema.md) |
