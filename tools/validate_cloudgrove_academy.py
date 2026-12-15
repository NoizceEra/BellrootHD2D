import pathlib,re,json,struct,sys
w=pathlib.Path(sys.argv[1]); c=(w/'scripts/cloudgrove.gd').read_text(); rooms=(w/'scripts/interiors.gd').read_text()
assert 'Rect2(120,14,16,12)' in c and 'Rect2(126,8,4,6)' in c
assert 'Vector3(158,0,-147.1)' in rooms
assert rooms.index('"cloudgrove_academy"')>rooms.index('"lebellia_posthouse"')
rects=[(118,-12,20,20),(126,8,4,6),(120,14,16,12)]
def walk(x,z):return any(a<=x<a+dx and b<=z<b+dz for a,b,dx,dz in rects)
# Route around the house collider via the east side; do not test a path through the building.
route=[(128,6),(128,17),(133,17),(133,23.0),(128,23.0)]
for (x,z),(xx,zz) in zip(route,route[1:]):
 for i in range(101):
  q=i/100; px=x+(xx-x)*q;pz=z+(zz-z)*q
  assert walk(px,pz)
  assert not (124.5<=px<=131.5 and 19.3<=pz<=22.7)
assert not walk(124,11)
for p in sorted((w/'art/cloudgrove_academy').glob('*.glb')):
 b=p.read_bytes();n=struct.unpack_from('<I',b,12)[0];j=json.loads(b[20:20+n])
 prim=j['meshes'][0]['primitives'];assert len(prim)==1 and 'COLOR_0' in prim[0]['attributes'];print(p.stem,'single primitive, vertex colors PASS')
print('Academy source topology, room append, door and 404 sampled route points PASS')
