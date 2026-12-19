from pathlib import Path
import numpy as np,gzip
from PIL import Image
out=Path('full8/assets')
v=np.load('../Track04/Lake.npy')
print(np.unique(v[:,:,7]))
v=v[(v[:,0,6]<18)&(v[:,0,7]<1.5)].reshape(-1,8)
sel=v[:,7]>.5
for k in [1,4]:
 y,z=v[sel,k:k+2].T
 v[sel,k]=y*np.sin(.53)-z*np.cos(.53)+(11.5 if k==1 else 0)
 v[sel,k+1]=y*np.cos(.53)+z*np.sin(.53)
(out/'tower.gz').write_bytes(gzip.compress(v.astype('<f4').tobytes(),4))
for n in ['pylon','shell']:
 im=Image.open('../Track04/'+n+'.png').convert('RGB');im.thumbnail((1024,1024));im.save(out/(n+'.jpg'),quality=95)
events=np.loadtxt('../Track08/Receiver15.tsv')
events=events[events[:,0]>=220]
f=np.arange(570)
arr=np.zeros((570,16),'f')
for k,(sec,midi,lane,amp) in enumerate(events):
 d=f-round((sec-220)*24)
 hold=min(5.,max(0.,24*(events[k+1,0]-sec)-3.3)) if k+1<len(events) else 1.
 arr[:,4+int(lane)]=np.maximum(arr[:,4+int(lane)],amp*(d>=0)*np.exp(-np.maximum(d-hold,0)/2.38))
for n in range(8):
 slot=12 if n<3 else 13 if n>5 else 14
 arr[:,slot]=np.maximum(arr[:,slot],arr[:,4+n]*.47)
for t,s,w in [(233.917,0,1),(234.433,1,.89),(235.925,2,.95),(236.65,1,.58),(236.808,0,.51),(236.925,1,.42)]:
 d=f-round((t-220)*24);arr[:,12+s]+=w*np.exp(-np.maximum(d,0)/5.2-2.1*np.minimum(d,0)**2)
u=1-(1-np.minimum(1,f/415))**1.45
pull=np.clip((f-312)/24,0,1.75)
lift=np.exp(3.83*pull**2/(.61+pull))-1
arr[:,0]=f/24-15;arr[:,1]=66*lift+4.9+2.8*u;arr[:,2]=u;arr[:,3]=43+17*u+20*lift
arr.tofile(out/'echo.bin')
for n in Path('site/assets').glob('*.jpg'):
 if n.name.startswith('mat') or n.stem in ['moon','nebula']:(out/n.name).write_bytes(n.read_bytes())

