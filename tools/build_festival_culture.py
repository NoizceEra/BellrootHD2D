"""Original festival costumes and instrumental loops. No external music samples.
Garments are new pixel geometry painted on existing character anatomy/pose art.
Only four front-facing frames are exported: performers are stage NPCs, not equipment.
"""
from pathlib import Path
from PIL import Image, ImageDraw
import math, array, wave, subprocess, tempfile, hashlib, json, sys
ROOT=Path(sys.argv[1]); OUT=Path(sys.argv[2])
ART=OUT/'art/festival'; ART.mkdir(parents=True,exist_ok=True)
# id, original anatomical source, textile shape, palette (outline, body, light), headpiece
COSTUMES=[
 ('acorn_fiddler','farmer','petalcoat',('#392a31','#c76c43','#ffcc75'),'acorn'),
 ('seed_dancer','brewer','scalloped',('#2c493e','#74b59a','#f1e5a0'),'flower'),
 ('chorus_harpist','npc_lebellia_skip','splitmantle',('#442e58','#9767ac','#e6d3f3'),'diadem'),
 ('silk_dancer','owl_archivist','wingcape',('#34324e','#b64e78','#ffdfae'),'fan'),
 ('wind_flutist','owl_wayfinder','windmantle',('#324e72','#54a6c5','#d5f6ec'),'feather'),
 ('ribbon_dancer','gatherer','ribbons',('#4a345c','#b387d8','#f5d692'),'ribbon'),
 ('reed_piper','turtle_talla','reedcoat',('#304f47','#458a76','#f7df9b'),'shell'),
 ('lily_dancer','turtle_talla','lilyskirt',('#583b63','#d090b7','#f6efe1'),'lily'),
 ('glow_drummer','npc_underroot_fen','quilt',('#3e3036','#a76e47','#88e3bf'),'lamp'),
 ('lantern_dancer','npc_underroot_pip','lanternrobe',('#323b51','#6f95c4','#ffce7a'),'star')]
def outfit(d,kind,head,c,y):
 a,b,h=c
 def poly(pts,fill=b):d.polygon(pts,fill=fill,outline=a)
 # A new silhouette for every performer. Keep eyes and species anatomy unpainted.
 if kind=='petalcoat':
  poly([(28,47+y),(51,47+y),(55,61+y),(48,68+y),(40,63+y),(33,69+y),(24,61+y)])
  for x in (32,40,48):d.line((x,49+y,x-2,62+y),fill=h,width=2)
 elif kind=='scalloped':
  poly([(29,47+y),(51,47+y),(55,60+y),(49,66+y),(43,62+y),(36,66+y),(29,62+y),(24,65+y)])
  d.arc((28,49+y,51,66+y),0,180,fill=h,width=2)
 elif kind=='splitmantle':
  poly([(29,45+y),(51,45+y),(56,55+y),(52,68+y),(42,61+y),(40,51+y),(37,62+y),(27,68+y),(24,55+y)])
  d.line((28,48+y,37,60+y),fill=h,width=2);d.line((52,48+y,43,60+y),fill=h,width=2)
 elif kind=='wingcape':
  poly([(30,43+y),(20,48+y),(16,63+y),(27,59+y),(31,65+y),(40,57+y),(49,65+y),(54,59+y),(64,63+y),(60,48+y),(50,43+y)])
  for x in (23,32,48,57):d.line((x,49+y,40+(x-40)*.7,58+y),fill=h,width=2)
 elif kind=='windmantle':
  poly([(29,45+y),(50,45+y),(56,53+y),(62,60+y),(50,58+y),(45,67+y),(32,64+y),(25,54+y)])
  d.line((28,49+y,52,56+y,59,59+y),fill=h,width=3)
 elif kind=='ribbons':
  poly([(29,47+y),(51,47+y),(51,58+y),(47,63+y),(33,63+y),(27,57+y)])
  for x,tail in ((29,19),(49,60)):poly([(x,51+y),(x+5,53+y),(tail,70+y),(tail-4,66+y)],h)
 elif kind=='reedcoat':
  poly([(29,48+y),(51,48+y),(54,59+y),(48,67+y),(41,65+y),(35,67+y),(26,58+y)])
  for x in range(30,52,5):d.line((x,50+y,x,62+y),fill=h,width=1)
 elif kind=='lilyskirt':
  poly([(30,47+y),(50,47+y),(53,54+y),(59,65+y),(50,69+y),(40,63+y),(29,69+y),(21,65+y),(27,54+y)])
  for x in (28,40,52):d.line((40,53+y,x,64+y),fill=h,width=2)
 elif kind=='quilt':
  poly([(28,45+y),(52,45+y),(54,58+y),(51,65+y),(28,65+y),(25,58+y)])
  for x in (31,40,49):
   for yy in (50,59):poly([(x,yy-3+y),(x+3,yy+y),(x,yy+3+y),(x-3,yy+y)],h)
 elif kind=='lanternrobe':
  poly([(29,45+y),(51,45+y),(54,62+y),(58,68+y),(22,68+y),(26,62+y)])
  d.rectangle((34,49+y,46,60+y),fill=h,outline=a)
  d.line((40,48+y,40,61+y),fill=a,width=2)
 # Additional individually shaped headwear, above the face.
 if head=='acorn':
  poly([(26,23+y),(29,17+y),(48,15+y),(55,21+y),(53,26+y),(27,27+y)])
  d.line((31,19+y,49,19+y),fill=h,width=2)
 elif head=='flower':
  for x,yy in [(24,22),(31,18),(40,16),(49,18),(56,22)]:d.ellipse((x-3,yy-3+y,x+3,yy+3+y),fill=h,outline=a)
 elif head=='diadem':
  poly([(27,25+y),(26,19+y),(33,22+y),(40,12+y),(47,22+y),(54,19+y),(53,25+y)],h)
 elif head=='fan':
  poly([(23,24+y),(17,13+y),(25,17+y),(30,8+y),(35,17+y),(40,7+y),(45,18+y),(50,11+y),(57,24+y)])
  d.line((23,23+y,40,19+y,56,23+y),fill=h,width=2)
 elif head=='feather':
  poly([(28,25+y),(24,20+y),(37,17+y),(48,18+y),(55,24+y)],h)
  poly([(47,19+y),(52,5+y),(58,3+y),(56,13+y),(50,22+y)])
 elif head=='ribbon':
  poly([(24,19+y),(39,24+y),(25,29+y),(18,24+y)],h)
  poly([(41,24+y),(56,19+y),(62,24+y),(56,29+y)],h)
 elif head=='shell':
  d.arc((25,15+y,55,29+y),180,360,fill=h,width=4)
  for x in (30,40,50):d.ellipse((x-2,22+y,x+2,26+y),fill=h,outline=a)
 elif head=='lily':
  poly([(40,22+y),(25,17+y),(33,13+y),(40,18+y),(47,11+y),(54,17+y),(46,24+y)],h)
 elif head=='lamp':
  d.rectangle((34,12+y,46,25+y),fill=h,outline=a);poly([(31,12+y),(40,6+y),(49,12+y)],b)
 elif head=='star':
  poly([(40,8+y),(44,18+y),(55,18+y),(47,25+y),(50,33+y),(40,27+y),(30,33+y),(33,25+y),(25,18+y),(36,18+y)],h)
def costumes():
 results=[]
 for id,source,kind,palette,head in COSTUMES:
  im=Image.open(ROOT/'art/heroes'/f'{source}.png').convert('RGBA')
  sheet=Image.new('RGBA',(320,80))
  for j in range(4):
   frame=im.crop((80*j,0,80*(j+1),80))
   # Anchor to the idle frame's foot baseline, preserving animated bobbing.
   y=max(-2,min(2,frame.getbbox()[3]-im.crop((0,0,80,80)).getbbox()[3]))
   outfit(ImageDraw.Draw(frame),kind,head,palette,y)
   sheet.alpha_composite(frame,(j*80,0))
  dest=ART/f'{id}.png';sheet.save(dest,optimize=True)
  results.append({'id':id,'shape':kind,'head':head,'source':source,'sha256':hashlib.sha256(dest.read_bytes()).hexdigest()})
 assert len({r['sha256'] for r in results})==10
 return results
TRACKS={
 'seeddance':([60,64,67,69,67,64,62,55],[48,55,53,55],.18),
 'silkchorus':([62,65,69,72,74,69,65,60],[50,57,55,48],.12),
 'windribbon':([67,71,74,76,74,71,69,62],[55,62,57,60],.10),
 'reedlily':([57,60,64,67,64,60,59,55],[45,52,48,50],.15),
 'glowlantern':([55,58,62,65,62,58,60,53],[43,50,46,48],.22)}
def music():
 rate=24000; duration=16;n=rate*duration;results=[]
 with tempfile.TemporaryDirectory() as tmp:
  for id,(notes,bass,timbre) in TRACKS.items():
   samples=array.array('h');peak=0;ss=0
   for i in range(n):
    t=i/rate
    sound=0.
    for m in bass:
     f=round((440*2**((m-69)/12))*duration)/duration
     sound+=.016*math.sin(math.tau*f*t)
    for j,m in enumerate(notes):
     age=(t-j*2)%duration
     if age<2.8:
      env=(1-math.exp(-age*24))*math.exp(-age*1.7)*(1-age/2.8)**2
      f=440*2**((m-69)/12)
      sound+=.20*env*(math.sin(math.tau*f*age)+timbre*math.sin(math.tau*f*2*age))
    # soft original hand percussion, no samples
    age=t%1
    sound+=.025*(1-math.exp(-age*90))*math.exp(-age*22)*math.sin(math.tau*83*age)
    peak=max(peak,abs(sound));ss+=sound*sound;samples.append(round(sound*32767))
   wav=Path(tmp)/'loop.wav'
   with wave.open(str(wav),'wb') as f:f.setnchannels(1);f.setsampwidth(2);f.setframerate(rate);f.writeframes(samples.tobytes())
   ogg=ART/f'{id}.ogg';subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-y','-i',str(wav),'-c:a','libvorbis','-q:a','4',str(ogg)],check=True)
   seam=abs(samples[0]-samples[-1])/32767
   assert .03<peak<.8 and seam<.03
   results.append({'id':id,'seconds':duration,'peak':peak,'rms':math.sqrt(ss/n),'source_seam':seam,'bytes':ogg.stat().st_size,'sha256':hashlib.sha256(ogg.read_bytes()).hexdigest()})
 return results
if __name__=='__main__':
 result={'costumes':costumes(),'tracks':music(),'human_review':'pending','source':'original procedural composition; no external samples or noncommercial model'}
 print(json.dumps(result))
