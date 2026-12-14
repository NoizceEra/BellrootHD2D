"""Original woodland and marsh scores, 48-second circular stereo loops."""
from pathlib import Path
exec((Path(__file__).resolve().parent/"compose_lebellia_royal.py").read_text().split("report=[]")[0])
home_chords=[(48,55,60,64,67),(45,52,57,60,64),(41,53,57,60,65),(43,55,59,62,67),
(48,55,60,64,69),(40,52,55,59,64),(41,53,57,60,65),(43,55,60,62,67)]*2
home_melody=[[(0,72,1),(1.5,76,1),(3,67,.75)],[(0,69,1.5),(2,72,1.5)],[(0,77,1),(1.5,76,1),(3,72,.75)],[(0,74,2),(2.5,71,1)],
[(0,72,1),(1.5,76,1),(3,81,.75)],[(0,79,1.5),(2,76,1)],[(0,77,1.5),(2,72,1)],[(0,67,2.5)],
[(0,72,1),(1.5,76,1),(3,79,.75)],[(0,81,2),(2.5,76,1)],[(0,77,1),(1.5,74,1),(3,72,.75)],[(0,71,2),(2.5,74,1)],
[(0,76,1),(1.5,79,1),(3,81,.75)],[(0,79,1.5),(2,76,1)],[(0,72,1.5),(2,69,1)],[(0,74,1.5),(2,71,1),(3.5,67,.5)]]
marsh_chords=[(50,57,60,65,69),(55,62,65,69,72),(48,55,60,64,67),(50,57,60,65,69),
(46,53,58,62,65),(55,62,65,70,74),(48,55,60,64,69),(50,57,60,65,69)]*2
marsh_melody=[[(0,69,2),(2.5,65,1)],[(0,67,1.5),(2,72,1.5)],[(0,64,2),(3,67,.75)],[(0,65,2.5)],
[(0,70,1.5),(2,65,1.5)],[(0,74,2),(2.5,70,1)],[(0,67,1.5),(2,64,1)],[(0,65,2.5)],
[(0,69,1),(1.5,72,1),(3,77,.75)],[(0,74,2),(2.5,70,1)],[(0,72,1.5),(2,67,1)],[(0,65,2.5)],
[(0,77,1.5),(2,74,1)],[(0,70,1.5),(2,67,1.5)],[(0,64,1.5),(2,67,1)],[(0,65,2),(3,69,.75)]]
report=[]
for name,title,chords,motifs,chamber in [("chimecross_home","Where the First Bell Rings",home_chords,home_melody,False),("willowmere_reeds","Lanterns on Stillwater",marsh_chords,marsh_melody,True)]:
 x=render(chamber=chamber,bed=False)
 with tempfile.TemporaryDirectory() as tmp:
  path=Path(tmp)/"source.wav"
  with wave.open(str(path),"wb") as w:
   w.setnchannels(2);w.setsampwidth(2);w.setframerate(RATE);w.writeframes((x*32767).astype("<i2").tobytes())
  dest=OUT/(name+".ogg")
  subprocess.run(["ffmpeg","-y","-loglevel","error","-i",str(path),"-c:a","libvorbis","-q:a","4",str(dest)],check=True)
  decoded=subprocess.check_output(["ffmpeg","-loglevel","error","-i",str(dest),"-f","f32le","-ac","2","-ar",str(RATE),"-"])
  z=np.frombuffer(decoded,dtype="<f4").reshape(-1,2)
  assert abs(len(z)/RATE-DUR)<.02 and np.max(abs(z))<.6
  entry={"id":name,"title":title,"duration_s":len(z)/RATE,"bpm":80,"rms_dbfs":round(float(20*np.log10(np.sqrt(np.mean(z*z)))),2),"peak_dbfs":round(float(20*np.log10(abs(z).max())),2),"bytes":dest.stat().st_size,"sha256":hashlib.sha256(dest.read_bytes()).hexdigest()}
  report.append(entry);print(entry)
(OUT/"woodland_marsh_music.json").write_text(json.dumps(report,indent=2)+"\n")
