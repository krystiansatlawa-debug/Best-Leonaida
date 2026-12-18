"""Read-only AutoLust NMVI preflight; run with Python 3 on Windows."""
import argparse
from pathlib import Path
import configparser
import hashlib
import sys

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("vodka", type=Path)
    args = parser.parse_args()
    root = args.vodka
    client = root / "NativeUIVI-probe/stream/clients/autolust"
    required = [
        root / "vodka.exe",
        root / "mods/NMVI.asi",
        root / "mods/AutoLust.asi",
        root / "plugins/vise-vfs.asi",
        client / "client.ini",
        client / "recipe.txt",
    ]
    failed = False
    for path in required:
        ok = path.is_file()
        print(("OK " if ok else "MISSING ") + str(path))
        failed |= not ok
    if not any((root / p).is_file() for p in ("mods/ViceHook.dll", "ViceHook.dll")):
        print("MISSING ViceHook.dll")
        failed = True
    recipe = client / "recipe.txt"
    if recipe.is_file():
        lines = recipe.read_text(encoding="utf-8").splitlines()
        outputs = [line.split() for line in lines if line.startswith("tree ")]
        target = "clients/autolust/nui_vi_autolust.zmt"
        matches = [row for row in outputs if len(row) == 3 and row[1] == target]
        if not lines or lines[0] != "nmvi-recipe 1" or not matches:
            print("INVALID recipe header or missing catalogue output")
            failed = True
        else:
            screen = client / "nui_vi_autolust.zmt"
            if screen.is_file():
                ok = hashlib.sha256(screen.read_bytes()).hexdigest() == matches[0][2]
                print("OK screen hash" if ok else "INVALID screen hash")
                failed |= not ok
            else:
                print("Screen not generated yet; inspect NMVI startup log.")
    ini = client / "client.ini"
    if ini.is_file():
        cfg = configparser.ConfigParser(interpolation=None)
        try:
            cfg.read(ini, encoding="utf-8")
            section = cfg["client"]
            for key, value in {"id":"autolust","resource":"nui_vi_autolust","route":"to_nui_vi_autolust","channels":"AUTOLUST"}.items():
                if section.get(key) != value:
                    print("INVALID client setting:", key)
                    failed = True
        except (configparser.Error, KeyError) as exc:
            print("INVALID client.ini:", exc)
            failed = True
    print("Preflight failed." if failed else "Preflight passed; runtime compatibility remains unverified.")
    return int(failed)

if __name__ == "__main__":
    sys.exit(main())
