"""Original short regional instrument phrases; procedural, sample-free."""
from pathlib import Path
import numpy as np,wave,hashlib,json
out=Path(__file__).resolve().parents[1]/"art/civic_audio"
rate=22050;rows=[]
for kind,notes,partials in [
 ("woodland",[60,67,64,67],[(1,1),(2.01,.22),(3,.08)]),
 ("royal",[67,71,74,71],[(1,1),(2,.25),(3,.09)]),
 ("sky",[74,78,81,78],[(1,1),(2.76,.14),(4.12,.07)]),
 ("marsh",[62,65,69,65],[(1,1),(2,.14),(3,.05)]),
 ("root",[52,59,64,59],[(1,1),(2.76,.22),(4.1,.06)])]:
 x=np.zeros(rate*4)
 for i,n in enumerate(notes):
  t=np.arange(int(rate*1.45))/rate
  hz=440*2**((n-69)/12)
  y=sum(a*np.sin(2*np.pi*hz*m*t) for m,a in partials)
  env=np.minimum(1,t/.035)*np.exp(-t*(2.4 if kind!="marsh" else 1.2))*np.minimum(1,(1.45-t)/.25)
  start=int(rate*(.08+i*.72));x[start:start+len(y)]+=y[:len(x)-start]*env[:len(x)-start]
 x*=.16/max(abs(x).max(),1e-9)
 f=out/("performance_"+kind+".wav")
 with wave.open(str(f),"wb") as w:
  w.setnchannels(1);w.setsampwidth(2);w.setframerate(rate);w.writeframes((x*32767).astype("<i2").tobytes())
 rows.append({"id":kind,"seconds":4,"peak":.16,"bytes":f.stat().st_size,"sha256":hashlib.sha256(f.read_bytes()).hexdigest()})
(out/"performances.json").write_text(json.dumps(rows,indent=2)+"\n")
print(rows)
