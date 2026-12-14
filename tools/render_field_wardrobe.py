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
from field_wardrobe_models import orchard_and_fog, marsh_set, face_traits, full_headwear, renaissance, heritage, chimecross_original, regional_original, calling_sets_original, lebellia_armory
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
def fast_primitives():
    # Mesh reuse avoids hundreds of context-sensitive Blender operator calls.
    # Dimensions, primitive resolution and local transform conventions match rh.
    import bmesh
    cache={}
    def mesh_obj(key, make, parent, pos, scale, rgb, glow=False, rot=(0,0,0)):
        full=(key,rgb,glow)
        if full not in cache:
            bm=bmesh.new()
            make(bm)
            mesh=bpy.data.meshes.new("renaissance_"+str(key[0]))
            bm.to_mesh(mesh);bm.free()
            mesh.materials.append(rh.toon(rgb,glow))
            cache[full]=mesh
        o=bpy.data.objects.new(str(key[0]),cache[full])
        bpy.context.collection.objects.link(o)
        o.parent=parent;o.location=pos;o.scale=scale;o.rotation_euler=rot
        return o
    def ball(parent,p,s,rgb,glow=False):
        return mesh_obj(("ball",),lambda bm:bmesh.ops.create_uvsphere(bm,u_segments=20,v_segments=12,radius=1),parent,p,s,rgb,glow)
    def box(parent,p,s,rgb,rot=(0,0,0)):
        return mesh_obj(("box",),lambda bm:bmesh.ops.create_cube(bm,size=1),parent,p,s,rgb,False,rot)
    def cone(parent,p,r1,r2,h,rgb,rot=(0,0,0)):
        radius=max(r1,r2,1e-8);a=r1/radius;b=r2/radius
        return mesh_obj(("cone",a,b),lambda bm:bmesh.ops.create_cone(bm,cap_ends=True,cap_tris=False,segments=18,radius1=a,radius2=b,depth=1),parent,p,(radius,radius,h),rgb,False,rot)
    rh.ball,rh.box,rh.cone=ball,box,cone

def renaissance_rig(pose):
    # Reuse the exact stock body builder and pivot definitions. Avoid creating
    # and deleting every stock equipment model just to render new equipment.
    def body_only(source):
        marker='    claim("body")'
        assert source.count(marker)==1
        return source.replace(marker,marker+"""
    if pose_name=="shoot":
        r["bow"]=pivot(r["hand_l"],(0,-.08,.04))
        r["arrow"]=pivot(r["bow"],(0,0,0))
    return r,layers
""",1).split('# "-- crown cape"')[0]
    return local_module("_renaissance_stock_body","render_layers.py",body_only).build(pose)

def geometry_check(sc,rig,kind,groups,pose):
    # Evaluate real rig transforms at every animation frame, without a GPU render.
    cam=sc.camera
    axes=cam.rotation_euler.to_matrix()
    right=np.array(axes@Vector((1,0,0))); up=np.array(axes@Vector((0,1,0)))
    origin=np.array(cam.location); scale=W/cam.data.ortho_scale
    meshes=[]
    for key,objects in groups.items():
        for o in objects:
            verts=np.empty(len(o.data.vertices)*3,dtype=np.float32)
            o.data.vertices.foreach_get("co",verts)
            meshes.append((key,o,verts.reshape(-1,3)))
    bad={};count=0
    for d in range(8):
        rig["root"].rotation_euler=(0,0,d*math.pi/4)
        for col in range(COLS):
            rh.pose(rig,kind,col)
            bpy.context.view_layer.update()
            bounds={}
            for key,o,v in meshes:
                m=np.array(o.matrix_world)
                p=v@m[:3,:3].T+m[:3,3]-origin
                x=p@right*scale+W/2
                y=p@up*scale+H/2
                ext=(float(x.min()),float(y.min()),float(x.max()),float(y.max()))
                if key in bounds:
                    q=bounds[key];ext=(min(q[0],ext[0]),min(q[1],ext[1]),max(q[2],ext[2]),max(q[3],ext[3]))
                bounds[key]=ext
            for key,(x0,y0,x1,y1) in bounds.items():
                count+=1
                if min(x0,y0)<0 or x1>W or y1>H:
                    bad.setdefault(key,[]).append((d,col,tuple(round(z,2) for z in (x0,y0,x1,y1))))
    print("REN06_GEOMETRY",pose,"frames",count,"overflow",{k:(len(v),v[:2]) for k,v in bad.items()},flush=True)
    return not bad

def render_batched(sc,rig,kind,groups,pose,output,batch):
    # Many independent animation frames in one orthographic render. Each tile
    # keeps the stock camera's scale and depth; no auto-shifting or resizing.
    order=list(groups)
    count=len(order)
    pad=10;tile=W+pad*2
    nc=math.ceil(math.sqrt(count*batch));nr=math.ceil(count*batch/nc)
    cam=sc.camera;axes=cam.rotation_euler.to_matrix()
    right=axes@Vector((1,0,0));up=axes@Vector((0,1,0))
    cell=cam.data.ortho_scale*tile/W
    cam.data.ortho_scale=cell*nc
    sc.render.resolution_x=tile*nc;sc.render.resolution_y=tile*nr
    placements=[];frames=[(d,c) for d in range(8) for c in range(COLS)]
    for f in range(batch):
        entries=[]
        for k,key in enumerate(order):
            row,col=divmod(f*count+k,nc)
            shift=Matrix.Translation(right*(cell*(col+.5-nc/2))+up*(cell*(nr/2-row-.5)))
            clones=[]
            for src in groups[key]:
                copy=src.copy();copy.parent=None;copy.hide_render=False
                sc.collection.objects.link(copy)
                clones.append((src,copy,shift))
            entries.append((key,col,row,clones))
        placements.append(entries)
    out=Path(output).resolve();out.mkdir(parents=True,exist_ok=True)
    sheets={k:[np.zeros((H*8,W*COLS,4),dtype=np.float32) for _ in range(2)] for k in order}
    depth=rl.depth_material();stage=sc.view_layers[0]
    with tempfile.TemporaryDirectory(prefix=f"bellroot_batch_{pose}_") as td:
        tmp=Path(td)/"tile.png"
        for base in range(0,len(frames),batch):
            current=frames[base:base+batch]
            for f,entries in enumerate(placements):
                if f>=len(current):
                    for _,_,_,clones in entries:
                        for _,copy,_ in clones:copy.hide_render=True
                    continue
                d,c=current[f]
                rig["root"].rotation_euler=(0,0,d*math.pi/4)
                rh.pose(rig,kind,c)
                # The hidden body is only a pose reference.
                for o in rig["eyes"]+rig["lids"]:o.hide_render=True
                bpy.context.view_layer.update()
                for _,_,_,clones in entries:
                    for src,copy,shift in clones:copy.matrix_world=shift@src.matrix_world
            for i,mat in enumerate((None,depth)):
                data=read_pass(sc,stage,tmp,mat)
                for f,(d,c) in enumerate(current):
                    for key,x,y,_ in placements[f]:
                        bx,by=x*tile,(nr-1-y)*tile
                        cell_data=data[by:by+tile,bx:bx+tile]
                        mask=cell_data[...,3]>.5
                        yy,xx=np.nonzero(mask)
                        if len(xx)==0:raise ValueError(f"Empty {pose} {key} {d} {c} pass {i}")
                        if xx.min()<pad or yy.min()<pad or xx.max()>=pad+W or yy.max()>=pad+H:
                            raise ValueError(f"Registration overflow {pose} {key} {d} {c} pass {i}: {(xx.min(),yy.min(),xx.max(),yy.max())}")
                        sy,sx=(7-d)*H,c*W
                        sheets[key][i][sy:sy+H,sx:sx+W]=cell_data[pad:pad+H,pad:pad+W]
            print("REN06_BATCH",pose,min(base+batch,len(frames)),len(frames),flush=True)
    for key,(color,z) in sheets.items():
        if not np.array_equal(color[...,3],z[...,3]):
            raise ValueError(f"Alpha mismatch {pose} {key}")
        rl.save(color,str(out/f"{pose}_{key}.png"))
        rl.save(z,str(out/f"{pose}_{key}_d.png"))
    print("REN06_BATCH_COMPLETE",pose,len(order),len(frames),flush=True)

def render_pose(pose,probe,repair,output,collection="classic",check_only=False,batch=1):
    sc=rh.setup_scene()
    if collection!="classic":fast_primitives()
    rig,stock=renaissance_rig(pose) if collection!="classic" else rl.build(pose)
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
    if collection!="classic":
        model={"renaissance":renaissance,"heritage":heritage,"chimecross-original":chimecross_original,"regional-original":regional_original,"calling-sets-original":calling_sets_original,"lebellia-armory":lebellia_armory}[collection]
        model.build(rig,label,rh,pose)
        order=list(groups)
        expected={key for slot,entries in model.ITEMS.items() for key in entries if slot!="staff" or model.WEAPONS[key]==pose}
        assert set(order)==expected,(order,expected)
        assert not repair,"Renaissance repair must use its own output"
    else:
        for module in (orchard_and_fog,marsh_set,face_traits,full_headwear):module.build(rig,label,rh)
        groups["covered-body-base"]=[o for o in stock["body"] if not ancestry(o,rig["head"])]
        order=[k for k in groups if pose=="cast" or k not in STAVES]
        assert len(order)==(23 if pose=="cast" else 20),order
    print("GEOMETRY_BUILT",pose,len(groups),sum(len(v) for v in groups.values()),flush=True)
    if check_only:
        return geometry_check(sc,rig,kind,groups,pose)
    for o in seen:o.hide_render=True
    if collection!="classic" and batch>1 and not probe:
        return render_batched(sc,rig,kind,groups,pose,output,batch)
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
    out=Path(output).resolve() if output else (stock_out if not probe else ROOT/"tmp_wardrobe_probe")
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
                        if (x0,y0)!=(pad,pad):
                            if collection!="classic":
                                raise ValueError(f"Registration overflow: {pose} {k} {d} {col} {(x0-pad,y0-pad)}")
                            touched[k].append((d,col,x0-pad,y0-pad))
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
    parser.add_argument("--collection",choices=("classic","renaissance","heritage","chimecross-original","regional-original","calling-sets-original","lebellia-armory"),default="classic")
    parser.add_argument("--geometry-check",action="store_true")
    parser.add_argument("--batch-frames",type=int,choices=(1,4,6,8),default=1)
    parsed=parser.parse_args(sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else [])
    pairs=[tuple(map(int,arg.split(":"))) for arg in parsed.repair]
    assert not pairs or parsed.pose,"A repair needs an explicit pose"
    if parsed.collection!="classic" and not parsed.out_dir:parser.error("Renaissance requires isolated --out-dir")
    ok=True
    for pose in ((parsed.pose,) if parsed.pose else rl.POSES):
        result=render_pose(pose,parsed.probe,pairs,parsed.out_dir,parsed.collection,parsed.geometry_check,parsed.batch_frames)
        if parsed.geometry_check:ok=bool(result) and ok
    if parsed.geometry_check and not ok:raise RuntimeError("Registration geometry overflow")
