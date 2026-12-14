"""Bellroot's original soft-touch UI cues. No external samples."""
from pathlib import Path
import numpy as np, wave, json, hashlib
out=Path(__file__).resolve().parents[1]/"art/ui_audio";out.mkdir(exist_ok=True)
rate=22050;rows=[]
for i,(name,duration,notes,noise,peak) in enumerate([
 ("press",.105,[(0,392,.10)],.17,.105),
 ("page",.19,[(.025,294,.15),(.075,392,.105)],.65,.085),
 ("confirm",.25,[(0,523.25,.17),(.075,659.25,.17)],.025,.11),
 ("interact",.20,[(0,392,.17),(.05,523.25,.14)],.12,.10),
 ("deny",.21,[(0,293.66,.13),(.075,220,.13)],.05,.105)]):
 x=np.zeros(round(rate*duration));rng=np.random.default_rng(441+i)
 for start,f,dur in notes:
  j=round(rate*start);n=min(round(rate*dur),len(x)-j);t=np.arange(n)/rate
  env=np.minimum(1,t/.006)*np.exp(-t*(22 if name=="press" else 11))*np.minimum(1,(n/rate-t)/.025)
  phase=2*np.pi*f*t
  tone=np.sin(phase)+.24*np.sin(phase*2.005)*np.exp(-t*22)+.05*np.sin(phase*3)
  paper=np.convolve(rng.normal(0,1,n),np.ones(6)/6,"same")
  x[j:j+n]+=((1-noise)*tone+noise*paper)*env
 x*=peak/max(abs(x).max(),1e-9)
 f=out/(name+".wav")
 with wave.open(str(f),"wb") as w:
  w.setnchannels(1);w.setsampwidth(2);w.setframerate(rate);w.writeframes((x*32767).astype("<i2").tobytes())
 rows.append({"id":name,"seconds":len(x)/rate,"peak":peak,"sha256":hashlib.sha256(f.read_bytes()).hexdigest(),"bytes":f.stat().st_size})
(out/"manifest.json").write_text(json.dumps(rows,indent=2)+"\n")
print(rows)
