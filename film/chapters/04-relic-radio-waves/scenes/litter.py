"""Bake autumn drift onto the salt terraces. Lengths are in scene units."""
import numpy as np
from scipy.ndimage import gaussian_filter
rng=np.random.default_rng(481)
m=np.load('Lake.npy')
p=m[m[:,0,6]==8,2,:3][2::51]
tris=m[np.isin(m[:,0,6],[8,9]),:,:3].astype(float)
s=np.load('Sakura.npy')
leaves=s[s[:,0,6]==21][::4,0]
table=np.zeros((len(leaves),8),'f')
snow=[]
step=.05
K=74
z,x=np.mgrid[-K:K+1,-K:K+1]*step
from planting import groves
offset=0
for index,scale,rot,density in groves:
 cx,_,cz=p[index]
 ground=np.zeros_like(x)
 for a,b,c in tris[(abs(tris[:,:,0]-cx).min(1)<6)&(abs(tris[:,:,2]-cz).min(1)<6)]:
  b,c=b-a,c-a
  den=b[0]*c[2]-b[2]*c[0]
  if abs(den)<1e-9:continue
  xx=x+cx-a[0]; zz=z+cz-a[2]
  u=(xx*c[2]-zz*c[0])/den;v=(zz*b[0]-xx*b[2])/den
  inside=(u>=0)&(v>=0)&(u+v<=1)
  h=a[1]+u*b[1]+v*c[1]
  np.maximum(ground,h,out=ground,where=inside)
 # favour sheltered slopes at the base and a second drift downwind
 ids=np.arange(offset,offset+64*density)
 offset+=len(ids)
 ids=ids[rng.random(len(ids))<.165]
 a=leaves[ids]; seed=a[:,7]
 time=53.94+3.22*seed+.24*np.sin(3*a[:,2]+a[:,0])
 endpoints=np.array([[.72,.42],[-.77,.59],[1.71,-.23],[-.28,-.78]])
 if index in (22,92):endpoints=np.array([[-.82,.84],[-1.69,.52],[-.62,-.63],[.59,.36]])
 spots=a[:,[0,2]]-[cx,cz]+[.68,.42]
 scores=((spots[:,None,:]-endpoints)**2).sum(2)+rng.normal(size=(len(a),4))*.97
 pool=endpoints[scores.argmin(1)]+rng.normal(size=(len(a),2))*[.326,.216]
 scatter=rng.random(len(a))<.12
 pool[scatter]=spots[scatter]
 col,row=np.clip(np.rint(pool/step).astype(int)+K,4,K*2-4).T
 base=ground[row,col]
 duration=np.maximum(.55,(a[:,1]-base)/(1.68+.72*((seed*47.22)%1)))
 height=np.zeros_like(x)
 gz,gx=np.gradient(ground,step)
 for k in np.argsort(time+duration):
  i,j=row[k],col[k]
  deep=base[k]<.02
  slope=np.array([gx[i,j],gz[i,j]])
  slope=np.clip(slope,-.69,.69)
  h=height[i,j]
  table[ids[k]]=[cx+x[i,j],base[k]+.012+h,cz+z[i,j],duration[k],*slope,rng.uniform(0,6.283),h]
  if not deep:
   height+=.0076*np.exp(-((x-x[i,j])**2+(z-z[i,j])**2)/.022)
 mass=gaussian_filter(height,1.45)+.21*gaussian_filter(height,2.25)
 top=ground+mass+.082*(1-np.exp(-mass*46))-.016
 dz,dx=np.gradient(top,step)
 normals=np.stack([-dx,np.ones_like(dx),-dz],2)
 normals/=np.linalg.norm(normals,axis=2,keepdims=True)
 grid=np.dstack([cx+x,top,cz+z,normals,np.full_like(x,22),top-ground+.025])
 for i,j in np.argwhere((mass[:-1,:-1]>.001)&(ground[:-1,:-1]>.02)):
  q=grid[i:i+2,j:j+2].reshape(4,8)
  snow.extend([q[[0,2,1]],q[[1,2,3]]])
 print(index,len(a),round(float(height.max()),3),round(float(max(time+duration)),2))
assert offset==len(leaves)
np.save('Landing.npy',table)
np.save('Drifts.npy',np.array(snow,'f'))
