"""Original Bellroot composition, no models, external recordings or samples.
Render a 48-second 12-bar original campaign closing suite using synthesized piano,
soft glass bells, warm bass, brushed percussion and quiet filtered air.
Use the studio local-music-generation loopify stage for final mastering.
"""
import argparse, json, subprocess, hashlib, pathlib
import numpy as np
import soundfile as sf
ap=argparse.ArgumentParser()
ap.add_argument("--work",required=True,type=pathlib.Path)
ap.add_argument("--loopify",required=True,type=pathlib.Path)
ap.add_argument("--output",required=True,type=pathlib.Path)
a=ap.parse_args()
a.work.mkdir(parents=True,exist_ok=True)
sr=32000; duration=48.; n=int(sr*duration); x=np.zeros(n,dtype=np.float64)
rng=np.random.default_rng(121226)
def add(start,midi,amp,dur,kind):
 t=np.arange(int(sr*dur))/sr
 f=440*2**((midi-69)/12); phase=2*np.pi*f*t
 attack=np.minimum(t/.045,1); release=np.minimum((dur-t)/.16,1)
 if kind=="piano":
  y=(np.sin(phase)+.28*np.sin(2*phase+.06)+.14*np.sin(3*phase)+.045*np.sin(4.006*phase))*np.exp(-t/1.05)
 elif kind=="bell":
  y=(np.sin(phase)+.19*np.sin(phase*2.76)*np.exp(-t*4)+.11*np.sin(phase*4.12)*np.exp(-t*6))*np.exp(-t/1.5)
 elif kind=="bass":
  y=(np.sin(phase)+.22*np.sin(2*phase))*np.exp(-t/1.3)
 else:
  y=np.sin(phase+.15*np.sin(2*np.pi*0.38*t))*np.sin(np.pi*t/dur)**2
 v=y*amp*attack*release
 np.add.at(x,(int(start*sr)+np.arange(len(v)))%n,v)
# Reprise the original Outer Watch motif, then resolve to a quiet C-major cadence.
chords=[(48,55,60,64,67),(45,52,57,60,64),(41,53,57,60,67),(43,55,59,62,67),(48,55,60,64,69),(40,52,55,59,67),(41,53,57,60,65),(43,55,57,62,67),(45,52,57,60,64),(41,53,60,64,69),(43,55,59,62,67),(48,55,60,64,72)]
melodies=[[(0,72),(1.5,67),(3,64)],[(0.5,69),(2.5,64)],[(0,65),(2,69)],[(1,67),(3,62)],[(0,72),(2,76)],[(1,71),(2.5,67)],[(0,69),(2,65)],[(1,67),(3,62)],[(0,72),(1.5,76),(3,81)],[(0,79),(2,77)],[(0,74),(2,71)],[(0,72),(2,67)]]
for b,(bass,*notes) in enumerate(chords):
 start=b*4
 add(start,bass,.052,3.4,"bass")
 add(start+2.5,bass+12,.022,1.1,"bass")
 for j,note in enumerate(notes):
  add(start+.13+j*.48,note,.049,2.4,"piano")
  add(start,note,.012,4.0,"pad")
 for j,(t,note) in enumerate(melodies[b]):
  add(start+t+.08,note,.068 if j==0 else .042,2.0,"bell" if j==0 else "piano")
# Soft brushed pulses, band-limited noise with slow envelope, no samples.
for beat in range(48):
 t=np.arange(int(.18*sr))/sr
 z=rng.standard_normal(len(t)); z=np.convolve(z,np.ones(24)/24,mode="same")
 v=.014*z*np.exp(-t*18)*np.sin(np.pi*np.minimum(t/.035,1)/2)
 np.add.at(x,(int((beat+.08)*sr)+np.arange(len(v)))%n,v)
# A little circular-room echo, preserving the musical seam.
x=x+.11*np.roll(x,int(.19*sr))+.065*np.roll(x,int(.37*sr))
raw=np.concatenate([x,x[:int(1.5*sr)]])
sf.write(a.work/"finale-raw.wav",raw,sr,subtype="PCM_24")
subprocess.run(["python",str(a.loopify),str(a.work/"finale-raw.wav"),str(a.work/"Beyond-the-Last-Bell"),"--xfade","1.5","--target-db","-23"],check=True)
wav=a.work/"Beyond-the-Last-Bell.wav"
a.output.parent.mkdir(parents=True,exist_ok=True)
subprocess.run(["ffmpeg","-y","-loglevel","error","-i",str(wav),"-c:a","libvorbis","-q:a","5",str(a.output)],check=True)
y,fs=sf.read(wav)
spec=abs(np.fft.rfft(y*np.hanning(len(y))))**2; freqs=np.fft.rfftfreq(len(y),1/fs)
report={"title":"Beyond the Last Bell","license":"Original procedural composition, no third-party samples or model outputs; intended for Bellroot, owner review pending.","score_bpm":60,"duration_s":len(y)/fs,"rate":fs,"rms_dbfs":20*np.log10(np.sqrt(np.mean(y*y))),"peak_dbfs":20*np.log10(max(abs(y))),"spectral_centroid_hz":float((spec*freqs).sum()/spec.sum()),"below_300_pct":float(100*spec[freqs<300].sum()/spec.sum()),"above_5000_pct":float(100*spec[freqs>5000].sum()/spec.sum()),"seam_sample_delta":float(abs(y[0]-y[-1])),"ogg_bytes":a.output.stat().st_size,"ogg_sha256":hashlib.sha256(a.output.read_bytes()).hexdigest()}
(a.work/"audio-profile.json").write_text(json.dumps(report,indent=2)+"\n")
print(json.dumps(report,indent=2))
