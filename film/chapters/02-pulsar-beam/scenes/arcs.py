"""World-space discharges in Firewalk. Camera and beat frame numbers are track local."""
from timeline import *
from functools import lru_cache
# Same snare accents and decay as Caldera, snapped to this phrase.
snare=[int(f) for _,f,kind,*_ in np.loadtxt('drums.tsv',dtype=str)
       if kind=='snare' and edit_bounds[13]<=int(f)<edit_bounds[14]]
assert len(snare)==8 and all(16<=b-a<=17 for a,b in zip(snare,snare[1:]))
profile=[(1.,.45,16,-1.8),(.81,-.72,12,-2.2),(.94,2.1,15,1.1),
         (.72,.72,17,-1.8),(1.08,-1.7,14,.44),(.77,.6,10.8,-2.3),
         (.94,2.1,15,-.48),(.88,.38,14,-1.95)]
cue=[(f,*p) for f,p in zip(snare,profile)]

@lru_cache(None)
def walls():
    import strata
    data=strata.build(13)[0]
    a=(data[:,:3]+data[:,6:9]).reshape(2,240,880,6,3)
    # Corners in the order used by Run.sheet.
    return a[:,:,:,[0,1,2,5]]
def surface(y,z):
    y,z=(y+18)*240/36,(z+10)*880/125
    a,b=int(y),int(z)
    v=walls()[:,a,b,:,0]
    p,r=y-a,z-b
    if p+r<=1:return v[:,0]*(1-p-r)+v[:,1]*p+v[:,2]*r
    return v[:,3]*(p+r-1)+v[:,1]*(1-r)+v[:,2]*(1-p)
def ridge(sign,y,z):
    pts=walls()[int(sign<0),:,:,0].reshape(-1,3)
    cost=sign*pts[:,0]+.58*(pts[:,1]-y)**2+.61*(pts[:,2]-z)**2
    return pts[cost.argmin()].astype(float)
def jag(a,b,N,rng,sway):
    v=np.linspace(a,b,N+1)
    for step in (N, N//2,N//4,N//8,N//16,N//32):
        if step<2:break
        v[step//2::step]=.5*(v[:-step:step]+v[step::step])+rng.normal(size=(N//step,3))*[.018,.219,.136]*step/N*sway
    return v
@lru_cache(None)
def layout(k):
    i,amp,y,depth,slant=cue[k]
    cam=camera(13,(i-bounds[13])/(bounds[14]-bounds[13]))[0]
    z=cam[2]+depth
    a=ridge(-1,y-.5*slant,z-.85*sin(k*4.))
    b=ridge(1,y+.5*slant,z+1.23*cos(k*4.))
    rng=np.random.default_rng(5174+k)
    trunk=jag(a,b,64,rng,3.85)
    for end,step in [(0,1),(-1,-1)]:
        for m in range(1,5):
            idx=end+m*step
            trunk[idx,1:]=trunk[end,1:]+(trunk[idx,1:]-trunk[end,1:])*((m-1)/4)**2
    pieces=[(trunk,1.)]
    for m in range(5):
        ix=int(rng.integers(10,53))
        tip=trunk[ix]+[rng.uniform(-1.5,1.5),(-1)**m*rng.uniform(.75,1.68),rng.uniform(-.76,.76)]
        tip[0]=np.clip(tip[0],-1.46,1.46)
        twig=jag(trunk[ix],tip,16,rng,1.48)
        pieces.append((twig,.52+.23*rng.random()))
        if m%2:pieces.append((jag(twig[8],twig[8]+[.5,-.12,.28],8,rng,.64),.26))
    return pieces
def bolts(i):
    links=[];lamps=np.zeros((5,4),'f')
    for k,(frame,amp,*_) in enumerate(cue):
        age=i-frame
        if not -1<=age<=5:continue
        power=amp*[.16,1.,.53,.29,.14,.06,.019][age+1]
        for j,(chain,width) in enumerate(layout(k)):
            pts=chain.copy()
            if j==0:
                lamps[:,:3]=pts[[5,16,32,48,59]]
                lamps[:,3]=power*np.array([1.,.71,.54,.71,1.])
            if age>=5:continue
            if age==-1 and j:continue
            t=np.linspace(0,1,len(pts))
            pts[:,1]+=.045*np.sin(pts[:,0]*6.+k+age*2.4)*np.clip(2.-abs(pts[:,0]),0.,1.)
            taper=np.maximum(.08,1.-t**1.7) if j else .85+.15*np.cos(31*t)
            if age==-1:taper*=np.clip(2.-3.5*(t if k%2 else 1.-t),0,1)
            # Each pair spans the local Y direction. The trunks run in X.
            v=np.column_stack((pts,width*taper,np.full(len(pts),power*width)))
            edge=np.repeat(v,2,axis=0)
            dy=np.tile([-1.,1.],len(pts))
            direction=np.gradient(pts[:,:2],axis=0)
            direction/=np.maximum(1.e-6,np.linalg.norm(direction,axis=1,keepdims=True))
            cross=np.stack((-direction[:,1],direction[:,0]),1)
            edge=np.column_stack((edge,dy,cross.repeat(2,axis=0)))
            ix=np.arange(len(pts)-1)[:,None]*2+[0,1,2,1,2,3]
            links.append(edge[ix.ravel()])
    return lamps,np.vstack(links).astype('f') if links else None
if __name__=='__main__':
    for k,(i,*_) in enumerate(cue):
        path=layout(k)[0][0]
        gaps=[]
        for a,b in zip(path[:-1],path[1:]):
            for x,y,z in np.linspace(a,b,9):
                r,l=surface(y,z)
                gaps.append(min(x-l,r-x))
        print(i,round(min(gaps),4),flush=True)
        assert min(gaps)>-.001

