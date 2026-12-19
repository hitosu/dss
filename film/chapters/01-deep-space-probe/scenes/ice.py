"""Thin field of drifting ice. Camera and particles share the Blender world."""
import numpy as np

def ramp(a,b,x):
    q=np.clip((x-a)/(b-a),0.,1.)
    return q*q*(3.-2.*q)

class Ice:
    def __init__(self,frames,xyz,width):
        self.view=frames
        self.cam=xyz+frames[:,:3]
        self.w=width
        rng=np.random.default_rng(12004+int(abs(frames[0,0])*1000))
        # Small grains are only resolved close up. Rare, larger flakes carry
        # the parallax into the middle distance. Positions never wrap or respawn.
        field=[]
        for reach,n in [(4.8,15600),(11.,2260),(29.,330)]:
            p=rng.uniform([-13.,-8.,-11.],[25.,69.,21.],(n,3))
            if reach<6:
                p=rng.uniform([.5,-7.,-4.],[20.,50.,14.],(n,3))
            lo,hi=self.cam.min(0),self.cam.max(0)
            p=rng.uniform(lo-reach,hi+reach,(n,3))
            v=rng.normal([.02,-.12,.01],[.084,.15,.055],(n,3))
            # Conservative pre-cull of grains outside both shot volumes.
            mask=np.zeros(n,bool)
            for i in range(0,len(frames),6):
                x=p+v*(i/24)-self.cam[i]
                mask |= np.sum(x*x,axis=1)<(reach*1.28+1.9)**2
            field.append(np.c_[p[mask],v[mask],rng.random((mask.sum(),3)),np.full(mask.sum(),reach)])
        field=np.vstack(field)
        self.origin=field[:,:3];self.v=field[:,3:6]
        self.mass,self.tint,self.phase,self.far=field[:,6:].T
        self.xyz=xyz

    def project(self,i,ids):
        a=self.view[i]
        pos=self.origin[ids]+self.v[ids]*(i/24)
        local=(pos-self.cam[i])@a[3:12].reshape(3,3).T
        z=local[:,0]
        return local[:,1:]*((self.w*.5*a[12])/np.maximum(.12,z))[:,None],z,pos

    def sample(self,i):
        xy,z,p=self.project(i,slice(None))
        ids=np.flatnonzero((z>.44)&(z<self.far)&(abs(xy[:,0])<.62*self.w)&(abs(xy[:,1])<.39*self.w))
        xy,z,p=xy[ids],z[ids],p[ids]
        # Use the actual projected motion over the exposure, never cross a cut.
        a=i-1 if i>0 else i
        b=i+1 if i<len(self.cam)-1 else i
        motion=(self.project(b,ids)[0]-self.project(a,ids)[0])/(b-a)
        scale=self.w/3840
        speed=np.linalg.norm(motion,axis=1)/scale
        reach=self.far[ids]
        grain=self.mass[ids]
        line=np.minimum(speed*.74,340.)
        delta=motion*(line/np.maximum(.001,speed))[:,None]
        size=(1.46+1.94*grain**2)*np.clip((.62*reach/z)**.58,.75,1.9)
        spread=1.+.78*(1.-ramp(.7,2.4,z))
        alpha=ramp(.48,1.25,z)*(1.-ramp(.49,.99,z/reach))
        # The flight enters a denser patch of illuminated ice above the limb.
        alpha*=.44+.56*ramp(-2.,28.,p[:,1])
        alpha*=.35+.65*ramp(.085,.31,np.linalg.norm(xy,axis=1)/self.w)
        alpha*=(.455+.824*grain)*(.87+.13*np.cos(self.phase[ids]*20.+i*.094))
        alpha*=np.clip((75./(line+12.))**.27,.46,1.)/spread**.56
        nozzle=self.xyz[i]-3.85*self.view[i,13:].reshape(3,3)[:,1]
        warm=np.exp(-np.sum((p-nozzle)**2,axis=1)*.05)
        return np.column_stack([xy,delta,z,size*spread*scale,alpha,self.tint[ids],warm]).astype('f')
