#!/usr/bin/env python3
"""Package a reviewed Godot Windows EXE/PCK pair with offline attribution.

No export, publication, installer, or source-provenance certification happens
here. The caller supplies independent SHA-256 receipts for the actual reviewed
binary and PCK. Only the explicit distribution allowlist is written to a new
ZIP; no source trees, saves, or debug artifacts are added.
"""
import argparse
import hashlib
import html
import json
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import tempfile
import zipfile

PROJECT = Path(__file__).resolve().parents[1]
ENGINE = (4, 7, 2)
FIXED = (2027, 1, 1, 0, 0, 0)
NAMES = {"Bellroot.exe", "Bellroot.pck", "START_HERE.txt", "credits.html",
         "THIRD_PARTY_NOTICES.txt", "OFL.txt", "release-manifest.json"}


def git_blob(project, revision, path):
    if not re.fullmatch(r"[0-9a-f]{40}", revision):
        raise ValueError("A full Git source revision is required")
    return subprocess.check_output(
        ["git", "-C", str(project), "show", f"{revision}:{path}"])


def sha(data):
    return hashlib.sha256(data).hexdigest()


def file_sha(path):
    with path.open("rb") as src:
        return hashlib.file_digest(src, "sha256").hexdigest()


def check_binary(path, expected, kind):
    if not path.is_file() or path.is_symlink():
        raise ValueError(f"{kind} must be a regular reviewed file")
    if not re.fullmatch(r"[0-9a-f]{64}", expected) or file_sha(path) != expected:
        raise ValueError(f"{kind} SHA-256 mismatch")
    with path.open("rb") as src:
        head = src.read(24)
        if kind == "EXE":
            if head[:2] != b"MZ":
                raise ValueError("Expected a Windows PE executable")
            src.seek(0x3c)
            offset = src.read(4)
            if len(offset) != 4:
                raise ValueError("Truncated PE header")
            src.seek(struct.unpack("<I", offset)[0])
            signature = src.read(6)
            if signature != b"PE\0\0\x64\x86":
                raise ValueError("Expected a Windows x86_64 PE executable")
        else:
            if len(head) < 20 or head[:4] != b"GDPC" or struct.unpack_from("<III", head, 8) != ENGINE:
                raise ValueError("Expected Godot 4.7.2 PCK")
    return {"sha256": expected, "bytes": path.stat().st_size}


def offline_notices(project, notice_revision):
    notice = git_blob(project, notice_revision, "web/THIRD_PARTY_NOTICES.txt")
    ofl = git_blob(project, notice_revision, "art/fonts/OFL.txt")
    web_credits = git_blob(project, notice_revision, "web/credits.html").decode("utf-8")
    text = notice.decode("utf-8")
    if (ofl.decode("utf-8") not in text or
            "Copyright (c) 2014-present Godot Engine contributors" not in text or
            "Complete license texts:" not in text or
            "Godot Engine 4.7.2-stable (official)" not in text or
            "SIL Open Font License 1.1" not in text):
        raise ValueError("Incomplete pinned third-party notice")
    # Match the actual reviewed web notice, but use portable same-folder links.
    # No external network, file roots, scripts or web launcher dependencies.
    if web_credits.count('<a href="/">Back to Bellroot</a>') != 1:
        raise ValueError("Unexpected reviewed credits navigation")
    page = web_credits.replace('<a href="/">Back to Bellroot</a>', '')
    for name in ("THIRD_PARTY_NOTICES.txt", "OFL.txt"):
        marker = 'href="/' + name + '"'
        if page.count(marker) != 1:
            raise ValueError("Unexpected reviewed credits download link")
        page = page.replace(marker, 'href="' + name + '"')
    if html.unescape(page.split('<pre id="notices">', 1)[1].split("</pre>", 1)[0]) != text:
        raise ValueError("Credits display does not match complete notice")
    if re.search(r'(?:href|src)="(?:/|https?:|file:)', page) or re.search(r"<script\b", page, re.I):
        raise ValueError("Unexpected absolute or executable credits reference")
    return {"THIRD_PARTY_NOTICES.txt": notice, "OFL.txt": ofl,
            "credits.html": page.encode("utf-8")}


def verify_archive(archive, expected_files, manifest):
    """Check exact flat member list, CRC, byte length and digest after streaming."""
    if set(expected_files) != NAMES - {"release-manifest.json"}:
        raise ValueError("Incomplete expected-file receipt")
    with zipfile.ZipFile(archive) as z:
        if len(z.infolist()) != len(NAMES) or set(z.namelist()) != NAMES:
            raise ValueError("Unexpected, duplicate, or missing distribution files")
        if json.loads(z.read("release-manifest.json")) != manifest:
            raise ValueError("Manifest changed in archive")
        for name, expected in expected_files.items():
            info = z.getinfo(name)
            if info.file_size != expected["bytes"]:
                raise ValueError(f"ZIP member size mismatch: {name}")
            # Reading entire ZipExtFile checks CRC as well as strong digest.
            with z.open(info) as src:
                if hashlib.file_digest(src, "sha256").hexdigest() != expected["sha256"]:
                    raise ValueError(f"ZIP member SHA-256 mismatch: {name}")
    return True


def package(exe, pck, output, source_revision, exe_sha, pck_sha,
            project=PROJECT, notice_revision=None, runtime_repo=None):
    if output.exists() or output.is_symlink() or output.suffix.lower() != ".zip":
        raise ValueError("Use a new .zip output path; never overwrite")
    if not re.fullmatch(r"[0-9a-f]{40}", source_revision):
        raise ValueError("A full reviewed runtime source revision is required")
    # Verify that source identity is a real commit, then read notices from the
    # explicitly pinned reviewed metadata commit (defaults to runtime source).
    runtime_repo = runtime_repo or project
    verified_commit = subprocess.check_output(["git", "-C", str(runtime_repo), "rev-parse",
                                               "--verify", source_revision + "^{commit}"]).decode().strip()
    if verified_commit != source_revision:
        raise ValueError("Runtime source revision is not an exact commit")
    source_tree = subprocess.check_output(["git", "-C", str(runtime_repo), "rev-parse",
                                           "--verify", source_revision + "^{tree}"]).decode().strip()
    notice_revision = notice_revision or source_revision
    metadata = offline_notices(project, notice_revision)
    metadata["START_HERE.txt"] = (
        "Bellroot: World Tree Saga - Windows x86_64\n"
        "Extract the entire archive into a new folder. Keep Bellroot.exe and Bellroot.pck together.\n"
        "Open Bellroot.exe to play. Open credits.html in your browser to read the complete offline credits and licenses.\n"
        "THIRD_PARTY_NOTICES.txt and OFL.txt are the corresponding plain-text files.\n"
        "Runtime source revision: " + source_revision + "\n"
        "This archive's notice inventory is not a claim that every project asset's redistribution rights are cleared.\n"
    ).encode("utf-8")
    files = {
        "Bellroot.exe": check_binary(exe, exe_sha, "EXE"),
        "Bellroot.pck": check_binary(pck, pck_sha, "PCK")}
    files.update({name: {"sha256": sha(data), "bytes": len(data)}
                  for name, data in metadata.items()})
    manifest = {"schema": 1, "platform": "windows-x86_64", "engine": "4.7.2",
                "runtime_source_revision": source_revision, "runtime_source_tree": source_tree,
                "notice_source_revision": notice_revision, "files": files}
    # Build on the same volume. Exclusive publication of the local archive
    # won't replace a pre-existing file even if another process creates it.
    with tempfile.TemporaryDirectory(prefix=".bellroot-native-", dir=output.parent) as temp:
        staged = Path(temp) / "package.zip"
        with zipfile.ZipFile(staged, "w", compression=zipfile.ZIP_STORED) as z:
            for name, path in (("Bellroot.exe", exe), ("Bellroot.pck", pck)):
                info = zipfile.ZipInfo(name, FIXED)
                with z.open(info, "w", force_zip64=True) as dst, path.open("rb") as src:
                    shutil.copyfileobj(src, dst, 1024 * 1024)
            for name, data in sorted(metadata.items()):
                z.writestr(zipfile.ZipInfo(name, FIXED), data)
            z.writestr(zipfile.ZipInfo("release-manifest.json", FIXED),
                       json.dumps(manifest, indent=2, sort_keys=True).encode("utf-8") + b"\n")
        verify_archive(staged, files, manifest)
        # A new archive only; failed checks never publish even a partial ZIP.
        # Hard link is atomic and fails on an existing destination.
        os.link(staged, output)
    return {"archive": str(output), "archive_sha256": file_sha(output),
            "archive_bytes": output.stat().st_size, "verified_members": len(NAMES),
            "manifest": manifest}


def main():
    p = argparse.ArgumentParser(description=__doc__)
    for name in ("exe", "pck", "output"):
        p.add_argument("--" + name, required=True, type=Path)
    for name in ("source-revision", "exe-sha", "pck-sha"):
        p.add_argument("--" + name, required=True)
    p.add_argument("--notice-revision")
    p.add_argument("--runtime-repo", type=Path, help="Read-only Git repository for older pinned runtime source")
    a = p.parse_args()
    print(json.dumps(package(a.exe, a.pck, a.output, a.source_revision,
                             a.exe_sha, a.pck_sha, notice_revision=a.notice_revision, runtime_repo=a.runtime_repo),
                     indent=2))


if __name__ == "__main__":
    main()
