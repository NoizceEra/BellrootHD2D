#!/usr/bin/env python3
"""Audit foundry kit GLBs: COLOR_0 presence, non-white colour, size, tris.

Foundry kits carry colour only in COLOR_0 (white baseColorFactor); a kit
built without COLOR_0 renders grey/white in game. This scans every
art/models/<kit>/*.glb without needing a Godot import, so a colourless
kit fails here instead of shipping. Exit 1 if any kit GLB lacks COLOR_0
or is all-white. Also reports meshopt/quantization extensions so the
packed-kit rollout stays visible.

Usage: python3 tools/glb_color_audit.py [--json]
"""
import json
import struct
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MODELS = ROOT / "art" / "models"


def read_glb(path):
    data = path.read_bytes()
    magic, _ver, _len = struct.unpack_from("<III", data, 0)
    if magic != 0x46546C67:
        raise ValueError("not a GLB")
    clen, ctype = struct.unpack_from("<II", data, 12)
    if ctype != 0x4E4F534A:
        raise ValueError("first chunk is not JSON")
    return json.loads(data[20:20 + clen]), data


COMP = {5126: ("f", 4), 5123: ("H", 2), 5121: ("B", 1), 5125: ("I", 4)}


def color_accessor_range(gltf, data):
    """(found, min_rgb, decodable) decoding COLOR_0 from the BIN chunk.

    Accessor min/max is only stored for POSITION, so colours must be read
    from the buffer (interleaved strides included). Meshopt-compressed
    bufferViews are not decodable here; those report decodable=False and
    colour is verified by the Godot vertex-colour smoke instead.
    """
    lo = [1.0, 1.0, 1.0]
    found = False
    # BIN chunk follows the JSON chunk.
    clen, _ct = struct.unpack_from("<II", data, 12)
    off = 20 + clen
    bin_off = None
    if off + 8 <= len(data):
        blen, btype = struct.unpack_from("<II", data, off)
        if btype == 0x004E4942:
            bin_off = off + 8
    for mesh in gltf.get("meshes", []):
        for prim in mesh.get("primitives", []):
            idx = prim.get("attributes", {}).get("COLOR_0")
            if idx is None:
                continue
            found = True
            acc = gltf["accessors"][idx]
            bv = gltf["bufferViews"][acc["bufferView"]]
            if "EXT_meshopt_compression" in bv.get("extensions", {}):
                return True, lo, False
            fmt, size = COMP[acc["componentType"]]
            comps = 4 if acc["type"] == "VEC4" else 3
            stride = bv.get("byteStride", size * comps)
            base = bin_off + bv.get("byteOffset", 0) + acc.get("byteOffset", 0)
            scale = 1.0
            if acc.get("normalized"):
                scale = 1.0 / (65535 if size == 2 else 255)
            for v in range(acc["count"]):
                vals = struct.unpack_from("<" + fmt * comps, data, base + v * stride)
                for i in range(3):
                    lo[i] = min(lo[i], vals[i] * scale)
    return found, lo, True


def tris(gltf):
    total = 0
    for mesh in gltf.get("meshes", []):
        for prim in mesh.get("primitives", []):
            if "indices" in prim:
                total += gltf["accessors"][prim["indices"]]["count"] // 3
            elif "POSITION" in prim.get("attributes", {}):
                total += gltf["accessors"][prim["attributes"]["POSITION"]]["count"] // 3
    return total


def main():
    kits = sorted(p for p in MODELS.iterdir() if p.is_dir())
    rows, failures = [], []
    tot_bytes = tot_tris = tot_files = packed = 0
    for kit in kits:
        kb = kt = kf = 0
        for glb in sorted(kit.glob("*.glb")):
            gltf, data = read_glb(glb)
            has_color, lo, decodable = color_accessor_range(gltf, data)
            exts = gltf.get("extensionsUsed", [])
            is_packed = "EXT_meshopt_compression" in exts
            packed += is_packed
            rel = glb.relative_to(ROOT).as_posix()
            if not has_color:
                failures.append(rel + ": no COLOR_0")
            elif decodable and all(v >= 0.98 for v in lo):
                failures.append(rel + ": COLOR_0 all white (min %s)" % lo)
            kb += len(data)
            kt += tris(gltf)
            kf += 1
        if kf:
            rows.append((kit.name, kf, kb, kt))
            tot_bytes += kb
            tot_tris += kt
            tot_files += kf
    if "--json" in sys.argv:
        print(json.dumps({
            "kits": [{"kit": k, "files": f, "bytes": b, "tris": t}
                     for k, f, b, t in rows],
            "total_files": tot_files, "total_bytes": tot_bytes,
            "total_tris": tot_tris, "meshopt_packed": packed,
            "failures": failures,
        }, indent=1))
    else:
        for k, f, b, t in rows:
            print("%-28s %3d glb %8.1f KB %7d tris" % (k, f, b / 1024, t))
        print("TOTAL %d kits, %d glb, %.1f MB, %d tris, %d meshopt-packed"
              % (len(rows), tot_files, tot_bytes / 1048576, tot_tris, packed))
        for f in failures:
            print("FAIL", f)
        print("glb_color_audit: %d failures" % len(failures))
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
