"""Positions of the colony in the ocean. Deterministic, independent of render order."""
from functools import lru_cache
import numpy as np
from scipy.spatial import cKDTree

@lru_cache(None)
def colony(frame):
    k=np.arange(104)
    dt=frame/24-22
    t=np.clip((dt-.019*k)/5.84,0,1)
    gather=t*t*(3-2*t)
    phase=k*2.39996323+.322*dt+.044*np.sin(k+dt)* (1-gather)
    height=1-(k/104)**.89
    radial=.612*np.sqrt(k)*(1-gather)+1.741*(1-height**2)**.58*gather
    y=.56*np.sin(k*7.+dt)*(1-gather)+(1.106*height-.402+.037*np.sin(k*.41+dt))*gather
    p=np.stack((np.cos(phase)*radial,y,np.sin(phase)*radial*(1-.105*gather)),axis=1)
    sizes=np.where(k==0,.185,.142)*(1.-.15*gather)
    # A small safety margin includes the changing membrane radius.
    for _ in range(32):
        pairs=cKDTree(p).query_pairs(.365,output_type='ndarray')
        a,b=pairs.T
        dx=p[a]-p[b]
        dist=np.linalg.norm(dx,axis=1)
        gap=1.075*(sizes[a]+sizes[b])-dist
        if gap.max(initial=0)<.00005:break
        offset=.48*np.maximum(0,gap/dist)[:,None]*dx
        np.add.at(p,a,offset)
        np.add.at(p,b,-offset)
    return p,sizes,gather

if __name__=='__main__':
    xyz=np.stack([colony(i)[0] for i in range(528,743)])
    from scipy.spatial.distance import pdist
    radii=np.stack([colony(i)[1] for i in range(528,743)])
    sep=(radii[:,:,None]+radii[:,None,:])[:,*np.triu_indices(104,1)]
    print('Closest centre distance / combined radii',min((pdist(f)/d).min() for f,d in zip(xyz,sep)))
    print('Largest frame step',np.linalg.norm(np.diff(xyz,axis=0),axis=2).max())
