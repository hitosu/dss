from pathlib import Path
import sys,os
import forge4,carbon4,organic4
def build(t):
 return (forge4 if t<92.5 else carbon4 if t<3061/24 else organic4).build(t)
folder=Path(__file__).resolve().parent
source=(folder/'title7.py').read_text(encoding='utf-8-sig').split('\nif proof:\n')[0]
source=source.replace('data=geometry(t)','data=geometry(t) if t<22.5 else objects').replace(' scene.use();scene.clear(depth=1.);draw.render(vertices=3)',''' scene.use();scene.clear(depth=1.)
 if t<22.5:draw.render(vertices=3)
 else:
  objects,zoom7,act,events,music=build(t)
  sky,clouds=contexts[0 if t<92.5 else 1 if t<3061/24 else 2]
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
# Keep the title material, but attenuate the far side of the deep structures.
source=source.replace('exec_NEVER','').replace("code(root7/'molecule.frag')", """code(root7/'molecule.frag').replace('float m=length(v);','float m=length(v);float rear=seconds>=159.5?smoothstep(.0,4.4,-a.z):0.;').replace('float pulse=', 'hue=mix(hue,vec3(.48,.086,.052),rear*.74);float pulse=(1.-.37*rear)*').replace('sphere*alpha*pulse','sphere*alpha*pulse*(1.-.24*rear)').replace('float strength=1.044','float strength=(seconds>=159.5?1.22-.59*smoothstep(0.,4.,-.5*(a.z+b.z)):1.044)')""")
source=source.replace("code(root7/'molecule.frag')","code(root7/'life.frag')")
source=source.replace("code(root7/'molecule.vert')", "code(root7/'molecule.vert').replace('x.xy*scale/z','x.xy*scale/max(.24,z)').replace('scale/(1.-scale*(a.z+b.z)*.21)','scale/max(.24,1.-scale*(a.z+b.z)*.21)')")
exec(source)
contexts=[shader('../Track07/'+name) for name in ('furnace','carbon','tide')]
N=6144
sections=(1020,1429,1850,2220,2675,3061,3572,3828,4342,4596,5108,5364,5889,6144)
if proof:
 stamps=list(map(float,sys.argv[2:])) or [127.6,131.2,135.3,139.5,143.5,148.6,149.3,152.3,157.7,159.3,163.5,168.75,171.6,175.6,180.4]
 board=Image.new('RGB',(1440,270*((len(stamps)+2)//3)))
 for j,t in enumerate(stamps):
  im=frame7(t)
  board.paste(im.resize((480,270),Image.Resampling.LANCZOS),(480*(j%3),270*(j//3)))
 board.save(folder/'Flow.jpg',quality=96)
else:
 for start,stop in zip(sections,sections[1:]):
  if start<int(sys.argv[2]) or start>=int(sys.argv[3]):continue
  dest=folder/f'Flow{start}.mp4'
  if dest.exists():continue
  proc=sp.Popen('ffmpeg -v error -y -f rawvideo -pix_fmt nv12 -s 3840x2160 -r 24 -i - -an -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:v h264_nvenc -preset p6 -profile:v high -b:v 43M -maxrate 54M -bufsize 86M -bf 2 -g 48'.split()+[str(folder/'life.tmp.mp4')],stdin=sp.PIPE)
  for i in range(start,stop):proc.stdin.write(frame7(i/24))
  proc.stdin.close();assert proc.wait()==0;(folder/'life.tmp.mp4').replace(dest)
  print(stop,flush=True)
