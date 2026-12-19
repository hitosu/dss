"""Act II, symbolic transition from stellar material to the family of DNA shapes.
No sequence is read or encoded. Far views use illustrative grouped motifs."""
from carbon import scalar,Frame,normalized,V,R,S,step,sin,cos,pi,TAU,circle,hits,unithex,np
from functools import lru_cache
H,O,C,N,P=1.,0.,.25,.65,.88
@lru_cache(None)
def motif(name,sugar=False):
 # Silhouette of a purine or pyrimidine, hydrogens implicit.
 pur=name in 'AG'
 pos=list(unithex(pi/6))
 k=[N,C,C,N,C,C] if pur else [C,C,N,C,C,N]
 e=[(i,(i+1)%6) for i in range(6)]
 if pur:
  # Adjacent pentagon shares the C-C side.
  k=[N,C,C,C,N,C]
  x=pos[2]
  for j in range(3):
   x=x+circle(pi*.9+j*TAU/5)
   pos.append(x);k.append([N,C,N][j])
  e.extend([(2,6),(6,7),(7,8),(8,3)])
  root=8
 else:root=2
 def attach(i,x,typ):
  e.append((i,len(pos)));pos.append(x);k.append(typ)
 for i,typ in {'A':[(1,N)],'G':[(1,O),(5,N)],'T':[(1,O),(4,O),(3,C)],'C':[(1,N),(4,O)]}[name]:
  attach(i,pos[i]*1.83,typ)
 split=len(pos)
 if sugar:
  centre=pos[root]+V(-1.87,0,0)
  for i in range(5):
   pos.append(centre+circle(TAU*i/5)*.88+V(0,0,.14*sin(2*TAU*i/5)))
   k.append(O if i==1 else C)
   e.append((split+i,split+(i+1)%5))
  e.append((root,split))
  attach(split+2,pos[split+2]+V(-.45,.91,.19),C)
  attach(len(pos)-1,pos[-1]+V(-.99,.08,.2),O)
  attach(len(pos)-1,pos[-1]+V(-.74,-.57,.05),P)
  ix=len(pos)-1
  for v in [V(-.76,.57,0),V(-.28,-.74,.51),V(.48,-.37,-.84)]:attach(ix,pos[ix]+v,O)
  attach(split+3,pos[split+3]+V(-.37,-.83,.28),O)
 return np.array(pos),np.array(k),e,split
class Organic(Frame):
 def plan(self):
  t=self.t;z=self.z
  if t<148.8:
   self.act=20
   # Trace a visual rhyme between the last ring in stellar gas and four new rings in water.
   self.zoom=.172-.065*S((t-131)/12)
   # Three secondary pairings in the wake of the departing caps.
   for j in range(3):
    g=t-hits[96+j]
    if -1.1<g<3.8:
     loc=V(2.65-2.65*j,-1.60-.47*cos(2*j)-1.21*max(0,g),-5.1-.9*j)
     ang=.4*t+.78*j
     d=circle(ang)
     self.graph(np.array([loc-.59*d,loc+.59*d]),[(0,1)],1.,.23,96+j,np.array([-2*d,2*d]),150+3*j,.85)
   for i,name in enumerate('ATGC'):
    p,k,e,count=motif(name)
    center=V((-1 if i%2==0 else 1)*3.19,(1 if i<2 else -1)*2.14,.56*cos(i+t))
    center*=S((t-127.5)/4.1)
    U=R(.35*cos(t*.69+i),.36*sin(.46*t+i),.4*sin(z*.86+i)+i*pi)
    d=96+4*i
    times=np.full(len(k),d+2)
    times[:6]=d
    times[6:min(len(k),9)]=d+1
    if i==0:times[:6]=-1;times[6:]=99
    if i==1:times[6:]=[101,102,103]
    if i==2:times[9:]=[106,107]
    if i==3:times[:]=[108,108,108,109,109,109,110,111]
    p=p-V(-.53 if name in 'AG' else 0.,0,0)
    sz=.84+.71*(1-S((t-127.5)/3.9))
    drift=np.array([V(0,0,3.3*(-1)**j) for j in range(len(k))])
    if i==0 and t<129.87:
     # Preserve the actual ring and camera angle across the cut. Release the H caps.
     from carbon import rings
     old,_,bonds,ends=rings(1)
     a=S((t-127.54)/2.33)
     Q=R(.56*sin(.59*t),.41*cos(t*.62),.16*t+z*pi/6)
     coords=V(.68*sin(z*1.73),.17*cos(t),0)+1.73*old@Q.T
     self.zoom=(.194-.053+.027*S((t-123)/4))*(1-a)+a*self.zoom
     # Rotate around the same ring instead of interpolating through its centre.
     ang=.16*t+z*pi/6
     dest=.4*sin(z*.86)+pi/6
     ang+=a*((dest-ang+pi)%TAU-pi)
     Q=R((1-a)*.56*sin(.59*t)+a*.35*cos(t*.69),(1-a)*.41*cos(.62*t)+a*.36*sin(.46*t),ang)
     origin=(1-a)*V(.68*sin(z*1.73),.17*cos(t),0)+a*(center+U@V(.53*sz,0,0))
     pts=origin+((1-a)*1.73+a*sz)*old@Q.T
     ext=origin+(3.18+4.2*a)*old@Q.T
     self.graph(np.vstack([pts,ext]),bonds+([(j,6+j) for j in range(6)] if a<.028 else []),np.r_[np.full(6,.225)*(1-a)+k[:6]*a,np.ones(6)],np.r_[np.full(6,.372*(1-a)+.219*sz*a),np.full(6,.235*(1-a))],-1,key=0,flash=False)
    else:self.graph(center+sz*p@U.T,e,k,sz*(.219+.023*(k==N)),times,drift@U.T,i*30,.67)
  elif t<159.5:
   self.act=21
   p,k,e,count=motif('A',True)
   p=p+V(.58+2.55*S((t-149)/8),0,0)
   U=R(.38*sin(t*.85),.45*cos(.71*t),-.24+.12*sin(z*1.9))
   self.zoom=.21-.052*S((t-149)/8)
   times=np.full(len(k),-1);times[count:]=[112,112,113,113,114,115,115,116,117,117,118,119]
   dirs=np.array([V(0,0,4*(-1)**j) for j in range(len(k))])
   dirs[-2]=V(0,0,-4)
   self.graph(p@U.T,e,k,np.where(k==P,.315,.211),times,dirs@U.T,41,.88)
  elif t<180.9:
   self.act=22
   # Two contact motifs followed by three. Individual contacts arrive on consecutive beats.
   self.zoom=.148+.029*sin(.68*t)
   for n,letters in ((120,'AT'),(123,'GC'),(126,'AT'),(129,'GC'),(132,'GC'),(135,'AT')):
    dy=(z-n-1.0)*2.05
    if abs(dy)>8:continue
    U=R(.26*sin(t*.6),.28*cos(t*.81),.21*sin(.38*t))
    ctr=V(.52*sin(t*.42),dy,0)
    arrive=step(t,n)
    space=1.68+(1-arrive)*4.65
    sides=[]
    for j,letter in enumerate(letters):
     p,k,e,count=motif(letter)
     side=2*j-1
     p=p.copy();p[:,0]*=-side
     pts=ctr+(p+V(space*side+.47,0,0))@U.T
     epochs=np.full(len(pts),-1)
     if letter=='T':epochs[-1]=n+2
     self.graph(pts,e,k,.227,epochs,np.tile(U[:,2]*3.,(len(pts),1)),key=100*(n-120)+j*25)
     sides.append(self.pieces[-2][:,:3])
    for j,(left,right) in enumerate([(9,6),(0,0)] if letters=='AT' else [(9,6),(0,0),(10,7)]):
     h=hits[n+j]-t
     if h>.13:continue
     a,b=sides[0][left],sides[1][right]
     self.pieces.append(np.array([[*a,*b,.168*S(1-h/.13),.12,self.attack,81+j]]))
     self.emit((a+b)*.5,.72,-h)
  else: helix(self)
import forge
forge.hits=np.r_[forge.hits,267.0]
forge.music=np.pad(forge.music,((0,50),(0,0)))
def zoom(t):
 return (.062+.161*(1-S((t-213)/28))**1.5)*np.exp(-1.9*S((t-234)/21)-3.94*S((t-247)/20))
def pan5(t):return np.array([-1600*S((t-254)/14),-490*S((t-255)/13),0])
ribbons=[]
def build(t):
 ribbons.clear()
 d,scale,mode,e,m=Organic(t).result()
 shift=pan5(t)
 d[:,:3]+=shift;d[:,3:6]+=shift
 e=[(* (np.array(x[:3])+shift),x[3],x[4]/(1+2*S((t-243)/14))) for x in e]
 return np.vstack([d,neighbors(t,scale,shift)]).astype('f4'),scale,mode,e,m

# Coarse scale. Each bead now stands for a group. The two backbones are
# interpolated through moving anchors, the rungs follow local radial vectors.
def helix(self):
 t=self.t;z=self.z
 b,m,air=self.sound
 if t<212.81:
  self.act=23
  rise=S((t-181)/16)
  self.zoom=.183-.089*rise-.014*S((t-198)/14)
  turn=S((z-142)/11)
  angle=.13+.22*sin(t*.63)+turn*(.31*(t-192)+.22*(z-142))
  U=R(0,.24*sin(.43*t),1.12-.96*S((t-183)/12)+.18*sin(t*.35))
  n=39
  start=np.r_[np.arange(136,144),144+np.arange(n-8)//2]
  focus=.72*(z-136)+1.19*max(0,z-144)
  center=V(0,.19*cos(t),0)
  size=1.
 else:
  self.act=25
  n=64;size=1.
  start=np.r_[np.full(4,-1),np.arange(160,168),168+np.arange(n-12)//2]
  turn=1.
  angle=.24*(t-223.46)+.35*(z-168)
  wide=S((t-225)/16)
  blend=S((t-213)/13)
  U=R(.15-.04*blend,.72*(1-blend)+blend*.32*cos(.25*t),-.41+blend*(1.34-.72*wide+.16*sin(.38*t)))
  focus=10.+(min(z,193)-168)*1.52-17*S((t-238)/16)
  focus=blend*focus+(1-blend)*(2.6+.91*(z-159))
  center=V(.39*cos(.5*t),.28*sin(.47*t),-.84*(1-blend))
  self.zoom=zoom(t)
 indices=np.arange(n)
 delta=t-hits[np.maximum(0,start)]
 live=scalar((delta+.77)/.38)
 move=scalar(-delta/.52)
 x=(indices-focus)*1.04
 phi=angle+TAU/10.5*turn*(indices-min(8.,focus))
 radial=np.column_stack((np.zeros(n),np.cos(phi),np.sin(phi)))
 normal=np.column_stack((np.zeros(n),-np.sin(phi),np.cos(phi)))
 axis=np.column_stack((x,np.zeros((n,2))))
 pulse=np.exp(-(delta/.17)**2)
 # Phase is continuous during each dwell and jumps forward with the carriage.
 sweep=(.5+.5*np.cos((x*.76-3.05*t)+.81*z))**6
 excite=1.14*pulse+(.27+.69*m+.28*air)*sweep
 atom=[];links=[]
 def rotate(q):return center+q@U.T
 def bead(points,r,shades,keys,strength):
  j=keys[:,None]*np.array([1.473,2.145,1.178])
  pos=rotate(points)+.012*np.sin(t*(46+6*np.sin(j))+j)
  atom.append(np.column_stack((pos,pos,r*live,shades,strength,keys))[live>.001])
  return pos
 def line(a,b,r,k,f,ids,mask):
  if mask.any():
   links.append(np.column_stack((a,b,r,np.full(len(a),k),f,ids))[mask])
 anchors=[]
 # Display a slightly asymmetric groove. Both chains rotate around the same axis.
 for side in (-1,1):
  base=axis+radial*((2.98+move*3.)*side)[:,None]+normal*(.48*turn)
  shade=np.full(n,.65 if side<0 else .88)
  A=bead(base,.234,shade,indices*19+side,excite)
  anchors.append(A)
  B=A
  for l in (1,2,3):
   r=(3.-l*.82)*side
   points=axis+radial*(r+move*side*3.)[:,None]+normal*(.48*turn*(1-l/3))
   col=np.where((indices+(side==1))%2==0,.65,.26) if l!=2 else np.full(n,.08 if side==1 else .88)
   X=bead(points,.145 if l<3 else .164,col,indices*19+side*(l+1),excite*.73)
   line(B,X,.112*live,.5,excite,indices+side*4,live>.01)
   B=X
  if side<0:inner=X
  else:line(inner,X,.112*scalar((delta+.125)/.125),.5,excite,indices+201,delta>-.124)
  # Subdivide at the genuine twist angle rather than cutting through the helix.
  for j in range(3):
   u=(j+1)/3.
   if j==0:prev=A[:-1]
   cur=(1-u)*A[:-1]+u*A[1:]
   bulge=(radial[:-1]+radial[1:])*.5*side*.54*u*(1.-u)*turn
   cur+=bulge@U.T
   w=scalar((delta[1:]+.16)/.16)
   line(prev,cur,.184*w,-2. if side<0 else -3.,excite[1:],indices[1:]+50,w>.002)
   prev=cur
 for i in np.where((delta>=-1/48)&(delta<.68))[0]:
  for a in anchors:self.emit(a[i],.68,delta[i])
 self.pieces.extend(atom+links)
 if t>=240:
  ribbons.append(((anchors[0]+anchors[1])*.5+pan5(t),phi[0]+pi/2,1.53,live))

# Each occupied corridor is separated from its neighbours in 3-D.
rng=np.random.default_rng(703)
arr=[]
for j in range(-4,5):
 for k in range(-3,4):
  y=16.5*j;z=20*k
  if y*y+z*z>68**2 or (abs(y)<28 and z>=0 and z<24):continue
  if k>0 and abs(j)<2:continue
  arr.append([rng.uniform(-25,25),y,z,rng.uniform(0,6.28),rng.uniform(-.23,.23),rng.uniform(-.22,.22),rng.integers(0,6)])
corr=np.array(arr)
def neighbors(t,s,shift,check=False):
 if t<233:return np.zeros((0,10))
 i=np.arange(42)[None,:]
 cx,cy,cz,phi,a,b,offset=[u[:,None] for u in corr.T]
 on=174+offset+(i//2)
 on=np.minimum(193,on).astype(int)
 # stagger the active ends, then leave the last incomplete runs as short filaments
 on=(193-np.floor((41-i)/2)).astype(int)+offset.astype(int)
 age=t-hits[np.minimum(on,193)]
 f=scalar((age+.57)/.44)*(on<=193)
 drift=1-scalar((age+.52)/.52)
 x=(i-20.5)*1.09
 theta=phi+i*.5984+.34*(t-230)+.18*np.sin(.6*t+phi)
 X=x+cx
 Y=cy+a*x+1.8*np.sin(x*.11+.18*t+phi)
 Z=cz+b*x+1.9*np.cos(x*.13+.21*t+phi)
 twist=.54*np.sin(.019*X+.099*(t-240))+.21
 Y,Z=Y*np.cos(twist)-Z*np.sin(twist),Y*np.sin(twist)+Z*np.cos(twist)
 v=.29*S((t-236)/20)
 X,Z=X*np.cos(v)+Z*np.sin(v),Z*np.cos(v)-X*np.sin(v)
 X,Y=X*np.cos(.31)-Y*np.sin(.31)+shift[0],X*np.sin(.31)+Y*np.cos(.31)+shift[1]
 # Smooth entry into focus as the near plane clears each bank.
 edge=scalar((1.-s*Z*.42-.27)/.38)*scalar((t-233)/5)
 edge*=scalar((.66-np.abs(Y*s/(1.-s*Z*.42+1.e-6)))/.13)
 r=f*edge
 hot=np.exp(-(age/.175)**2)
 bank=[]
 def put(A,B,r,k,p):
  mask=r>.002
  bank.append(np.column_stack((A[mask],B[mask],r[mask],np.broadcast_to(k,r.shape)[mask],p[mask],(i+phi*10)[:,:r.shape[1]][mask])))
 base=np.stack((X,Y,Z),axis=2)
 if t>=240:
  ribbons.extend(zip(base,theta[:,0]+pi/2,phi[:,0],r))
 tangent=np.gradient(base,axis=1)
 tangent/=np.linalg.norm(tangent,axis=2,keepdims=True)
 B=np.cross(tangent,[0.,0.,1.])
 B/=np.linalg.norm(B,axis=2,keepdims=True)
 D=np.cross(tangent,B)
 unit=B*np.cos(theta[:,:,None])+D*np.sin(theta[:,:,None])
 for sign in (-1,1):
  rad=sign*(2.73+drift*1.94)
  U=base+rad[:,:,None]*unit
  put(U,U,r*.298,.65 if sign<0 else .88,hot*1.54)
  put(U[:,:-1],U[:,1:],.205*np.minimum(r[:,:-1],r[:,1:]),-2 if sign<0 else -3,hot[:,1:])
  if sign<0:L=U
  else:
   put(L,U,.116*r*scalar((age+.12)/.12),.5,hot+.25)
   for q in (.32,.68):
    p=L*(1-q)+q*U
    put(p,p,.14*r,np.where(i%2==0,.26,.65) if q<.5 else .88,hot)
 return np.vstack(bank)

