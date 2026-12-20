"""Bounded offline battles. Repeat the same arguments and run name to resume."""
import argparse
from collections import Counter
import hashlib
import itertools
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile
import time

ROOT = Path(__file__).resolve().parents[3]
SCRIPT = Path(__file__).with_suffix(".gd").resolve()
ENGINE = ROOT / ".tools/linux/godot/4.8/godot"
ROLES = ["Hacker", "Operator", "Rogue"]
PAIRS = [":".join(p) for p in itertools.combinations_with_replacement(ROLES, 2)]


def arguments():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run", required=True, help="directory name under build/overnight/campaign")
    parser.add_argument("--pairs", nargs="+", choices=["all", *PAIRS], default=["Hacker:Rogue"])
    parser.add_argument("--seeds", nargs="+", type=int, default=[1])
    parser.add_argument("--maps", nargs="+", type=int, choices=range(10), default=[0])
    parser.add_argument("--levels", nargs="+", type=int, choices=range(3), default=[1])
    parser.add_argument("--hp", nargs="+", type=int, choices=[84, 100], default=[100])
    parser.add_argument("--sizes", nargs="+", type=int, choices=[1, 2, 4], default=[1])
    parser.add_argument("--modes", nargs="+", choices=["lts", "elimination", "ctf"], default=["lts"])
    parser.add_argument("--controls", nargs="+", choices=["base", "order", "ids", "slots"], default=["base"])
    parser.add_argument("--lanes", nargs="+", choices=["base", "short"], default=["base"])
    parser.add_argument("--no-abilities", dest="abilities", action="store_false")
    parser.add_argument("--duration", type=int, default=180, help="game clock in seconds")
    parser.add_argument("--ticks", type=int, default=1800, help="harness ceiling per game")
    parser.add_argument("--respawns", type=int, default=0)
    parser.add_argument("--seconds", type=int, default=600, help="wall budget for all remaining work")
    parser.add_argument("--limit-legs", type=int, help="stop after this many new games, including half pairs")
    parser.add_argument("--verify", type=int, help="rerun one committed pair by zero-based index")
    args = parser.parse_args()
    if not re.fullmatch(r"[a-zA-Z0-9_-]+", args.run):
        parser.error("invalid run name")
    if "all" in args.pairs:
        args.pairs = PAIRS
    for key, values in vars(args).items():
        if isinstance(values, list) and len(set(values)) != len(values):
            parser.error("duplicate " + key)
    if not (1 <= args.seconds <= 1800 and 1 <= args.ticks <= 216000 and
            10 <= args.duration <= 3600 and 0 <= args.respawns <= 20 and
            all(0 <= seed <= 2**31-1 for seed in args.seeds)):
        parser.error("invalid limits")
    if args.limit_legs is not None and (args.limit_legs < 1 or args.verify is not None):
        parser.error("use a positive --limit-legs outside verification")
    return args


def leg(case, mirror):
    n = case["size"]
    pair = case["pair"].split(":")
    pilots = []
    for i in range(n * 2):
        squad, lane = divmod(i, n)
        side = squad ^ mirror
        direction = 1 - 2 * side
        # Slots at equal distances from the center under a 180 degree rotation.
        slot = (4 - lane if side == 0 else 5 + lane)
        if case["control"] == "slots":
            slot = 9 - slot
        x, y, z = (slot - 4.5) * 3, 12.903, 96 * direction
        if case["lane"] == "short":
            x, y, z = x + (-18 if x < 0 else 18), 0.903, 16 * direction
        peer = n * 2 - i if case["control"] == "ids" else i + 1
        role = ROLES[(ROLES.index(pair[squad]) + lane) % 3]
        pilots.append(dict(id=peer, role=role, side=side, slot=slot, x=x, y=y, z=z,
                           seed=case["seed"] + i * 997, controller="PracticeBot"))
    order = list(range(2 * n))
    if case["control"] == "order":
        order.reverse()
    return dict(case, mirror=mirror, pilots=pilots, join_order=order)


def source_hash():
    digest = hashlib.sha256()
    for path in [SCRIPT, SCRIPT.with_suffix(".py"), *sorted((ROOT / "v1/game").rglob("*"))]:
        if ".godot" in path.parts or "tests" in path.parts:
            continue
        if path.suffix in (".gd", ".py", ".tscn", ".tres", ".godot") and path.is_file():
            digest.update(str(path.relative_to(ROOT)).encode())
            digest.update(hashlib.sha256(path.read_bytes()).digest())
    return digest.hexdigest()


def atomic(path, data):
    temp = path.with_suffix(".tmp")
    temp.write_text(json.dumps(data, indent=2, sort_keys=True, allow_nan=False) + "\n")
    temp.replace(path)


def run_leg(folder, spec, deadline):
    folder.mkdir()
    atomic(folder / "leg.json", spec)
    env = dict(os.environ, XDG_DATA_HOME=str(folder / "data"), XDG_CACHE_HOME=str(folder / "cache"),
               XDG_CONFIG_HOME=str(folder / "config"))
    log = folder / "godot.log"
    with log.open("wb") as output:
        subprocess.run([ENGINE, "--headless", "--path", ROOT / "v1/game", "--script", SCRIPT, "--", folder],
                       stdout=output, stderr=subprocess.STDOUT, env=env, check=True,
                       timeout=min(180, max(0, deadline-time.monotonic())))
    text = log.read_text(errors="replace")
    matches = re.findall(r"^BATTLE (.+)$", text, re.M)
    if "ERROR:" in text or "Assertion failed" in text or len(matches) != 1:
        raise ValueError(f"invalid engine log {log}")
    result = json.loads(matches[0])
    reason = result["reason"]
    if not (1 <= result["ticks"] <= spec["ticks"] and len(result["pilots"]) == len(spec["pilots"])
            and re.fullmatch("[a-f0-9]{64}", result["trajectory"]) and
            ((reason == "draw" and result["result"] == "Draw") or
             (reason == "completed" and result["result"] in ("Volt wins", "Ember wins")) or
             (reason in ("timeout", "no_contact") and result["ticks"] == spec["ticks"]
              and bool(result["contact"]) == (reason == "timeout")))):
        raise ValueError(f"invalid measurements {log}")
    inputs = folder / "inputs.bin"
    if not inputs.stat().st_size:
        raise ValueError(f"missing input trace {inputs}")
    result["input_sha256"] = hashlib.sha256(inputs.read_bytes()).hexdigest()
    result["spec"] = spec
    result["path"] = str(folder.relative_to(ROOT))
    atomic(folder / "result.json", result)
    return result


def deterministic(row):
    return {k: v for k, v in row.items() if k not in ("simulation_us", "path")}


def main():
    args = arguments()
    deadline = time.monotonic() + args.seconds
    root = ROOT / "build/overnight/campaign" / args.run
    root.mkdir(parents=True, exist_ok=True)
    revision = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
    version = subprocess.check_output([ENGINE, "--headless", "--version"], text=True, timeout=10).strip()
    if version != "4.8.stable.official.6b1d9928d":
        raise ValueError("unexpected engine version")
    identity = dict(run=args.run, revision=revision, source_sha256=source_hash(), engine=version)
    axes = dict(pair=args.pairs, arena=args.maps, level=args.levels, hp=args.hp, size=args.sizes,
                mode=args.modes, lane=args.lanes, control=args.controls, seed=args.seeds)
    cases = [dict(zip(axes, values), ticks=args.ticks, duration=args.duration,
                  respawns=args.respawns, abilities=args.abilities)
             for values in itertools.product(*axes.values())]
    manifest = dict(identity, cases=cases)
    path = root / "manifest.json"
    if path.exists():
        if json.loads(path.read_text()) != manifest:
            raise ValueError("source or cases changed, choose a new run name")
    else:
        atomic(path, manifest)
    if args.verify is not None and args.verify not in range(len(cases)):
        raise ValueError("verification index outside manifest")
    committed = {}
    totals = Counter()
    for i, case in enumerate(cases):
        path = root / f"pair-{i:06d}.json"
        if path.exists():
            data = json.loads(path.read_text())
            if data["identity"] != identity or [r["spec"] for r in data["legs"]] != [leg(case, m) for m in range(2)]:
                raise ValueError(f"invalid committed pair {path}")
            committed[i] = data["legs"]
            totals.update(row["reason"] for row in data["legs"])
    if args.verify is not None and args.verify not in committed:
        raise ValueError("pair not yet committed")
    remaining = args.limit_legs
    try:
        for i, case in enumerate(cases):
            if i != args.verify and (i in committed or args.verify is not None):
                continue
            if time.monotonic() >= deadline or remaining == 0:
                break
            attempt = Path(tempfile.mkdtemp(prefix=f"attempt-{i:06d}-", dir=root))
            rows = []
            try:
                for mirror in range(2):
                    if remaining == 0 or time.monotonic() >= deadline:
                        return
                    rows.append(run_leg(attempt / str(mirror), leg(case, mirror), deadline))
                    if remaining is not None:
                        remaining -= 1
                if source_hash() != identity["source_sha256"]:
                    raise ValueError("source changed mid-pair")
                if args.verify is not None:
                    if list(map(deterministic, rows)) != list(map(deterministic, committed[i])):
                        raise ValueError("replay mismatch")
                    print("Verified", i, flush=True)
                    continue
                atomic(root / f"pair-{i:06d}.json", dict(identity=identity, legs=rows))
                committed[i] = rows
                totals.update(row["reason"] for row in rows)
                print(i, [row["result"] or row["reason"] for row in rows], flush=True)
            except Exception as error:
                atomic(attempt / "invalid.json", {"error":str(error)})
                raise
    finally:
        summary = dict(identity, pairs=len(committed), planned=len(cases), outcomes=dict(totals),
                       invalid_attempts=sum(1 for _ in root.glob("attempt-*/invalid.json")),
                       complete=len(committed) == len(cases))
        atomic(root / "summary.json", summary)
        print(root, summary, flush=True)


if __name__ == "__main__":
    main()
