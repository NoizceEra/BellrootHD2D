"""Validate isolated Renaissance art before it can enter the live catalog.
Usage: python tools/validate_renaissance_wardrobe.py <dir> [--probe]
"""
import argparse, ast
from pathlib import Path
from PIL import Image
import numpy as np

ROOT=Path(__file__).resolve().parents[1]
POSES=("cast","melee","heavy","shoot")
PROBE={(0,0),(1,5),(3,10)}
def manifest(collection="renaissance"):
    tree=ast.parse((ROOT/"tools/field_wardrobe_models"/(collection+".py")).read_text(encoding="utf-8"))
    data={}
    for node in tree.body:
        if isinstance(node,ast.Assign):
            for target in node.targets:
                if isinstance(target,ast.Name) and target.id in ("ITEMS","WEAPONS"):
                    data[target.id]=ast.literal_eval(node.value)
    return data
def expected(collection="renaissance"):
    m=manifest(collection)
    return {(pose,key) for pose in POSES for slot,entries in m["ITEMS"].items() for key in entries if slot!="staff" or m["WEAPONS"][key]==pose}
def verify(folder,probe=False,poses=POSES,collection="renaissance"):
    pairs={p for p in expected(collection) if p[0] in poses}
    frames=PROBE if probe else {(d,c) for d in range(8) for c in range(15)}
    failures=[]; checked=0
    for pose,key in sorted(pairs):
        stem=folder/(pose+"_"+key)
        paths=[Path(str(stem)+suffix+".png") for suffix in ("","_d")]
        if not all(p.is_file() for p in paths):
            failures.append(f"{pose}/{key}: missing pair");continue
        with Image.open(paths[0]) as im: color=np.asarray(im.convert("RGBA"))
        with Image.open(paths[1]) as im: depth=np.asarray(im.convert("RGBA"))
        if color.shape!=(640,1200,4) or depth.shape!=color.shape:
            failures.append(f"{pose}/{key}: invalid dimensions");continue
        for d in range(8):
            for c in range(15):
                a=color[d*80:(d+1)*80,c*80:(c+1)*80]
                z=depth[d*80:(d+1)*80,c*80:(c+1)*80]
                mask=a[:,:,3]>127; zm=z[:,:,3]>127
                if not np.array_equal(mask,zm):
                    failures.append(f"{pose}/{key}/{d}/{c}: depth mask mismatch")
                if (d,c) not in frames:
                    if mask.any():failures.append(f"{pose}/{key}/{d}/{c}: unexpected probe frame")
                    continue
                if not mask.any():
                    failures.append(f"{pose}/{key}/{d}/{c}: blank");continue
                if np.all(z[:,:,0][mask]==0) or np.all(z[:,:,0][mask]==255):
                    failures.append(f"{pose}/{key}/{d}/{c}: invalid depth")
                checked+=1
    print(f"REN06_ASSET_VALIDATION pairs={len(pairs)} frame_pairs={checked} failures={len(failures)}")
    for fail in failures[:30]:print(fail)
    if failures:raise SystemExit(1)
def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("folder",type=Path)
    parser.add_argument("--probe",action="store_true")
    parser.add_argument("--pose",choices=POSES,action="append")
    parser.add_argument("--collection",choices=("renaissance","heritage"),default="renaissance")
    args=parser.parse_args()
    verify(args.folder,args.probe,args.pose or POSES,args.collection)
if __name__=="__main__":main()
