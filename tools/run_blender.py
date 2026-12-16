#!/usr/bin/env python3
"""Run a Bellroot bpy script headless: python tools/run_blender.py tools/render_enemies.py -- imp

Blender is taken from $BLENDER, then PATH, then the studio copy. Nothing is installed.
"""
import os
import shutil
import subprocess
import sys
from pathlib import Path

STUDIO = Path("D:/ai-studio/blender.exe")


def find_blender():
    chosen = os.environ.get("BLENDER")
    if chosen:
        if Path(chosen).is_file():
            return chosen
        sys.exit("run_blender: BLENDER is set to %r but no such file exists." % chosen)
    found = shutil.which("blender") or (str(STUDIO) if STUDIO.is_file() else None)
    if not found:
        sys.exit("run_blender: Blender not found. Set BLENDER to the executable path "
                 "(looked on PATH and at %s)." % STUDIO)
    return found


def main(argv):
    if not argv or not Path(argv[0]).is_file():
        sys.exit(__doc__)
    return subprocess.run([find_blender(), "-b", "--factory-startup", "--python-exit-code", "1",
                           "-P", argv[0], *argv[1:]]).returncode


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
