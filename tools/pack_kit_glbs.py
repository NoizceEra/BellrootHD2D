#!/usr/bin/env python3
"""Pack foundry kit GLBs smaller without breaking Godot 4.7.2 import.

Proven 2026-12-18 (docs/COLOR_AND_OPTIMIZATION.md): Godot 4.7.2's glTF
importer rejects both EXT_meshopt_compression and KHR_mesh_quantization
(import writes valid=false), so plain `gltfpack -cc` output will not load.

What does work: `gltfpack -vpf` (float positions, no node transform --
scenery.mesh_of() discards node transforms) quantizes normals to
normalized bytes and COLOR_0 to normalized ubytes. Those are core glTF
attribute types; only gltfpack's KHR_mesh_quantization declaration blocks
Godot. This script packs, strips that declaration after verifying every
accessor is a core type, and checks tris/bounds/COLOR_0 are preserved.

Usage: GLTFPACK=/path/to/gltfpack python3 tools/pack_kit_glbs.py <kit_dir>...
"""
import json
import os
import struct
import subprocess
import sys
import tempfile
from pathlib import Path

# Core glTF accessor component types Godot imports without extensions.
CORE_TYPES = {5120, 5121, 5122, 5123, 5125, 5126}


def read_glb(path):
    data = Path(path).read_bytes()
    clen, _ct = struct.unpack_from("<II", data, 12)
    return json.loads(data[20:20 + clen]), data


def write_glb(path, gltf, data):
    clen, _ct = struct.unpack_from("<II", data, 12)
    rest = data[20 + clen:]
    js = json.dumps(gltf, separators=(",", ":")).encode()
    js += b" " * ((4 - len(js) % 4) % 4)
    total = 12 + 8 + len(js) + len(rest)
    out = struct.pack("<III", 0x46546C67, 2, total)
    out += struct.pack("<II", len(js), 0x4E4F534A) + js + rest
    Path(path).write_bytes(out)


def summary(gltf):
    tris = 0
    bounds = None
    has_color = True
    for mesh in gltf.get("meshes", []):
        for prim in mesh.get("primitives", []):
            tris += gltf["accessors"][prim["indices"]]["count"] // 3
            pos = gltf["accessors"][prim["attributes"]["POSITION"]]
            bounds = (pos["min"], pos["max"])
            has_color = has_color and "COLOR_0" in prim["attributes"]
    return tris, bounds, has_color


def already_packed(gltf):
    """Packed form: COLOR_0 stored as normalized ubytes (5121)."""
    for mesh in gltf.get("meshes", []):
        for prim in mesh.get("primitives", []):
            acc = gltf["accessors"][prim["attributes"]["COLOR_0"]]
            if acc["componentType"] != 5121:
                return False
    return True


def pack_one(path, gltfpack):
    before, _ = read_glb(path)
    if already_packed(before):
        size = Path(path).stat().st_size
        print("%s already packed, skipped" % path)
        return size, size
    tris0, bounds0, color0 = summary(before)
    size0 = Path(path).stat().st_size
    with tempfile.NamedTemporaryFile(suffix=".glb", delete=False) as tmp:
        tmp_path = tmp.name
    try:
        subprocess.run([gltfpack, "-i", str(path), "-o", tmp_path, "-vpf"],
                       check=True, capture_output=True)
        gltf, data = read_glb(tmp_path)
        # Only strip the declaration if nothing actually needs it:
        # every accessor a core type, no meshopt bufferViews, no node
        # transform carrying quantization scale/offset.
        assert all(a["componentType"] in CORE_TYPES for a in gltf["accessors"])
        assert all("EXT_meshopt_compression" not in bv.get("extensions", {})
                   for bv in gltf["bufferViews"])
        assert all("scale" not in n and "translation" not in n
                   for n in gltf.get("nodes", []))
        for key in ("extensionsUsed", "extensionsRequired"):
            if key in gltf:
                gltf[key] = [e for e in gltf[key]
                             if e != "KHR_mesh_quantization"]
                if not gltf[key]:
                    del gltf[key]
        def norm(o):
            if isinstance(o, float):
                return round(o, 6)
            if isinstance(o, dict):
                return {k: norm(v) for k, v in o.items()}
            if isinstance(o, list):
                return [norm(v) for v in o]
            return o
        assert norm(gltf.get("materials")) == norm(before.get("materials")), path
        tris1, bounds1, color1 = summary(gltf)
        assert tris0 == tris1, (path, tris0, tris1)
        assert color0 == color1 and color1, path
        drift = max(abs(a - b) for pair in zip(bounds0, bounds1)
                    for a, b in zip(*pair))
        assert drift < 0.001, (path, drift)
        write_glb(path, gltf, data)
    finally:
        os.unlink(tmp_path)
    size1 = Path(path).stat().st_size
    print("%s %d -> %d bytes (-%.1f%%)" % (path, size0, size1,
                                           100 * (1 - size1 / size0)))
    return size0, size1


def main():
    gltfpack = os.environ.get("GLTFPACK", "gltfpack")
    total0 = total1 = 0
    for arg in sys.argv[1:]:
        for glb in sorted(Path(arg).glob("*.glb")):
            try:
                s0, s1 = pack_one(glb, gltfpack)
            except AssertionError as e:
                # e.g. gltfpack would drop degenerate tris: leave the
                # original untouched rather than change geometry.
                print("SKIP (assert) %s" % (e,))
                s0 = s1 = glb.stat().st_size
            total0 += s0
            total1 += s1
    print("TOTAL %d -> %d bytes (-%.1f%%)" % (total0, total1,
                                              100 * (1 - total1 / total0)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
