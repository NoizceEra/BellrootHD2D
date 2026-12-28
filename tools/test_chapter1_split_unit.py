"""Fast PCK-level split tests: exact membership, byte retention and failure gates."""
import hashlib
import struct
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from split_web_pack import CHAPTER1_SOURCES, read_pack, sources, split_chapter1

def make_pack(path, assets):
    # A valid Godot v3 pack: per-source remap and imported payload.
    header=bytearray(112)
    header[:4]=b'GDPC'
    struct.pack_into("<5I",header,4,3,4,7,2,2)
    index=[]
    out=header
    enc=lambda name: name.encode()+b'\0'*(4-len(name.encode())%4)
    for i,owner in enumerate(sorted(assets)):
        imported=f".godot/imported/test-{i}.res"
        for name,payload in ((owner+'.import',f'[remap]\npath="res://{imported}"\n'.encode()),
                             (imported,('payload:'+owner).encode())):
            name=enc(name)
            offset=len(out)-112
            out+=payload
            index.append(struct.pack("<I",len(name))+name+struct.pack("<QQ",offset,len(payload))+hashlib.md5(payload).digest()+b'\0'*4)
    struct.pack_into("<QQ",out,24,112,len(out))
    out+=struct.pack("<I",len(index))+b''.join(index)
    path.write_bytes(out)

def data_map(path):
    blob=path.read_bytes()
    entries=read_pack(blob)
    return {entry[0]:(source,blob[entry[1]:entry[1]+entry[2]],entry[3])
            for entry,source in zip(entries,sources(blob,entries))}

class Split(unittest.TestCase):
    def test_exact_split(self):
        with tempfile.TemporaryDirectory() as d:
            folder=Path(d)
            boot=folder/'index.pck'
            shared={"art/narration/bed_dusk.ogg","art/prologue/page_1.jpg","art/chapter1/unexpected.jpg","art/models/bell_tower.glb"}
            make_pack(boot, CHAPTER1_SOURCES|shared)
            original=data_map(boot)
            with patch('split_web_pack.preloaded',return_value=set()):
                record=split_chapter1(folder)
            opt=folder/'packs'/record['file']
            core,media=data_map(boot),data_map(opt)
            self.assertFalse(core.keys()&media.keys())
            self.assertEqual(core|media,original)
            self.assertEqual({e[0] for e in media.values()},CHAPTER1_SOURCES)
            self.assertEqual({e[0] for e in core.values()},shared)
            self.assertEqual(record['sha256'],hashlib.sha256(opt.read_bytes()).hexdigest())
    def test_missing_media_rejected_unchanged(self):
        with tempfile.TemporaryDirectory() as d:
            folder=Path(d)
            boot=folder/'index.pck'
            make_pack(boot,CHAPTER1_SOURCES-{'art/chapter1/wheel.jpg'})
            previous=boot.read_bytes()
            with patch('split_web_pack.preloaded',return_value=set()), self.assertRaises(RuntimeError):
                split_chapter1(folder)
            self.assertEqual(boot.read_bytes(),previous)
    def test_hard_preload_rejected_unchanged(self):
        with tempfile.TemporaryDirectory() as d:
            folder=Path(d)
            boot=folder/'index.pck'
            make_pack(boot,CHAPTER1_SOURCES)
            previous=boot.read_bytes()
            with patch('split_web_pack.preloaded',return_value={'art/chapter1/wheel.jpg'}),self.assertRaises(RuntimeError):
                split_chapter1(folder)
            self.assertEqual(boot.read_bytes(),previous)

if __name__=='__main__':
    unittest.main()
