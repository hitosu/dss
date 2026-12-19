"""Surface-tension duet and a travelling fold of polar light, shots 16–17."""
import numpy as np
from functools import lru_cache
from strata import Run,unit
from timeline import camera,bounds,Rotation
events=[3185,3202,3219,3236,3253,3270,3287,3304]
arrivals=[3312,3321,3338,3355,3363,3372,3388,3405,3410,3422,3435,3448]
def eye_at(j,i):
    return camera(j,(i-bounds[j])/(bounds[j+1]-bounds[j]))[0]

def pair(k,i):
    age=i-events[k]
    t=max(0.,age)
    sign=(-1)**k
    home=np.array([sign*(1.19+.12*np.sin(3.7*k)),.62*np.sin(4.34*k+.64),eye_at(16,events[k])[2]+6.2+.47*np.cos(3*k)])
    n=unit(np.array([-sign*(.64+.35*np.cos(k*3)),np.sin(2.3*k+.73),.38*np.cos(k*.84)]))
    R=.51+.041*np.cos(k*2.6)
    r=.324+.054*np.cos(4.2*k+1.)
    # Relative separation, driven faster as the two free surfaces approach.
    d=R+r+.98*np.tanh(-age/11.) if age<0 else (R+r)*np.exp(-(.119*t+.012*t*t))
    x1=-d*r**3/(R**3+r**3)
    x2=d+x1
    shells=[]
    phi=np.arange(40)[:,None,None]*2*np.pi/40
    e=unit(np.cross(n,[0.,0.,1.]))
    radial=e*np.cos(phi)+np.cross(n,e)*np.sin(phi)
    for lo,hi in ([(x1-R,x1+R),(x2-r,x2+r)] if age<0 else [(x1-R,max(x1+R,x2+r))]):
        x=lo+(hi-lo)*(.5-.5*np.cos(np.linspace(0,np.pi,69)))
        a=R*R-(x-x1)**2
        b=r*r-(x-x2)**2
        # Smooth union in axial cross-section. The neck grows into one
        # closed surface. A damped capillary wave leaves the contact line.
        width=.044 if age>=0 else .00001
        s=np.maximum(a,b)+.25/width*np.maximum(width-abs(a-b),0.)**2
        wave=np.abs(x-.32)-t*.126
        amp=np.exp(-.155*t)*np.cos(16.*wave)*np.exp(-2.*wave**2)
        rho=np.sqrt(np.maximum(s,0.))*(1.+.138*amp*(age>=0))
        light=np.exp(-.14*t)*(.4+.6*np.exp(-30.*wave**2)) if age>=0 else x*0.
        shells.append((x,rho,light))
    mass=sum(np.trapezoid(y*y,x) for x,y,_ in shells)
    center=sum(np.trapezoid(x*y*y,x) for x,y,_ in shells)/mass
    f=np.sqrt(4.*(R**3+r**3)/(3.*mass))
    stretch=1.+(.12*np.exp(age*.17) if age<0 else .12*np.cos(t*.8)*np.exp(-t*.17))
    for x,y,l in shells:
        a=(x-center)*stretch
        b=y*f/np.sqrt(stretch)
        yield home,n*a[:,None]+radial*b[:,None],l

def drops(i):
    m=Run(16)
    lamps=np.zeros((5,4),'f')
    for k,h in enumerate(events):
        if i-h>16:continue
        age=i-h
        for home,p,light in pair(k,i):
            m.sheet(p,home,[0,0,0],8,light,smooth=1.,seed=5.+k)
        if 0<=age<16:
            lamps[0]=[*home,3.3*np.exp(-age*.28)]
    return lamps,np.vstack(m.blocks[1])

@lru_cache(None)
def quartz():
    m=Run(17)
    from strata import later
    later(m,17)
    return [(a[0,6:9],np.unique(a[:,:3],axis=0),a[0,9:12]) for a in m.blocks[1][:12]]

def tip(k,i):
    home,local,spin=quartz()[k]
    t=(i-np.mean(bounds[17:19]))/24
    cut=Rotation.from_rotvec(spin*t).apply(local)
    return home+.965*cut[np.argmin(cut[:,0]*home[0])]

def fold(i):
    # The folds follow the rotating inward tips. The light travels in 3D
    # through the gap, with an afterimage left at each receiving crystal.
    m=Run(17)
    lamps=np.zeros((5,4),'f')
    if i<arrivals[0]:return lamps,None
    k=np.searchsorted(arrivals,i,'right')-1
    for j in range(max(0,k-1),k+1):
        a,b=arrivals[j:j+2]
        head=(i-a)/(b-a)
        if head>1.73:continue
        P,Q=tip(j,i),tip(j+1,i)
        w,v=np.mgrid[0.:1.:85j,-1.:1.:21j]
        s=(-1)**j
        arc=np.sin(w*np.pi)
        line=(1-w[...,None])*P+w[...,None]*Q
        line[:,:,1]+=s*arc*(.85+.44*np.cos(j*3.4)+.28*np.cos(5*w+j))
        line[:,:,2]-=arc*1.3
        lateral=unit(np.cross(np.gradient(line,axis=0),[0.,0.,1.]))
        width=.07+.62*arc**.74
        p=line+lateral*((v+.17*np.sin(12.*w+j))*width)[...,None]
        p[:,:,2]+=v*arc*.44*np.cos(7*w+j)
        # Vary along the entire strip. Encode distance to moving crest in
        # the third coordinate of the vertex tag, transverse in the fourth.
        m.sheet(p,[0,0,0],[0,0,0],7,v,False,seed=90.+j)
        m.blocks[2][-1][:,14]=np.stack([(head-w)[:-1,:-1],(head-w)[1:,:-1],(head-w)[:-1,1:],(head-w)[:-1,1:],(head-w)[1:,:-1],(head-w)[1:,1:]],-1).ravel()
        if j==k:
            lamps[0]=[*line[round(head*84),10],1.37]
            lamps[1]=[*P,5.6*np.exp(-(i-a)*.24)]
            lamps[2]=[*Q,1.45*np.exp(-.72*(b-i))]
    return lamps,np.vstack(m.blocks[2])
