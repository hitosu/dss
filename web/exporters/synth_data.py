from pathlib import Path
import math,os,sys,gzip,json,struct
import numpy as np
out=Path('Film/07').resolve();out.mkdir(exist_ok=True)
root=out.parents[2]/'Track07';os.chdir(root);sys.path.insert(0,str(root))
import forge4,carbon4,organic4,cell7,field7,hall
from visibility7 import visibility,detail
from math import *
code=lambda p:Path(p).read_text(encoding='utf-8-sig')
root7=root
src=code('title7.py')
exec(src[src.index('hits=np.loadtxt'):src.index('def frame7')])
exec('def pose(t):\n  obj={}\n'+src[src.index("  obj['pan']"):src.index('  buf.write')]+'  return list(obj.values())')
class Capture:
 def program(self,**kw):return {}
 def buffer(self,b):return b
 def vertex_array(self,p,attrs,ids):
  j=len(meshes);meshes.append([len(ids)//4,len(attrs[1][0])//48])
  for n,data in zip(['uv','inst','idx'],[attrs[0][0],attrs[1][0],ids]):save(n+str(j),data)
def save(k,raw):(out/(k+'.bin')).write_bytes(gzip.compress(raw,3,mtime=0))
meshes=[]
hall.setup(Capture(),None,root)
field=field7.field();save('field',field.tobytes())
dist=np.linalg.norm(field[:,:3],axis=1)
(out/'hall.json').write_text(json.dumps(meshes))
def nearby():
 chunks=[]
 for mid,phase,seed,weight in cell7.ribbons:
  direction=np.gradient(mid[:,:2],axis=0)
  cross=np.column_stack((-direction[:,1],direction[:,0],np.zeros(len(mid))))
  cross*=4.7/np.maximum(.01,np.linalg.norm(cross,axis=1,keepdims=True))
  pos=np.stack((mid-cross,mid+cross),axis=1).reshape(-1,3)
  u=np.arange(len(mid))*.5984/.577
  st=np.column_stack((np.repeat(u,2),np.tile([-4.7,4.7],len(mid))))
  chunks.append(np.column_stack((pos,st,np.full(len(pos),phase),np.full(len(pos),seed),np.repeat(weight,2))))
 return np.vstack(chunks).astype('f4') if chunks else np.empty((0,8),'f4')
for start in range(0,6385,96):
 chunk=bytearray()
 for i in range(start,min(start+96,6385)):
  t=i/24
  shift=np.zeros(3);v=1;alpha=n=beat=cycle=0;strip=np.empty((0,8),'f4')
  if i<540:
   d=geometry(t);pan,s,yaw,roll=pose(t);act=0;music=np.zeros(4);events=[]
  else:
   mod=forge4 if t<92.5 else carbon4 if i<3061 else organic4 if i<5108 else cell7
   d,s,act,events,music=mod.build(t);pan=yaw=roll=0
   if i>=5108:
    shift=cell7.pan5(t)
    vis,accent=visibility(s);v=vis*detail(s)
    if v<=0:d=d[:0]
    if accent<=0:events=[]
    d[:,8]*=accent
    if 236<t<260 and vis>0:
     n=int(np.searchsorted(dist,3.51/s))
     cycle=field7.batch(t);beat=accent*float(np.exp(-(np.min(abs(field7.hits-t))/.17)**2))
     z=min(1.,max(0.,(t-250.7)/3.3))
     alpha=vis*(1-detail(s))*(.86-.65*z*z*(3-2*z))
     if alpha>0 and n:strip=nearby()
  waves=np.zeros((10,4),'f4');weights=np.zeros(10,'f4')
  for j,(x,y,z,dt,amp) in enumerate(events[:10]):
   mag=s/(1.-s*z*.42);waves[j]=(x*mag,y*mag,z,dt);weights[j]=amp*(accent if i>=5108 else 1.)
  row=np.r_[len(d),len(strip),pan,s,yaw,roll,act,music,shift,v,n,cycle,beat,alpha,waves.ravel(),weights].astype('f4')
  assert len(row)==69,(i,row.shape)
  chunk.extend(row.tobytes())
  # Keep the endpoints bit-identical for atom classification.
  for arr in [d,strip]:
   a=np.asarray(arr,dtype='<f4').view('u1').reshape(len(arr),arr.shape[1]*4 if len(arr) else 0)
   chunk.extend(a.T.tobytes())
 save('take'+str(start//96),chunk)
 print(start,len(chunk),flush=True)

