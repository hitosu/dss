"""Extract the original sleeve camera, background, depth and response passes."""
from pathlib import Path
import sys,os
import numpy as np
root=Path(__file__).resolve().parent
dest=root/'tmp'/'covers'
dest.mkdir(exist_ok=True)
plate=root.parent/'Covers/Tracks/plates.py'
k=int(sys.argv[1])
stamp=['','19','89','154','279','194','309','201','177.8'][k]
sys.argv=['plates',str(k),'1600',stamp]
def alter(file,s):
 if file=='life.frag':s=s.replace('float pulse=.94+.16*p;', 'uniform' if False else 'float pulse=(.94+.16*p)*boost;').replace('void main(){','uniform float boost;void main(){')
 if file=='title7.py':s=s.replace("obj['seconds']=t","obj['seconds']=t;obj['boost']=1.62 if accent else 1.")
 if file=='voyage.py':
  # Preserve pulses in the tubes, omit the frozen frame of the secondary arcs.
  s=s.replace("added=snare27.active(j,i)","added=False").replace("    for ribbons,is_side in","    ribbons=bolts=None\n    for ribbons,is_side in")
  s=s.replace("tide.lamps(i).tobytes()", "tide.lamps(i+accent).tobytes()")
  s=s.replace('sky.render(vertices=3)','sky.render(vertices=3)\n    if empty:solid=glass=wind=ribbons=bolts=None').replace('geo["beatArc"]','geo["beatArc"]')
 if file=='render.py' and k==3:
  s=s.replace('signal=responses[i]', 'signal=(1.,1.,.5,1.) if accent else responses[i]').replace('beat=top','beat=1. if accent else top')
  s=s.replace(';va.render();',';empty or va.render();').replace('beacon=float(beacons[i])','beacon=1. if accent else float(beacons[i])')
 if file=='render.py' and k==4:
  s=s.replace("T=t,mag0","T=t,mag0").replace('sceneQuad.render(vertices=3)',"lake['cleanMenu']=int(empty);sceneQuad.render(vertices=3)")
 if file=='lake.frag':
  s=s.replace('if(delta.z>.2&&T>2.2)', 'if(cleanMenu==0&&delta.z>.2&&T>2.2)').replace('void main(){','uniform int cleanMenu;void main(){').replace('if(shot==32&&T>=274.36)', 'if(cleanMenu==0&&shot==32&&T>=274.36)')
 if file=='render.py' and k==4:
  s=s.replace(';body.render()',';empty or body.render()').replace('riff=strings[i,:4]','riff=strings[i+accent,:4]').replace('riffTail=strings[i,4:]','riffTail=strings[i+accent,4:]')
 if file=='pair.glsl':
  s=s.replace('float heat=1.+','float heat=(auxMenu==3?1.7:1.)+').replace('c+=streamLight(', 'c+=(auxMenu==3?1.7:1.)*streamLight(')
  s=s.replace('void main(){','uniform int auxMenu;\nvoid main(){').replace(' vec3 hot=vec3(1.,.38',' if(auxMenu==1){frag=vec4(c,1.);return;}\n vec3 hot=vec3(1.,.38').replace('frag=vec4(c,1.);\n}', 'frag=vec4(c,max(ra/max(ra,length(p-a)),rb/max(rb,length(p-b))));\n}')
 if file=='near.frag':
  s=s.replace('void main(){','uniform int auxMenu;\nvoid main(){').replace('    c+=bloomPair(q,a,b)','    if(auxMenu==1){frag=vec4(c,1.);return;}\n    c+=bloomPair(q,a,b)').replace('  if(shot==5)c=occultation','  if(auxMenu==2){frag=vec4(vec3(max(r/max(r,length(q-a)),s/max(s,length(q-b)))),1.);return;}\n  if(shot==5)c=occultation')
 if file=='title7.py':
  s=s.replace(' if len(data):',' if len(data) and not empty:')
 if file=='render6.py':s=s.replace('drums=tuple(a[:4])','drums=(1.,.92,1.,1.) if accent else tuple(a[:4])')
 if file=='chapter.py':
  s=s.replace('give(song,view=V,lens=F,t=t,eye=eye)','give(song,view=V,lens=F,t=t+accent/24,eye=eye)').replace(' if rays and not empty:', ' if rays and not empty:')
  s=s.replace(' if rays:\n  give(song',' if rays and not empty:\n  give(song').replace('  if arr:group[1].render(instances=len(arr))','  if arr and not empty:group[1].render(instances=len(arr))')
  s=s.replace('if arr and not empty:group','if arr:group').replace(' beat19=drum19',' if not empty and not accent:print("groups",[(l,len(a),sorted(set(int(v[8]) for v in a))) for l,a in enumerate(items) if a])\n beat19=drum19')
 return s
def capture(g,k,i):
 from PIL import Image
 from functools import partial
 size=g['size']
 if k==2:
  j=int(np.searchsorted(g['edit_bounds'],i,'right')-1)
  print("shot",j)
  fn=partial(g['frame'],j,i,g['prepare'](j),True)
 if k==3:fn=partial(g['frame'],i)
 if k==4:fn=partial(g['frame'],i,True)
 if k in (5,6):
  j=int(np.searchsorted(g['cuts'],i,'right')-1)
  g['p'],g['draw']=g['shader']('pair' if k==5 else 'near')
  fn=partial(g['frame'],j,i)
 if k==7:fn=partial(g['frame7'],i/24)
 if k==8:
  import inspect
  ns=g['scene'].__globals__
  original=g['scene']
  code=inspect.getsource(original).replace('swim=False,bow=0):','swim=False,bow=0):\n  return')
  exec(code,ns)
  clean=ns['scene']
  fn=partial(g['render'],i)
 extra={2:range(-12,25,3),4:[-6,4,9,14,20],8:[-3,3,6,9]}.get(k,[7])
 for label,empty,accent in [('full',False,0),('back',True,0)]+[(f'light{j}',False,x) for j,x in enumerate(extra)]:
  if k==8:g['scene']=clean if empty else original
  g.update(empty=empty,accent=accent)
  if k in (5,6):g['p']['auxMenu']=3 if k==5 and accent else int(empty)
  im=fn()
  if isinstance(im,bytes):im=Image.frombytes('RGB',size,im).transpose(Image.Transpose.FLIP_TOP_BOTTOM)
  im.save(dest/f'{k}{label}.png',compress_level=1)
  if label!='full':continue
  if k not in (5,6):
   fb=g[{2:'canvas',3:'target',4:'objfb',7:'scene',8:'fb'}[k]]
   z=1-np.frombuffer(fb.read(attachment=-1,components=1,dtype='f4'),np.float32).reshape(size[::-1])[::-1]
  else:
   if k==6:
    g['p']['auxMenu']=2
    fn()
   z=np.frombuffer(g['fb'].read(components=4,dtype='f4'),np.float32).reshape(*size[::-1],4)[::-1,:,3 if k==5 else 0]
  np.save(dest/f'{k}z.npy',z)
  print(k,size,np.percentile(z,[0,25,50,80,95,99,100]))
  if z.max()>0:Image.fromarray(np.uint8(255*np.clip(z/max(1e-5,np.percentile(z,99)),0,1))).save(dest/f'{k}depth.png')
s=plate.read_text().split('  if k in [1,3]:im=')[0].replace('  return src','  return alter(self.name,src)')+'  capture(g,k,i)\nplate()\n'
exec(s,dict(__file__=str(plate),alter=alter,capture=capture))
