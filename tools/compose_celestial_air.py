"""Original offline Cloudgrove wind/water/bell bed; no external samples or model weights."""
import numpy as np, wave, subprocess, shutil, json, sys
from pathlib import Path
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
rate=22050;dur=48;n=rate*dur;t=np.arange(n)/rate
rng=np.random.default_rng(62815)
def noise_band(low,high):
    f=np.fft.rfftfreq(n,1/rate);s=np.fft.rfft(rng.standard_normal(n))
    s*=((f/(f+low))**2)/(1+(f/high)**4)
    z=np.fft.irfft(s,n=n);return z/max(np.std(z),1e-9)
wind=noise_band(60,330);water=noise_band(400,1700)
swell=.65+.18*np.cos(2*np.pi*t/16)+.12*np.cos(2*np.pi*t/12)
mid=wind*.027*swell+water*.007*(.75+.25*np.cos(2*np.pi*t/24))
side=noise_band(120,500)*.006
mix=np.column_stack((mid+side,mid-side))
for start,freq,pan in [(2.2,523.25,-.6),(8.9,659.25,.5),(16.2,783.99,-.4),(23.6,587.33,.6),(31.0,659.25,-.3),(40.2,523.25,.5),(45,783.99,-.25)]:
    tt=np.arange(int(3.1*rate))/rate
    env=np.minimum(1,tt/.025)*np.exp(-tt*1.65)*np.minimum(1,(3.1-tt)/.22)
    sig=(np.sin(2*np.pi*freq*tt)+.17*np.sin(2*np.pi*freq*2.74*tt)*np.exp(-tt*2.5))*env*.033
    idx=(int(start*rate)+np.arange(len(tt)))%n
    mix[idx,0]+=sig*np.sqrt((1-pan)/2);mix[idx,1]+=sig*np.sqrt((1+pan)/2)
dry=mix.copy()
for delay,gain in [(.11,.15),(.27,.09),(.43,.04)]:mix+=np.roll(dry[:,::-1],int(delay*rate),axis=0)*gain
mix=np.tanh(mix*1.25)/1.25
mix*=.24/max(np.max(np.abs(mix)),1e-9)
# Silent seam, circular components already periodic.
fade=np.minimum(1,np.minimum(t/.035,(dur-1/rate-t)/.035));mix*=fade[:,None]
pcm=np.round(mix*32767).astype('<i2')
wav=out/'cloudgrove_celestial_bed.wav'
with wave.open(str(wav),'wb') as f:f.setnchannels(2);f.setsampwidth(2);f.setframerate(rate);f.writeframes(pcm.tobytes())
ogg=out/'cloudgrove_celestial_bed.ogg'
subprocess.run([shutil.which('ffmpeg'),'-hide_banner','-loglevel','error','-y','-i',str(wav),'-c:a','libvorbis','-q:a','3',str(ogg)],check=True,timeout=15)
receipt={'duration':dur,'sample_rate':rate,'channels':2,'peak':float(np.max(np.abs(mix))),'rms_dbfs':float(20*np.log10(np.sqrt(np.mean(mix**2)))),'seam_step':float(np.max(np.abs(mix[0]-mix[-1]))),'bytes':ogg.stat().st_size,'source':'original procedural synthesis; no external samples or model weights'}
assert receipt['peak']<.25 and receipt['seam_step']<.001
(out/'audio_receipt.json').write_text(json.dumps(receipt,indent=2)+'\n')
print(receipt)
