#!/usr/bin/env python3
"""Bellroot: From the First Bell to the Last Lantern. Original 36s stereo teaser.
Uses only deterministic synthesis; no samples, external audio or music models.
Requires Python 3, numpy and soundfile. ffmpeg is optional for an MP3 derivative.
"""
import argparse, hashlib, json, pathlib, shutil, subprocess
import numpy as np
import soundfile as sf

def compose(out):
    out=pathlib.Path(out); out.mkdir(parents=True,exist_ok=True)
    sr=32000; duration=36.; n=int(sr*duration); x=np.zeros((n,2),dtype=np.float64)
    rng=np.random.default_rng(12132026)
    def note(at,midi,amp,length,kind,pan=0):
        i=int(at*sr); t=np.arange(min(int(length*sr),n-i))/sr
        if not len(t): return
        w=2*np.pi*440*2**((midi-69)/12)*t
        if kind=='bell': y=(np.sin(w)+.22*np.sin(2.76*w)*np.exp(-t*5)+.09*np.sin(4.12*w)*np.exp(-t*7))*np.exp(-t/.95)
        elif kind=='piano': y=(np.sin(w)+.25*np.sin(2*w+.03)+.10*np.sin(3*w))*np.exp(-t/1.05)
        elif kind=='bass': y=(np.sin(w)+.17*np.sin(2*w))*np.exp(-t/1.7)
        else: y=(np.sin(w+.1*np.sin(2*np.pi*.33*t))+.1*np.sin(2*w))*np.sin(np.pi*t/length)**2
        env=np.minimum(t/.04,1)*np.minimum(np.maximum(0,length-t)/.18,1)
        gain=np.array([np.cos((pan+1)*np.pi/4),np.sin((pan+1)*np.pi/4)])
        x[i:i+len(t)]+=amp*(y*env)[:,None]*gain
    # 72 BPM, 10 bars of four beats (33.33 s), then a natural 2.67 s tail.
    beat=60/72; bar=4*beat
    chords=[(48,55,60,64,67),(45,52,57,60,64),(41,53,57,60,67),(43,55,59,62,67),(45,52,57,60,69),(40,52,55,59,67),(41,53,57,60,65),(43,55,59,62,67),(48,55,60,64,72),(48,55,60,64,67)]
    # Reprise the project's own closing motif; new orchestration and phrasing.
    melody=[[(0,72),(1.5,67),(3,64)],[(.5,69),(2.5,64)],[(0,65),(2,69)],[(1,67),(3,62)],[(0,72),(1.5,76),(3,81)],[(0,79),(2,77)],[(0,76),(2,72)],[(0,74),(2,71)],[(0,72),(2,67)],[(0,72)]]
    for b,(bass,*tones) in enumerate(chords):
        start=b*bar; lift=[.60,.70,.85,.92,1,1,1.08,1.10,.85,.58][b]
        note(start,bass,.075*lift,3.1,'bass')
        for j,m in enumerate(tones):
            note(start+.11+j*.48,m,.055*lift,2.65,'piano',(-1)**j*.28)
            if 2<=b<=8: note(start,m,.018*lift,bar+.3,'pad',(-1)**j*.5)
        for j,(t,m) in enumerate(melody[b]): note(start+t*beat+.045,m,.087*lift,3.0 if b==9 else 2.1,'bell' if j==0 else 'piano',.12 if j==0 else -.16)
        if 2<=b<=7:
            for k in (0,2):
                st=int((start+k*beat+.06)*sr); t=np.arange(int(.22*sr))/sr
                noise=np.convolve(rng.standard_normal(len(t)),np.ones(28)/28,mode='same')*.016*lift*np.exp(-t*17)*np.minimum(t/.025,1)
                x[st:st+len(t)]+=noise[:,None]*np.array([.8,.6])
    # Quiet asymmetric room reflections with zero padding (no circular seam).
    dry=x.copy()
    for delay,g in [(.145,.13),(.287,.065),(.423,.035)]:
        k=int(delay*sr); x[k:]+=dry[:-k,::-1]*g
    x[:int(.10*sr)]*=np.linspace(0,1,int(.10*sr))[:,None]
    x[-int(1.15*sr):]*=np.linspace(1,0,int(1.15*sr))[:,None]
    rms=np.sqrt(np.mean(x*x)); x*=min(10**(-20/20)/rms,10**(-1.5/20)/max(abs(x).max(),1e-12))
    wav=out/'bellroot_first_bell_last_lantern.wav'; sf.write(wav,x,sr,subtype='PCM_24')
    mono=x.mean(axis=1); power=abs(np.fft.rfft(mono*np.hanning(n)))**2; freq=np.fft.rfftfreq(n,1/sr)
    result={'title':'From the First Bell to the Last Lantern','duration_seconds':duration,'score_bpm':72,'sample_rate':sr,'channels':2,'rms_dbfs':round(20*np.log10(np.sqrt(np.mean(x*x))),2),'peak_dbfs':round(20*np.log10(np.max(abs(x))),2),'spectral_centroid_hz':round(float((freq*power).sum()/power.sum()),1),'above_5khz_percent':round(float(100*power[freq>5000].sum()/power.sum()),3),'finite_samples':bool(np.isfinite(x).all()),'source':'Original deterministic synthesis of Bellroot motif; no third-party samples or music model outputs. Teaser cue, not a seamless gameplay loop. Owner listening approval pending.','wav_sha256':hashlib.sha256(wav.read_bytes()).hexdigest()}
    if shutil.which('ffmpeg'):
        mp3=out/'bellroot_first_bell_last_lantern.mp3'; subprocess.run(['ffmpeg','-v','error','-y','-i',str(wav),'-c:a','libmp3lame','-b:a','192k',str(mp3)],check=True)
        result['mp3_sha256']=hashlib.sha256(mp3.read_bytes()).hexdigest()
    (out/'audio_profile.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps(result,indent=2))
if __name__=='__main__':
    ap=argparse.ArgumentParser(); ap.add_argument('--output',required=True); args=ap.parse_args(); compose(args.output)
