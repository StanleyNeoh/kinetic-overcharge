"""Compare two campaigns on identical scenarios, one row per controller and side."""
import argparse
import csv
import hashlib
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[2]


def rows(path):
    manifest = json.loads((path / "manifest.json").read_text())
    cases = manifest.pop("cases")
    if not json.loads((path / "summary.json").read_text())["complete"]:
        raise ValueError(f"incomplete campaign {path}")
    seen = set()
    results = {}
    for i, case in enumerate(cases):
        pair = json.loads((path / f"pair-{i:06d}.json").read_text())
        if pair["identity"] != manifest or len(pair["legs"]) != 2:
            raise ValueError(f"wrong campaign or incomplete pair {i}")
        for mirror, row in enumerate(pair["legs"]):
            spec = row["spec"]
            if spec["mirror"] != mirror or any(spec[k] != v for k, v in case.items()):
                raise ValueError(f"wrong scenario in pair {i}")
            inputs = (ROOT / row["path"] / "inputs.bin").read_bytes()
            if hashlib.sha256(inputs).hexdigest() != row["input_sha256"]:
                raise ValueError(f"bad replay input in pair {i}")
            row["repeated_trace"] = row["trajectory"] in seen
            seen.add(row["trajectory"])
            key = json.dumps(spec, sort_keys=True)
            if key in results:
                raise ValueError(f"duplicate scenario in pair {i}")
            results[key] = row
    return results


def measurements(row, index):
    pilot = row["pilots"][index]
    result = dict(outcome=row["result"] or row["reason"], ticks=row["ticks"],
                  trajectory=row["trajectory"], repeated_trace=row["repeated_trace"])
    for field in ("first_contact", "first_shot", "first_death", "kills", "deaths", "air_ticks",
                  "sprint_ticks", "wing_ticks", "ability_requests", "frozen_ticks"):
        result[field] = pilot[field]
    result.update(shots=pilot["range_stats"]["shots"], hits=pilot["range_stats"]["hits"],
                  damage_received=pilot["range_stats"]["damage"])
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("control", type=Path)
    parser.add_argument("candidate", type=Path)
    args = parser.parse_args()
    control, candidate = rows(args.control), rows(args.candidate)
    if not candidate or not candidate.keys() <= control.keys():
        raise ValueError("some candidate legs have no matching control")
    writer = None
    for key, row in candidate.items():
        spec = row["spec"]
        for i, pilot in enumerate(spec["pilots"]):
            data = {k: spec[k] for k in ("pair", "arena", "lane", "level", "size", "mode",
                                         "control", "hp", "seed", "mirror")}
            data.update(controller=i, side=pilot["side"], role=pilot["role"])
            for label, source in [("before", control[key]), ("after", row)]:
                for metric, value in measurements(source, i).items():
                    data[f"{label}_{metric}"] = value
            if writer is None:
                writer = csv.DictWriter(sys.stdout, list(data))
                writer.writeheader()
            writer.writerow(data)


if __name__ == "__main__":
    main()
