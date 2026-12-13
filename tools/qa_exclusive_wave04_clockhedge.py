"""Raster QA and optional transparent pose contact for Wave 3 clockwork and topiary monsters."""
import hashlib
import sys
from pathlib import Path
from PIL import Image

IDS = ('cobblepeck', 'hedge_herald')
SRC = Path(sys.argv[1])
DEST = Path(sys.argv[2])
DEST.mkdir(parents=True, exist_ok=True)
contact = Image.new('RGBA', (128 * 5, 256))
for row, slug in enumerate(IDS):
    path = SRC / (slug+'.png')
    im = Image.open(path)
    assert im.mode == 'RGBA' and im.size == (1920, 1024), (slug, im.mode, im.size)
    hashes = {}
    margin = 128
    def frame(d,c):
        return im.crop((c*128,d*128,(c+1)*128,(d+1)*128))
    for d in range(8):
        for c in range(15):
            cell = frame(d,c)
            alpha = cell.getchannel('A')
            b = alpha.getbbox()
            hist = alpha.histogram()
            assert b and hist[255] > 190 and not sum(hist[1:255]), (slug,d,c,b)
            margins = min(b[0],b[1],128-b[2],128-b[3])
            assert margins >= 2, (slug,d,c,b)
            margin=min(margin,margins)
            hashes[d,c] = hashlib.sha256(cell.tobytes()).digest()
        assert len({hashes[d,c] for c in range(4,10)}) == 6, (slug,d,'gait')
        assert len({hashes[d,c] for c in range(10,14)}) == 4, (slug,d,'attack')
        assert hashes[d,14] != hashes[d,0], (slug,d,'hurt')
    assert len({hashes[d,0] for d in range(8)}) == 8, (slug,'facings')
    for i,d_c in enumerate(((7,0),(2,8),(2,11),(2,12),(2,13))):
        contact.alpha_composite(frame(*d_c),(i*128,row*128))
    print(f'{slug}: 120 cells, binary alpha, minimum margin {margin}, {path.stat().st_size} B')
contact.save(DEST/'ClockHedge_Wave04_Atlas_Contact.png')
