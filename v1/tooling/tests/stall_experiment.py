"""Compare recovery in a disposable project copy. The live game is never edited."""
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

import campaign

ROOT = campaign.ROOT


def main():
    folder = Path(tempfile.mkdtemp(prefix="stall-",dir=ROOT / "build/overnight"))
    print(folder, flush=True)
    (folder/"v1/tooling/tests").mkdir(parents=True)
    # The probes resolve their project and executable relative to their source.
    (folder/".tools").symlink_to(ROOT/".tools",target_is_directory=True)
    for script in ("campaign.gd","campaign.py","run_probes.py"):
        shutil.copy2(Path(__file__).with_name(script),folder/"v1/tooling/tests")
    (folder/"v1/tooling/tests/probes").symlink_to(ROOT/"v1/tooling/tests/probes",target_is_directory=True)
    shutil.copytree(ROOT/"v1/game",folder/"v1/game")
    combat = folder/"v1/game/team_combat.gd"
    source = combat.read_text()
    original = "const STALL_FULL := 5*60"
    if source.count(original) != 1:
        raise ValueError("Stall rule changed")
    for name in ("control","recovery"):
        if name == "recovery":
            combat.write_text(source.replace(original,"const STALL_FULL := 60"))
        runner = [sys.executable, str(folder/"v1/tooling/tests/campaign.py"),"--run",name,
                  "--pairs","Hacker:Rogue","Hacker:Operator","--maps","0","3",
                  "--seeds","1","41","--ticks","1800","--seconds","210"]
        subprocess.run([sys.executable,str(folder/"v1/tooling/tests/run_probes.py"),
                        "balance","--seconds","60"], check=True, timeout=65)
        subprocess.run(runner, check=True, timeout=215)
        path = folder/"build/overnight/campaign"/name/"summary.json"
        if not json.loads(path.read_text())["complete"]:
            raise ValueError(f"incomplete {name}")
    compare = Path(__file__).with_name("compare_campaign.py")
    shutil.copy2(compare,folder/"v1/tooling/tests")
    with (folder/"comparison.csv").open("w") as output:
        subprocess.run([sys.executable, str(folder/"v1/tooling/tests"/compare.name),
                        "build/overnight/campaign/control","build/overnight/campaign/recovery"],
                       cwd=folder,check=True,stdout=output,timeout=15)


if __name__ == "__main__":
    main()
