"""Check literal dependencies in one or both game trees. No editor or Git required."""
import argparse
from pathlib import Path
import re
import sys

SOURCE = {
    ".gd", ".gdshader", ".gdshaderinc", ".gdextension", ".tscn", ".tres",
    ".godot", ".cfg", ".import", ".py", ".sh", ".ps1", ".cmd", ".bat",
    ".js", ".cjs", ".css", ".html", ".json",
}


def check(folder):
    version = folder.name.lower()
    if version not in ("v1", "v2") or not (folder / "game/project.godot").is_file():
        raise ValueError(f"Expected a v1 or v2 tree with game/project.godot at {folder}")
    other = "v2" if version == "v1" else "v1"
    dependency = re.compile(rf"(?<![\w.-]){other}[/\\]", re.I)
    count = 0
    problems = []
    for path in folder.rglob("*"):
        if ".godot" in path.parts or "__pycache__" in path.parts:
            continue
        if not path.resolve().is_relative_to(folder):
            problems.append(f"{path} links outside {version}")
            continue
        if path.suffix.lower() not in SOURCE or not path.is_file():
            continue
        count += 1
        for number, line in enumerate(path.read_text(encoding="utf-8-sig").splitlines(), 1):
            if dependency.search(line):
                problems.append(f"{path}:{number} references {other}")
    print(f"{version}: checked {count} source and configuration files")
    return problems


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("folders", nargs="*", type=Path, default=[Path(__file__).resolve().parents[1]])
    args = parser.parse_args()
    findings = []
    for folder in args.folders:
        try:
            findings.extend(check(folder.resolve()))
        except (ValueError, OSError) as exc:
            parser.error(str(exc))
    for problem in findings:
        print(problem, file=sys.stderr)
    return int(bool(findings))


if __name__ == "__main__":
    sys.exit(main())
