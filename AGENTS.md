# Repository instructions

**Default to [V2](v2/game/README.md) for all new work.** Use [v2/game](v2/game/) for gameplay and bots, [v2/game/tests](v2/game/tests/) for tests, [v2/scripts](v2/scripts/) for builds and [v2/tooling](v2/tooling/) for supporting tools. Keep [art and generators](v2/concepts/README.md) under `v2/concepts/`.

[V1](v1/docs/README.md) is archived. Leave it unchanged unless the user explicitly requests V1 work. Keep both projects independently runnable. Use V2’s own setup and build scripts. See [DR 0010](docs/agents/decisions/0010-v2-development.md).

Run commands from the repository root. Use the [agent guide](docs/agents/README.md) for procedures and the [master field kit](docs/index.html) to compare versions.

## Game development

Consult the [skill index](docs/agents/skill-index.md) and read the linked `SKILL.md` that best matches the task. Add other skills only as needed. For editor setup and headless checks, follow the [Linux x86-64](docs/agents/godot-linux.md) or [Windows x64](docs/agents/godot-windows.md) guide.

## Research and findings

Keep current V2 guides directly in [v2/docs](v2/docs/README.md). Update them in place. Keep current verification methods and necessary evidence in `v2/docs/studies/<topic>/`. Check the [studies index](v2/docs/studies/README.md) before repeating a study. Use the [research guide and schemas](docs/agents/research.md) and choose a [documentation format](docs/README.md#choose-a-format). Link recurring data to its local schema and update the schema when fields change.

## Shared context

Use [GLOSSARY.md](docs/GLOSSARY.md) for project language. Check [decisions](docs/agents/decisions/README.md) and [owner preferences](docs/agents/preferences.md) relevant to the task. Record agreed choices separately from proposals. Follow [domain conventions](docs/agents/domain.md).
