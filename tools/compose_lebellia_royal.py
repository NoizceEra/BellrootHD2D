"""Original Bellroot capital score: 48-second cyclic stereo arrangements, 80 BPM.
No external samples. Circular tails; normalized RMS and peak headroom.
"""
from pathlib import Path
import numpy as np, wave, tempfile, subprocess, json, hashlib
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'art/ambience'; RATE=32000; DUR=48; N=RATE*DUR; BEAT=.75
# G major, 16 bars; suspended, lyrical ceremonial theme, soft resolving cadence.
chords=[(43,55,59,62,66),(40,55,59,64,67),(48,55,59,64,67),(50,54,57,62,64),
(43,55,59,62,67),(47,54,59,62,66),(48,55,60,64,69),(50,57,62,64,66),
(40,52,55,59,66),(45,52,57,60,64),(48,55,60,64,67),(50,54,57,62,67),
(43,55,59,62,67),(40,55,59,64,66),(48,55,59,62,64),(50,54,57,62,67)]
motifs=[[(0,74,1.5),(2,71,1),(3,69,.75)],[(0,67,2),(2.5,71,1.5)],[(0,72,1.5),(2,76,1),(3,74,1)],[(0,69,2.5)],
[(0,74,1),(1.5,76,.75),(2.5,79,1.5)],[(0,78,2),(2.5,74,1)],[(0,76,1.5),(2,72,1),(3,71,.75)],[(0,69,2.5)],
[(0,71,1.5),(2,74,1),(3,76,.75)],[(0,72,2),(2.5,69,1)],[(0,67,1),(1.5,72,1),(3,76,1)],[(0,74,2.5)],
[(0,79,1.5),(2,74,1),(3,71,.75)],[(0,76,2),(2.5,71,1)],[(0,72,1.5),(2,71,1),(3,67,1)],[(0,69,1.5),(2,66,1),(3.5,69,.5)]]
def hz(n):return 440*2**((n-69)/12)
def render(chamber=False,bed=False):
 rng=np.random.default_rng(9214+(1 if chamber else 0)+(2 if bed else 0))
 mix=np.zeros((N,2),dtype=np.float64)
 def insert(start,y,pan):
  idx=(round(start*RATE)+np.arange(len(y)))%N
  mix[idx,0]+=y*np.sqrt((1-pan)/2)
  mix[idx,1]+=y*np.sqrt((1+pan)/2)
 def note(start,midi,dur,amp,pan,voice):
  t=np.arange(round(RATE*dur))/RATE;ph=2*np.pi*hz(midi)*t
  att=.20 if voice=='strings' else .04 if voice=='flute' else .012
  env=np.minimum(1,t/att)*np.minimum(1,(dur-t)/(.24 if voice in ('strings','flute') else .12))
  if voice=='harp':y=(np.sin(ph)+.26*np.sin(ph*2.005)*np.exp(-t*3)+.09*np.sin(3*ph))*np.exp(-t*2.1)
  elif voice=='bell':y=(np.sin(ph)+.18*np.sin(ph*2.76)*np.exp(-t*3.8)+.06*np.sin(ph*4.1)*np.exp(-t*5))*np.exp(-t*1.5)
  elif voice=='strings':y=.63*np.sin(ph+.17*np.sin(2*np.pi*4.2*t))+.18*np.sin(ph*1.002)+.11*np.sin(ph*2)+.04*np.sin(ph*3)
  elif voice=='flute':y=np.sin(ph+.18*np.sin(2*np.pi*4.9*t))+.13*np.sin(2*ph)
  else:y=(np.sin(ph)+.15*np.sin(2*ph))*np.exp(-t*.9)
  insert(start,y*env*amp,pan)
 if not bed:
  for bar,(bass,*notes) in enumerate(chords):
   s=bar*4*BEAT
   note(s,bass,2.9,.044,0,'bass')
   for j,m in enumerate(notes):
    note(s-.12,m-12,3.24,.011 if chamber else .015,-.42+.28*j,'strings')
   for j in range(8):
    if chamber and j in (3,6):continue
    m=notes[[0,2,1,3,0,2,1,3][j]]
    note(s+j*BEAT/2+(0.034 if j%2 else 0),m+(12 if j in (3,7) else 0),1.9,.035 if chamber else .041,(-1)**j*.35,'harp')
   for j,(offset,m,d) in enumerate(motifs[bar]):
    note(s+offset*BEAT,m,d*BEAT+.35,.042 if chamber else .052,.13,'flute' if chamber or j else 'bell')
   if not chamber:
    for beat in (0,2):
     t=np.arange(int(.22*RATE))/RATE
     y=np.sin(2*np.pi*(61*t+18*(1-np.exp(-t*22))/22))*np.exp(-t*21)*np.minimum(1,t/.015)
     insert(s+beat*BEAT,y*.018,0)
    for beat in (1,3):
     t=np.arange(int(.23*RATE))/RATE
     y=np.convolve(rng.normal(0,1,len(t)),np.ones(18)/18,'same')*np.exp(-t*12)*np.minimum(1,t/.025)
     insert(s+beat*BEAT+.05,y*.020,.2)
 else:
  # Circular, non-tonal water/air texture. No harmonic conflict with either score.
  freq=np.fft.rfftfreq(N,1/RATE)
  time=np.arange(N)/RATE
  for ch in range(2):
   noise=rng.normal(0,1,N)
   spec=np.fft.rfft(noise)
   band=(freq/(freq+120))/(1+(freq/1100)**2)
   y=np.fft.irfft(spec*band,n=N);y/=np.std(y)
   mix[:,ch]=y*.012*(.83+.17*np.cos(2*np.pi*time/12+ch*.3))
 dry=mix.copy()
 for delay,gain in [(0.091,.13),(.237,.085),(.414,.05)]:
  mix+=np.roll(dry[:,::-1],round(delay*RATE),axis=0)*gain
 mix=np.tanh(mix*1.7)/1.7
 target=10**((-34 if bed else -24)/20)
 mix*=target/max(1e-9,np.sqrt(np.mean(mix**2)))
 mix*=min(1,.50/max(abs(mix).max(),1e-9))
 return mix
report=[]
for name,title,chamber,bed in [('lebellia_royal','Crown of Living Roots',False,False),('lebellia_chamber','Pages Beneath the Heartroot',True,False),('lebellia_royal_bed','Heartroot Fountains',False,True)]:
 x=render(chamber,bed)
 with tempfile.TemporaryDirectory() as tmp:
  path=Path(tmp)/'source.wav'
  with wave.open(str(path),'wb') as w:
   w.setnchannels(2);w.setsampwidth(2);w.setframerate(RATE);w.writeframes((x*32767).astype('<i2').tobytes())
  dest=OUT/(name+'.ogg')
  subprocess.run(['ffmpeg','-y','-loglevel','error','-i',str(path),'-c:a','libvorbis','-q:a','4',str(dest)],check=True)
  decoded=subprocess.check_output(['ffmpeg','-loglevel','error','-i',str(dest),'-f','f32le','-ac','2','-ar',str(RATE),'-'])
  z=np.frombuffer(decoded,dtype='<f4').reshape(-1,2)
  assert abs(len(z)/RATE-DUR)<.02 and np.max(abs(z))<.6
  # Cyclic mixing means no truncated tail; codec may slightly change endpoints.
  entry={'id':name,'title':title,'duration_s':len(z)/RATE,'bpm':None if bed else 80,'rms_dbfs':round(float(20*np.log10(np.sqrt(np.mean(z*z)))),2),'peak_dbfs':round(float(20*np.log10(abs(z).max())),2),'seam_delta':round(float(np.max(abs(z[0]-z[-1]))),5),'bytes':dest.stat().st_size,'sha256':hashlib.sha256(dest.read_bytes()).hexdigest()}
  report.append(entry);print(entry)
(ROOT/'art/ambience/lebellia_royal_music.json').write_text(json.dumps(report,indent=2)+'\n')
