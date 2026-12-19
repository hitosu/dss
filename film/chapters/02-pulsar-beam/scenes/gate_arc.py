"""Local discharges on the faces of the two entrance anomalies."""
from functools import lru_cache
import numpy as np
from pathlib import Path
from arcs import jag
from formations import scene
notes=[int(f) for _,f,k,*_ in np.loadtxt('drums.tsv',dtype=str) if k=='snare' and (740<int(f)<805 or 860<int(f)<930)]
@lru_cache(None)
def anchors(j):
    m=scene(j)
    if j==4:
        from agate import rounded_ridges
        rounded_ridges(m)
    return m[m[:,12]==(4 if j==3 else 5),:3].astype(float)
@lru_cache(None)
def layout(j,f):
    v=anchors(j)
    k=notes.index(f)
    if j==3:
        a=[.63,2.01,-.29,1.19][k]
        axis=np.array([np.cos(a),np.sin(a),0])
        ends=[v[np.argmin(((v-sign*.19*axis)**2).sum(1)+.075*v[:,2])] for sign in [-1,1]]
    else:
        x,z=[(-.32,-.78),(.42,-.74),(-.18,-.65),(.12,-.46),(-.066,-.22)][k-4]
        ends=[v[np.argmin(((v-[x,.12*sign,z])**2).sum(1))] for sign in [-1,1]]
    a,b=ends
    rng=np.random.default_rng(192+f)
    t=np.linspace(0,1,65)
    length=np.linalg.norm(a-b)
    flow=np.linspace(a,b,65)
    delta=jag(np.zeros(3),np.zeros(3),64,rng,length*.62)
    delta[:,[0,1]]=delta[:,[1,0]]
    if j==3:delta[:,1]=delta[:,2]*1.7
    path=flow+delta*np.sin(t[:,None]*np.pi)
    lines=[(path,1.)]
    for n,ix in enumerate([18,29,38,46]):
        tail=path[ix]+length*np.array([(-1)**n*.11,.075,.03])
        lines.append((jag(path[ix],tail,16,rng,length*.14),.46))
    return lines
def flash(j,i,rot,offset,radius):
    lamps=np.zeros((5,4),'f')
    if j not in (3,4):return lamps,None
    import snare27 as sn
    item=sn.active(j-5,i)
    for f in ([item[0]] if item else notes):
        age=i-f
        if not -1<=age<=5:continue
        amp=[.16,1.,.53,.29,.14,.06,.019][age+1]
        strips=[]
        if item:eye=sn.view(j-5,i)[0]
        for k,(p,w) in enumerate(sn.lines(j-5,i,item) if item else layout(j,f)):
            pts=p-eye if item else (p@rot.T)*radius+offset
            if not k:
                lamps[:,:3]=pts[[3,16,32,48,61]]
                lamps[:,3]=amp*np.array([1.,.68,.49,.68,1.])
            if age>3 or (k and age<0):continue
            side=np.gradient(pts[:,:2],axis=0)[:,::-1]*[-1,1]
            side/=np.maximum(.00001,np.linalg.norm(side,axis=1,keepdims=True))
            half=np.repeat(pts,2,axis=0)
            y=np.tile([-1.,1.],len(pts))
            half[:,:2]+=.16*w*y[:,None]*side.repeat(2,axis=0)
            strip=np.column_stack((half,y,y*0+w*amp))
            ix=2*np.arange(len(p)-1)[:,None]+[0,1,2,1,2,3]
            strips.append(strip[ix.ravel()])
        return lamps,np.vstack(strips).astype('f') if strips else None
    return lamps,None
