"""Original meshes of the dead belt. Local stone coordinates survive every tumble."""
import numpy as np
from scipy.spatial import ConvexHull
from scipy.spatial.transform import Rotation
from math import sin,cos,pi,sqrt
bounds=[384,482,615,739,858,1011]
belt_edit=[384,460,595,733,858,1005]
def scene(j,arrange=None):
    from flight import travel,icepaths,centers,radii,route,geometry_route
    # Keep the finite virtual emitter clear of drifting bodies throughout the shot.
    dt=(bounds[j+1]-bounds[j])/48
    def emitter(u):
        src,eye,*_=geometry_route(j,u,(2*u-1)*dt)
        return eye+np.r_[src*48/1.55,48.]
    star0=emitter(0.)
    axis=emitter(1.)-star0
    unit=axis/(axis@axis)
    if j==2:
        # Clear the view of the whole geode through the pulse. Remove complete
        # foreground trajectories at build time, never switch visibility in flight.
        eyes=np.array([route(j,(i-bounds[j])/(bounds[j+1]-bounds[j]),0.)[1]
                       for i in range(668,697,2)])
        lines=centers[j]-eyes
        lengths2=np.sum(lines*lines,axis=1)
    rng=np.random.default_rng(157+j)
    rnd=rng.uniform
    chunks=[]
    def build(v,faces,kind,home=(0,0,0),turn=(0,0),salt=0,flat=True):
        v=np.asarray(v)
        a=v[faces]
        n=np.cross(a[:,1]-a[:,0],a[:,2]-a[:,0])
        n/=np.maximum(1e-8,np.linalg.norm(n,axis=1)[:,None])
        p=a.reshape(-1,3)
        n=n.repeat(3,axis=0)
        tags=np.broadcast_to([*home,*turn,salt,kind],(len(p),7))
        # Coordinates in each object's rest frame. Crystal growth follows its own axis.
        tex=v
        if kind==3:
            axis=v[-6:].mean(0)-v[:6].mean(0)
            axis/=np.linalg.norm(axis)
            u=v[0]-v[3];u/=np.linalg.norm(u)
            tex=v@np.stack([u,axis,np.cross(u,axis)]).T
        st=(tex-tex.min(axis=0))/np.maximum(1e-7,np.ptp(tex,axis=0))
        chunks.append(np.hstack([p,n,tags,st[faces].reshape(-1,3)]))
    def hull(v,kind,home=(0,0,0),turn=(0,0),salt=0):
        build(v,ConvexHull(v).simplices,kind,home,turn,salt)
    def boulder(size,home,turn,kind=0,k=22):
        v=rng.normal(size=(k,3));v/=np.linalg.norm(v,axis=1)[:,None]
        v*=rnd(.71,1.16,(k,1))
        v*=np.array([1.,rnd(.35,.91),rnd(.38,.88)])*size
        seed=rnd(0,74)
        clearance=1.18*size+.45
        # Consume the RNG before any cull to preserve the layout of the other rocks.
        delta=home-star0
        if np.linalg.norm(delta-axis*min(1.,max(0.,delta@unit)))<clearance+1.8:return
        if j!=3:
            if home[2]<travel[j]+clearance and np.hypot(*home[:2])<clearance+.42:return
            x,z,r=icepaths[j]
            if np.linalg.norm(np.array(home)-[x,0.,z])<clearance+1.38*r+2.83:return
            if radii[j] and np.linalg.norm(np.array(home)-centers[j])<clearance+1.34*radii[j]:return
        if j==2:
            ahead=home-eyes
            frac=np.clip(np.sum(ahead*lines,axis=1)/lengths2,0.,1.)
            if np.any(np.linalg.norm(ahead-frac[:,None]*lines,axis=1)
                      <clearance+frac*radii[j]*1.4):return
        hull(v,kind,home,turn,seed)
    # A broad annulus over three narrower, partially cleared particle orbits.
    # All material is in 3D, with perspective, drift and rigid-body rotation.
    for i in range(2050 if j==0 else 1270):
        z=rnd(8.,98.)
        x=rnd(-1.94,2.02)
        lane=rng.choice([-.14,0,.18],p=[.25,.63,.12])
        y=lane+.23*x+.12*(x*x-.35)-.055+.074*rng.normal()
        if j==1:y=.19-.28*x+lane+rnd(-.17,.17)
        if j==2:y=-.11+.42*x+lane+.11*rng.normal()
        if j==3:y+=.19
        if j==4:y=.11-.14*x+lane+.17*rng.normal()
        r=(.002+.036*rnd()**6)*z/1.55
        if i<44:r*=2.2
        if z<19 and abs(y)<.41 and abs(x)<1.25 and j in (1,2,4):continue
        if j==3 and abs(x*z)<5.2 and z<55:continue
        if j==3 and np.hypot(x*z,y*z)/1.55<1.32*r+1.7:continue
        if j==0 and z<20:r*=1.42
        boulder(r,(x*z/1.55,y*z/1.55,z),(rnd(-1.,1.),rnd(-.23,.23)))
    for side in [-1,1]:
        for n in range(10):
            z=rnd(5,21)
            boulder(rnd(.33,1.53),(rnd(-1.,1.)*z,side*rnd(.32,.58)*z,z),(rnd(.16,1.2),rnd(-.19,.19)))
    if j==0:
        for i in range(7):
            boulder(rnd(.46,1.03),(-6.+i*2.27,rnd(-1.31,1.23),rnd(9.,15.)),(rnd(-.5,.8),rnd(-.17,.17)),0,76)
    def grid(n,m,fn,kind):
        u,v=np.meshgrid(np.arange(n)*2*pi/n,np.linspace(0,1,m+1))
        pts=np.stack(fn(u,v),-1).reshape(-1,3)
        k=np.arange(m*n)
        l=k+1-(k%n==n-1)*n
        faces=np.stack([k,l,k+n,l,l+n,k+n],-1).reshape(-1,3)
        build(pts,faces,kind)
    def erode(a,v):
        return .061*np.sin(5*a+7*v)+.058*np.cos(3*a-6*v)+.031*np.sin(9*a+5*v)+.027*np.sin(21*a-13*v)+.016*np.cos(41*a+36*v)
    if j==1 or j==2:
        # Eroded stone with an open pocket. Local -Z faces the camera.
        def pocket(a,v):
            b=pi*.50+v*1.56*pi
            h=erode(a,v)
            R=.81+.27*np.cos(b)+.84*h
            return R*np.cos(a)*1.17,R*np.sin(a)*.88,.57*np.sin(b)+h
        grid(108,37,pocket,1)
        def bowl(a,v):
            return .97*v*np.cos(a),.74*v*np.sin(a),.05-.36*v*v+erode(a,v)*v*.31
        grid(88,14,bowl,1)
        if j==1:
            for r in range(-6,7):
                for k in range(-6,7):
                    x=.153*(k+(r%2)*.5);y=.133*r
                    l=(x/.77)**2+(y/.57)**2
                    if l>.99:continue
                    high=.21+.26*l+.17*rnd()+.091*sin(8*x+2*y)
                    q=np.arange(6)*pi/3+pi/6
                    pts=np.vstack([np.stack([x+w*np.cos(q),y+w*np.sin(q),z+.13*w*np.cos(q)],-1)
                        for w,z in ((.083,.13),(.083,-high),(.074,-high-.026))])
                    hull(pts,2,salt=rnd(0,17))
        else:
            for n in range(94):
                a=rnd(0,2*pi);r=rnd(.08,.54)
                x=r*cos(a);y=.81*r*sin(a)
                s=rnd(.038,.116);length=rnd(.30,.90)*(1.13-r*.50)
                q=np.arange(6)*pi/3+a
                pts=np.vstack([np.stack([s*w*np.cos(q),s*w*np.sin(q),np.full(6,-length*z)],-1)
                   for w,z in ((1.,0.),(.93,.78),(.08,1.))])
                pts=Rotation.from_euler('xyz',[rnd(-.54,.53),rnd(-.56,.57),a]).apply(pts)
                hull(pts+[x,y,.18-.48*r*r],3,salt=rnd(0,17))
    if j==3:
        def arch(a,v):
            b=2*pi*v
            h=erode(a,np.sin(b))
            r=.72+.254*np.cos(b)+h+.071*np.sin(4*a+b)
            return 1.06*r*np.cos(a),.93*r*np.sin(a),.31*np.sin(b)+h+.092*np.cos(3*a)
        grid(148,45,arch,4)
        for n in range(185):
            a=rnd(0,pi*2)
            r=rnd(.3,1.31)
            boulder(rnd(.003,.031)*6.,(6*r*cos(a),5*r*sin(a),24+rnd(-4.,5.)),(a,.21),0,14)
    if j==4:
        # Fractured planetoid. Its interior has an agate cut, a dark core and
        # a string of magnetically trapped fragments in the vacant layer.
        for sign in [-1,1]:
            def cap(a,v):
                b=v*1.5707963
                h=erode(a,v)*.59
                r=(.91+h)*np.cos(b)
                return r*np.cos(a),sign*(.205+.645*np.sin(b)+h*.64),r*np.sin(a)
            grid(132,31,cap,1)
            def cut(a,v):
                h=erode(a,0)*.59
                r=(.91+h)*v
                return r*np.cos(a),sign*(.205+.64*h*v+.022*np.sin(24*r)*np.minimum(1.,(1.-v)*9.)),r*np.sin(a)
            grid(132,38,cut,5)
        for n in range(103):
            a=n*2.399963
            r=.87*sqrt(n/103)
            v=rng.normal(size=(12,3));v/=np.linalg.norm(v,axis=1)[:,None]
            v*=rnd(.018,.056)*np.array([1.,.95,.93])
            # Keep the axis of the cleft open, even as the body rolls.
            if abs(r*cos(a))>.245:
                hull(v+[r*cos(a),.025*sin(a),r*sin(a)],6,salt=n)
    # A second tilted seam, beyond the hero formation. Preserve its layout
    # and the offsets of all foreground crystals by adding this field last.
    from flight import start
    endZ=start[j]+travel[j]
    for k in range(320):
        z=endZ+rnd(-7.,38.)
        x=rnd(-1.,1.)*(4.+.71*(z-endZ+7.))
        y=(.28 if j%2 else -.34)*x+rnd(-2.16,2.16)
        size=.055+rnd()**3*(.53+.016*(z-endZ+7.))
        if np.hypot(x,y)<1.95+size*1.24:continue
        if radii[j] and np.linalg.norm([x,y,z]-centers[j])<radii[j]*1.38+2.+size:continue
        boulder(size,(x,y,z),(rnd(-1.,1.),rnd(-.46,.46)))
    if j==3:
        # Extend the belt into the new approach. Keep the opening down the axis clear.
        for k in range(840):
            z=rnd(-100.,7.)
            x=rnd(-17.,17.)
            y=.27*x+1.65*sin(.062*z)+rng.normal()*2.85
            radius=.074+1.12*rnd()**4
            if np.hypot(x,y)<2.25+1.34*radius:continue
            boulder(radius,(x,y,z),(rnd(-1.,1.),rnd(-.33,.33)))
    if arrange:arrange(chunks)
    elif j>=3:
        from flyby import apply
        apply(j-5,[chunks])
    return np.vstack(chunks).astype('f')

