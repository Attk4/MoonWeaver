"""Build and validate the MoonWeaver release zip. No upload is performed."""
from pathlib import Path
import re
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parents[1]
addon = root / "MoonWeaver"
toc = (addon / "MoonWeaver.toc").read_text(encoding="utf-8-sig")
match = re.search(r"^## Version:\s*(\d+\.\d+\.\d+)\s*$", toc, re.MULTILINE)
if not match or not re.search(r"^## Interface:\s*16001\s*$", toc, re.MULTILINE):
    raise SystemExit("Expected a semantic version and Forever interface 16001 in the TOC")
if (root / "LICENSE").read_bytes() != (addon / "LICENSE").read_bytes():
    raise SystemExit("Addon and repository licenses differ")
if (root / "README.md").read_bytes() != (addon / "README.md").read_bytes():
    raise SystemExit("Addon and repository READMEs differ")
files = ("MoonWeaver.toc", "MoonWeaver.lua", "README.md", "LICENSE")
archive = root / f"MoonWeaver-{match.group(1)}.zip"
with ZipFile(archive, "w", ZIP_DEFLATED) as z:
    for name in files:
        z.write(addon / name, f"MoonWeaver/{name}")
with ZipFile(archive) as z:
    if z.testzip() is not None or set(z.namelist()) != {f"MoonWeaver/{n}" for n in files}:
        raise SystemExit("Archive integrity or layout check failed")
    for name in files:
        if z.read(f"MoonWeaver/{name}") != (addon / name).read_bytes():
            raise SystemExit(f"Archive contents differ for {name}")
print(f"Built and verified {archive}")
