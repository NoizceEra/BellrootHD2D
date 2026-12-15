import struct,json,pathlib,hashlib,sys
p=pathlib.Path(sys.argv[1]); rows=json.loads((p/'manifest.json').read_text())
assert len(rows)==8
hashes=set()
for r in rows:
 f=p/(r['id']+'.glb'); b=f.read_bytes(); magic,version,n=struct.unpack_from('<4sII',b)
 assert magic==b'glTF' and version==2 and n==len(b)==r['bytes']
 size,typ=struct.unpack_from('<II',b,12); assert typ==0x4e4f534a
 doc=json.loads(b[20:20+size]); primitives=[x for m in doc['meshes'] for x in m['primitives']]
 assert len(primitives)==1
 a=primitives[0]['attributes']; assert 'COLOR_0' in a and 'NORMAL' in a
 tri=doc['accessors'][primitives[0]['indices']]['count']//3; assert 0<tri<=6500 and tri==r['triangles']
 bounds=doc['accessors'][a['POSITION']]
 assert 1.50<bounds['max'][1]-bounds['min'][1]<1.60
 h=hashlib.sha256(b).hexdigest(); assert h not in hashes;hashes.add(h)
 print(r['id'],tri,len(b),h)
print('8/8 GLB structure, distinct hashes, vertex colors, normals, height and triangle budget PASS')
