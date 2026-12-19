"""Physical motifs in chapter time. Positions use a common camera before the GPU perspective divide."""
import numpy as np
from math import pi,sin,cos,exp
from pathlib import Path
base=Path(__file__).resolve().parent
hits=np.loadtxt(base/'Steps.tsv',skiprows=1,usecols=2)
music=np.load(base/'Energy.npy')
V=lambda *x: np.array(x,dtype=float)
def R(x=0,y=0,z=0):
 a,b=cos(x),sin(x);d,e=cos(y),sin(y);f,g=cos(z),sin(z)
 return np.array([[f,-g,0],[g,f,0],[0,0,1]])@np.array([[d,0,e],[0,1,0],[-e,0,d]])@np.array([[1,0,0],[0,a,-b],[0,b,a]])
def S(x):
 x=min(1.,max(0.,x));return x*x*(3.-2*x)
def step(t,n,d=.56):return S(1+(t-hits[n])/d)
def batch(t):
 j=np.searchsorted(hits,t)-1
 return j+step(t,j+1)
def note(t):
 i=round((t-.043)*100)
 a=music[i-22:i+2,1:6]*np.exp(-np.arange(23,-1,-1)[:,None]/6)
 b=a.max(axis=0)
 return max(b[:2]),max(b[2:4]),b[4]
tetra=np.array([[1,1,1],[-1,-1,1],[-1,1,-1],[1,-1,-1]])*.192
# Each site receives one complete alpha group. First three make a triangle.
sites=np.array([(0,0,0),(1,1,0),(1,0,1),(0,1,1),(0,1,-1),(1,0,-1),(1,-1,0),(0,-1,1),(-1,0,1),(-1,1,0),(-1,0,-1),(0,-1,-1),(-1,-1,0),(0,0,2),(0,0,-2),(0,2,0)])*.85
def build(t):
 zt=batch(t); beat=int(np.searchsorted(hits,t)-1); age=t-hits[beat]
 bass,mid,air=note(t)
 out=[];events=[]
 def ball(P,r,k,seed,pulse=0.,jit=.012):
  h=seed*1.527
  P=P+jit*V(sin(t*(47+6*sin(h))+h),sin(t*(49+5*cos(h))+.75*h),cos(t*44+h))
  out.append((*P,*P,r,k,pulse+.18*mid+.09*air,seed))
  return P
 def flash(P,dt,energy):
  if 0<=dt<.85:events.append((*P,dt,energy))
 def together(P,Q,r=.16,pulse=0.,key=0):
  out.append((*P,*Q,r,.5,pulse,key))
 def alpha(P,U,seed,f,r=.26):
  for a,x in enumerate(tetra):ball(P+U@x*(r/.26),r,.05+.81*(a%2),seed+a,f,.02*r)
 def burst(dt):return 1.28*exp(-(dt/.15)**2)
 if t<42.5:
  scale=.15
 if t<31.88:
  # H+H, D+H, He3+He3. Two incoming chains meet, two protons escape.
  s=S((t-22.5)/7.8)
  cam=R(.22*sin(t*.96),-.48+.9*s,-.18+.36*s)
  scale=.202-.078*sin(pi*s)
  focus=-3.45+6.66*s
  def view(P):return cam@(P-V(focus,0,0))
  for n in range(16,27):
   stage=zt-n
   if not -2.5<stage<4.55:continue
   x=-3.2+3.2*stage
   join=step(t,n+2)
   u=R(0,t*.46+n,0)
   target=view(V(x,0,0))
   if t>=hits[n+2]:
    dt=t-hits[n+2]
    alpha(target,cam@u,n*8,burst(dt),.338)
    flash(target,dt,1.2)
    if dt<1.25:
     for side in [-1,1]:
      ball(target+cam@V(.14+dt*1.4,side*(.90+dt*5.7),-dt*2.2),.31,0,n*8+side+5,burst(dt))
    continue
   for j,side in enumerate((-1,1)):
    centre=V(x,side*1.63*(1.-join),0.)
    seed=8*n+j*4
    angle=u@R(0,pi*.25+pi*j*.5,0)
    for m in range(3):
     if m<2:
      offset=u@V((2*m-1)*.258,side*.258,side*(2*m-1)*.258)
      loc=centre+offset
      if m==1:loc+=V(0,side*3.6,0)*(1-step(t,n))
     else:
      loc=centre+V(0,side*(.89+4.*(1-step(t,n+1))+.01*join),0)
     k=(.86 if m==1 else .05)*step(t,n,.13)
     ball(view(loc),.338 if m<2 else .305,k,seed+m,burst(t-hits[n])+burst(t-hits[n+1]))
    for num in (n,n+1):flash(view(centre),t-hits[num],.74)
  mode=1
 elif t<42.5:
  # Converging three-arm flow. The third capture follows the unstable pair within the impact.
  mode=2
  scale=.208+.036*cos((t-32)*.85)
  turn=.55*zt+.14*t
  cam=R(.37*sin(.65*t),.51*sin(.56*t),turn)
  for n in range(22,35):
   dt=t-hits[n]
   if dt< -2.35 or dt>3.96:continue
   progress=step(t,n,.66)
   away=zt-n if dt>0 else 0
   origin=V(.6*sin(.67*t)+away*1.15,.28*cos(.42*t)-.93*away,-away*7.4)
   if dt>0:flash(origin,dt,1.3)
   for j in range(3):
    a=2*pi*j/3
    p=step(t+.047*(j!=2),n,.64)
    radius=.67+(1.-p)*3.9+max(0.,n-zt-1.)*4.
    direction=V(cos(a),sin(a),0)
    U=cam@R(0,0,(1-p)*.52)
    pos=origin+U@(direction*radius+V(0,0,-1.75*(1.-p)))
    alpha(pos,U@R(.2*t+.4*j,.7*t,j),n*12+4*j,burst(dt),.244*(1-.98*S((dt-2.36)/1.58)))
 elif t<59.55:
  mode=3
  # Follow a single seed. Its centre advances along a winding path in short steps.
  scale=.187+.034*cos((t-43)*.53)
  cam=R(.59*sin(.48*t),t*.39+.31*zt,-.37+.27*sin(zt*.84))
  count=min(16,max(3,beat-29))
  f=step(t,beat+1) if count<16 else 0.
  center=sites[:count].mean(axis=0)*(1-f)+sites[:min(16,count+1)].mean(axis=0)*f
  origin=V(1.29*sin(zt*1.33),.58*cos(zt*1.76),.43*cos(zt*.8))
  for j in range(16):
   n=29+j
   if j>=3 and t<hits[n]-1.76:continue
   dt=t-hits[n] if j>=3 else 10.
   pos=sites[j]-center
   q=0. if j<3 else (1.-step(t,n,.59))*5.8+max(0.,n-zt-1)*3.8
   direction=pos/max(.001,np.linalg.norm(pos))
   pos=origin+cam@(pos+q*direction)
   alpha(pos,cam@R(.6*j,.45*j,.2*j),13*j,burst(dt)+.23*burst(age))
   flash(pos,dt,1.11)
  if t>57.48:
   scale*=1+.84*S((t-57.48)/2.1)
   # move the assembly into the optical axis as the camera dives
   shift=origin*S((t-57.48)/1.25)
   for j,a in enumerate(out):out[j]=(*(a[:3]-shift),*(a[3:6]-shift),*a[6:])
   events=[(*(a[:3]-shift),*a[3:]) for a in events]
 else:
  mode,scale=molecules(t,zt,ball,together,flash,burst)
 return np.array(out,'f4'),scale,mode,events,(bass,mid,air,zt)

def molecules(t,zt,ball,bond,flash,burst):
 # Atom symbols are rendered as single emissive bodies. No shell or orbit geometry.
 styles={'H':(.255,1.),'C':(.46,.29),'O':(.48,0.),'N':(.41,.62)}
 angle=104.5*pi/360
 unit={'CO':[('C',V(0,0,0)),('O',V(1.85,0,0))],
 'HH':[('H',V(0,0,0)),('H',V(1.18,0,0))],
 'water':[('O',V(0,0,0))]+[('H',1.65*V(side*sin(angle),cos(angle),0)) for side in (-1,1)],
 'dioxide':[('C',V(0,0,0)),('O',V(-1.8,0,0)),('O',V(1.8,0,0))],
 'ammonia':[('N',V(0,0,0))]+[('H',1.72*V(.94*cos(2*pi*j/3),-.34,.94*sin(2*pi*j/3))) for j in range(3)],
 'methane':[('C',V(0,0,0))]+[('H',x*5.65) for x in tetra]}
 def form(which,n,P,U,idx,sz=1):
  atoms=unit[which]
  local=[]
  for j,(name,xyz) in enumerate(atoms):
   r,k=styles[name]
   d=t-hits[n+j-1] if j else 9.
   slide=step(t,n+j-1,.55) if j else 1
   if j and d<= -1.48:continue
   offset=xyz*(1+(1-slide)*2.9+max(0.,-d-.55)*2.6)
   if which in ('HH','CO') and j:
    offset=xyz+V(0,1 if which=='HH' else -1,-.24)*(4.6*(1-slide)+max(0.,-d-.55)*4.5)
   pos=ball(P+U@offset*sz,r*sz*(S((d+1.48)/.31) if j else 1.),k,idx+j,burst(d)*.73,.016*sz)
   if j:
    if d>=0:flash((local[0]+pos)*.5,d,.68*sz)
    if slide>.7:
     bond(local[0],pos,.215*sz*S((slide-.70)/.30),burst(d)+.17,idx+j)
   local.append(pos)
 if t<66.24:
  # Two distinct streams through the cooling atmosphere.
  scale=.166+.034*cos((t-60)*.86)
  U=R(.18,-.38*sin(t*.54),.22)
  for n in range(44,51):
   if abs(zt-n)>2.8:continue
   for j in range(2):
    pos=U@V((zt-n)*4.-.67,1.18-2.46*j,.56*sin(n))
    form(('HH','CO')[j],n,pos,U@R(0,.44*sin(t+n),.34*cos(.9*t+n)),11*n+4*j)
  return 4,scale
 if t<77.02:
  # Keep feeding water into the close pass.
  held=zt
  scale=.161+.071*S((t-71.6)/3.7)
  U=R(-.2,.33,-.29+.1*cos(t))
  for n in (49,51,53,55,57):
   if abs(held-n)>3.5:continue
   x=(held-n-.5)*3.94+.47*sin(t-72)*S((t-72)/1.4)
   pos=U@V(x,-.37,.41*sin(n))
   form('water',n,pos,U@R(.37*sin(t),.47*cos(.85*t)+.86*S((t-74)/2.8),.39*sin(t*.9+n)),5*n,1.13)
  return 5,scale
 if t<82.25:
  for n in (56,58,60,62):
   if abs(zt-n)>4.4:continue
   P=V(.75*sin(zt*1.4),.78*(zt-n-.6),3.55*(zt-n-1.25))
   P[1]+=4.3*max(0.,zt-n-1.55)
   if P[2]>6.:continue
   form('dioxide',n,P,R(.38,.41*sin(t),.8*(zt-n)+.14*t),3*n)
  return 6,.177
 # The third dimension opens out from a pyramid into a tetrahedron.
 if t<86.24:
  form('ammonia',62,V(.94*sin(zt*1.72),.16,0),R(.48*cos(t),.68*t+.51*zt,.14),40,1.26)
  return 7,.205
 form('methane',65,V(.88*cos(zt*1.75),.28*sin(t),0),R(.28*sin(t*1.64),.32*cos(zt*1.72),.53*t),90,1.19)
 form('HH',69,V(-2.85,-1.7,-3),R(.25,.5,.2),110,1.1) if t>86.23 else None
 return 8,.188
