import numpy as np
from math import *
from pathlib import Path
A=np.array
Y=A([0.,1.,0.]); X=A([1.,0.,0.]); Z=A([0.,0.,1.]);O=X*0
def unit(a):return a/np.linalg.norm(a)
def radial(a):return cos(a)*X+sin(a)*Z
def angles(n):return np.arange(n)*tau/n
# Preserve the approved instrument markings without requiring Windows fonts.
def plate():
 source=Path(__file__).with_name('LakeArrayPlate.png')
 target=Path('engraved.png')
 data=source.read_bytes()
 if not target.exists() or data!=target.read_bytes():target.write_bytes(data)
plate()
parts=[];group=0
def quad(a,b,c,d,m):
 parts.extend([(a,b,c,m,group),(a,c,d,m,group)])
def pole(a,b,r,m=1,N=6,r2=None):
 a=A(a);b=A(b);v=unit(b-a);u=unit(np.cross(v,X if abs(v[0])<.85 else Z));w=np.cross(v,u)
 ring=np.outer(np.cos(angles(N)),u)+np.outer(np.sin(angles(N)),w)
 lo=a+r*ring;hi=b+(r if r2 is None else r2)*ring
 for i in range(N):
  quad(lo[i-1],lo[i],hi[i],hi[i-1],m)
  if N>7:parts.extend([(a,lo[i],lo[i-1],m,group),(b,hi[i-1],hi[i],m,group)])
def box(pt,dim,m=0,u=X,v=Y):
 w=np.cross(u,v)
 c=A(pt)
 a,b,d=[t*j*.5 for t,j in zip([u,v,w],dim)]
 for h,i,j in [(a,b,d),(b,d,a),(d,a,b)]:
  for s in [-1,1]:quad(c+s*h-i-j,c+s*h+i-j,c+s*h+i+j,c+s*h-i+j,m)
def ring(o,r,thick,m=1,N=64,u=X,v=Z):
 path=[o+r*(cos(a)*u+sin(a)*v) for a in angles(N)]
 for a,b in zip(path,path[1:]+path[:1]):pole(a,b,thick,m,5)
def drum(y,h,r,m=0,r2=None,o=O):pole(o+y*Y,o+(y+h)*Y,r,m,48,r2)
def rails(h,r,num):
 for a in angles(num):
  v=r*radial(a)+Y*h
  pole(v,v+.46*Y,.022,1,4)
 for dh in [.19,.46]:ring(Y*(h+dh),r,.021,1,num)
# 00 enamel 01 bronze 02 shade 03 amber 04 ruby 05 glass 06 grille 07 sign 08 porcelain 09 slate
for a in angles(6):
 u=radial(a);v=radial(a+pi/2)
 pole(u*4.0-Y*.25,u*4+Y*.64,.84,9,32,.71)
 # Sockets bury both slant-cut ends within load bearing flanges.
 drum(.46,.39,.80,2,.76,u*4)
 drum(.78,.14,.795,1,.77,u*4)
 drum(.91,.19,.735,0,.64,u*3.91)
 pole(u*4.104+Y*.40,u*2.68+Y*3.65,.65,0,24,.50)
 for phi in angles(12):
  d=radial(phi)
  pole(u*4+.68*d+Y*.90,u*4+.68*d+Y*.97,.055,1,8)
 pole(u*3.87+Y*.52,u*2.50+Y*3.52,.69,1,24,.33)
 for s in [-1,1]:pole(u*3.9+v*s*.47+.6*Y,u*2.6+v*s*.33+3.6*Y,.06,2)
 ring(u*4+.33*Y,.83,.04,1,20)
for y,h,r,m,r2 in [(2.75,.32,4.38,2,None),(3.07,.23,4.6,0,None),(3.3,2.29,3.1,0,2.7),(5.45,.56,3.21,1,None),(6.,.12,3.4,3,None),(6.12,.24,3.53,2,None),(6.36,.24,3.68,0,None),(6.6,2.84,2.53,2,1.5),(9.44,1.85,1.72,1,None)]:drum(y,h,r,m,r2)
rails(3.3,4.48,52);rails(6.6,3.57,47)
for a in angles(36):
 u=radial(a);v=radial(a+pi/2)
 box(u*3+Y*4.44,(.32,1.16,.19),2,v)
 box(u*3.102+Y*4.42,(.23,.95,.022),3 if cos(a*7)>.12 else 5,v)
 pole(u*3.2+5.44*Y,u*3.2+6*Y,.043,2)
 pole(u*2.42+6.65*Y,u*1.55+9.4*Y,.106,1,6)
pole(-2.35*X+11.5*Y,2.35*X+11.5*Y,.54,2,32)
for side in [-1,1]:
 u=side*X
 pole(u*1.04+11.5*Y,u*2.26+11.5*Y,.76,1,32,.7)
 drum(6.34,.43,.91,2,.88,u*2.63)
 pole(u*2.7+6.5*Y,u*2.22+11.5*Y,.9,0,12,.52)
 pole(u*2.5+6.5*Y+Z*1.3,u*2.22+11.5*Y,.54,0,9,.42)
 for j,r in enumerate([1.05,.96,.81,.73,.38]):
  pole(u*(2.1+j*.2)+Y*11.5,u*(2.3+j*.2)+Y*11.5,r,[2,1,0,2,3][j],28)
 for k in range(35):
  y=3.42+k*.204
  pole(u*3.87+y*Y-Z*.23,u*3.87+y*Y+Z*.23,.023,1,5)
  if k%6==0:pole(u*3.87+Y*y,u*2.3+Y*y,.04,1)
 for s in [-1,1]:pole(u*3.87+3.32*Y+s*Z*.22,u*3.87+10.54*Y+s*Z*.22,.031,1)
# radio facade
P=Y*4.58+Z*3.28
for i,(w,h,m) in enumerate([(5.88,1.93,2),(5.72,1.82,0),(5.49,1.61,1),(5.32,1.43,5),(5.21,1.304,7)]):
 box(P+Z*(.12*i),(w,h,.185),m)
for x in [-2.79,2.79]:
 for y in [-.81,.81]:pole(P+x*X+y*Y+Z*.18,P+x*X+y*Y+Z*.25,.06,1,10)
for i in range(2):
 for j in range(12):
  box(P+Z*.28+X*((j-5.5)*.4)+Y*((1 if i else -1)*.863),(.29,.043,.06),10+j%8)
# 1 rotating reflector
group=1
def bowl(a,r,w=0):return radial(a)*r+Y*(1.07+.036*r*r+w)
for j in range(64):
 a,b=angles(64)[j],angles(64)[j]+tau/64
 for k in range(10):
  r=.85+k*.915
  quad(bowl(a,r),bowl(b,r),bowl(b,r+.915),bowl(a,r+.915),6)
  pole(bowl(a,r,.018),bowl(a,r+.915,.018),.025,1,4)
  if j%2==0:
   pole(bowl(a,r,-.44),bowl(a,r+.915,-.44),.045,0,5)
   pole(bowl(a,r,-.44),bowl(a,r+.915),.032,1,4)
   pole(bowl(a,r,-.44),bowl(a+tau/32,r+.915,-.44),.021,2,4)
 if j%2==0:pole(bowl(a,10,-.45),bowl(a,10),.046,0)
for k in range(1,11):
 r=.85+k*.915
 ring(Y*(1.07+.036*r*r),r,.032 if k!=10 else .083,0)
 if k%2==0:ring(Y*(.63+.036*r*r),r,.041,1)
for a in angles(4)+.65:
 for side in [-1,1]:
  pole(bowl(a+side*.064,9.65),Y*10.05+.42*radial(a),.046,0)
 pole(bowl(a,6),Y*9.95,.018,1,4)
for y,h,r,m,z in [(-.6,1.7,1.26,2,None),(1.1,.3,1,1,None),(1.4,.2,.9,3,None),(9.52,.68,.32,1,.68),(10.2,.16,.7,2,None),(10.36,.25,.62,0,None),(10.61,.13,.61,3,None),(10.74,.37,.55,0,.36),(11.11,.12,.4,1,None),(11.23,.96,.05,2,None),(12.19,.25,.098,4,None)]:drum(y,h,r,m,z)
for a in angles(16):pole(radial(a)*.64+10.14*Y,radial(a)*.37+11.08*Y,.029,1,4)
for j in range(8):
 r=2.1+j*1.015
 ring(Y*(1.12+.036*r*r),r,.033,10+j,64)
# listening buoys in alternating shoals
group=0
for i in range(24):
 a=i*2.39996
 r=16+i*2.35
 pt=radial(a)*r
 h=.98+(i%5)*.18
 for y,dy,w,m,end in [(-.22,.65,.74,2,.55),(.43,.22,.56,0,.36),(.65,.23,.32,1,None),(.88,h,.18,0,None),(.88+h,.3,.19,10+i%8,None),(1.18+h,.28,.21,1,0.035)]:
  pole(pt+y*Y,pt+(y+dy)*Y,w,18 if m>=10 else m,40 if m>=10 or end==.035 else 16,end)
 for dh in [.888,1.17]:
  ring(pt+Y*(h+dh),.194,.013,1,32)
 for k in range(8):
  p0=pt+radial(k*tau/8+.17)*.192
  pole(p0+Y*(h+.89),p0+Y*(h+1.17),.0065,2,6)
 for j in [-1,1]:
  pole(pt+Y*.61,pt+X*.53*j+Y*1.1,.036,1)
  pole(pt+X*.53*j+Y*1.1,pt+X*.53*j+Y*(h+1.29),.041,1)
 ring(pt+.15*Y,.85,.043,1,18)
# salt terraces 
rng=np.random.default_rng(814)
for i in range(84):
 a=rng.random()*tau
 p=radial(a)*rng.uniform(34,108)
 if p[2]>0 and -.78<p[0]/p[2]<.19:p=-p*1.19
 for j in range(8):
  h=rng.uniform(.1,1.);r=rng.uniform(.5,4)
  pt=p+rng.normal()*3*X+rng.normal()*1.5*Z
  sides=17
  points=[radial(a)*r*rng.uniform(.81,1.15)*A([1.,1.,.72]) for a in angles(sides)]
  heights=[h*rng.uniform(.62,1.) for a in points]
  for k,u in enumerate(points):
   v=points[k-1]
   x=pt+u*.91+Y*heights[k];y=pt+v*.91+Y*heights[k-1]
   quad(pt+u*1.18-Y*.08,pt+v*1.18-Y*.08,y,x,9)
   quad(x,y,pt+v*.7+Y*h,pt+u*.7+Y*h,8)
   parts.append((pt+v*.7+Y*h,pt+u*.7+Y*h,pt+Y*h*1.12,8,group))
# articulated migratory birds, centred at shoulders, body along Z
group=2
for s in (-1,1):
 for a,b,h in [(0.,.36,.06),(.36,.72,.12),(.72,1.,.25)]:
  def wing(x,z):return A([x*s, .09*sin(x*3.15),z-.23*x*x])
  quad(wing(a,.099),wing(a,-.18+.24*a**3),wing(b,-.18+.24*b**3),wing(b,.099),2)
 for k in range(8):
  f=.46+.06*k
  parts.append((wing(f,-.08),wing(f+.034,-.235+.25*f**3),wing(f+.085,.08),2,group))
pole(-.32*Z,.14*Z,.028,2,9,.077)
pole(.14*Z,.40*Z+.045*Y,.077,0,9,.024)
pole(.37*Z+.045*Y,.55*Z+.045*Y,.033,1,9,.002)
for j in range(24):
 a=2.4*j
 # parametric flock offset and phase packed into the part attribute
 base=[(*p[:4],3+j) for p in parts if p[4]==2]
 parts.extend(base)
V=np.array([q[:3] for q in parts],dtype='f')
N=np.cross(V[:,1]-V[:,0],V[:,2]-V[:,0])
N/=np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-8)
M=np.column_stack((N,np.array([q[3:] for q in parts])))
out=np.concatenate((V,np.repeat(M[:,None,:],3,axis=1)),axis=2).astype('f')
np.save('Lake.npy',out)
print(out.shape)

