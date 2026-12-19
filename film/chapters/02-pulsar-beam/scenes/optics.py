"""Parallel incident rays, solid blockers and transmission inside the ice."""
import numpy as np
from functools import lru_cache
from scipy.spatial.transform import Rotation
from scipy.spatial import ConvexHull
from formations import scene
from math import pi,sin,cos
from pulsar import envelope
from flight import INTRO_RATE,belt_time
A=np.arange(6)*pi/3
base=np.vstack([np.stack([.78*r*np.cos(A),r*np.sin(A),np.full(6,h)],-1)
            for r,h in ((.57,-.65),(1.,-.32),(.94,.32),(.52,.61))])
f=np.unique(ConvexHull(base).equations.round(6),axis=0)
assert len(f)==20
def crystal_orientation(t,j):
    quat={0:[-.606868,-.107883,.724718,.307988],
          1:[.862907,.081115,.491491,-.085144],
          4:[.399941,.481542,.164454,.762312]}
    if j not in quat:return np.eye(3)
    dt=(t-{0:409,1:545,4:883}[j]/24.)*(INTRO_RATE if j<3 else 1.)
    return (Rotation.from_rotvec(np.array([.064,-.061,.045])*dt)*Rotation.from_quat(quat[j])).as_matrix()
def project(x):return 1.55*x[:2]/x[2]
def refract(d,n,k):
    a=n@d;w=1.-k*k*(1.-a*a)
    return None if w<0 else k*d-(k*a+np.sqrt(w))*n
@lru_cache(None)
def capture(j):
    data=scene(j)
    solid=data[data[:,12]!=0,:3].reshape(-1,3,3).astype(float)
    loose=data[data[:,12]==0].reshape(-1,3,16)
    home,first,counts=np.unique(loose[:,0,6:9],axis=0,return_index=True,return_counts=True)
    radii=np.maximum.reduceat(np.linalg.norm(loose[:,:,:3],axis=2).max(1),np.sort(first))[np.argsort(np.argsort(first))]
    from flyby import speeds
    return solid,loose,home,first,counts,radii,speeds(j-5,home) if j>=3 else np.zeros(len(home))
def triangle_hit(tri,o,d):
    if not len(tri):return np.inf
    a,b,c=tri.transpose(1,0,2)
    e=b-a; h=c-a
    p=np.cross(d,h)
    det=(e*p).sum(1)
    t=o-a
    inv=np.divide(1.,det,out=np.zeros_like(det),where=abs(det)>1.e-10)
    u=(t*p).sum(1)*inv
    q=np.cross(t,e)
    v=(q*d).sum(1)*inv
    dist=(h*q).sum(1)*inv
    return np.min(dist[(u>=0)&(v>=0)&(u+v<=1)&(dist>.0001)],initial=np.inf)
class Surfaces:
    def __init__(self,j,dt,eye,center,r,rot):
        a,b,home,ix,count,self.rad,velocity=capture(j)
        self.center=center-eye
        self.r=r
        self.solid=a;self.rot=rot
        self.tri=b
        self.first=ix;self.count=count
        self.dt=dt
        seed=b[ix,0,11]
        self.h=home-eye+.07*dt*np.stack([np.cos(seed),np.sin(seed),seed*0+.45],1)
        self.h[:,2]-=dt*velocity
    def hit(self,o,d):
        dist=np.inf
        if self.r and np.linalg.norm(np.cross(self.center-o,d))<1.6*self.r:
            dist=self.r*triangle_hit(self.solid,(o-self.center)@self.rot/self.r,d@self.rot)
        k=np.flatnonzero(np.linalg.norm(np.cross(self.h-o,d),axis=1)<=self.rad+.0001)
        for l in k:
            ix=self.first[l]
            geo=self.tri[ix:ix+self.count[l]]
            a,w,seed=geo[0,0,9:12]
            m=Rotation.from_euler('xz',[.1*seed+self.dt*.14,a+self.dt*w]).as_matrix()
            dist=min(dist,triangle_hit(geo[:,:,:3]@m.T+self.h[l],o,d))
        return dist
def entry(planes,o,d):
    nd=planes[:,:3]@d
    b=planes[:,3]-planes[:,:3]@o
    if np.any((abs(nd)<1.e-10)&(b<0)):return None
    r=np.divide(b,nd,where=abs(nd)>1.e-10,out=np.zeros_like(nd))
    front=np.where(nd< -1.e-10,r,-np.inf).argmax()
    back=np.min(r[nd>1.e-10])
    if r[front]>=back or r[front]<0:return None
    return r[front],planes[front,:3],back-r[front]
def _instant(j,t,dt,star,eye,center,radius,rot,gem,r,diagnostic=True):
    m=crystal_orientation(t,j)
    aspect=np.array([[1.,.94,1.],[.83,1.19,.91],[1.19,.76,1.03],[1.,1.,1.],[.98,1.08,.99]][j])
    planes=np.c_[(f[:,:3]/aspect)@m.T,-f[:,3]]
    planes/=np.linalg.norm(planes[:,:3],axis=1)[:,None]
    surface=Surfaces(j,dt,eye,center,radius,rot) if diagnostic else None
    # Distance to the first obstruction on the line of sight to the star.
    direction=-star/np.linalg.norm(star)
    limit=surface.hit(star,direction) if diagnostic else np.inf
    stop=max(0.,star[2]+limit*direction[2])
    result=dict(planes=planes.astype('f'),iceLocal=m.astype('f'),streak=np.zeros((6,4),'f'),
                tones=np.zeros((6,3),'f'),extent=np.zeros((6,3),'f'),cutZ=stop,contact=0.,rays=0)
    result['sensor']=envelope(t)
    if not r or gem[2]<.55:return result
    # Parallel rays through the aperture, individually tested against solid geometry.
    if surface is None:surface=Surfaces(j,dt,eye,center,radius,rot)
    axis=-star/np.linalg.norm(star)
    across=np.cross(axis,[0,1,0]);across/=np.linalg.norm(across)
    up=np.cross(across,axis)
    weight=0.;best=-1.;area=0.
    for k in range(17):
        a=k*2.39996323
        rr=.84*np.sqrt(k/16)
        offset=r*rr*(cos(a)*across+sin(a)*up)
        if k==0:
            x,y={0:(.26,-.27),1:(-.30,-.38),4:(.27,.14)}[j]
            offset=r*(x*m[:,0]+y*m[:,1])
        d=axis
        origin=gem+offset-axis*145.
        o=(origin-gem)/r
        test=entry(planes,o,d)
        if test is None:continue
        dist,n,chord=test
        flux=result['sensor'] if result['sensor']>=.00001 else 0.
        w=min(1.,chord*2.)
        area+=w
        # The central facet also couples out stored light pumped through the
        # rest of the aperture. Only unoccluded incident rays charge the ice.
        if k==0:
            result['chief']=d.copy()
            best=k;start=o+d*dist;normal=n;direction=d
        if flux<=0 or dist*r>=surface.hit(origin,d):continue
        weight+=flux*w
        result['rays']+=1
    if best<0:
        # A grazing touch may light the ice before it reaches the
        # principal facet. Only the latter produces the outgoing spectrum.
        if area:result['contact']=float(weight/area)
        return result
    result['contact']=float(min(1.,weight/area)*np.clip((gem[2]-.55)/1.7,0,1))
    for l,(ior,rgb) in enumerate(zip((1.265,1.313,1.367),[(1.,.18,.044),(.045,1.,.35),(.24,.21,1.)])):
        a=start.copy()
        d=refract(direction,normal,1./ior)
        for bounce in range(6):
            u=planes[:,:3]@d
            h=np.divide(planes[:,3]-planes[:,:3]@a,u,out=np.full_like(u,np.inf),where=u>.00001)
            b=h.argmin();a+=d*h[b]
            n=planes[b,:3]
            out=refract(d,-n,ior)
            if out is None:
                d-=2*(n@d)*n
                continue
            p=gem+r*a
            if p[2]<.08:break
            assert abs(np.linalg.norm(out)-1)<1e-5 and (planes[:,:3]@a-planes[:,3]).max()<1.e-5
            length=min(100.,surface.hit(p,out))
            if out[2]<0:length=min(length,(p[2]-.075)/-out[2])
            end=p+out*length
            delta=project(end)-project(p)
            size=np.linalg.norm(delta)
            if size<1e-6:break
            result['streak'][l]=[*project(p),*(delta/size)]
            result['extent'][l]=[size,1./p[2],1./end[2]]
            result['tones'][l]=rgb
            break
    return result


@lru_cache(None)
def instant(j,i):
    from flight import route
    from formations import bounds
    a,b=bounds[j:j+2]
    dt=belt_time(j,i)
    src,eye,c,r,rot,g,rad=route(j,(i-a)/(b-a),dt)
    return _instant(j,i/24,dt,np.r_[src*48/1.55,48.],eye,c,r,rot,g,rad,False)

def trace(j,t,dt,star,eye,center,radius,rot,gem,r,diagnostic=True):
    from formations import belt_edit
    i=round(t*24)
    data=_instant(j,t,dt,star,eye,center,radius,rot,gem,r,True) if diagnostic else instant(j,i).copy()
    data['memory']=0.
    if r and gem[2]>.55:
        for lag in range(1,min(i-belt_edit[j],32)+1):
            w=min(1.,(33-lag)/11.)
            decay=(1.-np.exp(-lag*.56))*np.exp(-(lag-1)/21.)*w*w*(3.-2.*w)
            data['memory']=max(data['memory'],float(instant(j,i-lag)['contact']*decay))
    if data['contact']+data['memory']<1e-5:
        for k in ('streak','tones','extent'):data[k]=np.zeros_like(data[k])
        data['memory']=0.
    return data
