"""Stamp human and machine readable release identity into the same web export."""
import html
import json
import re
from pathlib import Path

TOKENS = {
    "__BELLROOT_RELEASE_VERSION__": "version",
    "__BELLROOT_RELEASE_TITLE__": "title",
    "__BELLROOT_RELEASE_CHANNEL__": "channel",
    "__BELLROOT_BUILD_LABEL__": "build_label",
}

def release_identity(project: Path, revision: str, hosted: bool = False):
    meta = json.loads((project / "web/release-version.json").read_text(encoding="utf-8"))
    if not re.fullmatch(r"[0-9]{4}\.[0-9]{2}\.[0-9]{2}(?:-rc\.[1-9][0-9]*)?", meta["version"]):
        raise ValueError("Invalid Bellroot release version")
    if meta["channel"] not in ("Release candidate", "Playtest", "Release"):
        raise ValueError("Invalid Bellroot release channel")
    if not meta["title"].strip() or len(meta["title"]) > 80:
        raise ValueError("Invalid Bellroot release title")
    valid = bool(re.fullmatch(r"[0-9a-f]{40}", revision))
    commit = revision if valid else "unknown"
    label = ("Build " + commit[:8]) if hosted and valid else ("Local build " + commit[:8] if valid else "Local build")
    return dict(meta, commit=commit, build_label=label)

def stamp_release_html(source: str, identity: dict, copies: int):
    for token, key in TOKENS.items():
        if source.count(token) != copies:
            raise ValueError("Unexpected release token count: " + token)
        source = source.replace(token, html.escape(identity[key], quote=True))
    return source
