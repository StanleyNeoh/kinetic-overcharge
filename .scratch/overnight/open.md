# Active tickets

- [45 · Run the final private playtest](../private-playtest/issues/45-final-playtest.md) · Owner · ready-for-human

[Audit the tracker](audit.ps1) after changing resolutions.

## Historical evidence

Commit `ae205ab` contains the closed tickets, including the checks transferred to #45. To read an earlier ticket, list the paths and then use the exact path with `git show`.

```powershell
git ls-tree -r --name-only ae205ab -- .scratch | Select-String "/issues/"
git show ae205ab:.scratch/fps-audit/issues/02-spawn.md
```
