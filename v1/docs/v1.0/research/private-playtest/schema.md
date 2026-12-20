# Private playtest records

[Overview](README.md) · [Shared playtest schema](../../../../../docs/agents/schemas/playtest.md)

| Record | One per | Required information |
| --- | --- | --- |
| [Build](release.md) | Release or rollback | Date, version, revision or tag, protocol, engine, target platform, archive name, checksum, local results and outstanding checks |
| [Trial](trial.md) | Pair of pilots and build | UTC, matching builds, devices, connection outcome, roles, catches, reversals, observations and retest |
| [Field checks](field-checks.md) | Session and scenario | Build, device and network conditions, expected result, actual result, feedback, evidence and remaining work |
| [Checklist](checklist.md) | Verification pass | Scope, linked evidence, completed criteria and pending checks |

Use the worksheets for detailed fields. Mark unavailable results as unknown or pending. Distinguish automated checks from remote human observations. Use pilot letters and omit private connection details.
