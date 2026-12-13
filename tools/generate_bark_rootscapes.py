"""Original regional environmental loops. No external samples."""
import math,random,wave,struct,subprocess,shutil,sys,json
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
RATE=16000
SECONDS=40
N=RATE*SECONDS
TAU=math.tau
PROFILES = [('seedways', 'Forgotten Seedways', 251, 0, 294), ('celestial_works', 'Sunken Celestial Works', 257, 4, 523), ('submerged_histories', 'Submerged Histories', 263, 2, 330)]
def render(row,out):
 key,zone,seed,style,freq=row
 rng=random.Random(seed)
 slow=0.;fast=0.;samples=[]
 for i in range(N):
  v=rng.uniform(-1,1);slow=.975*slow+.025*v;fast=.68*fast+.32*v
  p=TAU*i/N
  swell=.58+.22*math.sin(p*(3+style%3))+.13*math.cos(p*7)
  a,b=[(.28,.018),(.15,.028),(.075,.052),(.24,.0),(.15,.0),(.38,.026),(.095,.039),(.16,.0)][style]
  samples.append((slow*a+fast*b)*swell+(.006*math.sin(p*39) if style==3 else .008*math.sin(p*48) if style==7 else 0))
 for j in range(7 if style in (0,2,6,7) else 5):
  start=int((1+j*5.1+rng.uniform(-.3,1.7))*RATE)%N
  duration= .38 if style==2 else .17 if style==6 else .65 if style==0 else 1.9
  f=freq*(1 if j%3==0 else 1.5)*rng.uniform(.96,1.04)
  count=int(duration*RATE)
  for k in range(count):
   t=k/RATE;x=k/count;env=min(1,x*32)*(1-x)**2
   if style==2:y=math.sin(TAU*(f*t-95*t*t))
   elif style==0:y=math.sin(TAU*(f*t+150*t*t))
   elif style==6:y=rng.uniform(-1,1)*.7
   elif style==7:y=math.sin(TAU*f*t)*.55+math.sin(TAU*f*1.5*t)*.25
   else:y=math.sin(TAU*f*t)*.7+.22*math.sin(TAU*f*2.76*t)*math.exp(-3*t)
   samples[(start+k)%N]+=.065*env*y
 for i in range(320):
  env=math.sin(math.pi*.5*i/319)**2
  samples[i]*=env;samples[N-1-i]*=env
 gain=.23/max(max(map(abs,samples)),.001)
 pcm=[int(x*gain*32767) for x in samples]
 wav=out/(key+"_rootscape.wav");ogg=out/(key+"_rootscape.ogg")
 with wave.open(str(wav),"wb") as f:
  f.setnchannels(1);f.setsampwidth(2);f.setframerate(RATE);f.writeframes(struct.pack("<"+"h"*N,*pcm))
 subprocess.run([shutil.which("ffmpeg"),"-hide_banner","-loglevel","error","-y","-i",str(wav),"-c:a","libvorbis","-q:a","2",str(ogg)],check=True,timeout=8)
 return {"id":key,"zone":zone,"seconds":SECONDS,"peak":max(map(abs,pcm))/32768,"seam":abs(pcm[0]-pcm[-1]),"bytes":ogg.stat().st_size}
if __name__=="__main__":
 out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
 with ThreadPoolExecutor(max_workers=4) as pool:rows=list(pool.map(lambda r:render(r,out),PROFILES))
 (out/"receipt.json").write_text(json.dumps(rows,indent=2))
 print("WILDSCAPES",len(rows),"duration",sum(r["seconds"] for r in rows),"bytes",sum(r["bytes"] for r in rows),"seams",max(r["seam"] for r in rows))
