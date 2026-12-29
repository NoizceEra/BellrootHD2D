#!/usr/bin/env python3
"""Prepare an isolated warm native export from a provenance-pinned prior pack.

No art or runtime file edits: copies generated import/UID sidecars and cache,
restores mtimes only for byte-identical sources. A subsequent untouched official
Godot export must be verified independently; not a cold-checkout certificate.
"""
import argparse
import hashlib
import json
import mmap
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import sys
from split_web_pack import read_pack


def digest(data):
    return hashlib.sha256(data).hexdigest()


def file_sha(path):
    with path.open("rb") as handle:
        return hashlib.file_digest(handle, "sha256").hexdigest()


def git(root, *args):
    return subprocess.check_output(["git", "-C", str(root), *args]).decode().strip()


def resource_index(data):
    rows = {}
    for raw, offset, size, tail in read_pack(data):
        key = raw.rstrip(b"\0").decode().removeprefix("res://")
        p = Path(key)
        if not key or p.is_absolute() or ".." in p.parts or "\\" in key or key in rows:
            raise ValueError(f"Unsafe or duplicate pack path: {key}")
        if offset < 0 or size < 0 or offset + size > len(data) or tail[16:] != bytes(4):
            raise ValueError(f"Unsupported pack entry: {key}")
        if hashlib.md5(data[offset:offset + size]).digest() != tail[:16]:
            raise ValueError(f"Pack MD5 differs: {key}")
        rows[key] = (offset, size, tail)
    return rows


def payload(data, row):
    return data[row[0]:row[0] + row[1]]


def remap_fields(text):
    remap = text.split("[deps]", 1)[0]
    return dict(re.findall(r'(?m)^((?:path(?:\.[\w]+)?|uid|type|importer))="([^"\n]+)"$', remap.rstrip("\0")))


def identical(source, dest):
    return source.is_file() and dest.is_file() and source.stat().st_size == dest.stat().st_size and file_sha(source) == file_sha(dest)


def copy_verified(source, dest):
    dest.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(source, dest)
    if not identical(source, dest):
        raise ValueError(f"Cache copy verification failed: {source.name}")


def restore_exported(reference, target, pack, reference_commit, target_commit, pack_sha):
    """Authenticate the exported scene cache through the previous official PCK.

    Godot otherwise assigns new node_ids when binary-converting unchanged
    textual scenes, despite preserved imported asset caches. Do not modify PCKs.
    """
    reference, target, pack = (p.resolve() for p in (reference, target, pack))
    if reference == target or reference in target.parents or target in reference.parents:
        raise ValueError("Use separate isolated checkouts")
    if git(reference, "rev-parse", "HEAD") != reference_commit or git(target, "rev-parse", "HEAD") != target_commit or file_sha(pack) != pack_sha.lower():
        raise ValueError("Pinned source or native pack mismatch")
    with pack.open("rb") as handle, mmap.mmap(handle.fileno(), 0, access=mmap.ACCESS_READ) as data:
        entries = resource_index(data)
        expected = {name for name in entries if name.startswith(".godot/exported/")}
        if not expected:
            raise ValueError("No prior exported scene payloads")
        seen, caches = set(), set()
        for name in sorted(expected):
            cache_file = (reference / name).parent / "file_cache"
            if cache_file in caches: continue
            rows = []
            for line in cache_file.read_text(encoding="utf-8-sig").splitlines():
                src, md5, timestamp, dest = line.split("::")
                if not src.startswith("res://") or not dest.startswith("res://.godot/exported/"):
                    raise ValueError("Unsupported exported cache path")
                original, output = src.removeprefix("res://"), dest.removeprefix("res://")
                if ".." in Path(original).parts or output not in expected or output in seen:
                    raise ValueError(f"Unexpected exported cache row: {output}")
                before, after = reference / original, target / original
                if not identical(before, after) or hashlib.md5(before.read_bytes()).hexdigest() != md5 or int(before.stat().st_mtime) != int(timestamp):
                    raise ValueError(f"Exported scene source differs: {original}")
                if not (reference / output).is_file() or (reference / output).read_bytes() != payload(data, entries[output]):
                    raise ValueError(f"Exported cache payload differs: {output}")
                remap = f"{original}.remap"
                if remap not in entries or dest not in payload(data, entries[remap]).decode():
                    raise ValueError(f"Exported remap differs: {original}")
                seen.add(output)
                rows.append((before, after, output))
            for before, after, output in rows:
                st = before.stat()
                os.utime(after, ns=(st.st_atime_ns, st.st_mtime_ns))
                copy_verified(reference / output, target / output)
            copy_verified(cache_file, target / cache_file.relative_to(reference))
            caches.add(cache_file)
        if seen != expected:
            raise ValueError("Incomplete exported scene cache")
    return {"exported_payloads": len(seen), "file_cache_records": len(seen), "exported_cache_files": len(caches)}

def prepare(reference, target, pack, reference_commit, target_commit, pack_sha):
    reference, target, pack = (p.resolve() for p in (reference, target, pack))
    if reference == target or reference in target.parents or target in reference.parents:
        raise ValueError("Use two separate isolated checkouts")
    if git(reference, "rev-parse", "HEAD") != reference_commit or git(target, "rev-parse", "HEAD") != target_commit:
        raise ValueError("Pinned source checkout mismatch")
    if file_sha(pack) != pack_sha.lower():
        raise ValueError("Pinned prior PCK mismatch")
    # Ensure target and reference are exactly the same tracked resource trees.
    for prefix in ("art", "content", "data", "shaders", "web", "project.godot", "export_presets.cfg", "default_bus_layout.tres"):
        if git(reference, "rev-parse", f"HEAD:{prefix}") != git(target, "rev-parse", f"HEAD:{prefix}"):
            raise ValueError(f"Resource tree changed: {prefix}")
    # Authenticate every remap and imported payload in the previous official pack
    # before touching target cache. Source .import includes editor-only metadata;
    # exported [remap] intentionally omits [deps]/[params] and unused ETC2 keys.
    with pack.open("rb") as handle, mmap.mmap(handle.fileno(), 0, access=mmap.ACCESS_READ) as data:
        entries = resource_index(data)
        remaps = [path for path in entries if path.endswith(".import")]
        imports = [path for path in entries if path.startswith(".godot/imported/")]
        if not remaps or not imports:
            raise ValueError("Prior pack has no imported assets")
        verified_originals = set()
        for name in remaps:
            fields = remap_fields(payload(data, entries[name]).decode())
            source_fields = remap_fields((reference / name).read_text(encoding="utf-8-sig"))
            if not {"uid", "type", "importer"} <= fields.keys() or any(source_fields.get(k) != v for k, v in fields.items()):
                raise ValueError(f"Reference remap differs: {name}")
            original = name.removesuffix(".import")
            if not identical(reference / original, target / original):
                raise ValueError(f"Source asset differs: {original}")
            verified_originals.add(original)
        for name in imports:
            original = reference / name
            if not original.is_file() or digest(original.read_bytes()) != digest(payload(data, entries[name])):
                raise ValueError(f"Reference imported payload differs: {name}")
    print(f"Verified {len(remaps)} remaps and {len(imports)} imported payloads", file=sys.stderr, flush=True)
    # Full generated sidecars, including untracked ones. Copy only if the
    # associated original exists and is byte-identical; never change source art.
    counts = {"pack_entries": len(entries), "pack_remaps": len(remaps), "pack_import_payloads": len(imports),
              "import_sidecars": 0, "untracked_import_sidecars": 0, "uid_sidecars": 0,
              "cache_files": 0, "timestamps_restored": 0}
    tracked = set(subprocess.check_output(["git", "-C", str(target), "ls-files", "-z"]).decode().split("\0"))
    # Import sidecars live beside project resources. Avoid recursing into generated
    # folders, build outputs, git internals, or user data.
    roots = [name for name in ("art", "content", "data", "scripts", "shaders", "tools", "addons", "web") if (reference / name).is_dir()]
    for directory in roots:
        for sidecar in (reference / directory).rglob("*"):
            if sidecar.suffix not in (".import", ".uid") or not sidecar.is_file():
                continue
            relative = sidecar.relative_to(reference).as_posix()
            original = relative.removesuffix(sidecar.suffix)
            before, after = reference / original, target / original
            if sidecar.suffix == ".import":
                if original not in verified_originals and not identical(before, after):
                    raise ValueError(f"Import source changed/missing: {original}")
                counts["import_sidecars"] += 1
                counts["untracked_import_sidecars"] += relative not in tracked
            else:
                # GDScript bodies may change; their previously assigned UID must
                # remain the same. Do not resurrect deleted source paths.
                if not before.is_file() or not after.is_file():
                    continue
                if (target / relative).is_file() and sidecar.read_text(encoding="utf-8-sig").strip() != (target / relative).read_text(encoding="utf-8-sig").strip():
                    raise ValueError(f"Committed UID differs: {relative}")
                counts["uid_sidecars"] += 1
            copy_verified(sidecar, target / relative)
    print(f"Prepared {counts['import_sidecars']} import and {counts['uid_sidecars']} UID sidecars", file=sys.stderr, flush=True)
    for cached in (reference / ".godot/imported").rglob("*"):
        if cached.is_file():
            copy_verified(cached, target / cached.relative_to(reference))
            counts["cache_files"] += 1
    for relative in (".godot/uid_cache.bin", ".godot/editor/filesystem_cache10", ".godot/global_script_class_cache.cfg", ".godot/.gdignore"):
        if not (reference / relative).is_file():
            raise ValueError(f"Missing required reference metadata: {relative}")
        copy_verified(reference / relative, target / relative)
    print(f"Verified {counts['cache_files']} cache files", file=sys.stderr, flush=True)
    for name in sorted(tracked):
        if not name or Path(name).suffix in (".uid", ".import") or name.startswith(("docs/", "multiplayer/", "tools/", "marketing/", "discord-", ".github/")):
            continue
        before, after = reference / name, target / name
        if identical(before, after):
            st = before.stat()
            os.utime(after, ns=(st.st_atime_ns, st.st_mtime_ns))
            counts["timestamps_restored"] += 1
    counts.update(restore_exported(reference, target, pack, reference_commit, target_commit, pack_sha))
    return {"reference_commit": reference_commit, "target_commit": target_commit,
            "reference_pck_sha256": pack_sha.lower(), "counts": counts,
            "scope": "verified isolated warm cache, not a cold build"}


def main():
    p = argparse.ArgumentParser(description=__doc__)
    for field in ("reference", "target", "pack"):
        p.add_argument("--" + field, type=Path, required=True)
    for field in ("reference-commit", "target-commit", "pack-sha"):
        p.add_argument("--" + field, required=True)
    p.add_argument("--exported-cache-only", action="store_true")
    a = p.parse_args()
    run = restore_exported if a.exported_cache_only else prepare
    print(json.dumps(run(a.reference, a.target, a.pack, a.reference_commit, a.target_commit, a.pack_sha), indent=2))

if __name__ == "__main__":
    main()
