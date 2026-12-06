"""Render native 8-direction/15-frame modular color and depth sprites using tiled Blender renders.
Usage: blender -b --factory-startup -P tools/render_field_wardrobe.py -- [pose] [--probe]
"""
from pathlib import Path
import argparse, math, sys, tempfile, types
sys.dont_write_bytecode=True
import bpy, numpy as np
from mathutils import Matrix, Vector


ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/"tools"))
from field_wardrobe_models import orchard_and_fog, marsh_set, face_traits, full_headwear
def local_module(name,filename,adapt):
    m=types.ModuleType(name)
    path=ROOT/"tools"/filename
    m.__file__=str(path)
    sys.modules[name]=m
    exec(compile(adapt(path.read_text(encoding="utf-8-sig")),str(path),"exec"),m.__dict__)
    return m
def hero_compat(source):
    try:
        bpy.context.scene.render.engine="BLENDER_EEVEE_NEXT"
    except TypeError:
        source=source.replace('"BLENDER_EEVEE_NEXT"','"BLENDER_EEVEE"')
    return source.replace("    sc.eevee.taa_render_samples = 1",
        "    if hasattr(sc.eevee, 'taa_render_samples'): sc.eevee.taa_render_samples = 1")
rh=local_module("render_heroes","render_heroes.py",hero_compat)
rl=local_module("_stock_layers","render_layers.py",lambda s:s.split('# "-- crown cape"')[0])
W,H,COLS=rh.W,rh.H,rh.COLS
STAVES={"rootbound-staff","tidebell-staff","foxfire-staff"}
def ancestry(o,root):
    while o is not None:
        if o==root:return True
        o=o.parent
    return False
def read_pass(sc,stage,tmp,depth):
    stage.material_override=depth
    sc.render.filepath=str(tmp)
    bpy.ops.render.render(write_still=True)
    img=bpy.data.images.load(str(tmp),check_existing=False)
    res=np.empty(len(img.pixels),dtype=np.float32)
    img.pixels.foreach_get(res)
    res=res.reshape(sc.render.resolution_y,sc.render.resolution_x,4)
    bpy.data.images.remove(img)
    solid=res[...,3]>.5
    res[~solid]=0
    res[solid,3]=1
    return res
def render_pose(pose,probe,repair,output):
    sc=rh.setup_scene()
    rig,stock=rl.build(pose)
    kind=rl.POSES[pose][0]
    for key,objects in stock.items():
        if key!="body":
            for o in objects:bpy.data.objects.remove(o,do_unlink=True)
    seen=set(stock["body"]); groups={}
    def label(name):
        obs=[o for o in bpy.data.objects if o.type=="MESH" and o not in seen]
        if not obs:raise ValueError(f"empty geometry group: {name}")
        groups[name]=obs
        seen.update(obs)
    for module in (orchard_and_fog,marsh_set,face_traits,full_headwear):module.build(rig,label,rh)
    groups["covered-body-base"]=[o for o in stock["body"] if not ancestry(o,rig["head"])]
    order=[k for k in groups if pose=="cast" or k not in STAVES]
    assert len(order)==(23 if pose=="cast" else 20),order
    for o in seen:o.hide_render=True
    # Camera-plane translation keeps the precise original Z-depth and pixel scale.
    nc=5; nr=math.ceil(len(order)/nc)
    pad=10; tile_w=W+2*pad; tile_h=H+2*pad
    cam=sc.camera; scale=cam.data.ortho_scale
    axes=cam.rotation_euler.to_matrix()
    right=axes@Vector((1,0,0)); up=axes@Vector((0,1,0))
    sc.render.resolution_x=tile_w*nc; sc.render.resolution_y=tile_h*nr
    cell_scale=scale*tile_w/W
    cam.data.ortho_scale=cell_scale*nc
    offsets=[]; tiles=[]
    for n,k in enumerate(order):
        y,x=divmod(n,nc)
        shift=Matrix.Translation(right*(cell_scale*(x+.5-nc/2))+up*(cell_scale*(nr/2-y-.5)))
        offsets.append((x,y))
        for original in groups[k]:
            obj=original.copy()
            obj.parent=None; obj.hide_render=False
            sc.collection.objects.link(obj)
            tiles.append((original,obj,shift))
    depth=rl.depth_material()
    stage=sc.view_layers[0]
    stock_out=ROOT/"art"/"field_wardrobe"
    out=Path(output) if output else (stock_out if not probe else ROOT/"tmp_wardrobe_probe")
    out.mkdir(parents=True,exist_ok=True)
    def source_sheet(k,suffix):
        if not repair:
            return np.zeros((H*8,W*COLS,4),dtype=np.float32)
        im=bpy.data.images.load(str(stock_out/f"{pose}_{k}{suffix}.png"),check_existing=False)
        pixels=np.empty(len(im.pixels),dtype=np.float32)
        im.pixels.foreach_get(pixels)
        bpy.data.images.remove(im)
        return pixels.reshape(H*8,W*COLS,4)
    sheets={k:[source_sheet(k,""),source_sheet(k,"_d")] for k in order}
    frames=repair or ([(0,0),(1,5),(3,10)] if probe else [(d,col) for d in range(8) for col in range(COLS)])
    touched={k:[] for k in order}
    with tempfile.TemporaryDirectory(prefix=f"bellroot_{pose}_") as td:
        tmp=Path(td)/"tile.png"
        for d,col in frames:
            rig["root"].rotation_euler=(0,0,d*math.pi/4)
            rh.pose(rig,kind,col)
            # Pose only changes the stock head mesh hide states. Restore stock visibility
            # after posing because the original, untiled rig must never reach the image.
            for original in stock["body"]:original.hide_render=True
            bpy.context.view_layer.update()
            for source,copy,shift in tiles:copy.matrix_world=shift@source.matrix_world
            crop_for={}
            for i,mat in enumerate((None,depth)):
                data=read_pass(sc,stage,tmp,mat)
                for k,(x,y) in zip(order,offsets):
                    bx,by=x*tile_w,(nr-1-y)*tile_h
                    tile=data[by:by+tile_h,bx:bx+tile_w]
                    if i==0:
                        yy,xx=np.nonzero(tile[...,3]>.5)
                        if len(xx)==0: raise ValueError(f"Empty frame: {pose} {k} {d} {col}")
                        # Keep the stock registration unless a rare attack or stride
                        # overhang crosses the native canvas, then move the crop by
                        # the smallest offset needed to keep the entire piece.
                        x0=max(0,min(int(xx.min()),max(pad,int(xx.max())-W+1)))
                        y0=max(0,min(int(yy.min()),max(pad,int(yy.max())-H+1)))
                        if xx.max()>=x0+W or yy.max()>=y0+H:
                            raise ValueError(f"Gear larger than canvas: {pose} {k} {d} {col}")
                        crop_for[k]=(x0,y0)
                        if (x0,y0)!=(pad,pad):touched[k].append((d,col,x0-pad,y0-pad))
                    x0,y0=crop_for[k]
                    sy,sx=(7-d)*H,col*W
                    sheets[k][i][sy:sy+H,sx:sx+W]=tile[y0:y0+H,x0:x0+W]
            if col==14:print("FIELD WARDROBE",pose,"direction",d+1,"of 8",flush=True)
    for k,(c,z) in sheets.items():
        rl.save(c,str(out/f"{pose}_{k}.png"))
        rl.save(z,str(out/f"{pose}_{k}_d.png"))
    print("FIELD WARDROBE COMPLETE",pose,len(order),len(frames),"border frames:",{k:v for k,v in touched.items() if v},flush=True)

if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("pose",nargs="?",choices=tuple(rl.POSES))
    parser.add_argument("--probe",action="store_true")
    parser.add_argument("--repair",nargs="*",default=[])
    parser.add_argument("--out-dir")
    parsed=parser.parse_args(sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else [])
    pairs=[tuple(map(int,arg.split(":"))) for arg in parsed.repair]
    assert not pairs or parsed.pose,"A repair needs an explicit pose"
    for pose in ((parsed.pose,) if parsed.pose else rl.POSES):render_pose(pose,parsed.probe,pairs,parsed.out_dir)
