"""Original short diegetic occupational cues, no external samples."""
from pathlib import Path
import numpy as np, wave, json, hashlib
out=Path(__file__).resolve().parents[1]/"art/civic_audio";out.mkdir(exist_ok=True)
rate=22050
rows=[]
for i,(name,frequencies,noise,spacing,decay) in enumerate([
 ("paper",[280,420],.92,.17,15),("wood",[175,283],.35,.21,22),
 ("glass",[820,1310,2077],.08,.24,11),("cloth",[150,310],.95,.23,9),
 ("tea",[420,655,940],.64,.28,7),("metal",[480,731,1337],.22,.19,15)]):
 rng=np.random.default_rng(971+i);x=np.zeros(int(rate*1.25))
 for j in range(3):
  start=int(rate*(.055+j*spacing));t=np.arange(int(rate*.42))/rate
  env=np.minimum(1,t/.012)*np.exp(-decay*t)*np.minimum(1,(.42-t)/.04)
  n=rng.normal(0,1,len(t));n=np.convolve(n,np.ones(6 if name in ["paper","cloth","tea"] else 3)/ (6 if name in ["paper","cloth","tea"] else 3),"same")
  tone=sum(np.sin(2*np.pi*f*(1+.016*j)*t)/(k+1) for k,f in enumerate(frequencies))/2
  y=((1-noise)*tone+noise*n)*env
  x[start:start+len(y)]+=y*(.8+.1*j)
 x*=.19/max(abs(x).max(),1e-9)
 dest=out/(name+".wav")
 with wave.open(str(dest),"wb") as w:
  w.setnchannels(1);w.setsampwidth(2);w.setframerate(rate);w.writeframes((x*32767).astype("<i2").tobytes())
 rows.append({"id":name,"seconds":len(x)/rate,"peak":float(abs(x).max()),"sha256":hashlib.sha256(dest.read_bytes()).hexdigest(),"bytes":dest.stat().st_size})
(out/"manifest.json").write_text(json.dumps(rows,indent=2)+"\n")
print(rows)
