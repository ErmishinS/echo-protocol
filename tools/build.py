"""Repeatable Godot 4.8 checks. Add --export to create fresh desktop archives."""
import argparse
import datetime
import hashlib
import os
from pathlib import Path
import re
import shutil
import subprocess
import zipfile

ROOT = Path(__file__).resolve().parent.parent
os.chdir(ROOT)
parser = argparse.ArgumentParser()
parser.add_argument("--export",action="store_true")
parser.add_argument("--out",type=Path)
args=parser.parse_args()
out=(args.out or ROOT/"builds"/datetime.datetime.now().strftime("%Y%m%d-%H%M%S")).resolve()
out.mkdir(parents=True,exist_ok=True)
log=out/"checks.txt"
engine=os.environ.get("GODOT") or shutil.which("godot") or "/Applications/Godot.app/Contents/MacOS/Godot"
log.write_text("Echo Protocol    "+datetime.datetime.now().astimezone().isoformat()+"\n",encoding="utf-8")

def run(*params,expected="Godot Engine"):
    cmd=[engine,"--headless","--log-file",str(out/"last.log"),*map(str,params)]
    print(" ".join(map(str,params)),flush=True)
    result=subprocess.run(cmd,capture_output=True,timeout=180)
    s=re.sub(r"\x1b\[[0-9;]*m","",(result.stdout+result.stderr).decode("utf8","replace"))
    with log.open("a",encoding="utf-8") as f:
        f.write("\n"+s.replace(str(ROOT),".").replace(str(out),"<out>"))
    failures=[l for l in s.splitlines() if "ERROR:" in l and 'Condition "ret != noErr"' not in l]
    if result.returncode or failures or expected not in s:
        raise SystemExit("Godot validation failed. "+str(failures[:6])+"\n"+s[-650:])

run("--import")
run("-s","tests/run.gd",expected="FAILURES 0")
run("-s","tests/interface.gd",expected="INTERFACE FAILURES 0")
run("--quit-after","8","--","--temporary")
if args.export:
    win=out/"Windows"
    win.mkdir(exist_ok=True)
    run("--export-release","Windows Desktop",win/"EchoProtocol.exe")
    mac=out/"Echo-Protocol-macOS.zip"
    run("--export-release","macOS",mac)
    for doc in ["GODOT-NOTICES.txt","PLAY.txt"]:
        shutil.copy2(ROOT/doc,win/doc)
    winzip=Path(shutil.make_archive(str(out/"Echo-Protocol-Windows-x64"),"zip",win))
    with zipfile.ZipFile(mac,"a") as z:
        assert any(n.endswith(".pck") for n in z.namelist())
        for doc in ["GODOT-NOTICES.txt","PLAY.txt"]:
            z.write(ROOT/doc,doc)
    run("--main-pack",win/"EchoProtocol.pck","--quit-after","5","--","--temporary")
    source=out/"Echo-Protocol-source.zip"
    with zipfile.ZipFile(source,"w",compression=zipfile.ZIP_DEFLATED) as z:
        for p in sorted(ROOT.rglob("*")):
            rel=p.relative_to(ROOT)
            if not p.is_file() or any(n in rel.parts for n in [".godot",".git","builds","__pycache__",".DS_Store"]) or p.is_relative_to(out):
                continue
            z.write(p,Path("echo-protocol")/rel)
    with (out/"SHA256SUMS.txt").open("w",encoding="utf8") as f:
        for archive in (source,mac,winzip):
            with zipfile.ZipFile(archive) as z:
                assert z.testzip() is None
            f.write(hashlib.sha256(archive.read_bytes()).hexdigest()+"  "+archive.name+"\n")
print("OK",out)
