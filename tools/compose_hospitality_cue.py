"""Quiet ceramic cup and spoon taps. Original deterministic synthesis."""
from pathlib import Path
import numpy as np,wave,hashlib,json
out=Path(__file__).resolve().parents[1]/"art/civic_audio"
r=22050;x=np.zeros(r*2);rng=np.random.default_rng(7741)
for offset,freq in [(.12,730),(.48,1040),(1.02,590)]:
 t=np.arange(round(r*.43))/r
 env=np.minimum(1,t/.009)*np.exp(-t*13)*np.minimum(1,(.43-t)/.035)
 y=(np.sin(2*np.pi*freq*t)+.22*np.sin(2*np.pi*freq*2.71*t)+.08*rng.normal(0,1,len(t)))*env
 i=round(offset*r);x[i:i+len(t)]+=y
x*=.09/max(abs(x).max(),1e-9)
f=out/"dining.wav"
with wave.open(str(f),"wb") as w:
 w.setnchannels(1);w.setsampwidth(2);w.setframerate(r);w.writeframes((x*32767).astype("<i2").tobytes())
(out/"dining.json").write_text(json.dumps({"id":"dining","seconds":2,"peak":.09,"sha256":hashlib.sha256(f.read_bytes()).hexdigest()},indent=2)+"\n")
