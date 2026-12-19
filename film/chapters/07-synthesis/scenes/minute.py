from pathlib import Path
import sys,os
from forge import build
folder=Path(__file__).resolve().parent
source=(folder/'title7.py').read_text(encoding='utf-8-sig').split('\nif proof:\n')[0]
source=source.replace('data=geometry(t)','data=geometry(t) if t<22.5 else objects').replace(' scene.use();scene.clear(depth=1.);draw.render(vertices=3)',''' scene.use();scene.clear(depth=1.)
 if t<22.5:draw.render(vertices=3)
 else:
  objects,zoom7,act,events,music=build(t)
  sky['clock']=t;sky['act']=act;sky['music7']=music
  waves=np.zeros((10,4),'f4');weights=np.zeros(10,'f4')
  for j,(x,y,z,dt,amp) in enumerate(events[:10]):
   mag=zoom7/(1.-zoom7*z*.42)
   waves[j]=(x*mag,y*mag,z,dt);weights[j]=amp
  sky['impact'].write(waves.tobytes());sky['power7'].write(weights.tobytes())
  clouds.render(vertices=3)''').replace("  buf.write(data.tobytes())","""  if t>=22.5:
   obj['pan']=obj['yaw']=obj['roll']=0.
   obj['scale']=zoom7
  buf.write(data.tobytes())""")
# Compact nuclei need weaker overlapping emission than the separated atoms of the title.
source=source.replace("code(root7/'molecule.frag')","code(root7/'molecule.frag').replace('float pulse=.94+.16*p;', 'float pulse=(.94+.16*p)*(seconds>=22.5&&seconds<59.55?.69:1.);').replace('pulse*.245','pulse*(seconds>=22.5&&seconds<59.55?.056:.245)').replace('hue*halo*mix','hue*halo*(seconds>=22.5&&seconds<59.55?.33:1.)*mix').replace('incident*1.14','incident*(seconds>=22.5&&seconds<59.55?.36:1.14)')")
exec(source)
sky,clouds=shader('../Track07/furnace')
N=2220
if proof:
 stamps=list(map(float,sys.argv[2:])) or [22.85,24.22,25.6,28.25,30.9,32.26,34.47,37.52,41.87,43.02,47.36,50.88,54.95,57.78,59.35,60.22,63.8,67.14,71.05,75.5,79.1,83.18,85.78,91.33]
 board=Image.new('RGB',(1440,270*((len(stamps)+2)//3)))
 for j,t in enumerate(stamps):
  im=frame7(t)
  board.paste(im.resize((480,270),Image.Resampling.LANCZOS),(480*(j%3),270*(j//3)))
 board.save(folder/'Forge.jpg',quality=96)
else:
 for start,stop in ((0,540),(540,1020),(1020,1429),(1429,1850),(1850,N)):
  dest=folder/f'Cycle{start}.mp4'
  if dest.exists():continue
  proc=sp.Popen('ffmpeg -v error -y -f rawvideo -pix_fmt nv12 -s 3840x2160 -r 24 -i - -an -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:v h264_nvenc -preset p6 -profile:v high -b:v 43M -maxrate 54M -bufsize 86M -bf 2 -g 48'.split()+[str(folder/'working.mp4')],stdin=sp.PIPE)
  for i in range(start,stop):proc.stdin.write(frame7(i/24))
  proc.stdin.close();assert proc.wait()==0;(folder/'working.mp4').replace(dest)
  print(stop,flush=True)
