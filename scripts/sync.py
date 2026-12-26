"""Mirror selected, self-contained Xmake recipes from a single upstream commit."""

import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
LOCK = "mirror.lock.json"


def git(directory, *args):
    return subprocess.check_output(["git", "-C", str(directory), *args])


def digest(data):
    return hashlib.sha256(data).hexdigest()


def plan(root, source):
    config = json.loads((root / "mirror.json").read_text())
    packages = config["packages"]
    if not packages or len(set(packages)) != len(packages):
        raise ValueError("Provide a nonempty list of distinct packages")
    commit = git(source, "rev-parse", "--verify", "HEAD^{commit}").decode().strip()
    files = {"licenses/repo-xmake.txt": git(source, "show", commit + ":LICENSE")}
    for name in packages:
        if not re.fullmatch("[a-z0-9][a-z0-9._+-]*", name):
            raise ValueError(f"Invalid package name: {name}")
        directory = f"packages/{name[0]}/{name}"
        path = directory + "/xmake.lua"
        tree = git(source, "ls-tree", "-r", "-z", commit, "--", directory)
        if not re.fullmatch(rb"100644 blob [0-9a-f]+\t" + re.escape(path.encode()) + rb"\x00", tree):
            raise ValueError(f"{directory} must contain only a regular xmake.lua. Review upstream changes.")
        data = git(source, "show", f"{commit}:{path}")
        if f'package("{name}")'.encode() not in data:
            raise ValueError(f"Package declaration mismatch in {path}")
        files[path] = data

    lock = root / LOCK
    previous = json.loads(lock.read_text()) if lock.exists() else {}
    tracked = previous.get("sha256", {})
    for path in set(tracked) | set(files):
        target = root / path
        if target.resolve() != target:
            raise ValueError(f"Unexpected symlink: {path}")
        if target.exists() and digest(target.read_bytes()) != tracked.get(path):
            raise ValueError(f"Refusing to overwrite a local recipe or edit: {path}")
        if path not in files:
            raise ValueError(f"Remove {path} from the lock explicitly to stop mirroring it")

    hashes = {path: digest(data) for path, data in files.items()}
    if hashes != tracked or config["repository"] != previous.get("repository"):
        record = {"repository": config["repository"], "commit": commit, "sha256": hashes}
        files[LOCK] = (json.dumps(record, indent=2, sort_keys=True) + "\n").encode()
    return {p: data for p, data in files.items()
            if not (root / p).exists() or (root / p).read_bytes() != data}


def sync(root, source, check=False):
    changes = plan(root, source)
    for path, data in changes.items():
        print(path)
        if not check:
            target = root / path
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(data)
    if not changes:
        print("Recipes are up to date.")
    return int(check and bool(changes))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="report pending updates without writing")
    args = parser.parse_args()
    config = json.loads((ROOT / "mirror.json").read_text())
    repo = config["repository"]
    if not re.fullmatch(r"[\w.-]+/[\w.-]+", repo):
        raise ValueError("Expected owner/repository")
    with tempfile.TemporaryDirectory() as source:
        git(source, "clone", "--no-checkout", "--depth=1", "--single-branch", "--no-tags",
            "--branch", config["branch"], f"https://github.com/{repo}.git", ".")
        return sync(ROOT, Path(source), args.check)


if __name__ == "__main__":
    raise SystemExit(main())
