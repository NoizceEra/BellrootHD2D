"""Bellroot original adventure cues. Deterministic filtered noise and resonances."""
from pathlib import Path
import numpy as np, wave, json, hashlib
out=Path(__file__).resolve().parents[1]/"art/adventure_audio";out.mkdir(exist_ok=True)
rate=22050
# id, seconds, start Hz, end Hz, noise fraction, decay, peak, resonant interval
specs=[
 ("cast",.25,440,660,.10,11,.15,1.5),
 ("arrow",.14,630,210,.70,19,.13,1.4),
 ("bell_cast",.42,523,523,.015,7,.17,2.76),
 ("frost_cast",.34,760,390,.24,8,.15,2.41),
 ("wind_cast",.28,210,440,.85,10,.14,1.5),
 ("spark_cast",.17,850,340,.55,17,.16,1.43),
 ("earth_cast",.29,170,65,.48,12,.18,1.6),
 ("root_cast",.26,260,390,.52,12,.14,1.5),
 ("frost_hit",.22,680,430,.42,13,.15,2.76),
 ("spark_hit",.16,980,220,.68,20,.16,1.6),
 ("earth_hit",.25,120,55,.52,15,.19,1.5),
 ("strike",.15,240,85,.58,18,.17,1.5),
 ("hit",.12,190,70,.55,24,.15,1.3),
 ("hurt",.20,170,95,.30,13,.16,1.2),
 ("boom",.46,95,36,.53,10,.19,1.4),
 ("heal",.36,392,523,.035,7,.13,1.5),
 ("shield",.30,294,392,.12,9,.14,2.01),
 ("dash",.19,180,370,.82,12,.13,1.5),
 ("die",.30,330,130,.16,10,.14,1.5),
 ("loot",.19,660,880,.04,12,.09,1.5),
 ("treasure",.36,440,660,.04,7,.13,2.0),
 ("ui_equip",.18,290,210,.32,15,.105,2.01),
 ("ui_craft",.27,330,440,.30,10,.115,1.5),
 ("ui_salvage",.21,320,160,.42,14,.10,1.6),
 ("step_grass",.13,115,55,.85,23,.085,1.3),
 ("step_wood",.12,220,125,.35,25,.09,1.8),
 ("step_stone",.10,310,175,.43,29,.085,2.01),
 ("step_water",.19,270,95,.88,16,.085,1.4)]
rows=[]
for i,(name,dur,f0,f1,noise,decay,peak,ratio) in enumerate(specs):
 rng=np.random.default_rng(5800+i)
 n=round(rate*dur);t=np.arange(n)/rate
 phase=2*np.pi*(f0*t+.5*(f1-f0)*t*t/dur)
 raw=rng.normal(0,1,n)
 k=9 if name in ("step_grass","step_water","boom","earth_cast","earth_hit","wind_cast") else 3
 grit=np.convolve(raw,np.ones(k)/k,"same")
 grit/=max(.001,np.std(grit))
 if name=="step_water":grit*=.65+.35*np.sin(2*np.pi*19*t)
 tone=np.sin(phase)+.27*np.sin(phase*ratio)*np.exp(-t*18)
 if name in ("loot","treasure","heal"):
  tone=.7*np.sin(phase)+.3*np.sin(phase*1.5)
 env=np.minimum(1,t/.008)*np.exp(-t*decay)*np.minimum(1,(dur-t)/.025)
 x=((1-noise)*tone+noise*.55*grit)*env
 x=np.tanh(x*1.2);x*=peak/max(.001,abs(x).max())
 f=out/(name+".wav")
 with wave.open(str(f),"wb") as w:
  w.setnchannels(1);w.setsampwidth(2);w.setframerate(rate);w.writeframes((x*32767).astype("<i2").tobytes())
 rows.append({"id":name,"seconds":len(x)/rate,"peak":peak,"bytes":f.stat().st_size,"sha256":hashlib.sha256(f.read_bytes()).hexdigest()})
(out/"manifest.json").write_text(json.dumps(rows,indent=2)+"\n")
print(len(rows),"original adventure cues",sum(r["bytes"] for r in rows),"bytes")
