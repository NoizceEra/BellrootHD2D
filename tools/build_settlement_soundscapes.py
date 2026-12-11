"""Original procedural settlement soundscapes. Deterministic, offline, no samples.
48-second original stereo lo-fi arrangements and regional motifs; Ogg for Web budget.
"""
from pathlib import Path
import numpy as np
import wave, subprocess, tempfile
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/"art"/"ambience"
OUT.mkdir(exist_ok=True)
RATE=22050
DUR=48
N=RATE*DUR
T=np.arange(N)/RATE
profiles={
 "lebellia":(57,[(0,4,7,11),(5,9,12,16),(2,5,9,12),(7,11,14,17)], [12,16,19,21,19,16,14,12,9,12,16,14], "city", 720),
 "village":(60,[(0,4,7),(5,9,12),(0,4,7),(7,11,14)], [12,16,19,16,14,12,9,12,16,19,21,19], "garden", 721),
 "cloudgrove":(62,[(0,5,9),(3,7,10),(5,9,12),(7,10,14)], [12,17,21,24,21,19,17,15,12,19,17,15], "wind", 722),
 "willowmere":(55,[(0,3,7,10),(5,8,12),(3,7,10),(7,10,14)], [12,15,19,17,15,12,10,7,12,15,17,15], "water", 723),
 "wetland":(53,[(0,3,7),(5,8,12),(3,7,10),(7,10,14)], [12,15,17,19,17,15,10,12,15,12,7,10], "water", 724)
}
def hz(n): return 440*2**((n-69)/12)
def smooth(x):return np.sin(np.pi*np.clip(x,0,1))**2
def build(key,root,chords,melody,kind,seed):
 rng=np.random.default_rng(seed)
 mix=np.zeros((N,2),dtype=np.float64)
 def add(start,dur,f,amp,pan=0,voice="pluck"):
  a=int(start*RATE); n=min(int(dur*RATE),N-a)
  if n<=0:return
  t=np.arange(n)/RATE
  if voice=="pluck":
   env=np.minimum(1,t/.018)*np.exp(-t*2.7)*np.minimum(1,(n/RATE-t)/.16)
   sig=np.sin(2*np.pi*f*t)+.23*np.sin(2*np.pi*f*2.003*t)*np.exp(-t*2)+.08*np.sin(2*np.pi*f*3*t)
  elif voice=="keys":
   env=np.minimum(1,t/.025)*np.exp(-t*1.4)*np.minimum(1,(n/RATE-t)/.22)
   # Warm, slightly detuned electric-piano style synthesis.
   phase=2*np.pi*f*t
   sig=.63*np.sin(phase+.45*np.exp(-t*3)*np.sin(phase*2.01))+.27*np.sin(phase*1.0018)+.10*np.sin(phase*3.003)*np.exp(-t*4)
  elif voice=="bell":
   env=np.minimum(1,t/.009)*np.exp(-t*3.1)*np.minimum(1,(n/RATE-t)/.14)
   sig=np.sin(2*np.pi*f*t)+.32*np.sin(2*np.pi*f*2.76*t)*np.exp(-t*2)
  elif voice=="flute":
   env=smooth(t/(n/RATE));sig=np.sin(2*np.pi*f*t+.12*np.sin(2*np.pi*4.8*t))+.12*np.sin(4*np.pi*f*t)
  else:
   env=smooth(t/(n/RATE));sig=np.sin(2*np.pi*f*t)+.20*np.sin(2*np.pi*f*2*t)
  sig*=env*amp
  mix[a:a+n,0]+=sig*np.sqrt((1-pan)/2)
  mix[a:a+n,1]+=sig*np.sqrt((1+pan)/2)
 def brush(start,kind,amp,pan=0):
  a=int(start*RATE); n=min(int(.26*RATE),N-a)
  if n<=0:return
  t=np.arange(n)/RATE
  noise=rng.normal(0,1,n)
  if kind=="kick":
   sig=np.sin(2*np.pi*(58*t+18*(1-np.exp(-t*28))/28))*np.exp(-t*20)
  else:
   noise=np.convolve(noise,np.ones(9)/9,mode="same")
   sig=noise*np.exp(-t*19)
  sig*=amp*np.minimum(1,t/.008)*np.minimum(1,(n/RATE-t)/.03)
  mix[a:a+n,0]+=sig*np.sqrt((1-pan)/2)
  mix[a:a+n,1]+=sig*np.sqrt((1+pan)/2)
 for bar in range(8):
  start=bar*6
  chord=chords[bar%4]
  for i,note in enumerate(chord):
   add(start,6,hz(root+note-12),.028,-.45+i*.27,"pad")
  # Soft bass and brushed rhythm; airier sky and wetland use fewer hits.
  for step in (0,3):
   add(start+.08+step*.92,2.4,hz(root+chord[0]-24),.033,0,"keys")
  for step in range(6):
   at=start+.06+step*.96+(.10 if step%2 else 0)
   if kind in ("city","garden"):
    if step in (0,3):brush(at,"kick",.021)
    if step in (2,5):brush(at,"brush",.018,.2)
   elif step in (2,5):brush(at,"brush",.008,-.25)
  # Original, unhurried arpeggio with rests.
  for step in range(6):
   if step==4 and bar%2:continue
   note=chord[(step+bar)%len(chord)]
   add(start+.36+step*.88,2.15,hz(root+note),.055,(-1)**step*.24,"keys" if kind in ("city","garden","water") else "pluck")
  if bar%2==0:
   for j in range(3):
    add(start+.9+j*1.4,1.55,hz(root+melody[(bar*3+j)%len(melody)]),.035,.35 if j%2 else -.35,"flute" if kind in ("wind","water") else "bell")
 # Circular filtered noise for wind, water and distant street texture.
 for ch in range(2):
  noise=rng.normal(0,1,N)
  spec=np.fft.rfft(noise)
  freq=np.fft.rfftfreq(N,1/RATE)
  low=(1/(1+(freq/(650 if kind=="water" else 350))**2))*np.minimum(1,freq/50)
  bed=np.fft.irfft(spec*low,n=N)
  bed/=max(1e-8,np.std(bed))
  amp=.008 if kind=="city" else .012
  mix[:,ch]+=bed*amp*(.75+.25*np.cos(2*np.pi*T/12+ch*.2))
 # Sporadic nonverbal, synthesized place markers: birds, chimes, water droplets.
 for s in range(2,46,5):
  st=s+rng.uniform(-.7,.7)
  if kind=="city":
   add(st,.8,hz(root+19+(s%3)*2),.018,-.6 if s%2 else .6,"bell")
   add(st+1.1,.26,hz(root-12),.018,.5,"pluck")
  elif kind=="water":
   add(st,.35,710+s*4,.012,-.5,"bell");add(st+.26,.25,1000+s*2,.009,.5,"bell")
  else:
   add(st,.25,1250+s*11,.015,-.5,"flute");add(st+.24,.3,1530+s*8,.012,.5,"flute")
 # Short circular room reflections and gentle tape-style saturation.
 # np.roll is circular; the final fade avoids an audible loop seam.
 dry=mix.copy()
 for delay,gain in ((.087,.11),(.173,.075),(.311,.035)):
  mix+=np.roll(dry[:,::-1],int(delay*RATE),axis=0)*gain
 mix=np.tanh(mix*2.2)/2.2
 # Seam-safe loop; keep the output quiet enough for long social sessions.
 fade=np.minimum(1,np.minimum(T/.55,(DUR-T)/.55))
 mix*=fade[:,None]
 peak=float(np.max(np.abs(mix)))
 mix*=min(1,.28/max(peak,1e-8))
 with tempfile.TemporaryDirectory() as tmp:
  wav=Path(tmp)/"track.wav"
  with wave.open(str(wav),"wb") as w:
   w.setnchannels(2);w.setsampwidth(2);w.setframerate(RATE)
   w.writeframes((mix*32767).astype("<i2").tobytes())
  dest=OUT/f"{key}.ogg"
  subprocess.run(["ffmpeg","-hide_banner","-loglevel","error","-y","-i",str(wav),"-c:a","libvorbis","-q:a","2",str(dest)],check=True)
 print(key,dest.stat().st_size,"bytes",round(peak,3))
for key,profile in profiles.items():build(key,*profile)
