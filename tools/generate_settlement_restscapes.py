"""Original deterministic environmental audio; no samples or model weights.
Periodic synthesis with wrapped events; Ogg encoding via local ffmpeg."""
import math,random,wave,struct,subprocess,shutil,json,sys
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
RATE=22050
SECONDS=48
N=RATE*SECONDS
TAU=math.tau
PROFILES={
 "village": (97,"woodland"),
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
  if style=="woodland":
   samples[i]=.064*low[i]*(.65+.19*math.sin(phase*7))+.008*math.sin(phase*53)*math.cos(phase*5)
  elif style=="market":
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
 # Sparse, nonidentically spaced events across the full 48-second bed.
 if style=="woodland":
  for a,f in [(2.4,392),(19.7,329.63),(38.1,440)]:event(a,1.6,f,.055,"bell")
  for a in [6.1,6.9,13.7,27.5,28.4,43.7]:event(a,.52,720+rng.random()*180,.045,"bird")
 elif style=="market":
  for a,f in [(1.2,392),(10.6,493.88),(23.4,329.63),(36.8,392),(45.2,440)]:event(a,1.7,f,.075,"bell")
  for a in [5.1,5.4,15.1,15.45,29.2,31.1,41.4]:event(a,.14,0,.055,"tap")
 elif style=="water":
  for a in [1.4,4.7,9.8,15.9,21.3,26.4,31.9,40.8,45.5]:event(a,.5,480+rng.random()*220,.075,"drop")
  for a in [7.2,18.1,35.5,36.3]:event(a,.65,780,.035,"bird")
 elif style=="wind":
  for a,f in [(2.0,659.25),(8.4,783.99),(19.7,523.25),(29.8,880),(43.7,659.25)]:event(a,2.1,f,.065,"bell")
 else:
  for a in [1.8,6.2,10.1,18.4,23.5,27.1,35.3,42.4,46.0]:event(a,.65,260+rng.random()*170,.075,"drop")
  for a in [14.6,33.1]:event(a,2.1,146.83,.045,"bell")
 # Low-level overlay; normalize to peak .30, no clipping, wrap events.
 # Short symmetric seam envelope ensures zero-valued endpoints.
 for i in range(441):
  env=math.sin(math.pi*.5*i/440)**2
  samples[i]*=env;samples[N-1-i]*=env
 peak=max(map(abs,samples));gain=.30/max(peak,.001)
 pcm=[int(max(-1,min(1,v*gain))*32767) for v in samples]
 out.mkdir(parents=True,exist_ok=True)
 wav=out/(key+"_restscape.wav")
 with wave.open(str(wav),"wb") as f:
  f.setnchannels(1);f.setsampwidth(2);f.setframerate(RATE);f.writeframes(struct.pack("<"+"h"*N,*pcm))
 dest=out/(key+"_restscape.ogg")
 subprocess.run([shutil.which("ffmpeg"),"-hide_banner","-loglevel","error","-y","-i",str(wav),"-c:a","libvorbis","-q:a","3",str(dest)],check=True,timeout=10)
 return {"key":key,"style":style,"duration":SECONDS,"peak":max(map(abs,pcm))/32768,"rms":math.sqrt(sum(x*x for x in pcm)/N)/32768,"boundary_step":abs(pcm[0]-pcm[-1])/32768,"bytes":dest.stat().st_size}
if __name__=="__main__":
 out=Path(sys.argv[1])
 with ThreadPoolExecutor(max_workers=4) as pool:rows=list(pool.map(lambda key:synth(key,out),PROFILES))
 (out/"soundscape-receipt.json").write_text(json.dumps(rows,indent=2))
 print(json.dumps(rows))
