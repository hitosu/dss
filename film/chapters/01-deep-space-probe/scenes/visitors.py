"""Independent meshes rendered in the same camera and depth buffer as the probe.
X right, Y up, Z toward lens in each shot's tracking frame."""
import numpy as np,moderngl as gl
from math import sin,cos,pi
from scipy.spatial.transform import Rotation
def grid(m,n,fn,kind):
    u,v=np.meshgrid(np.linspace(0,1,m+1),np.linspace(0,1,n+1))
    vert=np.stack([*fn(u,v),u,v,u*0+kind],-1).reshape(-1,6)
    i=(np.arange(m)[None,:]+(m+1)*np.arange(n)[:,None]).flatten()
    return vert[i[:,None]+[0,1,m+2,0,m+2,m+1]].reshape(-1,6)
def bulb(loc,r,kind,m=18,n=12):
    def shape(u,v):
        a,b=2*pi*u,pi*v
        return loc[0]+r[0]*np.cos(a)*np.sin(b),loc[1]+r[1]*np.sin(a)*np.sin(b),loc[2]+r[2]*np.cos(b)
    return grid(m,n,shape,kind)
def torus(R,w,h,kind):
    return grid(108,10,lambda u,v:((R+w*np.cos(2*pi*v))*np.cos(2*pi*u),(R+w*np.cos(2*pi*v))*np.sin(2*pi*u),h*np.sin(2*pi*v)),kind)
def rayfish():
    # Closed cross sections from the keel through both shoulders to the tips.
    def mantle(u,v):
        z=2*u-1
        span=abs(z)
        core=np.exp(-(span/.156)**2)
        a=2*pi*v
        lead=.53-.91*span**1.63+.04*core
        trail=-.38+.17*np.sin(pi*span)-.056*np.sin(6*pi*span)*(1-span**10)-.11*core
        chord=np.maximum(lead-trail,0.)
        camber=(1-core)*(.046*np.sin(pi*(.5-.5*np.cos(a)))-.013*(1-np.cos(a)))*chord
        return lead-.5*chord*(1-np.cos(a)),camber+(.014+.092*core)*chord*np.sin(a),1.183*z
    disc=grid(148,48,mantle,0)
    disc[:,3]=abs(disc[:,2])/1.183
    disc[:,4]=.5-.5*np.cos(2*pi*disc[:,4])
    b=[disc]
    for side in (-1,1):
        for k in range(2):
            b+=[grid(52,10,lambda u,v:(-.29-(1.87-.53*k)*u,.014*(1-u)*np.cos(2*pi*v),side*(.052+.074*k+(.16+.056*k)*u)+.013*(1-u)*np.sin(2*pi*v)),4)]
        b+=[grid(20,6,lambda u,v:(.34+.32*u,.036*u+.031*np.cos(2*pi*v)*(1.-u*.65),side*(.095+.16*u*u)+.018*np.sin(2*pi*v)),1)]
    return b
GIMBAL_SCALES=(1.,.8,.64)
CORE_SCALE=.73
def orrery():
    b=[torus(.88,.054,.033,5),torus(.956,.009,.012,6),torus(.805,.01,.015,6)]
    for i in range(24):
        a=i*pi/12
        b+=[bulb((.88*cos(a),.88*sin(a),.025),(.026,.026,.024),7,32,20)]
        if i%3==0:
            block=bulb((0,.89,0),(.036,.084,.045),6,28,18)
            block[:,:3]=Rotation.from_euler('z',a).apply(block[:,:3])
            b.append(block)
    return b
def core():
    b=[bulb((0,0,0),(.23,.23,.23),31,112,64),torus(.32,.033,.05,6),torus(.38,.008,.009,7)]
    for i in range(14):
        p=grid(16,8,lambda u,v:(.06*np.sin(2*pi*v)*np.sin(pi*u)+.113*u*u,.32+.32*u,.074*np.cos(2*pi*v)*np.sin(pi*u)),5)
        p[:,:3]=Rotation.from_euler('z',i*pi/7).apply(p[:,:3])
        b.append(p)
    return b
def stone(seed):
    rng=np.random.default_rng(seed)
    def cut(u,v):
        a,b=u*2*pi,v*pi
        r=(1.+.12*np.sin(5*a+3*b)+.108*np.cos(4*b-2*a)+.076*np.sin(8*b+a))*np.sin(b)
        return r*np.cos(a),.81*r*np.sin(a),1.2*np.cos(b)+.08*np.sin(4*a)*r
    mesh=grid(19,13,cut,8)
    mesh[:,:3]*=rng.uniform(.57,1.2,3)
    return [mesh]
def flower():
    b=[bulb((0,0,0),(.156,.156,.156),33,38,24)]
    for i in range(12):
        def petal(u,v):
            h=np.maximum(0,np.sin(pi*v))
            return (.139*np.sin(2*pi*u)*h**.68,.104+.88*v,
                    .038*np.cos(2*pi*u)*h**.73+.076*h*np.sin(2*pi*u)**2+.186*v*v-.054*h)
        m=grid(42,36,petal,9)
        m[:,3]+=2*i
        b.append(m)
    return b
from fauna import collection
from encounters import stage
def cut():
 from scipy.spatial import ConvexHull
 v=[];angles=np.arange(5)*2*np.pi/5
 for z,w,d in [(-1,.13,.1),(-.63,.86,0),(-.21,.99,.02),(.43,1,.04),(.71,.78,.16),(1,.055,.1)]:
  for a in angles+d:v.append([.153*w*np.cos(a),z,.17*w*np.sin(a)])
 v=np.array(v)
 faces=ConvexHull(v)
 xyz=v[faces.simplices].reshape(-1,3)
 return [np.c_[xyz,xyz[:,0]*3+.5,.5+.5*xyz[:,1],np.full(len(xyz),18)]]

class Visitors:
    def __init__(self,c,head):
        self.score=np.load("score.npy")
        self.notes=np.load("phrases.npy")
        # The dragon solo has a separate transcription so edits cannot retime the moth.
        from shots import shots
        self.notes[shots[25][0]:shots[27][0]]=0
        for mark,pitch,gain in np.loadtxt('dragon_notes.tsv'):
            i=round(mark*24)
            key={55:0,57:2,59:4,62:5,64:7,66:8,67:9,69:10,71:12}[int(pitch)]
            tail=self.notes[i:i+12,key]
            np.maximum(tail,gain*np.exp(-np.arange(len(tail))/2.45),out=tail)
        self.c=c
        from scipy.spatial import ConvexHull
        verts=np.load('probe.npy')[::1,:3].astype('d')
        points=np.unique(verts,axis=0)
        self.bounds=points[ConvexHull(points).vertices]
        flora=head+open('corolla.glsl').read()+'\n'
        self.p=c.program(vertex_shader=flora+open('visitor.vert').read(),fragment_shader=flora+open('../ScriptDSS.glsl',encoding='utf-8-sig').read()+open('visitor.frag').read())
        self.p['quartz']=13;self.p['petals']=14;self.p['nacre']=15;self.p['mothSilk']=16;self.p['enamelCloud']=0;self.p['hide']=12;self.p['atlas']=10;self.p['grain']=2
        from PIL import Image
        with Image.open('WhaleFin.png') as fin:
            self.fin=c.texture(fin.size,3,fin.convert('RGB').tobytes(),alignment=1)
        self.fin.repeat_x=self.fin.repeat_y=False
        self.fin.build_mipmaps()
        self.fin.anisotropy=8
        self.fin.use(20)
        self.p['whaleFin']=20
        im=Image.open('../Track08/Glyphs.png').convert('L')
        self.script=c.texture(im.size,1,im.tobytes(),alignment=1)
        self.script.build_mipmaps();self.script.use(19);self.p['scriptDSS']=19
        self.va=[]
        for mesh in [rayfish(),orrery(),core(),flower(),stone(3),stone(7),stone(11),*collection(grid,bulb,torus)]:
            if len(self.va)==10:mesh=cut()
            buf=c.buffer(np.vstack(mesh).astype('f'))
            self.va.append(c.vertex_array(self.p,[(buf,'3f 2f 1f','P','tex','kind')]))
    def perform(self,i,j,u,a,hit,mode,drive):
        self.target=None
        self.focus_depth=None
        self.glows=[]
        self.key=-1
        self.bus=self.notes[i]
        self.solo=float(self.bus.max()) if 25<=j<=31 else 0.
        self.pitch=float(self.bus.argmax()/12)
        self.p['tune'].value=(self.pitch,self.solo)
        if j<4:return
        p=self.p
        p['t']=i/24
        p['beat']=float(self.score[i,1])
        p['attack']=float(self.score[i,0])
        sun=np.array([.163,.885,.44])
        p['keyDir'].value=tuple(a[3:12].reshape(3,3)[[1,2,0]]@sun*[1,1,-1])
        p['lens']=a[12];p['pulse']=hit;p['sustain']=drive
        dist=28 if j in (24,29,36) else np.linalg.norm(a[:3]);lens=float(a[12])
        rng=np.random.default_rng(311+j)
        # Place the whole mesh on one side of the probe's depth interval.
        # Reprojecting the centre AND world size preserves the composition.
        fwd=a[3:6]
        depth_range=self.bounds@(a[13:].reshape(3,3).T@fwd)-a[:3]@fwd
        near,far=depth_range.min(),depth_range.max()
        if j==40:
            dist=25.+31.*(.54*u+.46*u*u*(3-2*u))
            near,far=dist-6.,dist+6.
        if j==41:
            # Keep the debris field stationary when the ship accelerates away.
            dist=56.+35.*(.54*u+.46*u*u*(3-2*u))
            near,far=dist-6.,dist+6.
        def draw(obj,x,y,depth,r,rot,time,assembly_radius=None):
            extent=[2.64,1.32,1.12,1.58,2.15,2.15,2.15,2.02,1.91,1.17,1.36,1.97,1.75,1.13,1.62][obj]
            # Resolve probe clearance once for the common pivot of the whole instrument.
            rel=(extent*r if assembly_radius is None else 1.32*assembly_radius)/lens
            if rel<.93:
                if depth<dist and near>1.2:
                    depth=min(depth,(near-.41)/(1.+rel))
                else:
                    depth=max(depth,(far+.41)/(1.-rel))
            # Follow the actual subject depth after collision clearance.
            if self.target is not None and self.focus_depth is None and abs(self.target[0]-x)+abs(self.target[1]-y)<1e-5:
                self.focus_depth=depth
            p['species']=obj
            if obj==3:p['flowerPos'].value=(x,y)
            p['flowerTime']=float(i/24 if obj==3 and j in (35,36,37) and abs(time-i/24)<.001 else 0.)
            if obj==3 and j in (35,36,37) and abs(time-i/24)<.001:
                q=i/24-294.5
                rot=(.15+.23*sin(q*.71),.15-.72*cos(.43*q),-.31*q+.6)
            origin=np.array([x*depth/lens,y*depth/lens,-depth])
            p['center'].value=tuple(origin)
            p['radius']=r*depth/lens
            p['localTime']=time
            rotation=Rotation.from_euler('xyz',rot).as_matrix()
            to_probe=(a[3:12].reshape(3,3)[[1,2,0]]@(-a[:3]))*[1,1,-1]-origin
            p['bearing']=float(rotation[:,0]@to_probe/max(.001,np.linalg.norm(to_probe)))
            level=0.
            def pin(local,gain,tint):
                if gain<.045:return
                v=origin+rotation@np.array(local)*(r*depth/lens)
                x,y=v[:2]*lens/-v[2]
                self.glows.append((gain,float(x),float(y),-v[2],tint))
            if obj==10:
                level=float(self.bus[self.key])
                pin([0,.12,0],level,1.)
            if self.solo>.02:
                s=self.pitch
                if obj==11 and r>.16:
                    x=-1.08+1.75*s
                    rise=time-3.86*(1.25-x);yaw=time*.79-3.3*(1.25-x)
                    tangent=np.array([1.,.865*cos(rise),-.505*sin(yaw)])
                    tangent/=np.linalg.norm(tangent)
                    lateral=np.cross(tangent,[0.,1.,0.]); lateral/=np.linalg.norm(lateral)
                    down=np.cross(lateral,tangent)
                    point=np.array([x,.224*sin(rise),.153*cos(yaw)])+down*(.20*(1.-((.972-x)/2.45)**1.53)**.74)
                    pin(point,self.solo,s)
                if obj==13 and j in (27,28):
                    if self.key<0:level=self.solo*.29
                    elif self.key==int(round(self.pitch*5)):
                        level=self.solo
                        pin([0,0,0],level,s)
                if obj==12 and r>.08:
                    side=1 if s>.50 else -1
                    # Project the painted ocellus itself, evaluated on the
                    # same UV grid, rather than the old guessed highlight.
                    u0,v0=.49,.66
                    az=pi*(u0-.5)
                    xx=v0*((.53+.51*cos(az))*cos(.76*az)-.078)
                    yy=.047+v0*(.436+.414*sin(az))+.018*sin(v0*pi)+(.033+.026*sin(az))*(1-v0)**3
                    zz=.053*sin(u0*pi*4)*v0
                    angle=.79*sin(time-.37*xx)+.39
                    pin([side*(.112+xx*cos(angle)-zz*sin(angle)),yy,.022+xx*sin(angle)+zz*cos(angle)],self.solo,s)
            p['keyGlow']=float(level)
            p['turn'].write(rotation.T.astype('f').tobytes())
            self.va[obj].render()
        stage(draw,self,i,j,u,dist,rng,self.score[i])
        # Flight formation. Each animal has its own beat, speed, tail delay and diving arc.
        if j in (4,5):
            k=i/24
            h=u
            side=1 if j in (4,6,8,15,24,26,39) else -1
            for n in range(16 if mode==7 else 9):
                x0,y0,s,z,phase=rng.random(5)
                x=side*(-1.17+(h*2.66-.62*x0)+.53*(phase-.5))
                y=.25*sin(2.7*h+phase*1.2+j*1.84)+.34*(y0-.5)+.058*sin(7*h+n)
                if j==4:
                    # Stagger the upper trio before they bank past the eclipse.
                    if n==3:
                        x+=.183
                        y+=.102+.029*np.sin(3*h)
                    elif n==4:
                        y-=.015
                    elif n==5:
                        x-=.105
                        y+=.115+.058*h
                    elif n==0:
                        x+=.092
                        y-=.115
                    elif n==6:
                        x+=.155
                    elif n==7:
                        y-=.037
                size=.034+.067*s
                depth=dist*(1.5+1.26*z)
                if n==0 and j in (5,7,14,24,26,39):
                    size=.235+.073*sin(3.14*h);depth=.61*dist
                    x=side*(-1.64+3.3*h)
                    y=.17+.21*sin(j+4*h)
                    if j==24:
                        x=.64-1.42*h;y=.064+.093*sin(h*6.28)
                        size=.25+.14*sin(3.14*h)
                        self.target=(x,y,depth)
                flap=k*(2.25+s*.88)+phase*6+.33*sin(3*h)+.51*self.score[i,11]
                draw(0,x,y,depth,size,(side*(.72+.37*cos(phase+4*h)),.23*sin(j+3*h)+(pi if side<0 else 0),(.24*cos(2.7*h+j*1.84)+.1*cos(7*h+n))),flap)
                if n==1 and j in (4,6,8,15,23,25):
                    self.target=(x,y,depth)
        if j in (9,10,11):
            # Successive views of the same three independently precessing gimbals.
            motion={
            9:(.84,.19,.31,.1,.045,.172),10:(-.78,.15,-.58,.08,.25,.49),
            11:(.52,-.08,.84,.12,.42,.13),12:(-.68,.28,-.54,.16,.17,.28),
            13:(-.64,.12,.57,-.04,.23,.09),17:(.37,.16,.36,.16,.03,.14),
            18:(.43,.11,.4,.07,.18,.39),19:(-.67,.14,-.94,.02,.45,.72),
            20:(.53,.19,.69,.24,.31,.12),27:(-.69,.11,-.5,.09,.22,.33),
            28:(.34,.18,.09,.12,.14,.23),29:(-.16,.064,.08,.03,.215,.417),
            30:(-.56,.09,-.78,.24,.48,.24),31:(.33,.14,.74,.21,.23,.08),
            32:(-.63,.11,-.73,.27,.29,.13),33:(.52,.11,.82,.21,.1,.041),
            37:(-.65,-.04,-.54,.11,.08,.24),38:(.62,.17,.61,.06,.22,.43)}
            X,Y,Z,V,A,B=motion[j]
            x=X+(Z-X)*u;y=Y+(V-Y)*u+.024*sin(3.14*u)
            r=A+(B-A)*u
            d=dist*(1.55 if j not in (10,19,30) else .68)
            self.target=(x,y,d)
            t=i/24
            for n,scale in enumerate(GIMBAL_SCALES):
                draw(1,x,y,d,r*scale,(.68*sin(.54*t+2*n),.96*cos(.38*t+n*2.6),.28*t*(1.-n*.79)),t,r)
            draw(2,x,y,d,r*CORE_SCALE,(.17*sin(t),.39*cos(t*.62),-.36*t),t,r)
            for n in range(3):
                angle=n*2.0944+t*.57
                draw(3,x+1.37*r*cos(angle),y+.53*r*sin(angle),d*(1.+.14*sin(angle)),.081*r,(t,n,.7*t),t)
        if mode in (3,10,11,12,13) or j in (21,22):
            if j>=40:
                if j==40:
                    # Last flower passes completely out of frame before the camera joins the beam.
                    ax,ay,z,w,e,g=rng.random(6)
                    x=-1.32+2.75*u
                    y=.29*sin(j+u*3.2)
                    if x<1.31:
                        draw(3,x,y,dist*.61,.173,(g*6+u*1.8,e*6+u*2.1,ax*5+u*1.2),i/24)
                        self.target=(x,y,dist*.61)
                j,mode,u=41,13,(i-8042)/262
                rng=np.random.default_rng(352)
            # Tumbling rock field with crystal nucleation along the path.
            for n in range(36 if mode in (10,11,13) else 14):
                ax,ay,z,w,e,g=rng.random(6)
                depth=(.44+z*2.49)*dist
                speed=.21+.76*(1-z)
                x=(ax-.5)*2.96+speed*(u-.5)*(1 if j%2 else -1)
                y=(ay-.5)*1.31+.12*(u-.5)*sin(j)
                size=(.006+.063*w**4)*(.57+1.3*(1-z))
                if n==0 and j in (11,33,35,36,40,41):
                    x=(-1.32+u*2.59)*(-1 if j%2 else 1);y=.29*sin(j+u*3.2);size=.173;depth=dist*.61
                kind=3 if (mode==4 or (mode in (10,11,12) and n%3==0)) else 4+n%3
                if n==0 and j==36:
                    x=.36-.61*u;y=.14-.09*u;size=.192+.16*u;kind=3
                if n==0 and j in (35,36,40):self.target=(x,y,depth)
                if abs(x)>1.1+size:continue
                draw(kind,x,y,depth,size,(g*6+u*1.8,e*6+u*2.1,ax*5+u*1.2),i/24+n)
from shots import shots,ends
duration=[e-s[0] for s,e in zip(shots,ends)]
