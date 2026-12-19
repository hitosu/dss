"""SYNTHESIS 07. Geometry grows in world coordinates; batches are pinned to the master FLAC."""
import numpy as np
from pathlib import Path
from scipy.spatial.distance import pdist,squareform
from forge import hits,note,batch,step,V,S,R,sin,cos,pi,exp
from functools import lru_cache
N=np.linalg.norm
TAU=2*pi
def circle(a):return V(cos(a),sin(a),0)
def normalized(x):return x/max(1.e-7,N(x))
def shell(points,spacing):
 d=squareform(pdist(points))
 return [(i,j) for i,j in zip(*np.where(np.triu((d<spacing*1.05)&(d>.1))))]
def unithex(a):return np.array([circle(a+i*pi/3) for i in range(6)])
# Hexagonal carbon sheet. Neighbouring faces share their vertices.
@lru_cache(None)
def rings(n):
 points=[];layers=[];heads=[]
 for k,o in enumerate([V(0,0,0),*(3**.5*unithex(pi/6))][:n]):
  for x in unithex(0)+o:
   if all(N(x-y)>.1 for y in points):
    layers.append(k);points.append(x)
 edges=shell(points,1)
 for i,x in enumerate(points):
  adjacent=[points[b if a==i else a] for a,b in edges if a==i or b==i]
  if len(adjacent)==2:heads.append((i,x+.84*normalized(2*x-sum(adjacent))))
 return np.array(points),np.array(layers),edges,heads
def scalar(x):
 x=np.clip(x,0.,1.);return x*x*(3.-2*x)
class Frame:
 def __init__(self,t):
  self.t=t;self.z=batch(t);self.pieces=[];self.events=[];self.sound=note(t)
  i=np.searchsorted(hits,t+1/48)-1
  self.beat=i;self.age=t-hits[i];self.attack=exp(-(self.age/.162)**2)
 def emit(self,P,strength,dt):
  if -1/48<=dt<.75:self.events.append((*P,max(0.,dt),strength))
 def graph(self,P,edges,colors=.27,radii=.29,times=-1,drift=None,key=0,level=1.,wave=None,light=1.,flash=True):
  t=self.t
  M=len(P)
  times=np.broadcast_to(times,M)
  dt=t-hits[np.maximum(times,0)]
  visibility=scalar((dt+1.16)/.4)
  active=visibility>.002
  if not np.any(active):return
  P=np.array(P,dtype=float)
  if drift is not None:
   P+=np.asarray(drift)*scalar(-dt/.58)[:,None]
  tag=np.arange(M)+key
  r=np.broadcast_to(radii,M)*visibility
  k=np.broadcast_to(colors,M)
  amp=np.exp(-(dt/.15)**2)*1.35
  seed=tag[:,None]*np.array([1.73,3.32,4.78])
  P+=np.sin(t*(46+8*np.sin(seed+1.6))+seed)*r[:,None]*.042
  if wave is None:wave=tag*.5
  b,m,h=self.sound
  audio=.12*b+(.55*m+.32*h)*(.5+.5*np.cos(wave-t*4.6))**4
  pulse=amp+.16*self.attack+audio
  out=np.column_stack((P,P,r,k,pulse,tag))
  if t>=159.5:
   # Foreshorten and cool the far wall of the shell, leaving near-side motifs legible.
   depth=scalar((1.9-P[:,2])/5.8)
   out[:,6]*=1.-.17*depth
  self.pieces.append(out[active])
  if flash:
   ids=np.where((dt>=-1/48)&(dt<.75))[0]
   for j in ids[::max(1,int(np.ceil(len(ids)/6)))]:self.emit(P[j],level*.64,dt[j])
  if not len(edges):return
  a,c=np.asarray(edges).T
  age=np.minimum(dt[a],dt[c]);width=scalar((age+.1)/.1)
  keep=width>.001
  if not np.any(keep):return
  # Negative key identifies a bond, without overloading its endpoint geometry.
  line=np.column_stack((P[a],P[c],width*.197,np.full(len(a),.5),light*(.26+np.maximum(pulse[a],pulse[c])),a+key+.12))
  self.pieces.append(line[keep])
 def aromatic(self,n,center,U,size,carbon,hydrogen,key=0,stage=0):
  p,l,e,H=rings(n)
  count=len(p)
  P=np.vstack([p,[v for j,v in H]])
  a=np.array([j for j,v in H])
  edges=e+[(j,count+b) for b,j in enumerate(a)]
  epochs=np.r_[np.broadcast_to(carbon,count),np.broadcast_to(hydrogen,len(a))]
  dirs=np.array([V(0,0,(-1)**int(j)*4.1) for j in l]+[normalized(v-p[j])*3. for j,v in H])
  P=P*size
  self.graph(center+P@U.T,edges,np.r_[np.full(count,.225),np.ones(len(a))],np.r_[np.full(count,.215),np.full(len(a),.136)]*size,epochs,dirs@U.T*size,key,.72,np.arctan2(P[:,1],P[:,0])*2.,flash=not stage)
 def plan(self):
  t=self.t;z=self.z
  if t<101.0:
   # A train of acetylene, diacetylene, triacetylene. End caps arrive last.
   self.act=9;self.zoom=.151+.019*cos((t-92.5)*.91)
   U=R(.24,.57*sin((t-92)*.69),-.24+.17*sin(t*.78))
   for j,stage in enumerate([69,71,73,75,77]):
    count=min(2+j*2,8)
    y=2.74*(z-stage-.6)
    if abs(y)>9:continue
    xyz=np.array([V((i-(count+1)/2)*1.33,y,.33*sin(stage)) for i in range(count+2)])
    epochs=[stage+1]+[stage-int(abs(i-(count-1)/2))%2 for i in range(count)]+[stage+1]
    drift=np.array([V(-3.,0,0)]+[V(0,0,(-1)**i*4.) for i in range(count)]+[V(3.,0,0)])
    self.graph(xyz@U.T,[(i,i+1) for i in range(count+1)],[1]+[.26]*count+[1],[.201]+[.321]*count+[.201],epochs,drift@U.T,20*j)
  elif t<111.45:
   # A methyl group with tetrahedral arms, oxygen on the fourth arm.
   self.act=10;self.zoom=.223-.056*S((t-101)/6)
   U=R(.31+.21*sin(t),.58*t+.53*z,.22*t)
   OH=V(1.84,0,0)
   P=np.array([V(0,0,0),*[1.52*V(-1/3,.94281*cos(a),.94281*sin(a)) for a in (0,TAU/3,2*TAU/3)],OH,OH+1.39*V(.322,.947,0)])
   axes=np.array([normalized(x)*4 for x in P]);axes[-1]=V(1,4,0)
   center=V(1.36*sin((z-76)*1.8),.22*cos(t),0)
   self.graph(center+P@U.T,[(0,1),(0,2),(0,3),(0,4),(4,5)],[.225,1,1,1,0,1],[.54,.237,.237,.237,.442,.231],[-1,77,78,79,80,81],axes@U.T)
   # distant complete molecules move through parallel planes
   for k in range(4):
    D=R(.83*k,.4*t,k)
    self.graph(V((k%2*2-1)*3.65,(z-79)*1.14+k*3.1-4.65,-5.-k)+.54*P@D.T,[(0,1),(0,2),(0,3),(0,4),(4,5)],[.225,1,1,1,0,1],[.23,.12,.12,.12,.2,.12],times=([-1,-1,-1,-1,-1,76] if k==3 else [-1,-1,-1,-1,82,83] if k==0 else -1),drift=axes@D.T,key=48+k*6,flash=k in (0,3))
  elif t<127.52:
   self.act=11
   U=R(.56*sin(.59*t),.41*cos(t*.62),.16*t+z*pi/6)
   self.zoom=.194-.053*S((t-116)/6)+.027*S((t-123)/4)
   center=V(.68*sin(z*1.73),.17*cos(t),0)
   self.aromatic(1,center,U,1.73,np.arange(84,90),[90,92,94,91,93,95])
  elif t<148.82:
   self.act=12
   # Assemble coronene face by face on a quiet phrase. Lead the eye to the new edge.
   p,l,e,H=rings(7)
   carbon=np.array([[-1,96,98,101,105,107,109][i] for i in l])
   hydrogen=[110 if j%2 else 111 for j,_ in H]
   U=R(.24+.47*sin(.43*t),.43*sin(.59*t),-.15*(t-128)-.39*(z-96))
   self.zoom=.19-.091*S((t-127.5)/17)
   pivot=(1-S((t-128)/17))*V(.94*cos((z-96)*.56),.94*sin((z-96)*.56),0)
   self.aromatic(7,-U@pivot,U,1.37,carbon,hydrogen)
  elif t<159.5:
   self.act=13;self.zoom=.127
   # Three successive PAHs in the outflow, depositing hydrogen along exposed edges.
   U=R(.71+.36*sin(t*.64),.27*cos(t*.81),-.28)
   for j,n in enumerate([2,3,4,7,7,7]):
    start=111+j*2
    pos=U@V(4.95*(z-start-.62),0,1.15*(-1)**j)
    if abs(pos[0])>16:continue
    p,l,e,H=rings(n)
    self.aromatic(n,pos,U@R(0,0,t*.38+.4*z+j),.96,np.where(l==0,-1,start),start+1,72*j)
  else: late(self)
 def result(self):
  self.plan()
  data=np.vstack(self.pieces).astype('f4')
  return data,self.zoom,self.act,self.events[:10],(*self.sound,self.z)
def build(t):return Frame(t).result()
# Truncate an icosahedron for C60. For a larger cage take the spherical dual
# of a frequency-three icosahedron. Every edge is shared by two triangular faces.
@lru_cache(None)
def cage(n):
 from scipy.spatial import ConvexHull
 from collections import defaultdict
 phi=(1.+5**.5)/2
 ic=np.array([np.roll(V(0,x,y*phi),j) for x in (-1,1) for y in (-1,1) for j in range(3)])
 base=ConvexHull(ic).simplices
 if n==60:
  points=[]
  for i,A in enumerate(ic):
   for j,B in enumerate(ic):
    if abs(N(A-B)-2.)<.01:points.append((2*A+B)/3)
  P=np.array(points)
  edges=shell(P,2/3)
  groups=np.arange(60)//5
  # distribute one pentagon per hit, building outwards from the first
  order=np.argsort(N(ic-ic[0],axis=1)+.011*ic[:,2]+.031*ic[:,0])
  groups=np.argsort(order)[groups]
 else:
  pts={}
  for a,b,c in base:
   for i in range(4):
    for j in range(4-i):
     v=normalized(i*ic[a]+j*ic[b]+(3-i-j)*ic[c])
     pts[tuple(np.round(v,6))]=v
  grid=np.array(list(pts.values()))
  tri=ConvexHull(grid).simplices
  P=np.array([normalized(grid[f].mean(0)) for f in tri])
  adjacent=defaultdict(list)
  for j,(a,b,c) in enumerate(tri):
   for edge in ((a,b),(b,c),(a,c)):adjacent[tuple(sorted(edge))].append(j)
  edges=list(adjacent.values())
  groups=np.argsort(np.argsort(P[:,1]+.13*P[:,0]))//12
 assert len(P)==n and len(edges)==n*3//2 and np.all(np.bincount(np.ravel(edges))==3)
 return P/N(P[0]),edges,groups
@lru_cache(None)
def tube(rows):
 pts=[];edges=[]
 for j in range(rows):
  for i in range(8):
   idx=8*j+i
   pts.append(V((i+(.5 if j%4 in (1,2) else 0)-3.75)*3**.5,.75*j-.25*(j%2),0))
   if j:
    edges.append((idx,idx-8))
    if j%2:edges.append((idx,8*(j-1)+(i+(1 if j%4==1 else -1))%8))
 pts=np.array(pts)
 pts[:,1]-=pts[:,1].mean()
 return pts,edges
def bend(points,amount):
 x,y,_=points.T
 r=8*3**.5/(TAU*max(.00001,amount))
 return np.column_stack((r*np.sin(x/r),y,r*(1.-np.cos(x/r))-amount*8*3**.5/TAU))
def late(self):
 t=self.t;z=self.z
 if t<191.5:
  # 12 five-membered units. Stagger impacts, retaining each previous unit.
  self.act=14
  p,e,l=cage(60)
  a=t-159.5; reveal=S((t-176)/5.7)
  U=R(.57*sin(.48*a)+.26,.19*a+.34*(z-120),.21*a)
  centre=V(.67*sin(z*1.17),.27*cos(z*.8),0)*(1-reveal)
  radius=3.45
  world=p@U.T
  drift=world*5.9
  self.zoom=.195-.071*S(a/12)+.142*S((t-181)/10.5)
  if t>181:
   self.act=15
   centre+=V(-1.08*sin(.54*(t-181)),.17,0)*S((t-181)/2)
  # Pentagons retain their shape during approach.
  drift=np.repeat(drift.reshape(12,5,3).mean(1),5,axis=0)
  latitude=p[:,1]
  light=np.exp(-((latitude-.87*sin(1.39*t))/ .24)**2)
  self.graph(centre+world*radius,e,.2+.34*light,.238,120+l,drift,30,.81,latitude*4)
  # Pulse follows a latitude around the assembled form, with the isolated notes.
  body=self.pieces[0]
  body[:,8]+=light[body[:,9].astype(int)-30]*.51*(.3+self.sound[1])
 elif t<212.83:
  self.act=16
  pts,edges=tube(12)
  level=np.arange(len(pts))//8
  a=S((t-199.1)/10.3)
  P=bend(pts,a)
  pos=V(.6*sin(z*.83),.2*cos(t),0)
  U=R(.28+.51*a,.59*sin(t*.51)+a*2.,.84+.34*sin(t*.36))
  self.zoom=.096+.024*a
  pos+=U@V(0,2.25*(1-S((t-191.5)/9)),0)
  # The seam joins only when the edges touch.
  span=np.linalg.norm(P[np.array(edges)[:,0]]-P[np.array(edges)[:,1]],axis=1)
  edges=[pair for pair,d in zip(edges,span) if d<1.16]
  epochs=144+level
  drift=np.column_stack((np.zeros(len(P)),np.full(len(P),5.4),np.zeros(len(P))))
  self.graph(pos+P@U.T,edges,.23+.19*(level%2),.182,epochs,drift@U.T,11,.57,level*.55)
 elif t<223.48:
  self.act=17
  self.zoom=.182
  pts,e=tube(44)
  idx=np.arange(len(pts))//8
  p=bend(pts,1.)
  dist=p[:,1]+5.15-1.82*(z-160)-.65*(t-213)
  # The camera travels along the axis. Cull in rings only after leaving frame.
  a=.34*z+.21*t
  U=R(0,0,a)
  P=np.column_stack((p[:,0],p[:,2],-dist))@U.T
  P[:,0]+=.27*sin(t*.65)
  epoch=160+(idx-28)//2
  valid=(dist>-11.)&(dist<19.)
  remap=np.cumsum(valid)-1
  edges=[(remap[x],remap[y]) for x,y in e if valid[x] and valid[y]]
  h=np.exp(-((dist-2.6*(1-self.age))/.77)**2)
  self.graph(P[valid],edges,.21+.51*h[valid],.163,epoch[valid],V(0,0,-3.25),20,.54,dist[valid]*1.27)
 else:
  self.act=18
  p,e,l=cage(180)
  # Grow from one pole. The incoming belt starts wide, then contracts on the pulse.
  a=t-223.48
  U=R(.23+.28*sin(.48*t),.117*a+.36*(z-168),.46*cos(.31*t))
  aim=.44*(1-S(a/17.))+.81*(1-S(a/3.7))
  P=4.58*p
  P[:,1]+=aim*4.58
  pos=V(.46*sin(z*.94),.21*cos(.61*z),0.)
  self.zoom=.124-.033*S(a/13)+.019*S((a-21)/8)
  light=np.exp(-((p[:,1]-.86*sin((z-182)*1.24+.52*(t-244.)))/.22)**2)
  if t>=244.:
   self.act=19
   # Follow one luminous wave around the exterior with the lens near the surface.
   self.zoom+=.092*S((t-244.)/7)
   pos+=V(1.56,-.46,0)*S((t-244.)/6)
  self.graph(pos+P@U.T,e,.24+.36*light,.177,168+l,3.9*p@U.T,64,.51,np.arctan2(p[:,0],p[:,2])*2.4)
  body=self.pieces[0]
  body[:,8]+=light[body[:,9].astype(int)-64]*(.41+.73*self.sound[1])


