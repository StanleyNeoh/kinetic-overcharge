"""Run matched Stall fixtures with isolated combat scripts, no imports or live edits."""
from pathlib import Path
import os
import csv
import hashlib
import json
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
ENGINE = ROOT / ".tools/linux/godot/4.8/godot"


def change(source, old, new):
    if source.count(old) != 1:
        raise ValueError("Probe needs review after a rule change: " + old)
    return source.replace(old, new)


def variant(source, name):
    if name == "control":
        return source
    if name == "short":
        # Cap each individual continuous cast. Do not alter recovery.
        source = change(source, 'p.erase("death")', 'p.erase("death")\n\tp.cast_age = 0')
        source = change(source, 'p.casting = "Stall"', 'p.cast_age = 0\n\t\t\t\t\tp.casting = "Stall"')
        return change(source, 'q.tracked = true\n\t\t\t\treturn',
                      'q.tracked = true\n\t\t\t\tp.cast_age += 1\n\t\t\t\tif p.cast_age < 21: return')
    # One shared victim budget. The countdown only resets after 60 clear ticks.
    source = change(source, 'p.erase("death")','p.erase("death")\n\tp.arrest = 21\n\tp.clear_ticks = 0')
    return change(source, "p.slow = 0 if p.armor else (STALL_FULL if p.tracked else maxi(0,p.slow-1))", """if p.tracked and not p.armor:
			p.clear_ticks = 0
			p.slow = STALL_FULL if p.arrest else STALL_FULL / 2
			p.arrest = maxi(0,p.arrest-1)
		else:
			p.clear_ticks += 1
			if p.clear_ticks >= 60: p.arrest = 21
			p.slow = 0 if p.armor else maxi(0,p.slow-5)""")


def save_csv(report,path):
    with path.open("w",newline="") as stream:
        writer = csv.DictWriter(stream,fieldnames=["variant",*report["control"]["rows"][0]],lineterminator="\n")
        writer.writeheader()
        for name,result in report.items():
            for row in result["rows"]:
                writer.writerow({"variant":name,**row})


def main():
    base = ROOT / "build/overnight"
    base.mkdir(parents=True, exist_ok=True)
    out = Path(tempfile.mkdtemp(prefix="stall-limits-",dir=base))
    print(out,flush=True)
    combat = (ROOT / "v1/game/team_combat.gd").read_text()
    match = (ROOT / "v1/game/team_match.gd").read_text()
    runner = (HERE / "stall_limits.gd").read_text()
    report = {}
    keys = None
    for name in ("control","short","cap"):
        profile = out / name
        profile.mkdir()
        rule = profile / "combat.gd"
        rule.write_text(variant(combat,name))
        teams = profile / "teams.gd"
        teams.write_text(change(match,"res://team_combat.gd",str(rule)))
        script = profile / "run.gd"
        script.write_text(change(runner,"res://team_match.gd",str(teams)))
        env = dict(os.environ, XDG_DATA_HOME=str(profile/"data"),XDG_CONFIG_HOME=str(profile/"cfg"),XDG_CACHE_HOME=str(profile/"cache"))
        log = profile/"run.log"
        with log.open("wb") as stream:
            subprocess.run([str(ENGINE),"--headless","--path",str(ROOT/"v1/game"),"--script",str(script)],
                            env=env,timeout=80,check=True,stdout=stream,stderr=subprocess.STDOUT)
        text = log.read_text()
        if "ERROR:" in text or "STALL LIMITS COMPLETE rows=172 failures=0" not in text:
            raise ValueError(log)
        rows = [json.loads(line[10:]) for line in text.splitlines() if line.startswith("STALL_ROW ")]
        current = {(r["role"],r["case"],r["attackers"],r["distance"]) for r in rows}
        if len(rows) != 172 or len(current) != 172 or (keys and keys != current):
            raise ValueError("Invalid scenario set")
        keys = current
        report[name] = {"combat_sha256":hashlib.sha256(rule.read_bytes()).hexdigest(),"rows":rows}
        print(name,len(rows),flush=True)
    for row in report["cap"]["rows"]:
        if row["budget"] > 21 or (not row["death"] and not row["cleared"] and row["recovered"] != 1):
            raise ValueError(row)
    save_csv(report,out/"stall-summary.csv")
    (out/"results.json").write_text(json.dumps(report,indent=2)+"\n")


if __name__ == "__main__":
    main()
