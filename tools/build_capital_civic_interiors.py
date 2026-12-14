from pathlib import Path
from PIL import Image, ImageDraw
import json,sys
p=Path(sys.argv[1]);out=p/'art/capital_civic_interiors';out.mkdir(parents=True,exist_ok=True)
for i,r in enumerate(json.loads("[[\"lebellia_court\",\"Hall of the Crown\",\"hall\",420,-38.1,\"Petition ledger\",\"The public ledger lists petitions from every ward; a blank line is reserved for travelers without a home kingdom.\",\"Council clerk Alderwick\",\"A council hearing begins with the citizen who has been waiting longest.\",\"owl_archivist\",\"916b52\",\"efca85\"],[\"lebellia_exchangehall\",\"Saffron Exchange\",\"market\",372,-4.1,\"Market weights\",\"The posted weights are checked by both stallholders and visitors. A margin reminds merchants that honest measures keep roads open.\",\"Factor Cassia\",\"The capital measures its wealth in safe roads as well as full baskets.\",\"merchant\",\"b88b55\",\"ead2a3\"],[\"lebellia_foundry\",\"Glassbell Foundry\",\"foundry\",468,-4.1,\"Apprentice pattern book\",\"A glassmaker's pattern records the same bell shape in three different materials. The final design has not been chosen.\",\"Glasswright Opal\",\"We polish a bell until it rings true. Nobody needs to rush the first lesson.\",\"turtle_bracken\",\"5f9294\",\"e8bc78\"],[\"lebellia_conservatory\",\"Petalglass Conservatory\",\"garden\",371,48.4,\"Seed register\",\"The register keeps seeds from distant settlements in separate trays, each named for the gardener who brought them.\",\"Seedkeeper Primrose\",\"A kingdom is a garden tended by many hands; we keep some space for unfamiliar seeds.\",\"gatherer\",\"75975d\",\"e2c2d0\"]]")):
 im=Image.open(p/'art/heroes'/f'{r[9]}.png').convert('RGBA').crop((0,0,80,80))
 d=ImageDraw.Draw(im)
 body='#'+r[10];trim='#'+r[11]
 coats=[[(28,44),(51,44),(57,55),(49,68),(40,62),(29,68),(23,55)],[(27,46),(53,46),(58,59),(51,66),(28,66),(22,59)],[(30,45),(50,45),(57,52),(55,66),(40,70),(25,66),(23,52)],[(28,46),(52,46),(58,58),(49,69),(40,64),(29,69),(22,58)]]
 hats=[[(22,24),(29,15),(40,10),(53,15),(58,24)],[(18,24),(28,17),(52,17),(62,24),(48,26),(31,26)],[(23,24),(26,19),(39,13),(52,19),(57,24)],[(22,24),(29,17),(36,12),(44,16),(51,12),(58,24)]]
 d.polygon(coats[i],fill=body,outline='#493a37');d.polygon(hats[i],fill=trim,outline='#493a37')
 d.line((30,49,40,59,51,49),fill=trim,width=2);d.rectangle((36+i,53,39+i,57),fill=trim)
 im.save(out/f'{r[0]}.png',optimize=True)
