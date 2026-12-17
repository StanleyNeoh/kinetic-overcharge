"""Run one bounded, offline diagnostic batch. Does not launch or meter AI agents."""
import argparse
import csv
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import time

ROOT = Path(__file__).resolve().parents[2]
AUDIT = ROOT / ".scratch/fps-audit"
FPS = (30, 60, 90, 120, 144, 240)


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def read_battles(text):
    baseline = (AUDIT / "matchups.csv").read_text(encoding="utf-8-sig").splitlines()
    header = baseline[0]
    lines = text.splitlines()
    require(lines.count(header) == 1, "missing or repeated CSV header")
    data = [line for line in lines[lines.index(header)+1:] if line.strip()]
    rows = list(csv.reader(data))
    expected = {tuple(row[:4]) for row in csv.reader(baseline[1:])}
    require(len(rows) == len(expected) == 108, "incomplete matchup batch")
    require({tuple(row[:4]) for row in rows} == expected, "missing or repeated matchup")
    for row in rows:
        require(len(row) == 9 and 0 < int(row[4]) <= 1800, "invalid row")
        require(row[5] in ("time", "Volt wins", "Ember wins", "Draw"), "unknown result")
        require(row[5] != "time" or int(row[4]) == 1800, "premature timeout")
        require(all(-10000 < float(x) <= 100 for x in row[6:8]), "invalid HP")
        require(0 <= int(row[8]) <= 16, "invalid lane count")
    return "\n".join([header]+data)+"\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("batch", choices=["balance", "cadence", "matchups", "all"])
    parser.add_argument("--seconds", type=int, default=600, choices=range(1, 1801), metavar="1..1800")
    args = parser.parse_args()
    deadline = time.monotonic() + args.seconds
    if os.name == "nt":
        engine = ROOT / ".tools/windows/godot/4.8/Godot_v4.8-stable_win64_console.exe"
    else:
        engine = ROOT / ".tools/linux/godot/4.8/godot"
    out = ROOT / "build/overnight" / (time.strftime("%Y%m%dT%H%M%SZ", time.gmtime()) + "-" + str(os.getpid()))
    out.mkdir(parents=True)
    print(out, flush=True)
    version = subprocess.check_output([str(engine), "--headless", "--version"], timeout=min(args.seconds, 15), text=True).strip()
    require(version == "4.8.stable.official.6b1d9928d", "check editor version")
    digest = hashlib.sha256()
    for folder in (ROOT/"game", AUDIT/"probes"):
        for source in sorted(folder.rglob("*.gd")):
            if ".godot" not in source.parts:
                digest.update(source.relative_to(ROOT).as_posix().encode())
                digest.update(source.read_bytes())
    report = dict(engine=version, gd_sha256=digest.hexdigest(), batch=args.batch, complete=False, results={})

    def save():
        temp = out/"summary.tmp"
        temp.write_text(json.dumps(report, indent=2)+"\n", encoding="utf-8")
        temp.replace(out/"summary.json")

    save()
    jobs = [("balance", None), *[("cadence", f) for f in FPS], ("matchups", None)]
    for name, fps in jobs:
        if args.batch not in ("all", name):
            continue
        key = name + (str(fps) if fps else "")
        profile = out/key
        profile.mkdir()
        env = dict(os.environ, APPDATA=str(profile), XDG_DATA_HOME=str(profile/"data"),
                   XDG_CONFIG_HOME=str(profile/"config"), XDG_CACHE_HOME=str(profile/"cache"))
        cmd = [str(engine), "--headless", "--path", str(ROOT/"game"), "--script", str(AUDIT/"probes"/(name+".gd"))]
        if fps:
            cmd.extend(["--fixed-fps", str(fps)])
        log = out/(key+".log")
        remaining = deadline - time.monotonic()
        require(remaining > 0, "batch deadline reached")
        with log.open("wb") as stream:
            subprocess.run(cmd, cwd=ROOT, env=env, stdout=stream, stderr=subprocess.STDOUT,
                           timeout=remaining, check=True)
        text = log.read_text(encoding="utf-8", errors="replace")
        require("ERROR:" not in text and "Assertion failed" not in text, "Godot errors in "+str(log))
        if name == "cadence":
            hits = re.findall(r"CADENCE frames=(\d+) weapon=Laser gun shots=(\d+)", text)
            require(len(hits) == 1 and abs(int(hits[0][0])-10*fps) <= 4 and int(hits[0][1]) > 0, "invalid cadence")
            result = int(hits[0][1])
        elif name == "balance":
            pairs = re.findall(r"^SPAWN (.+?) lethal first tick ([012])/2", text, re.M)
            require(len(pairs) == 10 and len(set(k for k,v in pairs)) == 10 and
                    text.count("FLAG contested return") == 2 and "SMOKE team" in text, "incomplete balance log")
            result = {"lethal_starts": sum(int(v) for k,v in pairs)}
        else:
            data = read_battles(text)
            (out/"matchups.csv").write_text(data, encoding="utf-8")
            result = {"rows": 108, "timeouts": data.count(",time,")}
        print(key, result, flush=True)
        report["results"][key] = result
        save()
    report["complete"] = True
    save()


if __name__ == "__main__":
    main()
