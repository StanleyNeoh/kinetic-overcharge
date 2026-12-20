"""Summarize committed paired runs without treating replayed legs as new trials."""
import argparse
from collections import Counter
import json
from compare_campaign import ROOT, rows

def summarize(name):
    path = ROOT / "build/overnight/campaign" / name
    data = list(rows(path).values())
    decisions = Counter()
    counts = Counter()
    pairs = []
    for row in data:
        for pilot in row["pilots"]:
            decisions.update(pilot.get("decisions", {}))
            for key in ("sprint_ticks", "wing_ticks", "slot_ticks", "frozen_ticks", "deaths", "kills"):
                counts[key] += pilot[key][1] if key == "slot_ticks" else pilot[key]
        pairs.append(dict(pair=row["spec"]["pair"], side=row["spec"]["mirror"],
                          size=row["spec"]["size"], mode=row["spec"]["mode"],
                          map=row["spec"]["arena"], seed=row["spec"]["seed"],
                          result=row["result"] or row["reason"], ticks=row["ticks"],
                          contact=row["contact"], first_shots=[p["first_shot"] for p in row["pilots"]],
                          score=row["events"][-1][1][1],
                          flag_moves=sum(a[1][2] != b[1][2] for a,b in zip(row["events"], row["events"][1:])),
                          hash=row["trajectory"][:12]))
    counts["secondary_ticks"] = counts.pop("slot_ticks", 0)
    return dict(summary=json.loads((path/"summary.json").read_text()),
                distinct_trajectories=len(set(r["trajectory"] for r in data)),
                observed=counts, requests={k:v for k,v in decisions.items() if k.endswith("_issued")}, legs=pairs)

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("runs", nargs="+")
    args = parser.parse_args()
    for run in args.runs:
        print(json.dumps(summarize(run), sort_keys=True))
