"""Check the 23 theorems of Measures.lean from a clean clone, in one command.

    lake exe cache get      # once: Mathlib's published build, about 5 GB
    python3 scripts/check.py

Six checks. Any failure gives exit code 1. The automatic build of this repository runs the
same script on every push.

1. The text. tools/check_statements.py: every definition and each of the 23 statements is the
   same as at tag statements-v1, character for character.
2. The build. `lake build`: no error, no sorry.
3. The axioms. `#print axioms` for each of the 23: only propext, Classical.choice, Quot.sound.
   A sorry would show here as sorryAx, and native_decide as Lean.ofReduceBool.
4. The meaning. The file at the tag is built in a scratch folder, and Lean prints the full type
   of each of the 23 theorems (every instance and implicit argument written out) from that
   build and from this one. The two printouts must be the same text: Lean reads each statement
   as the same proposition now as it did at the tag.
5. The replay. `leanchecker`, which comes with the pinned Lean, sends every declaration of the
   built module through Lean's kernel once more.
6. The bridge. `Spec/Model.lean` is byte for byte the model Aristotle returned (by its sha256),
   `lake build Spec Bridge` passes, and every declaration of `Bridge` rests on the three
   allowed axioms only (`BridgeAxioms.lean`).

Needs git (with the tag), elan, and Python 3.9 or later. Works on Linux and macOS.
"""
from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TAG = "statements-v1"
ALLOWED = {"propext", "Classical.choice", "Quot.sound"}
MODEL_SHA256 = "1447facd442f0877ca118d8ba92987de1c22d2fb1a029ca99e614985ff1b6862"
OUT = ROOT / "out"


def run(cmd: list[str], cwd: Path = ROOT) -> subprocess.CompletedProcess:
    return subprocess.run(cmd, cwd=cwd, capture_output=True, text=True)


def text_of(done: subprocess.CompletedProcess) -> str:
    return (done.stdout or "") + (done.stderr or "")


def main() -> int:
    failed = False
    OUT.mkdir(exist_ok=True)

    # 1. The text.
    done = run([sys.executable, "-B", str(ROOT / "tools" / "check_statements.py")])
    print("1. " + text_of(done).strip())
    if done.returncode:
        return 1

    tag = run(["git", "show", f"{TAG}:Measures.lean"]).stdout.replace("\r\n", "\n")
    names = re.findall(r"^theorem (\S+)", tag.split("\nsection Theorems\n")[1], re.M)
    assert len(names) == 23, len(names)

    # 2. The build.
    done = run(["lake", "build"])
    log = text_of(done)
    (OUT / "build.log").write_text(log, encoding="utf-8")
    errors = len(re.findall(r"^error", log, re.M))
    sorries = len(re.findall(r"declaration uses .sorry.", log))
    print(f"2. lake build: exit {done.returncode}, errors {errors}, sorries {sorries}")
    if done.returncode or errors or sorries:
        print(log[-3000:])
        return 1

    # 3. The axioms.
    (OUT / "Axioms.lean").write_text(
        "import Measures\n" + "".join(f"#print axioms Measures.{n}\n" for n in names), encoding="utf-8")
    done = run(["lake", "env", "lean", str(OUT / "Axioms.lean")])
    printed = text_of(done)
    axioms: dict[str, list[str]] = {}
    for name, body in re.findall(r"'Measures\.(\S+)' depends on axioms: \[([^\]]*)\]", printed):
        axioms[name] = [a.strip() for a in body.replace("\n", " ").split(",") if a.strip()]
    for name in re.findall(r"'Measures\.(\S+)' does not depend on any axioms", printed):
        axioms[name] = []
    bad = {n: a for n, a in axioms.items() if not set(a) <= ALLOWED}
    missing = [n for n in names if n not in axioms]
    print(f"3. axioms: {len(axioms)} of {len(names)} theorems printed, "
          f"{len(bad)} with an axiom outside {sorted(ALLOWED)}")
    for n in names:
        print(f"     {n}: {', '.join(axioms.get(n, ['NOT PRINTED']))}")
    if done.returncode or bad or missing:
        print(printed)
        failed = True

    # 4. The meaning: the tag's file built beside this one, sharing the downloaded packages.
    scratch = OUT / "at-tag"
    if scratch.exists():
        shutil.rmtree(scratch)
    (scratch / ".lake").mkdir(parents=True)
    os.symlink(ROOT / ".lake" / "packages", scratch / ".lake" / "packages", target_is_directory=True)
    for name in ("lakefile.toml", "lean-toolchain", "lake-manifest.json"):
        shutil.copyfile(ROOT / name, scratch / name)
    (scratch / "Measures.lean").write_text(tag, encoding="utf-8")
    done = run(["lake", "build", "Measures"], cwd=scratch)
    if done.returncode:
        print("4. the file at the tag did not build in the scratch folder")
        print(text_of(done)[-2000:])
        return 1
    types = OUT / "Types.lean"
    types.write_text("import Measures\nset_option pp.all true\n"
                     + "".join(f"#check @Measures.{n}\n" for n in names), encoding="utf-8")
    then = text_of(run(["lake", "env", "lean", str(types)], cwd=scratch))
    now = text_of(run(["lake", "env", "lean", str(types)]))
    count = len(re.findall(r"^@?Measures\.\S+ :", now, re.M))
    same = then == now and count == len(names) and "error" not in now
    print(f"4. full types: {count} printed, {len(now)} characters, "
          f"{'the same text at the tag and now' if same else 'DIFFERENT'}")
    if not same:
        failed = True

    # 5. The replay.
    lean = run(["elan", "which", "lean"]).stdout.strip()
    checker = str(Path(lean).parent / "leanchecker")
    done = run(["lake", "env", checker, "--verbose", "Measures"])
    replay = text_of(done).strip()
    replayed = done.returncode == 0 and "replaying Measures" in replay
    print(f"5. leanchecker: exit {done.returncode}, "
          f"{'the module replays through the kernel' if replayed else 'FAILED: ' + replay[-400:]}")
    if not replayed:
        failed = True

    # 6. The bridge.
    import hashlib
    model_sha = hashlib.sha256((ROOT / "Spec" / "Model.lean").read_bytes()).hexdigest()
    model_ok = model_sha == MODEL_SHA256
    done = run(["lake", "build", "Spec", "Bridge"])
    blog = text_of(done)
    bridge_built = done.returncode == 0 and not re.search(r"^error", blog, re.M) \
        and "declaration uses 'sorry'" not in blog
    done = run(["lake", "env", "lean", str(ROOT / "BridgeAxioms.lean")])
    printed = text_of(done)
    m = re.search(r"declarations with any other axiom: \[([^\]]*)\]", printed)
    walked = re.search(r"declarations of Bridge walked: (\d+)", printed)
    bridge_axioms_ok = done.returncode == 0 and m is not None and m.group(1).strip() == "" \
        and walked is not None
    print(f"6. bridge: Model.lean {'is the returned file' if model_ok else 'DIFFERS from the returned file'}, "
          f"build {'passes' if bridge_built else 'FAILED'}, "
          f"{walked.group(1) if walked else '?'} declarations walked, "
          f"{'all on the three allowed axioms' if bridge_axioms_ok else 'AXIOM CHECK FAILED'}")
    if not (model_ok and bridge_built and bridge_axioms_ok):
        print(blog[-2000:] + printed[-2000:])
        failed = True

    (OUT / "check.json").write_text(json.dumps(
        {"build_errors": errors, "sorries": sorries, "axioms": axioms, "types_same": same,
         "replayed": replayed, "bridge_model_sha256": model_sha, "bridge_built": bridge_built,
         "bridge_axioms_ok": bridge_axioms_ok}, indent=2) + "\n", encoding="utf-8")
    print("FAILED" if failed else "All six checks pass.")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
