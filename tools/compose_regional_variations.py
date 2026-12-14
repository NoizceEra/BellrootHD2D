"""Original pastoral Crownlands variation and Cloudgrove airship waltz.
Uses the established circular stereo synthesis and encoder, without external samples.
"""
from pathlib import Path
source=Path(__file__).resolve().parent/"compose_lebellia_royal.py"
exec(source.read_text().split("report=[]")[0])
royal_chords=chords.copy();royal_motifs=motifs.copy()
# Crownlands retains the opening motif, softened with harp and flute.
pastoral_chords=[(43,55,59,62,67),(40,52,55,59,67),(48,55,60,64,67),(50,54,57,62,69)]*4
pastoral_motifs=[[(0,74,1.5),(2,71,1),(3,69,.75)],[(0,67,2),(2.5,71,1.5)],[(0,72,1.5),(2,76,1),(3,74,1)],[(0,69,2.5)]]+royal_motifs[4:8]+[[(0,67,2),(2.5,69,1)],[(0,71,1.5),(2,74,1)],[(0,76,1.5),(2,72,1)],[(0,69,2.5)]]+royal_motifs[12:]
sky_chords=[(50,57,62,66,69),(47,54,59,62,66),(43,55,59,62,69),(45,57,61,64,71),(50,57,62,66,71),(42,54,57,61,66),(43,55,59,62,67),(45,57,62,64,69)]*2
sky_motifs=[[(0,78,1),(1.5,81,1),(3,76,.7)],[(0,74,2),(2.5,78,1)],[(0,79,1.5),(2,76,1),(3,74,.7)],[(0,73,2.5)],[(0,81,1.5),(2,83,1),(3,78,.7)],[(0,76,2),(2.5,73,1)],[(0,74,1.5),(2,79,1)],[(0,76,2.5)],[(0,78,1.5),(2,81,1)],[(0,83,1),(1.5,81,1),(3,78,.75)],[(0,79,2),(2.5,74,1)],[(0,73,2.5)],[(0,86,1.5),(2,81,1),(3,78,.75)],[(0,76,2),(2.5,73,1)],[(0,79,1.5),(2,76,1),(3,74,.75)],[(0,73,2),(2.5,76,1)]]
report=[]
for name,title,profile,bed in [("crownlands_pastoral","Roads Beneath the Crown","pastoral",False),("cloudgrove_skyline","Sails Above the Canopy","sky",False),("crownlands_air","Crownlands Breeze","pastoral",True),("cloudgrove_air","High Canopy Wind","sky",True)]:
 chords,motifs=(pastoral_chords,pastoral_motifs) if profile=="pastoral" else (sky_chords,sky_motifs)
 x=render(chamber=profile=="pastoral",bed=bed)
 if bed and profile=="sky":
  # Use a different noise realization and slightly brighter, decorrelated air.
  x=np.roll(x[:,::-1],RATE*7,axis=0)
 with tempfile.TemporaryDirectory() as tmp:
  path=Path(tmp)/"source.wav"
  with wave.open(str(path),"wb") as w:
   w.setnchannels(2);w.setsampwidth(2);w.setframerate(RATE);w.writeframes((x*32767).astype("<i2").tobytes())
  dest=OUT/(name+".ogg")
  subprocess.run(["ffmpeg","-y","-loglevel","error","-i",str(path),"-c:a","libvorbis","-q:a","3",str(dest)],check=True)
  decoded=subprocess.check_output(["ffmpeg","-loglevel","error","-i",str(dest),"-f","f32le","-ac","2","-ar",str(RATE),"-"])
  z=np.frombuffer(decoded,dtype="<f4").reshape(-1,2)
  assert abs(len(z)/RATE-DUR)<.02 and np.max(abs(z))<.6
  entry={"id":name,"title":title,"duration_s":len(z)/RATE,"bpm":None if bed else 80,"rms_dbfs":round(float(20*np.log10(np.sqrt(np.mean(z*z)))),2),"peak_dbfs":round(float(20*np.log10(abs(z).max())),2),"bytes":dest.stat().st_size,"sha256":hashlib.sha256(dest.read_bytes()).hexdigest()}
  report.append(entry);print(entry)
(OUT/"regional_variations.json").write_text(json.dumps(report,indent=2)+"\n")
