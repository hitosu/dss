from math import sin,cos,pi,exp,sqrt
import numpy as np
from bisect import bisect_right
cuts=[22,30.98,40.76,47.72,58.38,74.3,84.68,96.92,109.3,123.02,133.18,139.00,166.10,177.46,191.1,204.25,217.34,220.0]
bounds=np.rint(np.array(cuts)*24).astype(int)
tau=2*pi
A=np.array
def S(v):
 v=max(0,min(1,v));return v*v*(3-2*v)
def mix(a,b,u):return a*(1-u)+b*u
def unit(a):return a/max(.0001,np.linalg.norm(a))
def frame(a,b):
 f=unit(b-a);x=unit(np.cross(f,[0.,1.,0.]));return np.stack([x,np.cross(x,f),f])
from functools import lru_cache
from pathlib import Path
@lru_cache(None)
def scatter(j):
 # Fixed alluvial deposits. Decal gravel carries on beyond the last 3D stone.
 rnd=np.random.default_rng(2718)
 out=[]
 for patch in range(172):
  cx,cz=rnd.uniform(-28,28),rnd.uniform(-44,13)
  for k in range(8):
   x,z=cx+rnd.normal(0,1.83),cz+rnd.normal(0,.74)
   if j==2 and beach25(x,z)<.04:continue
   if j in (9,10) and (x-(1.4 if j==9 else 0))**2+(z-(1.9 if j==9 else 0))**2<10:continue
   r=rnd.uniform(.18,.62)**2*(.48+.69*S((abs(x)+abs(z)-3)/14))
   if abs(z)<3.1 or -19<z<3 and abs(x)<13:r*=.35
   if r<.025:continue
   out.append((x,(beach25(x,z) if j==2 else 0.)-.053*r,z,4,r,r*rnd.uniform(.31,.82),r*.79,0,4,k%2,0,0,rnd.uniform(-.21,.23),k,0,rnd.uniform(0,77)))
 if 8<=j<=14:
  # Break up both the lanes and the distance with clustered scree.
  for k in range(395):
   cx,cz=rnd.uniform(-21,21),rnd.uniform(-34,12)
   if k<185:cx,cz=rnd.uniform(-9,9),rnd.uniform(-9,8)
   R=rnd.uniform(.044,.245)
   for l in range(9):
    x,z=cx+rnd.normal()*.51,cz+rnd.normal()*.29
    r=R*(1 if not l else rnd.uniform(.13,.52))
    if j in (9,10) and (x-(1.4 if j==9 else 0))**2+(z-(1.9 if j==9 else 0))**2<6.:continue
    if abs(z)<2.65 and abs(x)<4.1:r*=.37
    if r>.019:out.append((x,-.09*r,z,4,r,r*rnd.uniform(.36,.87),r*.68,0,4,k%2,0,0,rnd.uniform(-.3,.3),l,0,k*.71))
 return out
def stepDust22(j,age,l):
 # Integral of drag from rest. Heavy grains stay near the print,
 # the finer part of the spray catches the valley wind.
 tauDrag=.39-.055*l
 distance=(.46+.135*l)*(age-tauDrag*(1.-exp(-age/tauDrag)))
 return 2.72*distance,(.51 if j>=9 else .30)*distance

def beach25(x,z):
 inlet=.81*sin(1.19*(z-3.59))+.32*sin(.64*z-.68)+.12*sin(2.47*z+.53)+.058*cos(4.11*z)
 return .185*(x-inlet*(1-S((abs(x)-1.5)/3.5))*(1-S((abs(z)-9)/8)))

def surf25(x,z,t):
 # Same height as surf25.inc for toe crossings and ballistic drop origins.
 distance=sqrt(x*x+z*z)
 d=beach25(x,z)/.185
 x-=.76*d*(1-S((abs(d)-.55)/2.1))
 wave=(3.38*x-3.03*(t-40.75)+.19*z+.48*sin(1.28*z+.25*x)+.69*sin(.67*z-.38*x+.35*t)
       +.19*sin(2.54*z-.53*t)+.68*exp(-sqrt((x+.12)**2+.014)*1.8))
 amp=.024+.016*exp(-abs(d+.48)*1.37)+.008*sin(1.81*z-.92*t)+.007*cos(1.16*x+.76*z-.81*t)
 shallow=1-S((abs(d)-.43)/1.05)
 wave+=.39*shallow*(1-cos(wave))
 amp+=shallow*(.011+.005*cos(.94*t-.62*z))
 return (amp*(cos(wave)+(.22-.13*shallow)*cos(2*wave))+(.014-.007*shallow)*sin(4.67*x-.82*z-3.78*t+.29*sin(1.9*z))
         +.006*sin(6.3*x+2.4*z-4.15*t))*(1-S((distance-9)/14))

def sandHeight(x,z):
 q=x-1.4;v=z-1.9
 fade=1-S((sqrt(q*q+v*v)-2.4)/1.6)
 if fade<=0:return 0.
 u=v+.173*sin(1.84*q+.45*v)+.044*sin(4.2*q-.5*v)
 pile=.116*exp(-((v-.22-.085*sin(q*5))*4.3)**2-(q*.8)**2)+.119*exp(-((q-.88)*2.9)**2-(v*3.)**2)
 return fade*(.08+.032*sin(q*3+v)+pile+.028*sin(13*u)+.014*sin(26*u+.52)+.006*sin(58*u+q*3))
fill17=(111.808,112.083,112.356,112.497,112.772)
# Transcribed upper melody. MIDI controls position, not loudness.
synth17=((119.48,60),(119.76,65),(119.92,72),(120.025,67),(120.303,71),(120.438,72),(120.576,67),(120.712,63),(120.844,60),(120.985,58),(121.123,60),(121.252,65),(121.393,63),(121.534,65),(121.666,68),(121.804,74),(121.931,77),(122.073,79),(122.209,80),(122.354,77),(122.483,72),(122.612,70),(122.758,72),(122.944,79))
@lru_cache(None)
def beats19():
 from pathlib import Path
 v=np.loadtxt(Path(__file__).with_name('voices.tsv'))
 return v[(v[:,0]>=8.24)&(v[:,0]<31.)]
def drum19(t):
 v=beats19()
 dt=t-v[:,0]
 weight=v[:,3]*np.exp(-np.maximum(0,dt)*8.7)*(dt>=-.0001)
 return float(min(.89,weight.max()**1.45*1.42))
def sky20(t):
 elapsed=min(38.5,max(0.,t-139.))
 tail=max(0.,elapsed-35.696)
 a=min(.38+2*pi*(elapsed-tail*tail/5.608)/6.58,.38+11.2*pi)
 orbit=elapsed*27.325/38.5
 d=orbit*(1.-orbit/54.65)
 large=A([.47-.19*d,.36+.13*sin(d*.94),-1.])
 small=A([.141-.122*d,.245+.18*sin(.57*d),-1.])
 star=unit(A([-cos(a),.84*sin(a),.57+.18*cos(a)]))
 twilight=S((.29-star[1])/.31)
 night=.065+.92*S((.32-sin(a))/.69)
 return large,small,star,twilight,night

@lru_cache(None)
def exchanges20():
 # Retain individual repeated attacks. The first answers come from silicon.
 cues=np.loadtxt(Path(__file__).with_name("voices.tsv"))
 return [(float(at),int(lane),float(amp)) for at,key,lane,amp in cues if 100.02<=at<108.5]

from functools import lru_cache
@lru_cache(maxsize=1)
def riseCurve():
 from pathlib import Path
 return np.loadtxt(Path(__file__).with_name('MelodyRise.tsv')).T
# A Choral is a community from birth. Silicon participants join the existing exchange.
def network20(sec):
 # Continuous phase. Integral of a smooth acceleration to 2.6x.
 u=max(0.,sec-100.025)
 h=min(u/1.65,1.)
 return sec+1.60*(1.65*(h**3-.5*h**4)+max(0.,u-1.65))

bassGain26={1:.53,6:.68}
@lru_cache(maxsize=1)
def accompaniment24():
 from pathlib import Path
 with np.load(Path(__file__).with_name("Ensemble24.npz")) as data:
  # Both bass fans play in depth. Apply the trim before drawing the
  # horns, local lights and beams so their timing and spill stay linked.
  parts=data["parts"]
  for kind,gain in bassGain26.items():parts[:,kind-1]*=gain
  return parts

# World positions persist into the crane shot. Doors remain closed until cue 14.
stage32=((-4.,1.),(2.6,-10.8),(8.,-6.),(-9.,-9.),(2.9,-2.4),(6.,-16.),(-5.,-18.))
entry32=((0,0,0,0),(7.4,-19.,178.3,188.6),(12.,-12.,178.,188.1),
         (-16.,-12.,177.9,187.7),(9.,-2.4,179.,189.1),(12.2,-22.,179.6,189.3),(-14.5,-22.,178.15,188.8))
def walk32(k,t):
 x,z=stage32[k]
 a,b,start,stop=entry32[k]
 u=S((t-start)/(stop-start))
 return mix(a,x,u),mix(b,z,u)

def scene(i,notes,exterior=False,mantle=False):
 t=i/24;j=bisect_right(bounds,i)-1
 u=(i-bounds[j])/(bounds[j+1]-bounds[j])
 if exterior:j,u=8,0.
 if mantle:j=1
 p=.68*u+.32*S(u);dt=t-cuts[j]
 items=[[],[],[]];rays=[];feet=[]
 def ob(loc,d,m=0,col=0,pow=0,k=0,rx=0,ry=0,b=0,seed=0,lod=1):
  items[lod].append((*loc,k,*d,b,m,col,pow,0,rx,ry,0,seed))
 def ball(loc,r,m=3,col=0,w=0,seed=0,lod=0,k=0):
  ob(loc,(r,r,r),m,col,w,k,seed=seed,lod=max(lod,int(m!=4 and r>.055)))
 def cable(a,b,r,s,m=1,col=0,w=0,bend=(0,0,0),seed=0,lod=0):
  items[lod].append((*a,1,*b,r,m,col,w,s,*bend,seed))
 def note(k):return float(notes[int(k)%12])
 def ring(loc,r,width,m,col,w,seed=0):
  ob(loc,(r,width,r*.88),m,col,w,2,b=width/r,seed=seed,lod=2)
 def giant(x,y,z,s,tech,kind=0,open=0,move=0,swim=False,bow=0):
  C=cos;D=sin
  arriving=j==13 and kind>0
  rate=3.38 if arriving else 3. if j==2 else 1.45
  # Match the resting pose and phase at the cut.
  phase=t*rate+kind*1.47-(rate-1.45)*cuts[14] if arriving else t*rate+kind*1.47
  altitude=2.39+.066*sin(phase*2)-.52*bow
  if move:
   load=((phase/tau-.42)%.5)*tau/rate
   altitude-=(move if arriving else 1.)*.112*(1-exp(-load*22))*exp(-load*4.8)
  def pt(X,Y,Z):return (x+s*X,y+s*(altitude+Y),z+s*Z)
  part=np.zeros_like(notes) if arriving else accompaniment24()[i,kind-1] if j==14 and kind else notes
  def note(k):return float(part[int(k)%12])
  hue=[.06,.99,1.25,.49][kind%4]
  H=[1.,.72,1.29,.9][kind%4]
  pitch=.0
  wake=0.
  if j==11:
   delay=[139.2,144.15,150.175,152.35,154.54,156.74,158.93,161.12][kind]
   wake=S((t-delay)/.58)*(.46+.81*exp(-max(0,t-delay)*.61)+.36*note(2*kind))
  phrase=np.zeros(12)
  if j==8:
   for when,key in synth17:
    if 0<=t-when<.53:
     pos=1+round((key-58)*4/22)
     phrase[pos]+=exp(-(t-when)*10.)
     phrase[(pos+6)%12]+=.45*exp(-(t-when)*10.)
  hot=wake+.2+.52*(max(part) if j==14 and kind else 0. if arriving else notes[12])+open*1.22
  lod=2 if s>.68 else 1
  ob(pt(0,0,0),(2.02*s,1.33*H*s,1.78*s),0,hue,hot*.43,3,pitch,seed=kind,lod=lod)
  ob(pt(0,-.038,0),(1.96*s,.56*s,1.73*s),1,hue,hot,b=-36,seed=kind,lod=2)
  ob(pt(0,-.32,0),(1.3*s,.49*s,1.15*s),6,hue,.21+.27*open,k=6,b=-36,seed=kind,lod=2)
  for off,R,w,m in [(-.15,1.93,.07,1),(-.21,1.86,.046,2),(.024,2.018,.046,2),(.098,2.039,.027,3),(.18,1.994,.038,1)]:
   ring(pt(0,off,0),s*R,s*w,m,hue,hot*.62 if m==3 else tech*.4)
  if j>=8:
   # The first silicon voice recurs as a shared transducer, still surrounded by living skin.
   link=1.
   if link>0:
    ob(pt(0,.32,1.71),(.176*s*link,.168*s*link,.143*s*link),12,.56,.68+.55*note(5),7,seed=4,lod=1)
    ball(pt(0,.32,1.71+.155*link),.063*s*link,3,.63,.61+1.75*note(5),3,2 if j==8 else 1)
   for rib in range(12):
    lag=min((rib-3)%12,(3-rib)%12)
    for row in range(3):
     stage17=int(lag<=1) if row==0 else 2+int(lag>=2) if row==1 else 4
     launch=fill17[stage17]
     join=S((t-launch+.017)/.112)
     if join<=.001:continue
     for sign in (-1,1):
      theta=tau*rib/12+sign*.13
      low=.135+.23*row
      high=low+.211*join
      energ=.19+.27*note(rib)+3.61*exp(-max(0.,t-launch)*12.)+3.16*phrase[rib]
      spread=(.104+.006*row)*join
      lift=join*(.68+.52*row+.78*open+1.09*exp(-max(0.,t-launch-.06)*6.))
      items[0].append((*pt(0,0,0),8,2.02*s,1.33*H*s,1.78*s,high,11,hue,energ,spread,theta,low,lift,rib+row*.41))
  if j==4 and kind==0:
   port=pt(0,.29,1.785)
   ob(port,(.23*s,.23*s,.105*s),1,hue,.32,lod=2)
   ob(pt(0,.29,1.86),(.19*s,.027*s,.19*s),2,hue,.7,2,pi/2,b=.14,lod=2)
   ball(pt(0,.29,1.84),.169*s,3,hue,.53+.68*note(3),3,2)
  for k in range(24):
   a=tau*k/24
   b=note(k//2 if j>=12 else k+kind*3)
   if j==8:
    if 119.4<t<123.:b=.11*b+2.31*phrase[k//2]
    for n,beat in enumerate(fill17):
     if t>=beat and (k//2+n)%3==0:b+=2.24*exp(-13*(t-beat))
   if j==11:
    b=b*(.21+.68*wake)+wake*(.21+1.23*exp(-3*(t-delay-.049*k)**2))
   for band in range(1+int(tech>.001)):
    R=1.96-.59*band
    Y=-.077 if not band else -.41
    f=pt(C(a)*R,Y,D(a)*R*.88)
    ball(f,s*(.046+.029*(k%3==0))*(tech if band else 1.),3,hue,.32+2.3*b+open*.77,k)
   if swim and k%4 in (2,3):
    # Paired cilia each stay in a radial corridor midway between adjacent paddles.
    mid=.27+(k//4+.5)*tau/6
    angle=mid+(.043 if k%4==2 else -.043)
    X,Z=C(angle),D(angle)
    reach=2.05+.23*sin(phase+angle)
    tail=pt(X*reach,-1.42-.36*cos(phase+angle),Z*reach)
    cable(pt(X*1.69,-.13,Z*1.69),tail,.032*s,.002,3,.76,.28+note(k),(.26*s*X,-.08*s,.26*s*Z),200+k,1)
   if k%2==0:
    # sensory ribs grow along the curved surface
    for h in range(1,6):
     l=.12+h*.15
     R=1.961*(1.-l*l)**.58
     f=pt(C(a)*R,l*1.33*H,D(a)*R*.88)
     ball(f,s*(.064+.047*tech),1,hue,.06,k,1)
     eyeR=R+.064+.047*tech
     ball(pt(C(a)*eyeR,l*1.33*H+.075,D(a)*eyeR*.88),s*(.029+.045*tech),3,hue,.28+(.7+tech*2.91)*b,k,1)
     if h>1:
      cable(prev,f,.021*s,.016*s,2,hue,.36,(.029*C(a)*s,.009,.029*D(a)*s))
     prev=f
    if tech>.001:
     crown=S((t-112.755-.047*min((k-6)%24,(6-k)%24))/1.51)
     if crown<.002:continue
     rad=.96;root=pt(rad*C(a),.99*H,rad*D(a)*.88)
     size=s*tech*crown*(.73+.23*C(a*3))
     tilt=.46+.85*(1.-open)-.59*sin(pi*S((t-112.77)/5.32))
     ob(root,(.186*s*crown,.139*s*crown,.18*s*crown),12,hue,.42+open*b,7,ry=a,seed=k)
     ob(root,(size*.31,size*(.77+1.89*open),size*.29),7,hue,.15+open*(.49+5.64*b)+2.26*phrase[k//2],5,tilt, a-pi/2,b=-.7,seed=k,lod=2 if j in (8,12,13) else 1)
     L=size*(.77+1.89*open)
     reach=L*D(tilt)-.7*size*.29*C(tilt)
     tip=(root[0]+C(a)*reach,root[1]+L*C(tilt)+.7*size*.29*D(tilt),root[2]+D(a)*reach)
     impact=exp(-max(0.,t-177.56)*4.6) if t>=177.56 else 0.
     ball(tip,size*.052,3,hue,.45+open*(.95+4*b)+3.3*impact)
     if open>.03 and t>=177.56:
      end=(tip[0]+C(a)*open*2.3,tip[1]+open*(8.+1.21*C(a*4)),tip[2]+D(a)*open*2.3)
      if j in (12,13,14):
       travel=min(1.,(t-177.56)*6.8+.16)
       vector=[(end[l]-tip[l])*travel for l in range(3)]
       if j==14:
        # Opening out from the tip preserves the geometric attachment.
        bass=kind in bassGain26
        fan=(1.12+1.05*max(part)/bassGain26[kind]) if bass else 1.21+.49*b
        vector[0]*=fan
        vector[2]*=fan
        vector[1]*=1.58+.28*b
       rays.append((*tip,open+impact*.54,*vector,0,hue,b+impact*.79,kind,a))
      else:cable(tip,end,.014*s*open,.001,3,hue,open*(.26+5.*b),(.87*D(a),.37,C(a)*.5),k,1)
  for k in range(6):
   a=tau*k/6+.27
   X=C(a);Z=D(a)
   f=(phase/tau+.5*(k%2))%1.
   swing=min(1.,f/.42)
   lift=6.75*swing*swing*(1.-swing)
   period=tau/rate
   drift=(f-.42)%1
   age=period*drift
   def ground(px,pz):
    return sandHeight(px,pz) if j==9 else beach25(px,pz) if j==2 else 0.

   # Horizontal support velocity cancels body travel during stance
   stride=move*(S(f/.42)-f-.29)
   if j==9:
    def at(t0):
     h=(t0-bounds[9]/24)*24/(bounds[10]-bounds[9])
     return -2.5+1.5*(.68*h+.32*S(h))
    front=t+(.42-f)*period
    stride=(mix(at(front-period),at(front),S(swing))-x)/s+.29*move
   dx,dz=stride*s,0.
   ankle=pt(1.87*X+stride,-altitude+.22+.48*lift*move,1.8*Z)
   if arriving:
    # Sample body position halfway through each planted interval. Only
    # interpolate while the three toes are clear of the sand.
    landing=t+(.42-f)*period
    last=walk32(kind,landing-.71*period)
    nxt=walk32(kind,landing+.29*period)
    dx=mix(last[0],nxt[0],S(swing))-x
    dz=mix(last[1],nxt[1],S(swing))-z
    travel=min(1.,sqrt((nxt[0]-last[0])**2+(nxt[1]-last[1])**2)/(.73*s))
    ankle=pt(1.87*X+dx/s,-altitude+.22+.43*lift*travel,1.8*Z+dz/s)
   if swim:
    # Fused flexible paddle before the cut to land.
    socket=pt(1.29*X,-.32,1.15*Z)
    ob(socket,(s,s,s),15,.77,.34+note(k),10,phase+a,a,seed=k,lod=2 if s>.6 else 1)
    continue
   # Fixed fulcrum below the curved plate. A constant-length thigh
   # folds outwards in the swing phase, tracking lateral foot travel.
   hip=pt(1.465*X,-.646,1.315*Z)
   flex=lift*(travel if arriving else move)
   angle=.871-.572*flex/(.66+.4*flex)
   yaw=.55*np.tanh((dz*X-dx*Z)/s)
   reach=.585*s*C(angle)
   knee=(hip[0]+reach*C(a+yaw),hip[1]-.585*s*D(angle),hip[2]+reach*D(a+yaw))
   if j==9:
    ax,_,az=ankle
    under=max(ground(ax+.42*s*C(a+h),az+.39*s*D(a+h)) for h in [-.69,0,.69])
    ankle=(ax,max(ground(ax,az),under)+s*(.22+.39*lift),az)
   if j==2:
    ankle=(ankle[0],ground(ankle[0],ankle[2])+s*(.22+.41*lift),ankle[2])
    # The previous impact stays in place while the foot lifts.
    elapsed=age-period*(drift>.91)
    plantX=ankle[0]+move*(1-S(swing)-(drift>.58 and drift<=.91))
    waterDepth=surf25(plantX,ankle[2],t-elapsed)-ground(plantX,ankle[2])
    wetTime=elapsed+min(.148,max(0.,waterDepth)*.40)
    feet.append((plantX,ankle[1],ankle[2],wetTime/period if wetTime>=0 and waterDepth>.012 else 1.))
    # Outstroke. Solve each toe's upward crossing, then detach the falling water.
    if f<.422:
     for toe in (-.69,0.,.69):
      px=ankle[0]+.42*C(a+toe);pz=ankle[2]+.39*D(a+toe)
      def toeAt(h):
       xx=px+move*(S(h)-S(swing))
       return xx,ground(xx,pz)+.022+.41*6.75*h*h*(1.-h)
      def clearWater25(h):
       xx,yy=toeAt(h)
       return yy-surf25(xx,pz,t+(h-swing)*.42*period)
      if clearWater25(0)>=0 or clearWater25(.66)<=0:continue
      lo,hi=0.,.66
      for _ in range(10):
       mid=(lo+hi)*.5
       if clearWater25(mid)>0:hi=mid
       else:lo=mid
      sec=(swing-hi)*.42*period
      if not 0.<sec<.52:continue
      base=toeAt(hi)[0]
      if sec<.36:
       w=sec/.36
       ob((base,0,pz),(.088+.42*w,.161*sin(pi*w**.68),.1),13,hue,w,9,b=.06,seed=k+toe,lod=1)
      for l in range(44):
       lag=.119*(l%11)/10.
       d=sec-lag
       if d<=0:continue
       xx,yy=toeAt(hi+lag/(.42*period))
       yy+=d*(.8+.97*C(l*13.1)-4.6*d)
       if yy<-.09:continue
       rad=.006+.003*D(l*1.23)
       ob((xx+d*(.74+.61*C(l*7.5)),yy,pz+d*.84*D(l*2.2)),(rad,rad*(1.+1.5*abs(1.-9.*d)),rad),13,hue,d,seed=l,lod=0)
      if sec<.148:
       xx,yy=toeAt(swing)
       w=.018*(1.-sec/.148)
       cable(A([base+sec*.34,surf25(base+sec*.34,pz,t),pz]),A([xx,yy,pz]),w,w*.66,13,hue,sec,(.014,-.02,.023*toe),k,1)
   if j in (2,3,4,9) and move and (drift<.58 or (j==2 and drift>.91)):
    ax,_,az=ankle
    if j==2:ax=plantX
    wet=j==2 and waterDepth>.012
    impact=wetTime if wet else age
    if impact<=0:impact=2.
    if j==2 and (wet or ground(ax,az)>.009):
     floor=0. if wet else ground(ax,az)
     w=impact/(.81 if wet else .56)
     if w<1.:
      crest=(.065+.235*(1-w) if wet else .097)*sin(pi*w**.56)**1.3
      radius=s*(.23+(.98 if wet else .32)*w**.7)
      if crest>.001:
       ob((ax,floor,az),(radius,s*crest,radius),13 if wet else 14,hue,w,9,b=.13*s,seed=k,lod=2)
     # Water beads and torn pieces of the crown follow gravity in world space.
     if wet and impact<.68:
      launchY=surf25(ax,az,t-impact)
      for l in range(317):
       phi=tau*l/317+2*k+.14*sin(61.49*l+k)
       vy=1.32+1.49*(.5+.5*C(l*71+k))
       h=impact*(vy*(.93+.24*sin(13*l+k))-4.5*impact)
       d=.19+impact*(.76+.96*(.5+.5*D(l*19)))
       if h>.004:
        size=.002+.0048*(1+C(l*17.1))
        ob((ax+d*C(phi),launchY+h,az+d*D(phi)),(size,size*(1.+.55*abs(vy-9*impact)),size),13,hue,.21,seed=l,lod=0)
   ball(hip,s*.29,1,hue,.32)
   cable(hip,knee,s*.272,s*.232,0,hue,.12,(.055*X*s,-.104*s,.055*s*Z),k,1)
   cable(knee,ankle,s*.21,s*.082,1,hue,.24,(-.11*X*s,0,-.08*Z*s),k,1)
   ball(knee,.25*s,1,hue,.34,k,1)
   for side in [-1,1]:
    cable(hip,knee,.049*s,.036*s,2,hue,.16,(s*(.17*X+side*.13*Z),-s*.079,s*(.17*Z-side*.13*X)),k,1)
   ball((knee[0]+X*.21*s,knee[1],knee[2]+Z*.21*s),.099*s,3,hue,.3+note(k)*2,k,1)
   for h in [-1,1]:
    cable(knee,ankle,.032*s,.018*s,2 if h>0 else 3,hue,.21+note(k+2),(.23*h*s*Z,0,-.23*h*s*X),-tau*(k+1),1)
   if (j in (3,4,9,10) and move>0) or (arriving and travel>.14):
    drift=(f-.42)%1
    if drift<.54:
     # The first half second belongs to the foot. Compress the bed at
     # three toes and eject short, fast fans to the sides of each toe.
     if age<.63:
      strideID=int((phase/tau+.5*(k%2))-.42)
      for l in range(6):
       toe=a+(-.69,0.,.69)[l//2]
       phi=toe+(-1 if l%2 else 1)*(.78+.33*cos(k*5+l))
       speed=1.12+.28*sin(k+l*7+kind)
       outward=.046+speed*.285*(1.-exp(-age/.175))
       dx,dz=stepDust22(j,age,l%5)
       px=ankle[0]+s*(.355*C(toe)+outward*C(phi))+.56*dx
       pz=ankle[2]+s*(.33*D(toe)+outward*D(phi))+.56*dz
       burst=(.57+.43*S(age/.034))*(1.-S((age-.125)/.505))
       width=s*(.26+.68*(1.-exp(-age/.128)))*(.93+.17*cos(l*3.7+k))
       height=s*(.13+.69*(1.-exp(-age/.067)))*(.88+.18*sin(l*2.27+k))*(1.-.55*S((age-.18)/.45))
       bank=(0,2,1,0,2,0)[l]
       atlas=4*bank+(strideID+l+k+kind)%4
       # Negative codes below -1 distinguish single launches from gusts.
       feet.append((px,ground(px,pz),pz,(travel*.81 if arriving else 1.25)*burst,width,height,atlas,-2.-l-age))
     ft=drift/.54
     spread=s*(.31+.81*sqrt(ft))*(1.32 if j==9 else 1.)
     baseX=ankle[0]
     for l in range(5):
      ang=tau*l/5+k
      size=spread*(1.17+.36*cos(l+k*9))
      px,pz=baseX+spread*.53*cos(ang),ankle[2]+spread*.47*sin(ang)
      dx,dz=stepDust22(j,age,l)
      px+=dx
      pz+=dz
      pos=(px,ground(px,pz)-.023*size,pz)
      if j==9:
       alpha=1.29*S(ft/.075)*(1.-S(ft**2.7))
       width,height=1.4+.72*ft,1.17-.49*ft
      else:
       alpha=(.94 if j==10 else 1.36)*S(ft/.075)*(1.-S(ft**1.42))
       width,height=1.4+.81*ft,.87-.35*ft
      # Keep the print dense, let thin streaks follow the wind.
      strideID=int((phase/tau+.5*(k%2))-.42)
      variant=(strideID*3+kind*7+k*5+l)%4
      bank=(0,2,0,2,1)[l]
      feet.append((*pos,alpha*(travel*.62 if arriving else 1.),size*width,size*height,4*bank+variant,cos(ang)))
   ball(ankle,s*.127,1,hue,.18)
   for h in [-.69,0,.69]:
    tip=(ankle[0]+s*.42*C(a+h),ankle[1]-.198*s,ankle[2]+s*.39*D(a+h))
    if j==2:
     tip=(tip[0],ground(tip[0],tip[2])+s*(.022+.41*lift),tip[2])
    if j==9:
     tip=(tip[0],ground(tip[0],tip[2])+s*(.028+.39*lift),tip[2])
    bendY=-.042*s
    if j in (2,9):
     bendY=-.016*s
     for v in (.25,.5,.67,.8,.9,.95):
      mx,my,mz=(mix(ankle[l],tip[l],v) for l in range(3))
      clear=(.089-.066*v)*s*(4*v*(1-v))**.115
      bendY=max(bendY,(ground(mx,mz)+clear-my)/(4*v*(1-v)))
    cable(ankle,tip,.089*s,.023*s,1,hue,.12,(0,bendY,0))
  for k in range(14):
   a=k*tau/14
   X,Z=.6*C(a),.6*D(a)
   d=1+.07*sin(5*X+t+kind)*cos(7*Z+1.6+t*.84)
   root=pt(1.3*d*X,-.32-.392*d,1.15*d*Z)
   ob(root,(.105*s,.083*s,.105*s),1,hue,.26,seed=k)
   rim=(root[0],root[1]-.057*s,root[2])
   ob(rim,(.063*s,.013*s,.063*s),3,hue,.36+.56*note(k),2,b=.21,seed=k)
   end=pt(.91*C(a)+.11*sin(phase+k),-1.36-.23*D(a*3+phase*.5),.87*D(a))
   cable(rim,end,.054*s,.004*s,3,hue,.24+.73*note(k),(.092*s*C(phase+k),-.06*s,.09*s*D(phase+k)),200+k,1)
 def landscape():
  rnd=np.random.default_rng(18)
  for k in range(138):
   side=1 if k%2 else -1
   x=rnd.uniform(10,48)*side;z=rnd.uniform(-54,2)
   h=rnd.uniform(.7,7.3)*(1+.39*sin(x))
   if k%3==0:x=rnd.uniform(-38,38);z=rnd.uniform(-56,-30)
   r=rnd.uniform(.74,4.05)
   if j==13 and -26-r<z<1+r and -18-r<x<14+r and not (x<-10 and z>-6):continue
   ob((x,-.38,z),(r,h,r*.79),4,k%2,0,4,rnd.uniform(-.17,.17),k,seed=k*.37,lod=1 if k<86 else 0)
  items[0].extend(scatter(j))
  if j>=8:
   banks=np.random.default_rng(741)
   for h in range(164):
    x,z=banks.uniform(-16.,16.),banks.uniform(-24.,11.)
    r=banks.uniform(.65,3.1)
    if abs(x)<4.2+r and abs(z)<3.4+r*.45:continue
    if j==13 and -26-r<z<2+r and -18-r<x<14+r:continue
    if j in (11,14) and abs(x)<11 and -23<z<3:continue
    if j==10 and abs(x)<3. and z>1:continue
    ob((x,-.028,z),(r,banks.uniform(.095,.27),r*.51),16,0.,0.,11,ry=.41+.22*sin(z),seed=h,lod=1)
  if j in (3,4,8,9,11,12,13,14):
   rng=np.random.default_rng(1701)
   # Low asymmetric dunes outside the walking paths cast real shadows.
   for l in range(126):
    x,z=rng.uniform(-32,32),rng.uniform(-43,9)
    r=rng.uniform(1.32,4.9)
    if abs(x)<3.65+r and z>-4.1-r*.45:continue
    if j==4 and -21<z<4 and abs(x)<14+r:continue
    if j==13 and -26-r<z<2+r and -18-r<x<14+r:continue
    if j in (11,14) and -23<z<5 and abs(x)<12+r:continue
    ob((x,-.025,z),(r,rng.uniform(.12,.72),r*.49),16,0.,0.,11,ry=.32+.32*sin(z*.79),seed=l,lod=1)
 def lensAt(a,b,f=1.18):return A(a,float),A(b,float),f
 def colonyLens():
  reveal=S((t-29.35)/1.65)
  return lensAt((1.6*sin(p*2.8),.28+1.38*p,3.36+2.93*p+.48*reveal),(0,.10-.26*reveal,0),1.22)
 if j==0:
  from shoal import colony
  positions,radii,settled=colony(i)
  cam=colonyLens()
  drum=drum19(t)
  for k,point in enumerate(positions):
   ball(point,radii[k],6,k%2,.49+.39*note(k)+1.01*drum,k,1,6)
   # Only neighbours within reach have luminous contact.
   for gap in (3,5,8,13,21):
    if gap>k:continue
    other=positions[k-gap]
    d0=np.linalg.norm(point-other)
    signal=settled[k]*S((.90-d0)/.35)
    if signal>.002:
     feet.append((*point,k*.173,*other,signal*(.19+.32*note(k)+.74*drum)))
 elif j in (1,2):
  if j==1:
   # Continue the tangential velocity from the colony, following the
   # swimmer from above. No cutaway to the underside or reverse orbit.
   h=S(u)
   tangent=u*(1.-u)**2*.68*(bounds[2]-bounds[1])/(bounds[1]-bounds[0])
   origin=A([1.6*sin(2.8),1.66,6.77])
   drift=A([1.6*2.8*cos(2.8),1.38,2.93])
   rise=S((t-31.)/4.3)
   path=mix(origin,A([-3.35,2.67,7.57]),h)+tangent*drift
   cam=lensAt(path,(0,-.16+.32*rise+.055*h-.12*sin(pi*rise),0),1.22-.09*h)
   if mantle:cam=colonyLens()
   start=-.426-.89*(2.39+.066*sin(2.9*t))
   giant(0,mix(start,-1.7+.24*sin(dt*1.4),rise),0,.89,0,swim=True)
   for k in range(4):
    giant(-7+4.2*k,-2+.8*sin(k+t)-10.*(1.-S((t-31.)/(6.3+.47*k))),-7-k,.47,0,k,swim=True)
  else:
   x=-2.12+.627*dt
   cam=lensAt((-.95+1.86*p,1.17+.48*p,7.96),(.56*x,1.71+.185*x,0),1.09)
   giant(x,.185*x,0,1,0,move=1.314);
   landscape()
 elif j in [5,6,7]:
  # One ganglion. Three independently attending sensory lobes, joined by a fourth.
  start=74.3
  age=t-start
  bond=S((t-83.3)/4.5)
  ai=S((t-96.45)/4.12)
  draw=S((t-74.3)/8.6)
  leave=S((t-101.7)/7.5)
  cam=lensAt((-1.1+1.1*draw+.56*sin(age*.24),.31*cos(age*.29),2.26+1.52*draw+5.35*leave),(-.94*(1.-draw),.02,-.27),1.14)
  homes=[(-1.27,.14,.0),(.06,.715,-.32),(1.21,-.31,.03),(-.35,-.74,-.46)]
  colors=[.02,1.25,.94,.56]
  cells=[A([x+.044*sin(t+k),y+.043*cos(t+k),z+.071*sin(.74*t+k)]) for k,(x,y,z) in enumerate(homes)]
  cells[3]+=A([3.3,-1.74,.33])*(1-ai)+A([-.48,-.18,.44])*sin(pi*ai)
  def flash(sec):return exp(-max(0,t-sec)*2.85-54*min(0,t-sec)**2)
  turns=[75.92,79.21,82.5,85.81,87.45,89.34,90.44,92.36,94.,95.65,98.93,100.59,103.666666,106.666666]
  arrivals=[(90.44,0),(89.34,0),(85.81,1),(92.36,1),(87.45,2),(94.,2),(100.59,3)]
  joint=sum(flash(x) for x in (95.65,103.666666,106.666666))
  # World-space layers extending beyond the camera frustum.
  net={}
  traffic=network20(t)
  strength=float(np.interp(t,*riseCurve(),left=0.,right=0.))
  attention=S((t-100.52)/.43)*(1-S((t-107.96)/.68))
  # B reel: 57s and 60s. Darken the breath before each collective response.
  def chorus(at,finish):
   return (1. if t>=at else 0.)*(1-S((t-finish)/.36))
  swell=chorus(103.666666,105.86)+1.25*chorus(106.666666,107.61)
  hush=S((t-102.93)/.31)*(1-S((t-107.68)/.36))
  # Arrival points on the rising pitched tremolo, then the ensemble accent.
  times=[101.01,101.71,102.26,102.67,102.94,103.666666,103.89,104.31,104.58,104.99,105.26,105.54,105.81,106.07,106.35]
  route=[0,3,2,3,1, 1,3,0,3,2,3,1,3,0,3]
  relay=[(route[i],route[i+1],a,b) for i,(a,b) in enumerate(zip(times,times[1:])) if b-a<.65 or i==0]
  relay.extend((k,3,103.666666,103.89) for k in (0,2))
  relay.extend((3,k,106.666666,106.92) for k in range(3))
  relay.extend((k,3,106.92,107.19) for k in range(3))
  relay.extend((3,k,107.19,107.47) for k in range(3))
  active=[(n,traffic-network20(at),lane,amp) for n,(at,lane,amp) in enumerate(exchanges20()) if at<=t+.0001 and t-at<1.65]
  for layer in range(5):
   for iy in range(-4,5):
    for ix in range(-7,8):
     i=layer*135+(iy+4)*15+ix+7
     step=1.22+.39*layer
     f=A([(ix+.37*sin(i*23.817)+.22*cos(i*1.21))*step,(iy+.35*cos(i*5.73))*step,-1.83-2.93*layer+.71*sin(i*54.7)])
     if layer==0 and abs(f[0])<1.85 and abs(f[1])<1.1:continue
     tint=colors[(i+layer+iy)%3]
     power=.27+.44*note(i)+1.67*flash(106.666666+layer*.31)+.73*flash(103.666666+layer*.25)
     r=.154+.053*cos(i*9)+.021*layer
     machine=(abs(f[0])>3.45 or abs(f[1])>2.0) and (i*47+ix*17+layer*13+iy*iy*7)%17<3
     # Silicon joins existing junctions after the first shared response.
     # Propagate outwards in depth. Keep all living peers and fibres in place.
     if machine:
      delay=.235*layer+.084*(abs(ix)+abs(iy))+.117*(1.+sin(23.1*i))
      join=S((t-100.59-delay)/.88)
      tint=mix(tint,.56,join)
      r*=1.02*join
     wave=(traffic-75.92-layer*.138-(ix+iy)*.19)%1.645
     power+=1.33*exp(-wave*6.4)
     if machine:
      power*=.83
     else:
      # Living peers answer after the neighbouring impulse reaches them.
      r*=1.09
      power+=.23+1.18*exp(-((wave-.79)/.16)**2)
     power*=(1+attention*(.98*strength-.69))*(1-.52*hush+1.27*swell)
     if machine and join<.65:
      # Light the junction first. The new shell encloses it as the pulse fades.
      ball(f,.028+.034*sin(pi*join),3,tint,.14+.27*power+1.45*sin(pi*join),i)
     if not machine or join>.005:
      ob(f,[r]*3,8 if machine else 7,tint,power,7 if machine else 6,seed=i,lod=0)
      look=unit(A([.35*sin(.41*t+i),.32*cos(.28*t+i),1.]))
      ob(f+look*r*1.02,[.39*r]*3,10 if machine else 9,tint,power+.19,seed=i,lod=0)
     for key in [(ix-1,iy,layer),(ix,iy-1,layer),(ix,iy,layer-1)]:
      if key in net:
       target=net[key]
       bend=(.22*sin(i),.21*cos(i),.22)
       feet.append((*f,tint,*target,power,*bend,-1.-i*.83))
       # Signal advances along the actual bend. Neighbours receive in sequence.
       if layer<4 and (i+sum(key))%3==0:
        v=wave/.72
        if 0.<v<1.:
         if i%2:v=1.-v
         point=mix(f,target,v)+4*v*(1-v)*A(bend)
         ob(point,[.036+.018*note(i)]*3,3,tint,2.2*sin(pi*v),seed=i,lod=0)
         for tail in range(1,4):
          w=v+(.026 if i%2 else -.026)*tail
          if 0.<w<1.:
           point=mix(f,target,w)+4*w*(1-w)*A(bend)
           ob(point,[.036-.006*tail]*3,3,tint,1.82*sin(pi*w),seed=i,lod=0)
     net[ix,iy,layer]=f
  for k,center in enumerate(cells):
   organic=k<3
   grow=1 if organic else S((t-94.1)/1.5)
   if grow<.004:continue
   accent=sum(flash(x) for l,x in enumerate(turns) if (l%3==k if organic else l in (10,12)))
   receive=sum(flash(sec) for sec,dst in arrivals if dst==k)
   power=.61+1.37*receive+accent*2.1+.52*note([3,7,11,5][k])+joint*1.45
   power*=(1+attention*(.69*strength-.57))*(1-.46*hush+1.16*swell)
   for src,dst,on,off in relay:
    if k==src:power+=(.42+1.55*strength)*exp(-((t-on)/.087)**2)
    if k==dst:power+=(.86+2.52*strength)*exp(-((t-off)/.093)**2)
   tint=colors[k]
   radius=[.415,.369,.44,.378][k]*grow
   ball(center,radius,7 if organic else 8,tint,power,k,2,6 if organic else 7)
   # The iris turns from external stimuli to the others.
   focus=S((t-83.-k*.49)/1.52)
   phase=age*(.51+.15*k)+k*2.
   gaze=unit(A([mix(.78*sin(phase),-center[0]*.61,focus),mix(.72*cos(phase*.78),-center[1]*.6,focus),1.]))
   X=unit(np.cross([0,1,0],gaze));Y=np.cross(gaze,X)
   iris=center+radius*.91*gaze
   ball(iris,.44*radius,1,tint,power*.27,k,1)
   ob(iris+.265*radius*gaze,[.329*radius]*3,9 if organic else 10,tint,power+.43,0,-np.arcsin(gaze[1]),-np.arctan2(gaze[0],gaze[2]),seed=k,lod=1)
   for l in range(19 if organic else 0):
    ang=tau*l/19
    axis=X*cos(ang)+Y*sin(ang)
    root=center+radius*(.94*axis-.12*gaze)
    tip=iris+radius*(.341*axis+.22*gaze)
    cable(root,tip,(.013+.006*sin(l*3.))*grow,.007*grow,1 if organic else 2,tint,power*.25,radius*(axis*(.187+.05*cos(l*8.))+gaze*.133),l)
    ball(tip,.024*grow,3,tint,power*(.45+.43*sin(l*4+phase)),l)
   if not organic:
    for l in range(2):ob(center,(radius*1.41,.009*grow,radius*1.41),2,tint,.33*power,2,.34+.05*sin(t)+l*.24,t*.32,.018,l)
   for l,key in enumerate([(-2,0),(-1,2),(1,2),(2,0),(1,-2),(-1,-2)] if organic else [(2,-2),(3,-1)]):
    outer=net[(*key,0)]
    bend=(.21*sin(l+k),.16*cos(l+k),.14)
    feet.append((*center,tint,*outer,grow*(.35+power*.48),*bend,l+1.2*k+.5))
    # Send a branch of every response out into the wider tissue.
    launch=[85.81,87.45,89.34,90.44,92.36,94.,95.65,100.59,103.666666,106.666666]
    for n,beat in enumerate(launch):
     if k==3 and n<7:continue
     if n not in (6,7,8,9) and (n+1)%3!=k:continue
     span=.76+.092*l
     progress=(t-beat-.035*l)/span
     if not 0.<progress<1.41:continue
     feet.append((*center,tint,*outer,progress,*bend,100.+l+1.2*k+.5))
     hit=flash(beat+.035*l+span)
     if hit>.02:ball(outer+[0.,0.,.155],.085,3,tint,3.7*hit,k)
    # A ripple from one voice fans out to its neighbours. Pulses stay
    # on the same 3D curve as their fibre, with a local flash at reception.
    for idx,passed,lane,amp in active:
     speaker=3 if idx<3 else (idx+lane)%4
     if k!=speaker and k!=(speaker+1)%4:continue
     if k!=3 and (l+idx+lane)%3==2:continue
     progress=(passed-.10-.032*l)/(.78+.058*l)
     if 0.<progress<1.26:
      feet.append((*center,tint,*outer,progress,*bend,100.+l+1.2*k+.5))
      if .86<progress<1.21:
       ball(outer+[0.,0.,.155],.072,3,tint,amp*3.1*exp(-((progress-1.)/.11)**2),k)
   if organic and focus<1:
    dest=center+gaze*(.71+radius)
    ball(dest,.039*(1-focus),3,tint,2.5*power,k)
  for k,l,when in [(0,1,85.81),(1,2,87.45),(2,0,89.34),(1,0,90.44),(2,1,92.36),(0,2,94.),(0,3,100.59),(1,3,100.59),(2,3,100.59),(3,1,103.58),(3,2,103.58),(3,0,103.58)]:
   if l==3 or k==3:grow=S((ai-.65)/.31)
   else:grow=1
   if grow<.004:continue
   a=cells[k];b=cells[l]
   bend=A([.14*sin(l+2*k),.24*cos(l*3+k),.36 if k<l else -.32])
   feet.append((*a,colors[k],*b,grow*(.31+.69*bond+joint),*bend,1.+k*3.+l))
   # A call goes through silicon to the blue peer, then comes back.
   for src,dst,on,off in relay:
    if (k,l)!=(src,dst) or not on<=t<off+.09:continue
    h=(t-on)/(off-on)
    feet.append((*a,colors[k],*b,h,*bend,201.+k*3.+l))
    for m in range(10):
     v=h-.024*m
     if 0.<v<1.:
      pos=mix(a,b,v)+4*v*(1-v)*bend
      ball(pos,(.049+.052*strength)*(1-.071*m),3,colors[k],(2.1+4.2*strength)*(1-.068*m)*sin(pi*v)**.35,k)
   # The initial silicon reply runs out along all three links.
   # After that, each pitch selects a route, and the next voice replies.
   for idx,passed,lane,amp in active:
    if attention>.65:continue
    sender=3 if idx<3 else (idx+lane)%4
    receiver=(sender+1+idx%3)%4
    if not ((k==sender and (l==receiver or idx in (0,4))) or
            (k==receiver and l==sender and idx%2==0)):continue
    progress=(passed-(.25 if k==receiver else 0.))/.69
    if 0.<progress<1.2:
     feet.append((*a,colors[k],*b,progress,*bend,101.+k*3.+l))
     if .0<progress<1.:
      for trail in range(6):
       v=max(0.,progress-.03*trail)
       pos=mix(a,b,v)+4*v*(1-v)*bend
       ball(pos,.053*(1.-trail*.101),3,colors[k],(2.7+amp*2.3)*(1.-trail*.13),k)
   for sec in (when,95.65 if max(k,l)<3 else 106.87):
    u=(t-sec+.84)/.84
    if 0<u<1:
     for m in range(12):
      v=max(0.,u-.018*m)
      dist=np.linalg.norm(b-a)
      h=mix(.32/dist,1.-.35/dist,v)
      pos=mix(a,b,h)+4*h*(1-h)*bend
      ball(pos,.042*(1-m/14),3,colors[k],(4.1 if m<3 else 2.65)*(1-m/15),k)
 else:
  if j<15:landscape()
  if j==3:
   x=.213*dt-1.1
   cam=lensAt((2.03-5.4*p,.21+1.1*p,3.41+6.2*p),(x+1.19*(1.-p),.52+1.33*p,1.17*(1.-p)),1.13)
   giant(x,0,0,1,0,move=.923)
  if j==4:
   # Start tracking the living eye one musical phrase earlier.
   # Match the old flight exactly on entry into the iris.
   dive=S((t-70.32)/4.)
   aim=S((t-70.)/3.6)
   q=dive+.54*S((t-63.74)/8.2)*(1.-dive)**1.45
   aim+=.52*S((t-63.41)/8.2)*(1.-aim)**1.45
   load=((1.45*t/tau-.42)%.5)*tau/1.45
   port=A([-1+.175*1.12*(dt-6),1.12*(2.68+.066*sin(2.9*t)-.112*(1-exp(-load*22))*exp(-load*4.8)),1.12*1.84])
   cam=lensAt(mix(A([-6+12*p,3.+4.1*p,12.9]),port+A([0,0,.224]),q),mix(A([0,1.52,-3]),port,aim),1.32)
   for k in range(5):
    s=[1.12,.91,1.45,.77,1.1][k]
    giant([-1,-6,5,1,10][k]+.175*s*(dt-6),0,[0,-5,-9,-14,-17][k],s,0,k,move=.758)
  if j==8:
   snap=S((t-111.77)/.97)-S((t-112.8)/1.89)
   pupil=A([0.,2.71+.066*sin(2.9*t),1.865])
   pull=S((t-108.59)/3.02)
   retreat=.091+.165*max(0.,t-107.68)**2
   route=A([-3.3+6.7*p,2.1+1.3*p,4.1+2.5*p-.31*snap+1.1*S((t-112.)/3.4)])
   cam=lensAt(mix(pupil+A([0,0,retreat]),route,pull),mix(pupil,A([0,2.51+.18*snap,.1]),pull**1.7),1.38)
   giant(0,0,0,1,S((t-111.1)/1.28))
  if j==9:
   cam=lensAt((6.-4*p,3.7-2.45*p,8.6-3*p),(0,1.8-p,0),1.02)
   giant(-1.-1.5*(1-p),0,-1.6,1.2,1,move=.42,bow=S(p*2-1))

  if j==10:
   dist=2.61-.84*S(p*1.64)+.24*S((p-.78)/.22)
   cam=lensAt((.51-.88*p,.82-.09*p,dist),(0,.235,0),1.25)
   giant(-.45+.78*p,0,5.4,1.52,1,bow=1)
   for h,(x,z,s) in enumerate([(-4.15,-11,.51),(4.9,-16,.67),(-2.,-18,.53)]):
    giant(x+.175*s*dt,0,z,s,1,1+h,move=.758)
  if j==11:
   a=S(dt/11.175)
   b=(t-150.175)/15.925
   arc=S((t-147.9)/3.55)
   # R21: stay at ground level. Sweep across the foreground as the herd wakes.
   cam=lensAt(mix(A([-6.3+6.5*a,1.12,6.69+.95*S((t-142.)/3.8)]),A([6.2-12*b,1.12,9.-.86*b-.63*sin(pi*b)]),arc),
              mix(A([-1.+3.34*a,2.42+.41*S((t-142.)/3.7),-3.1*a]),A([1.3-3.9*b,2.69,-4.7+3.45*b]),arc),1.16+.08*arc)
   for h,(xx,zz,scale) in enumerate([(-1,0,1.18),(5,-7,.91),(-4,-7,1.09),(0,-12,.98),(8,-14,1.42),(-8,-16,1.36),(-3,-20,1.08),(5,-22,1.17)]):
    giant(xx,0,zz,scale,1,h,bow=(1-S(dt/4.1)) if h==0 else .38*(1-S((t-144.15-max(0,h-1)*2.61)/2.05)))
  if j==12:
   # Crane around the shell, matching the original overhead orbit
   # 2 seconds before the ears start opening at 175 s.
   a=1.5+3*p
   lift=S((t-169.3)/3.7)
   low=A([6.65*sin(a),1.12,6.78*cos(a)])
   high=A([4.1*sin(a),5.69+1.3*p,4.18*cos(a)])
   cam=lensAt(mix(low,high,lift),(0,mix(2.19,3.12,lift),0),1.04)
   giant(0,0,0,1,1,0,.67*S((t-175.)/3.15))
  if j==13:
   cam=lensAt((-4+.89*(5.1-10*p),.89*(1.16+1.54*p),1+.89*(8.6+4*p)),(-4,.89*(2.78+2.21*p),1),1.1)
   giant(-4,0,1,.89,1,0,.67*S((t-175.)/3.15)+.33*S((t-178.)/1.85))
   for k in range(1,7):
    xx,zz=walk32(k,t)
    _,_,start,stop=entry32[k]
    giant(xx,0,zz,.89+.2*sin(k),1,k,move=S((t-start)/.7)*S((stop-t)/.7))
  if j==14:
   cam=lensAt((-7+13*p,4.+15*p,16.6),(0,3.6,-4),1.22)
   for k in range(7):
    giant(stage32[k][0],0,stage32[k][1],.89+.2*sin(k),1,k,S(1+dt*.73-k*.87))
 if j in (3,4,8,9,10,11,12,13,14):
  feet.extend(gusts28(t,j))
 eye,target,focal=cam if j<15 else lensAt((0,0,7),(0,0,0))
 return j,p,eye,frame(eye,target),focal,items,rays,feet

@lru_cache(None)
def windField28():
 rng=np.random.default_rng(8594)
 # Fixed world lanes. The whole valley shares the same clock across cuts.
 lanes=[]
 for i in range(120):
  if i<52:
   x,z=rng.uniform(-11,11),rng.uniform(-8,6.5)
  else:
   x,z=rng.uniform(-24,23),rng.uniform(-32,7.)
  lanes.append((x,z,rng.uniform(4.7,9.6),rng.random(),rng.uniform(1.95,3.18),
                rng.uniform(.68,1.26),rng.uniform(.42,1.12)))
 return lanes

def gusts28(t,j):
 for i,(x,z,period,offset,speed,scale,strength) in enumerate(windField28()):
  phase=t/period+offset
  cycle=int(phase)
  u=phase-cycle
  seed=i*8.321+cycle*19.351
  weight=sin(pi*u)**2*strength*(.67+.33*sin(.71*t+.53*z+seed)**2)
  front=x+(u-.5)*period*speed+.91*cos(seed)
  across=z+.1875*(front-x)+.72*sin(seed)+.19*sin(t*.91+seed)
  for k in range(3):
   # Leading ripple, rolling dust and a fragment of its trailing wake.
   a=seed+2.17*k
   f=.5+.5*sin(a+1.37*t)
   px=front-k*(.72+.2*cos(a))+.14*sin(.91*t+a)
   pz=across-.19*k+.36*cos(a)+.13*sin(1.14*t+a)
   bank=(1,(i+cycle)%3,2 if i%2 else 0)[k]
   atlas=4*bank+(i*3+cycle+k)%4
   r=scale*(1.08+.24*cos(a))*(4.12,2.84,1.92)[k]
   h=r*(.21,.25,.34)[bank]*(.75+.42*f)
   alpha=weight*(.82,.49,.36)[k]*(1.36 if j>=11 else 1.)
   if j==10:alpha*=1-S((pz+4.)/3.)
   if j==9:alpha*=1-S((pz+1.4)/2.)
   if alpha<.002:continue
   yield (px,0.,pz,alpha,r,h,atlas,2.+(a%6.283))

 if j in (3,4,8,9,10):
  # Near-ground wind independent of the footprints. The leading front,
  # its lower tongues and its slow wake cross even an empty patch of ground.
  for lane in range(13):
   period=5.64+.87*sin(3.58*lane)
   phase=(t-47.71)/period+.5+.383*lane
   cycle=int(phase)
   u=phase-cycle
   x=(u-.5)*period*(2.84+.37*sin(2.6*lane))+.72
   z=(1.68 if j==3 else 5.6 if j==4 else 3.5 if j==8 else -1.7 if j==9 else -4.3)
   z+=.1875*x-1.32*lane+.38*sin(cycle*2.33+lane)
   for k in range(4):
    seed=lane*3.33+cycle*5.57+k*1.73
    px=x-k*.86+.17*sin(1.34*t+seed)
    pz=z-.19*k+.27*cos(seed+t*.73)
    w=(4.25,3.16,3.28,2.78)[k]*(1+.19*sin(seed))
    h=(1.23,.73,.81,.59)[k]*(1.+.19*cos(seed+.74*t))
    bank=(0,1,2,1)[k]
    atlas=4*bank+(lane+cycle+k)%4
    alpha=(1.16,1.04,.87,.71)[k]*sin(pi*u)**2*(.86+.14*cos(seed+.78*t))
    if j==10:alpha*=1-S((pz+4.)/3.)
    if j==9:alpha*=1-S((pz+1.4)/2.)
    if alpha>.002:yield (px,0.,pz,alpha,w,h,atlas,2.+seed%tau)

 if j>=11:
  # Intermittent wind near the herd. One leading edge splits into
  # wakes with slightly different drag. World positions survive the cut.
  for i in range(14):
   period=6.82+.91*sin(8.3*i)
   phase=(t-140.)/period+.37+i*.618
   cycle=int(phase)
   u=phase-cycle
   wave=sin(pi*u)**2
   x=(u-.5)*period*(2.81+.42*sin(i*3.6)) - 1.1
   z=2.14+.183*(x+3.6)+3.7*sin(i*5.16)+.43*sin(cycle*5.+i)
   for k in range(4):
    seed=1.47*i+3.11*k+cycle*1.6
    roll=.5+.5*sin(.96*t+seed)
    px=x-.66*k+.23*sin(seed+.63*t)
    pz=z+.56*sin(seed)+.12*roll
    width=(3.32,2.12,3.82,1.74)[k]*(.81+.37*roll)
    height=width*(.32,.38,.23,.29)[k]*(.86+.31*roll)
    bank=(1,2,0,1)[k]
    alpha=wave*(.73,.43,.39,.52)[k]*(.88+.12*roll)
    if alpha>.002:yield (px,0.,pz,alpha,width,height,4*bank+(cycle+i+k)%4,2.+seed%6.283)

