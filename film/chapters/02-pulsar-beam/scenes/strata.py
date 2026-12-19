"""Mineral formations in forward flight. All surfaces retain local texture coordinates."""
from timeline import *
from scipy.spatial import ConvexHull
def unit(v):return v/np.maximum(1e-8,np.linalg.norm(v,axis=-1,keepdims=True))
def rot(e):return Rotation.from_euler('xyz',e).as_matrix()
def xyz(x,y,z):return np.stack(np.broadcast_arrays(x,y,z),-1)
class Run:
 def __init__(self,j):
    self.j=j;self.rng=np.random.default_rng(15170+j)
    self.r=self.rng.uniform;self.blocks=[[],[],[]];self.bounds=[];self.paths=[]
    self.stones=[]
    for k in range(18):
        p=unit(self.rng.normal(size=(18,3)))*self.r(.68,1,(18,1))
        self.stones.append(p[ConvexHull(p).simplices])
 def emit(self,p,center,spin,ty,attr,normal=None,seed=None,tag=True):
    seed=self.r(.1,40.) if seed is None else seed
    radius=np.max(np.linalg.norm(p,axis=-1))
    if tag:self.bounds.append((*center,radius))
    if normal is None:normal=unit(np.cross(p[:,1]-p[:,0],p[:,2]-p[:,0]))[:,None,:]
    d=np.empty((*p.shape[:2],16),'f')
    d[:,:,:3]=p;d[:,:,3:6]=normal;d[:,:,6:9]=center;d[:,:,9:12]=spin;d[:,:,12:15]=[ty,seed,radius];d[:,:,15]=attr
    self.blocks[2 if ty==7 else int(ty>=5)].append(d.reshape(-1,16))
 def sheet(self,p,center,spin,ty,attr,wrap=True,smooth=.84,**kw):
    a,b=p.shape[:2];r=np.arange(a*b).reshape(a,b)
    q=r if wrap else r[:-1]
    l=np.roll(r,-1,axis=0)[:len(q)]
    ix=np.stack([q[:,:-1],l[:,:-1],q[:,1:],q[:,1:],l[:,:-1],l[:,1:]],-1).reshape(-1,3)
    e=np.roll(p,-1,axis=0)-np.roll(p,1,axis=0) if wrap else np.gradient(p,axis=0)
    n=unit(np.cross(e,np.gradient(p,axis=1))).reshape(-1,3)[ix]
    tri=p.reshape(-1,3)[ix]
    f=unit(np.cross(tri[:,1]-tri[:,0],tri[:,2]-tri[:,0]))
    self.emit(tri,center,spin,ty,np.broadcast_to(attr,(a,b)).ravel()[ix],unit(n*smooth+f[:,None,:]*(1.-smooth)),**kw)
 def hoop(self,center,R,r,ty=1,tilt=(0,0,0),s=.14,lobes=4,noise=.1,aspect=1.,wave=0):
    a,b=np.mgrid[0:2*pi:181j,0:2*pi:30j];a=a[:-1];b=b[:-1];seed=self.r(0,7)
    w=R*(1+noise*(.47*np.sin(lobes*a)+.19*np.cos(9*a+seed)))+wave*np.cos(lobes*a)
    e=r*(1+noise*(np.sin(a*13+b*3)+.62*np.sin(21*a+6*b+seed)+.56*np.cos(31*a-5*b)))
    t=w+e*np.cos(b)
    p=xyz(t*np.cos(a),t*np.sin(a)*aspect,e*np.sin(b)+.53*wave*np.sin(lobes*a)+noise*R*np.sin(3*a))
    attr=(.5-.5*np.cos(b+.37*np.sin(lobes*a)))*(.88+.12*np.cos(7*a+seed))
    self.sheet(p@rot(tilt).T,center,[0,0,s],ty,attr)
 def crystal(self,center,r,ty=5,e=(0,0,0),spin=(.02,.13,.04),sides=6):
    a=np.arange(sides)*2*pi/sides
    v=np.vstack([xyz(np.cos(a+offset)*w,np.sin(a+offset)*w,z) for z,w,offset in ((-1,.13,.1),(-.63,.86,0),(-.21,.99,.02),(.43,1,.04),(.71,.78,.16),(1,.055,.1))])
    p=(v*r)@rot(e).T
    ix=ConvexHull(p).simplices
    glow=np.exp(-((v[:,2]+.24)/.38)**2)
    self.emit(p[ix],center,spin,ty,glow[ix])
 def rubble(self,count=340,plane=.0,width=3,skip=(),slab=1.,glass=0,fall=0):
    rnd=self.r
    horizon=run_length(self.j)+43.
    count=round(count*(1.53 if self.j<26 or 30<=self.j<40 else 1.23))
    existing=len(self.bounds)
    cache=np.empty((existing+count,4))
    if existing:cache[:existing]=self.bounds
    for k in range(count):
        z=rnd(0,horizon)
        x=rnd(-1,1)*(.9+min(z*.58,24.))
        y=self.rng.normal(plane,width)+x*.11
        r=.038+rnd()**3*min(1.62,.055*z+.27)
        if k%5==0:x,y,z,r=rnd(-7,7),rnd(-3.,3.),rnd(0,horizon-17),rnd(.042,.57)
        if k%7==0:x,y,z,r=rnd(-14,14),rnd(-4.7,4.7),rnd(horizon-54,horizon),rnd(.14,1.52)
        if k%8==1:y*=2.8
        if np.hypot(x,y)<r+.97 or any(a-r<z<b+r for a,b in skip):continue
        center=np.array([x,y,z])
        if self.bounds:
            boxes=cache[:len(self.bounds)]
            if np.any(((boxes[:,:3]-center)**2).sum(1)<(boxes[:,3]+r+.035)**2):continue
        spin=rnd(-.27,.27,3)
        q=self.stones[k%18]*[r,.71*r*slab,.85*r]
        p=q@rot([rnd(-.63,.63),rnd(-2.,2.),rnd(-.36,.36)]).T
        ty=5 if rnd()<glass else (3 if k%9==2 else 0)
        self.emit(p,center,spin,ty,.13)
        cache[len(self.bounds)-1]=self.bounds[-1]
 def torrent(self,center,R,minor,zlen,ty=2,waves=3,twist=1.1,phase=0.,s=.12):
    a,b=np.mgrid[0:2*pi:31j,0:1:509j];a=a[:-1];b=b[:-1]
    d=b*twist*2*pi+phase
    rr=R+minor*(np.cos(a)+.16*np.sin(b*89+3*a)+.14*np.cos(a*5-b*39))+.38*np.sin(waves*d)
    p=xyz(rr*np.cos(d),rr*np.sin(d),zlen*(b-.5)+minor*np.sin(a))
    self.sheet(p,center,[0,0,s],ty,.51-.48*np.cos(a+np.sin(23*b)*.4))
 def finish(self):
    return tuple(np.vstack(x) if x else [] for x in self.blocks)
def build(j,arrange=None):
 m=Run(j);r=m.r
 if j==0:
    for k in range(5):
        m.torrent((0,0,46),6.12,1.17,99,2,4,1.28,k*2*pi/5,.10)
    m.rubble(540,width=4)
 elif j==1:
    for k in range(6):
        m.crystal(((-1)**k*3.65,(-1)**k*.4,12+12*k),[1.77,1.58,5.67],5,(1.4,.08,.13*(-1)**k),(.06,.12,.038))
    m.rubble(680,width=4,glass=.17)
 elif j==2:
    for k in range(6):
        m.hoop((0,0,10+16*k),6.1,.86,1,(.3,-.27,1.3*k),.33,3,.15,1.,2.)
    m.rubble(630)
 elif j==3:
    for sign in (-1,1):
        for k in range(24):
            m.crystal((sign*(3.9+1.23*np.sin(.52*k)),r(-2.3,2.3),k*3.9+4),[1.2,1.1,r(3.,7.)],4 if k%3 else 5,(1.37,.14*sign,.07),(.01,.03,.025),6)
    m.rubble(480,width=2)
 elif j==4:
    for k in range(232):
        sign=(-1)**k
        x=(2.0+r(0,15.))*sign
        m.crystal((x,r(-3,4),r(2,114)),[.12,.14,r(.6,3.2)],4,(.44,0,.08),(.02,.04,.03),4)
    m.rubble(790,width=.8,slab=.24)
 elif j==5:
    m.hoop((0,0,41),10.4,4.9,5,(.38,.22,0),-.17,6,.043,.95,.4)
    for k in range(18):
        a=k*2.4
        d=2.61+.74*np.cos(.72*k)
        m.crystal((d*cos(a),d*sin(a),6.+3.8*k),[.65,.5,1.51],6,(0,.22,a),(0,0,.21))
    m.rubble(550)
 elif j==6:
    for k in range(7):
        m.hoop((0,0,10+k*13),4.7+k*.5,.64,2,(.3*(-1)**k,.37,k),.22,9,.092,1.,.83)
        m.hoop((0,0,10+k*13),3.32+k*.5,.093,4,(.3*(-1)**k,.37,k),.22,9,.015,1.,.45)
    m.rubble(430)
 elif j==7:
    for k in range(12):
        a=k*2*pi/5
        m.crystal((3.7*cos(a),3.7*sin(a),12+6*k),[1.15,1.3,4.1],6,(1.3,0,a),(.03,.05,.08),5)
    m.rubble(920,width=3.,glass=.12)
    # Reserve a narrow sightline to the pulsar throughout the shot. Select once
    # at build time, never hide boulders dynamically as the camera advances.
    cams=[camera(j,u) for u in np.linspace(0.,1.,136)]
    eyes=np.array([x[0] for x in cams])
    rays=unit(np.array([v.T@np.r_[src,1.47] for _,v,src in cams]))
    def near_source(chunk):
        if chunk[0,12]==6:return False
        offset=chunk[0,6:9]-eyes
        z=np.sum(offset*rays,axis=1)
        sep=np.linalg.norm(offset-z[:,None]*rays,axis=1)
        return np.any((z>0.)&(sep<chunk[0,14]+z*.009))
    for group in m.blocks[:2]:group[:]=[q for q in group if not near_source(q)]
 elif j==8:
    for k in range(3):
        m.torrent((0,0,48),5.71,1.83,107,5 if k==1 else 4,2,-1.15,2*pi*k/3,-.06)
    m.rubble(490,width=.8)
 elif j==9:
    for k in range(12):
        m.hoop((0,0,8+8*k),4.7+.64*np.cos(k*2),.43 if k%2 else .85,6 if k%2 else 3,(.34,.18,k*.7),.22,6,.09,.86)
    m.rubble(540,width=4)
 else:later(m,j)
 if arrange:arrange(m)
 else:
    from flyby import apply
    apply(j,m.blocks)
 return m.finish()

def landscape(m,kind=0,sign=1,height=2.6,material=1):
    # Impact craters with asymmetrical ejecta fields, or a triaxial fissure.
    x,z=np.mgrid[-24.:24.:191j,-44.:95.:500j]
    if m.j in (13,21):x,z=np.mgrid[-18.:18.:241j,-39.:86.:881j]
    h=.18*np.cos(x*.84+np.sin(.94*z))+.095*np.sin(1.52*x+.65*z)+.074*np.cos(3.2*z+np.cos(3.*x))+.064*np.cos(7*x-z*4)
    if kind==0:
        o=np.zeros_like(h)
        for k in range(103):
            a,b,s=m.r(-20,20),m.r(-39,91),m.r(.42,3.48)
            if k<8:a,b,s=1.8*(-1)**k,13*k-17.,m.r(3.5,5.2)
            d=np.hypot(x-a,z-b)/s
            h+=s*(.19*np.exp(-((d-1.)/.147)**2)-.32*np.exp(-d**4/.37))
            o=np.maximum(o,np.exp(-d**4/.31)+.34*np.exp(-((d-.88)/.14)**2))
        attr=o*.9
    else:
        ridge=np.sin(.37*x+.09*z)+.42*np.cos(1.8*x+.18*z+.7*np.sin(.42*z))
        f=.43*np.cos(x*1.57+.5*np.sin(.95*z)+.52*ridge)+.35*np.sin(z*.48+x*.8)
        h+=ridge*.61+.26*np.sign(f)*abs(f)**.36
        attr=.97*np.exp(-((f+.13*ridge)*7)**2)
    if m.j in (13,21):
        # The two banks fractured independently. Cut a channel, including its raised lips.
        a=x if sign>0 else x-.83+.37*np.cos(z*.51)
        b=z if sign>0 else z+5.1-.68*np.sin(x*.85)
        if m.j==21:a,b=a*.89+.46*np.sin(b*.63),b+13.3+sign*1.35*np.cos(.73*a)
        ridge=np.sin(.37*a+.09*b)+.42*np.cos(1.8*a+.18*b+.7*np.sin(.42*b))
        f=.43*np.cos(a*1.57+.5*np.sin(.95*b)+.52*ridge)+.35*np.sin(b*.48+a*.8)
        attr=f+.13*ridge+.026*np.sin(7.1*a+1.37*b)
        h=.74*ridge+.21*np.tanh(10*f)+.14*np.sin(2.8*a+.46*b)+.071*np.cos(b*2.51+np.sin(5.*a))
        h+=.11*np.exp(-((abs(attr)-.204)*10)**2)-.43*np.exp(-(attr*8.4)**2)
        h+=.052*np.sin(5.*b+sign*6.41*a+2.3*np.sin(2.8*a+b*.94))+.036*np.cos(6.3*a-7.4*b+2.*np.cos(3.45*b+a))
    if kind==2:p=xyz(sign*(height-h),x,z)
    else:p=xyz(x,sign*(h-height),z)
    m.sheet(p,(0,0,29),[0,0,0],material,attr,False,.87 if m.j in (13,21) else .78,tag=False)
def wind(m,n,shade=7):
    for k in range(n):
        z,b=np.mgrid[-28.:98.:347j,-1.:1.:23j]
        s=(-1)**k
        x=s*(4.3+3.3*(k//2)+1.36*np.sin(z*.27+k)+1.06*np.cos(.53*z+k)+.8*b)
        if m.j==21:x=s*(1.48+.23*np.sin(.56*z+k)+.26*b)
        y=b*5+np.cos(z*.45+k)+1.4*np.sin(.22*z)
        if m.j in (20,34):
            from scipy.ndimage import map_coordinates,gaussian_filter1d
            floor=m.blocks[0][0].reshape(190,499,6,16)[:,:,0,1]
            under=map_coordinates(floor,[(x[:,8]+24)*190/48,(z[:,8]+37)*499/139],order=1,mode='nearest')
            y+=((gaussian_filter1d(under,2)+1.93-y[:,8])+.32*np.cos(.47*z[:,8]+k))[:,None]
        m.sheet(xyz(x,y,z),(0,0,22),[0,0,.026*s],shade,(b+1)*.5,False,1.,seed=k+1)
def dewdrop(m,home,R,ty=8,wobble=.08):
    a,b=np.mgrid[0:2*pi:65j,-pi/2:pi/2:35j];a,b=a[:-1],b[:-1]
    r=R*(1+wobble*(np.cos(4*a+2*b)*np.cos(b)**2+.47*np.sin(b*7)))
    p=xyz(r*np.cos(a)*np.cos(b),r*np.sin(a)*np.cos(b),r*np.sin(b))
    m.sheet(p,home,[.035,.13,.16],ty,.5+.5*np.cos(3.*b))
def later(m,j):
    r=m.r
    if j==10:
        for k in range(30):
            sign=(-1)**k
            m.crystal((sign*r(3.,6.3),r(-1.7,1.7),k*3.3+1.),[r(.48,1.25),.54,r(6.,10.)],0,(1.67,0,.07),(.04,.09,.02),5)
        m.rubble(670,width=.78,slab=.28)
    if j in (11,14,20,34):
        landscape(m,0,1,3.35,2 if j in (14,34) else 1)
        if j==14:landscape(m,1,-1,4.3,3)
        if j==20:wind(m,3)
        if j==34:wind(m,4)
    if j in (12,17,35):
        wind(m,4 if j==12 else 6)
        for k in range(14):
            m.crystal(((-1)**k*2.97,r(-2,2),k*7.1+4.),[.46,.53,1.58],6 if j!=12 else 0,(.55,1.14,.2),(.07,.22,.12))
        m.rubble(530,width=.46,slab=.42)
    if j in (13,16,21):
        landscape(m,2,1,3.5,2 if j==13 else 1)
        landscape(m,2,-1,3.7,5 if j==16 else 2)
        if j==21:wind(m,2)
        # Shot 16 uses dynamic coalescing surfaces from confluence.drops.
    if j in (15,23,37):
        for k in range(5):
            m.rubble(164,(-1)**k*(1.+1.73*(k//2)),width=.34,slab=.38,glass=.24 if j!=15 else .07)
        for k in range(0 if j==37 else 3):
            z,a=np.mgrid[-40.:99.:368j,0:2*pi:11j]
            p=xyz(.34*np.sin(z*.19)+.19*np.sin(a),(-1)**k*(2.63+1.07*k)+.17*np.sin(z*.45)+.074*np.cos(a),z)
            m.sheet(p,((k-1)*5,0,30),[0,0,0],4,.32+.53*np.cos(.34*z+k)**2,False)
    if j in (18,25,30,39):
        m.rubble(1010 if j==18 else 328 if j==30 else 730,width=1.29,slab=.72,glass=.21 if j==30 else .04)
    if j in (19,32):
        for k in range(47):
            R=r(.29,1.69)
            a=k*2.4
            rad=R+r(1.21,4.81)
            loc=[rad*cos(a),rad*sin(a),2.23*k+4]
            if all(np.linalg.norm(np.array(loc)-q[:3])>q[3]+R*1.17 for q in m.bounds):
                dewdrop(m,loc,R,8 if j==19 or k%2 else 6,.023 if j==19 else .144)
        m.rubble(320)
    if j==22:
        for k in range(8):
            a=2*pi*k/8
            for h in range(12):
                m.crystal((4.4*cos(a),4.4*sin(a),5.+7.6*h),[1.04,.95,r(1.6,3.5)],4 if (h+k)%3 else 6,(0.,-.52,a+h*.084),(.02,.05,.06),4)
        m.rubble(450)
    if j==36:m.rubble(540,width=2.9,slab=.66)
    if j==24:
        for k in range(4):
            m.hoop((0,0,25+13*k),8.4-1.26*k,.17+.11*(k%2),6,(.32,.48,k*.31),(-1)**k*.22,5,.05,1.,.23)
        m.rubble(670,width=.84)
    if j in (26,27,28,29,40,41,42,43):
        m.rubble([295,95,61,206,234,132,55,12][[26,27,28,29,40,41,42,43].index(j)],width=.58,slab=.52)
    if j==31:
        for k in range(5):
            a=2*pi*k/5
            m.torrent((0,0,52),5.52,.84,113,6 if k%2 else 1,4,2.24,a,.31)
        m.rubble(460,width=3)
    if j==33:
        for k in range(43):
            a=k*pi*.49
            m.crystal((3.64*cos(a),3.64*sin(a),3.05+k*2.38),[1.26,.91,2.79],5 if k%3 else 6,(1.37,0,a),(.07,.1,.06),6)
        m.rubble(530)
    if j==38:
        for k in range(10):
            a,b=np.mgrid[0:2*pi:161j,-1.:1.:24j];a,b=a[:-1],b[:-1]
            angle=a+.54*k
            rad=4.45+1.17*np.cos(a*5.)+b*(1.24+.16*np.sin(a*15.))
            p=xyz(rad*np.cos(angle),rad*np.sin(angle),1.64*np.sin(5.*a)+b*b+.28*np.sin(15.*a))
            m.sheet(p,(0,0,6+k*10),[0,0,-.224],2 if k%2 else 6,.87-.81*b*b)
        m.rubble(530,width=1.2)
