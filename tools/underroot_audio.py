"""Original Quiet Roots preview, deterministic 16-second stereo loop.
No samples or external media. Run with Python 3 and ffmpeg/ffprobe.
"""
import math, wave, array, pathlib, subprocess, json, sys
rate=24000
duration=16
n=rate*duration
tau=math.tau
out=pathlib.Path(sys.argv[1])
out.mkdir(parents=True, exist_ok=True)
wav=out/"quiet_roots.wav"
ogg=out/"quiet_roots.ogg"
notes=[(0,48),(2,55),(4,60),(6,62),(8,53),(10,57),(12,60),(14,55)]
def hz(m): return 440*2**((m-69)/12)
def cycle(freq,t): return math.sin(tau*round(freq*duration)*t/duration)
def tone(t,pan):
 bed=sum(cycle(hz(m),t)*v for m,v in [(36,.035),(43,.022),(48,.014)])
 bed*=.8+.2*math.cos(tau*t/duration)
 bell=0
 for idx,(start,m) in enumerate(notes):
  age=(t-start)%duration
  if age<2.8:
   env=(1-math.exp(-age*18))*math.exp(-age*1.8)*(1-age/2.8)**2
   weight=.80+.20*math.cos(idx*1.7+pan)
   bell+=.15*weight*env*(math.sin(tau*hz(m)*age)+.17*math.sin(tau*hz(m)*2.01*age))
 water=.009*cycle(181,t)*cycle(1.125,t+pan)+.006*cycle(227,t)*cycle(.75,t)
 return bed+bell+water
buf=array.array("h")
peak=0
square=0
for i in range(n):
 t=i/rate
 for pan in (-.65,.65):
  v=tone(t,pan)
  peak=max(peak,abs(v));square+=v*v
  buf.append(round(max(-1,min(1,v))*32767))
if sys.byteorder!="little":buf.byteswap()
with wave.open(str(wav),"wb") as f:
 f.setnchannels(2);f.setsampwidth(2);f.setframerate(rate);f.writeframes(buf.tobytes())
subprocess.run(["ffmpeg","-hide_banner","-loglevel","error","-y","-i",str(wav),"-c:a","libvorbis","-q:a","4",str(ogg)],check=True)
probe=json.loads(subprocess.check_output(["ffprobe","-v","error","-show_streams","-of","json",str(ogg)]))
stream=probe["streams"][0]
assert stream["codec_name"]=="vorbis" and stream["channels"]==2 and abs(float(stream["duration"])-duration)<.03
assert peak<.8 and peak>.03
seam=max(abs(tone(0,p)-tone(duration-1/rate,p)) for p in (-.65,.65))
assert seam<.03
report={"duration_seconds":duration,"sample_rate":rate,"channels":2,"peak":peak,"rms":math.sqrt(square/(2*n)),"source_seam_delta":seam,"codec":"vorbis","bytes":ogg.stat().st_size,"human_listening_review":"pending"}
(out/"audio-validation.json").write_text(json.dumps(report,indent=2)+"\n")
print(json.dumps(report))
