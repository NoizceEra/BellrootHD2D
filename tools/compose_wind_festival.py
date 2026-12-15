"""Original procedural festival loop: no external samples or model weights."""
import numpy as np, sys, wave
from pathlib import Path
sr=24000; beat=.75; beats=32; length=int(sr*beat*beats)
mix=np.zeros((length,2),np.float64)
def note(midi, start, duration, gain, pan, bell=False):
    t=np.arange(int(sr*duration))/sr
    f=440*2**((midi-69)/12)
    env=np.minimum(1,t/.035)*np.exp(-t/(.48 if bell else .9))*np.minimum(1,(duration-t)/.12)
    sig=(np.sin(2*np.pi*f*t)+.24*np.sin(2*np.pi*f*2*t)+(.12 if bell else .04)*np.sin(2*np.pi*f*3.01*t))*env*gain
    idx=(int(start*beat*sr)+np.arange(t.size))%length
    for side,p in enumerate([np.sqrt((1-pan)/2),np.sqrt((1+pan)/2)]):np.add.at(mix[:,side],idx,sig*p)
chords=[(55,59,62,66),(52,55,59,62),(48,52,55,59),(50,54,57,60)]*2
for bar,ch in enumerate(chords):
    note(ch[0]-12,4*bar,2.4,.12,-.18)
    for i in range(8):
        note(ch[i%4]+12,bar*4+i*.5,1.1,.072,(-1)**i*.35,True)
    if bar%2==0:note(ch[2]+24,bar*4+1.5,1.6,.055,.25,True)
    else:note(ch[1]+24,bar*4+2.5,1.4,.05,-.25,True)
# Circular echoes preserve the loop boundary.
mix+=.10*np.roll(mix[:,::-1],int(sr*.26),axis=0)+.055*np.roll(mix,int(sr*.52),axis=0)
mix*=.27/max(np.abs(mix).max(),.001)
with wave.open(str(Path(sys.argv[1])),"wb") as f:
    f.setnchannels(2);f.setsampwidth(2);f.setframerate(sr);f.writeframes((mix*32767).astype("<i2").tobytes())
print("original 24-second loop", "peak",round(float(np.abs(mix).max()),3),"RMS",round(float(np.sqrt(np.mean(mix**2))),4))
