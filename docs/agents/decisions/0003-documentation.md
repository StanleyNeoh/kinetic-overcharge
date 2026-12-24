# DR 0003 · Organize research by version

**Scope and standing** — Repository workflow · Accepted by the owner

## Context

The previous local ticket and triage process did not fit the project. Measurements, worksheets and packaging dependencies had accumulated alongside tracker metadata.

## Decision

Keep shared instructions, schemas, preferences and general decision records under `docs/agents/`. Store research by version and topic. Keep human checks alongside their evidence without a separate issue queue.

## Consequences and evidence

The [research guide](../research.md) defines the workflow. Both V1 package scripts source the [V1.0 trial sheet](../../../v1/docs/v1.0/research/private-playtest/trial.md). Update those scripts if that sheet moves.
