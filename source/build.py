"""Build and validate Valcour locally. Never touches a player's user:// directory."""
from pathlib import Path
import argparse
import hashlib
import os
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
LOGS = ROOT / "build" / "logs"
TESTS = ROOT / "tests"
APP = "哑钟.app"
GAME = ROOT / "game"


def find_tool(var, *candidates):
    paths = [os.getenv(var)] if os.getenv(var) else candidates
    for item in paths:
        if item and Path(item).expanduser().is_file():
            return Path(item).expanduser().resolve()
    raise SystemExit(f"Missing tool. Set {var} to a file for Godot 4.5.1.")


def run(name, command, env, marker=None, timeout=180):
    print(f"[{name}]", flush=True)
    log = LOGS / (name + ".log")
    with log.open("wb") as stream:
        result = subprocess.run(command, cwd=ROOT, env=env, timeout=timeout,
                                stdout=stream, stderr=subprocess.STDOUT)
    output = log.read_text(errors="replace")
    errors = [line for line in output.splitlines() if "ERROR:" in line]
    if result.returncode or errors or (marker and marker not in output):
        print("\n".join(errors[:6] + output.splitlines()[-12:]), file=sys.stderr)
        raise SystemExit(f"Failed {name}. See {log}")
    if marker:
        print(next(s for s in output.splitlines() if marker in s), flush=True)


def validate(engine, game, env, pack=None, render=False, full=False):
    cmd = [engine, "--audio-driver", "Dummy"]
    cmd += ["--main-pack", pack] if pack else ["--path", game]
    name = "bundle" if pack else "game"
    run(name+"-fonts", cmd+["--headless","--script",TESTS/"glyphs.gd","--",game],
        env, "Serif glyphs missing 0")
    run(name+"-upgrade", cmd+["--headless","--script",TESTS/"upgrade.gd"],env,"UPGRADE OK")
    mode = ["--resolution","1360x765","--max-fps","75"] if render else ["--headless"]
    run(name+"-journey", cmd+mode+["--script",TESTS/"journey.gd"], env, "FAILURES []")
    walk_mode = mode if full else ["--headless","--fixed-fps","60"]
    run(name+"-full", cmd+walk_mode+["--script",TESTS/"playthrough.gd","--",TESTS],
        env, "TOTAL ", timeout=720 if full else 120)


def build(args, engine, work, game, env):
    template = find_tool("VALCOUR_TEMPLATE", ROOT / ".tools/macos.zip",
                         Path.home() / "Library/Application Support/Godot/export_templates/4.5.1.stable/macos.zip")
    preset = game / "export_presets.cfg"
    preset.write_text(preset.read_text().replace('custom_template/release=""',
                                                 f'custom_template/release="{template}"'))
    app = work / APP
    run("export", [engine,"--headless","--path",game,"--export-release","macOS",app], env)
    resources = app / "Contents/Resources"
    licenses = ROOT / "licenses"
    for part in game.glob("part*/main.tscn"):
        if not (licenses / ("Chapter-" + part.parent.name[4:] + ".md")).exists():
            raise SystemExit(f"Missing credits for {part.parent.name}")
    shutil.copytree(licenses, resources/"Licenses",
                    ignore=shutil.ignore_patterns(".*","*.bak"))
    run("sign", ["codesign","--force","--sign","-","--timestamp=none",app], env)
    verify = ["codesign","--verify","--deep","--strict","--verbose=2"]
    run("signature", verify+[app], env, "valid on disk")
    validate(engine, game, env, resources/"哑钟.pck", args.render, args.full)
    run("startup", [app/"Contents/MacOS/哑钟","--headless","--audio-driver","Dummy",
                    "--quit-after","320","--","--check-startup"], env, "STARTUP VALCOUR")
    if args.zip:
        package = work/"Valcour-macOS.zip"
        run("package", [sys.executable,ROOT/"source/pack.py",package], env)
        run("extract", ["ditto","-x","-k",package,work/"unpacked"], env)
        run("unpacked-signature", verify+[work/"unpacked"/APP], env, "valid on disk")
        run("compare", ["diff","-qr",app,work/"unpacked"/APP], env)
        digest = hashlib.sha256()
        with package.open("rb") as stream:
            for chunk in iter(lambda: stream.read(1048576), b""):
                digest.update(chunk)
        (work/"SHA256SUMS.txt").write_text(f"{digest.hexdigest()}  {package.name}\n")
        for f in [package,work/"SHA256SUMS.txt"]:
            f.replace(ROOT/"build"/f.name)
    target = ROOT/APP
    if target.exists():
        target.rename(work/"previous.app")
    try:
        app.rename(target)
    except BaseException:
        if (work/"previous.app").exists():
            (work/"previous.app").rename(target)
        raise
    print(target)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="verify sources without replacing the app")
    parser.add_argument("--render", action="store_true", help="test with GPU and photo capture")
    parser.add_argument("--full", action="store_true", help="include the full rendered walkthrough")
    parser.add_argument("--zip", action="store_true", help="also create a verified ZIP under build/")
    args = parser.parse_args()
    if args.check and args.zip:
        parser.error("--check cannot produce a ZIP")
    if args.full:
        args.render = True
    engine = find_tool("GODOT", ROOT/".tools/Godot.app/Contents/MacOS/Godot",
                       "/Applications/Godot.app/Contents/MacOS/Godot",shutil.which("godot"))
    if not subprocess.check_output([engine,"--version"],text=True).startswith("4.5.1."):
        raise SystemExit("Use Godot 4.5.1 for this build")
    LOGS.mkdir(exist_ok=True,parents=True)
    # Same filesystem as the app. Import, export and all user files stay isolated.
    with tempfile.TemporaryDirectory(dir=ROOT/"build") as tmp:
        work=Path(tmp)
        home=work/"home"
        home.mkdir()
        env=dict(os.environ,HOME=str(home))
        game=work/"game"
        shutil.copytree(GAME,game,ignore=shutil.ignore_patterns(".godot",".DS_Store","*.tmp"))
        run("import",[engine,"--headless","--path",game,"--import"],env)
        if args.check:
            validate(engine,game,env,render=args.render,full=args.full)
        else:
            build(args,engine,work,game,env)


if __name__=="__main__":
    main()
