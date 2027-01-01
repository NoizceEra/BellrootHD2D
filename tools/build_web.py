"""Build Bellroot's static web export locally or on Vercel."""
import hashlib
import io
import json
import os
import re
from pathlib import Path
import shutil
import subprocess
import tempfile
import urllib.request
from urllib.parse import urlsplit
import zipfile
from release_identity import release_identity, stamp_release_html
from split_web_pack import split, split_prologue, split_chapter1

VERSION = "4.7.2"
RELEASE = f"https://github.com/godotengine/godot-builds/releases/download/{VERSION}-stable"
PREFIX = f"Godot_v{VERSION}-stable"
PROJECT = Path(__file__).resolve().parents[1]
ARCHIVE_SIZE = 1281349702
SHA256 = {
    "web_nothreads_debug.zip": "08962aefef811b603541d7951ac67ef00413aad2d978855183c28adee98f626a",
    "web_nothreads_release.zip": "d3ee2f08cef0cf3cf6678a6355a92a8db48ccdd35cbd2e8bfd5f0e8a0b4032a0",
    f"{PREFIX}_linux.x86_64.zip": "cadd3204e728a35d3f13adb7fd0d7902636b79f6b95c40c265eb73b6c35329e4",
}


def checked(filename, data):
    if hashlib.sha256(data).hexdigest() != SHA256[filename]:
        raise OSError(f"Unexpected checksum for {filename}")
    return data


class RemoteTemplates(io.RawIOBase):
    """Read only ZIP directory and selected members, not the 1.28 GB archive."""
    def __init__(self):
        self.position = 0

    def seekable(self):
        return True

    def tell(self):
        return self.position

    def seek(self, offset, whence=0):
        if whence == 0:
            self.position = offset
        elif whence == 1:
            self.position += offset
        elif whence == 2:
            self.position = ARCHIVE_SIZE + offset
        if self.position < 0:
            raise OSError("Negative ZIP offset")
        return self.position

    def read(self, size=-1):
        start = self.position
        end = min(start + size, ARCHIVE_SIZE) if size >= 0 else ARCHIVE_SIZE
        if end <= start:
            return b""
        wanted = f"bytes {start}-{end - 1}/{ARCHIVE_SIZE}"
        url = f"{RELEASE}/{PREFIX}_export_templates.tpz?range={start}-{end - 1}"
        request = urllib.request.Request(url, headers={"Range": f"bytes={start}-{end - 1}"})
        with urllib.request.urlopen(request, timeout=90) as response:
            if response.status != 206 or response.headers.get("Content-Range") != wanted:
                raise OSError("Godot template server did not honor the requested byte range")
            data = response.read()
        if len(data) != end - start:
            raise OSError("Godot template range was truncated")
        self.position = end
        return data


def check_boot_pack(godot, pack):
    """The title must start from the boot pack alone."""
    with tempfile.TemporaryDirectory() as empty:
        run = subprocess.run([godot, "--headless", "--main-pack", str(pack), "--quit-after", "300"],
                             cwd=empty, capture_output=True, text=True, errors="replace", timeout=600)
    log = run.stdout + run.stderr
    broken = [line for line in log.splitlines()
              if any(k in line for k in ("Failed loading resource", "No loader found", "SCRIPT ERROR", "Parse Error"))]
    if run.returncode or broken:
        raise RuntimeError("The boot pack does not start cleanly:\n" + "\n".join(broken[:20] or log.splitlines()[-20:]))


def copy_static_release_assets(output):
    """Copy the exact reviewed public assets and required attribution sidecars."""
    # Homepage and loading assets; license notices remain directly accessible.
    # Do not copy historical teaser until its audio provenance is verified.
    for name in ("playtest.css", "playtest-cover.webp", "favicon.ico", "favicon.svg", "social-preview.png", "cloudgrove-discover.webp", "chimecross-discover.webp", "robots.txt", "sitemap.xml", "THIRD_PARTY_NOTICES.txt", "credits.html"):
        shutil.copyfile(PROJECT / "web" / name, output / name)
    atlas_dir = output / "loading-lore"
    atlas_dir.mkdir(exist_ok=True)
    shutil.copyfile(PROJECT / "web/loading-lore/atlas.js", atlas_dir / "atlas.js")
    for region in ("chimecross","cloudgrove","lebellia","willowmere","underroot","great-plains"):
        for suffix in (".webp","-lite.webp"):
            name = region + suffix
            shutil.copyfile(PROJECT / "web/loading-lore" / name, atlas_dir / name)
    for name in ("Briarhand-Regular.ttf", "Briarhand-Bold.ttf", "OFL.txt"):
        shutil.copyfile(PROJECT / "art" / "fonts" / name, output / name)
    # Historical teaser AAC has no recorded provenance; retain source but do not distribute.
    for name in ("bellroot-trailer.mp4", "Bellroot_Vertical_Teaser_01.mp4"):
        (output / name).unlink(missing_ok=True)


def main():
    cache = PROJECT / ".godot" / "web_toolchain"
    cache.mkdir(parents=True, exist_ok=True)
    data_home = (Path(os.environ["APPDATA"]) if os.name == "nt" else
                 Path(os.environ.get("XDG_DATA_HOME", Path.home() / ".local/share")))
    templates = data_home / ("Godot" if os.name == "nt" else "godot") / "export_templates" / f"{VERSION}.stable"
    templates.mkdir(parents=True, exist_ok=True)
    names = [f"web_nothreads_{mode}.zip" for mode in ("debug", "release")]
    if any(not (templates / name).is_file() for name in names):
        with zipfile.ZipFile(RemoteTemplates()) as archive:
            for name in names:
                if not (templates / name).is_file():
                    temp = cache / name
                    temp.write_bytes(checked(name, archive.read(f"templates/{name}")))
                    shutil.copyfile(temp, templates / name)
    godot = os.environ.get("BELLROOT_GODOT")
    if godot is None:
        name = f"{PREFIX}_linux.x86_64"
        executable = cache / name
        if not executable.is_file():
            zipped = cache / f"{name}.zip"
            urllib.request.urlretrieve(f"{RELEASE}/{name}.zip", zipped)
            with zipfile.ZipFile(io.BytesIO(checked(zipped.name, zipped.read_bytes()))) as archive:
                executable.write_bytes(archive.read(name))
            executable.chmod(0o755)
        godot = str(executable)
    output = PROJECT / "build" / "web"
    output.mkdir(parents=True, exist_ok=True)
    packs = output / "packs"
    packs.mkdir(exist_ok=True)
    subprocess.run([godot, "--headless", "--path", str(PROJECT), "--script",
                    "tools/build_optional_packs.gd", "--", str(packs)], check=True)
    manifest = json.loads((packs / "manifest.json").read_text(encoding="utf-8"))
    subprocess.run([godot, "--headless", "--path", str(PROJECT), "--export-release",
                    "Web", str(output / "index.html")], check=True)
    # Later-region art moves to a second pack that the page fetches after boot.
    exported = (output / "index.pck").stat().st_size
    later = split(output)
    manifest["later"] = later   # the package audit requires every pack to be listed
    prologue = split_prologue(output)
    manifest["prologue"] = prologue
    chapter1 = split_chapter1(output)
    manifest["chapter1"] = chapter1
    (packs / "manifest.json").write_text(json.dumps(manifest) + "\n", encoding="utf-8")
    check_boot_pack(godot, output / "index.pck")
    # Portable host configuration: a public WSS URL, never a credential.
    endpoint = os.environ.get("BELLROOT_WORLD_URL", "wss://bellroot-coop-alpha.onrender.com/world")
    parsed = urlsplit(endpoint)
    if (parsed.scheme != "wss" or not parsed.hostname or parsed.username or parsed.password
            or parsed.path != "/world" or parsed.query or parsed.fragment
            or not re.fullmatch(r"wss://[A-Za-z0-9.-]+(?::[0-9]+)?/world", endpoint)):
        raise ValueError("BELLROOT_WORLD_URL must be a public wss://host/world endpoint")
    entry = output / "index.html"
    html = entry.read_text(encoding="utf-8")
    marker = "'wss://bellroot-coop-alpha.onrender.com/world'"
    # Dedicated isolated playtest branch: fail closed if its exact local-only
    # launch/auth contract changes. Never substitute a world endpoint here.
    isolated_marker = "const soloQA = true; // dedicated isolated build, not a query-switch on production"
    isolated = html.count(isolated_marker) == 1
    if isolated:
        required = (
            "const worldEndpoint = soloQA ? '' : 'wss://bellroot-coop-alpha.onrender.com/world';",
            "const SB_URL = soloQA ? '' : 'https://hjsxgctwgcwrgorrkdye.supabase.co';",
            "const args = soloQA ? ['--world-url=off'] : ['--world-url=' + worldEndpoint, '--world-name=' + name];",
            "if (soloQA) return Promise.resolve('');",
            "if (soloQA) return {ok:false,status:0,body:null};",
        )
        if not all(html.count(v) == 1 for v in required):
            raise RuntimeError("Unexpected isolated playtest launch contract")
        endpoint = ""
    elif html.count(marker) != 1:
        raise RuntimeError("Unexpected web entry endpoint marker")
    pack_marker = "const optionalPacks = null;"
    if html.count(pack_marker) != 1:
        raise RuntimeError("Unexpected optional pack marker")
    html = html.replace(pack_marker, "const optionalPacks = " + json.dumps(manifest) + ";")
    later_marker = "const laterPack = null;"
    size_marker = f'"index.pck":{exported}'
    if html.count(later_marker) != 1 or html.count(size_marker) != 1:
        raise RuntimeError("Unexpected later pack or file size marker")
    html = html.replace(later_marker, "const laterPack = " + json.dumps(later) + ";")
    prologue_marker = "const prologuePack = null;"
    if html.count(prologue_marker) != 1:
        raise RuntimeError("Unexpected prologue pack marker")
    html = html.replace(prologue_marker, "const prologuePack = " + json.dumps(prologue) + ";")
    chapter1_marker = "const chapter1Pack = null;"
    if html.count(chapter1_marker) != 1:
        raise RuntimeError("Unexpected Chapter I media pack marker")
    html = html.replace(chapter1_marker, "const chapter1Pack = " + json.dumps(chapter1) + ";")
    html = html.replace(size_marker, f'"index.pck":{(output / "index.pck").stat().st_size}')
    entry.write_text(html if isolated else html.replace(marker, json.dumps(endpoint)), encoding="utf-8")
    copy_static_release_assets(output)
    revision = os.environ.get("VERCEL_GIT_COMMIT_SHA", "")
    hosted_revision = bool(re.fullmatch(r"[0-9a-f]{40}", revision))
    if not re.fullmatch(r"[0-9a-f]{40}", revision):
        try:
            revision = subprocess.check_output(
                ["git", "rev-parse", "HEAD"], cwd=PROJECT, text=True, stderr=subprocess.DEVNULL
            ).strip()
        except (OSError, subprocess.CalledProcessError):
            revision = "unknown"
    identity = release_identity(PROJECT, revision, hosted_revision)
    entry.write_text(stamp_release_html(entry.read_text(encoding="utf-8"), identity, 2), encoding="utf-8")
    notes = (PROJECT / "web/release-notes.html").read_text(encoding="utf-8")
    (output / "release-notes.html").write_text(stamp_release_html(notes, identity, 1), encoding="utf-8")
    (output / "release.json").write_text(json.dumps({**identity, "world_endpoint": endpoint, "pck_bytes": (output / "index.pck").stat().st_size, "wasm_bytes": (output / "index.wasm").stat().st_size}) + "\n", encoding="utf-8")
    for filename in ("index.html", "index.js", "index.wasm", "index.pck"):
        if not (output / filename).is_file() or not (output / filename).stat().st_size:
            raise RuntimeError(f"Godot did not produce {filename}")


if __name__ == "__main__":
    main()
