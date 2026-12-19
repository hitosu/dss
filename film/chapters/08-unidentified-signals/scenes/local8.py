import numpy as np
from scipy.spatial import cKDTree
def emitters(c):
 sources=c.buffer(reserve=4096*32)
 grid=c.buffer(reserve=1400000*48)
 sources.bind_to_storage_buffer(6);grid.bind_to_storage_buffer(7)
 def update(items,shot,notes,parts=None):
  lights=[]
  for row in (x for group in items for x in group):
   x,y,z,k,r,ry,rz,b,m,hue,w,_,rx,rot,u,seed=row
   if m==3 and k==0 and r>.012:
    lights.append((x,y,z,r*1.47,hue,.73+1.11*w,0,0))
   if m==6 and k==6:
    if shot==0 and r<.24:lights.append((x,y,z,r*.83,hue,.21+.39*w,0,0))
    else:
     voice=parts[int(seed)-1] if shot==14 and seed>0 else notes
     for l in range(6):
      a=l*np.pi/3.
      lights.append((x+.65*r*np.cos(a),y-.36*ry,z+.66*rz*np.sin(a),.24*r,.83,.43+.67*max(voice[l*2:l*2+2]) if shot==14 else .43 if shot==13 and seed>0 else .43+.67*notes[l*2],0,0))
  if not lights:return np.zeros(3),np.zeros(3)
  lights=np.asarray(lights,'f')
  loc=lights[:,:3]
  cell=.39 if shot else .22
  low=np.floor((loc.min(axis=0)-1.9)/cell)*cell
  shape=np.ceil((loc.max(axis=0)+1.9-low)/cell).astype(int)
  coords=np.indices(shape).reshape(3,-1).T
  tree=cKDTree(loc)
  ids=tree.query(low+(coords+.5)*cell,k=12,workers=6 if len(coords)>45000 else 1)[1]
  assert len(ids)<=1400000
  sources.write(lights.tobytes());grid.write(np.minimum(ids,len(lights)-1).astype('i4').tobytes())
  return low,shape
 return update
