"""Original deterministic environmental audio; no samples or model weights.
Periodic synthesis with wrapped events; Ogg encoding via local ffmpeg."""
import math,random,wave,struct,subprocess,shutil,json,sys
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
RATE=22050
SECONDS=16
N=RATE*SECONDS
TAU=math.tau
PROFILES={
 "lebellia": (161,"market"),
 "willowmere": (263,"water"),
 "cloudgrove": (367,"wind"),
 "root_hearth": (461,"cavern"),
}
def synth(key,out):
 seed,style=PROFILES[key]; rng=random.Random(seed)
 # Circularly filtered noise: periodic in the sampled domain.
 noise=[rng.uniform(-1,1) for _ in range(N)]
 low=[0.0]*N
 for k in (3,17,63):
  for i in range(N):low[i]+=noise[(i-k)%N]*.18
 samples=[0.0]*N
 for i in range(N):
  t=i/RATE; phase=TAU*i/N
  swell=.55+.25*math.sin(phase*3)+.12*math.cos(phase*5)
  if style=="market":
   samples[i]=.07*low[i]*swell+.013*math.sin(phase*11)*math.sin(phase*172)
  elif style=="water":
   samples[i]=.085*low[i]*(.6+.22*math.sin(phase*7))+.009*math.sin(phase*39)
  elif style=="wind":
   samples[i]=.11*low[i]*swell+.011*math.sin(phase*19)*math.cos(phase*3)
  else:
   samples[i]=.055*low[i]*(.6+.17*math.cos(phase*2))+.012*math.sin(phase*23)+.006*math.cos(phase*41)
 def event(start,duration,f,amp,kind):
  for j in range(int(duration*RATE)):
   t=j/RATE;x=t/duration
   env=min(1,x*30)*(1-x)**2
   if kind=="bell":y=(math.sin(TAU*f*t)+.32*math.sin(TAU*f*2.76*t)*math.exp(-5*t))*.7
   elif kind=="drop":y=math.sin(TAU*(f*t-120*t*t))*math.exp(-8*t)
   elif kind=="bird":y=math.sin(TAU*(f*t+180*t*t))*.55
   else:y=noise[(int(start*RATE)+j)%N]*.7
   samples[(int(start*RATE)+j)%N]+=amp*env*y
 if style=="market":
  for a,f in [(1.2,392),(6.6,493.88),(12.8,329.63)]:event(a,1.5,f,.095,"bell")
  for a in [3.1,3.4,8.1,8.45,14.2]:event(a,.14,0,.075,"tap")
 elif style=="water":
  for a in [.4,2.7,5.8,9.9,13.3,15.4]:event(a,.5,480+rng.random()*220,.10,"drop")
  for a in [4.2,11.1]:event(a,.65,780,.045,"bird")
 elif style=="wind":
  for a,f in [(1.0,659.25),(4.4,783.99),(8.7,523.25),(13.8,880)]:event(a,1.6,f,.075,"bell")
 else:
  for a in [.8,4.2,7.1,10.4,14.5]:event(a,.65,260+rng.random()*170,.095,"drop")
  for a in [5.6,12.1]:event(a,1.4,146.83,.07,"bell")
 # Low-level overlay; normalize to peak .30, no clipping, wrap events.
 # Short symmetric seam envelope ensures zero-valued endpoints.
 for i in range(441):
  env=math.sin(math.pi*.5*i/440)**2
  samples[i]*=env;samples[N-1-i]*=env
 peak=max(map(abs,samples));gain=.30/max(peak,.001)
 pcm=[int(max(-1,min(1,v*gain))*32767) for v in samples]
 out.mkdir(parents=True,exist_ok=True)
 wav=out/(key+"_settlement.wav")
 with wave.open(str(wav),"wb") as f:
  f.setnchannels(1);f.setsampwidth(2);f.setframerate(RATE);f.writeframes(struct.pack("<"+"h"*N,*pcm))
 dest=out/(key+"_settlement.ogg")
 subprocess.run([shutil.which("ffmpeg"),"-hide_banner","-loglevel","error","-y","-i",str(wav),"-c:a","libvorbis","-q:a","3",str(dest)],check=True,timeout=10)
 return {"key":key,"style":style,"duration":SECONDS,"peak":max(map(abs,pcm))/32768,"rms":math.sqrt(sum(x*x for x in pcm)/N)/32768,"boundary_step":abs(pcm[0]-pcm[-1])/32768,"bytes":dest.stat().st_size}
if __name__=="__main__":
 out=Path(sys.argv[1])
 with ThreadPoolExecutor(max_workers=4) as pool:rows=list(pool.map(lambda key:synth(key,out),PROFILES))
 (out/"soundscape-receipt.json").write_text(json.dumps(rows,indent=2))
 print(json.dumps(rows))
