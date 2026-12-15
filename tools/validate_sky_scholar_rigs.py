import pathlib,struct,json,sys
p=pathlib.Path(sys.argv[1])
for f in sorted(p.glob('*.glb')):
 b=f.read_bytes();n=struct.unpack_from('<I',b,12)[0];j=json.loads(b[20:20+n])
 skin=j['skins'][0]; names={j['nodes'][i]['name'] for i in skin['joints']}
 assert {'Torso','Head','Leg0','Leg1','Arm0','Arm1'}<=names,(f,names)
 attrs=j['meshes'][0]['primitives'][0]['attributes']
 assert 'JOINTS_0' in attrs and 'WEIGHTS_0' in attrs
 print(f.stem,'6 expected skin joints and weights PASS')
