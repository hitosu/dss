"""Voyager III • local Y through antenna, +Z towards survey side."""
import numpy as np
from math import sin,cos,pi
from scipy.spatial.transform import Rotation
from pathlib import Path
parts=[]; unwrap=[]
def unit(v):return v/np.linalg.norm(v)
def tri(a,b,c,k):
 a,b,c=map(np.array,(a,b,c))
 n=unit(np.cross(b-a,c-a))
 parts.append([list(p)+list(n)+[k] for p in (a,b,c)])
def quad(a,b,c,d,k):
 tri(a,b,c,k);tri(a,c,d,k)
X,Y,Z=np.eye(3)
def rod(a,b,r,k,N=10,end=None):
 start=len(parts)
 a,b=map(np.array,(a,b));axis=unit(b-a);u=unit(np.cross(axis,Y if abs(axis[1])<.9 else Z));v=np.cross(axis,u)
 for i in range(N):
  t=i*2*pi/N;w=t+2*pi/N
  p=u*cos(t)+v*sin(t);q=u*cos(w)+v*sin(w)
  h=r if end is None else end
  quad(a+r*p,a+r*q,b+h*q,b+h*p,k)
  tri(a,a+r*q,a+r*p,k);tri(b,b+h*p,b+h*q,k)
 unwrap.append((start,len(parts),'rod',a,b,u,v,r))
def box(p,size,k,bevel=.02):
 start=len(parts)
 p=np.array(p);x,y,z=np.array(size)*.5;b=min(x*.35,y*.35,bevel)
 ring=[(x-b,y),(-x+b,y),(-x,y-b),(-x,-y+b),(-x+b,-y),(x-b,-y),(x,-y+b),(x,y-b)]
 for i,(a,d) in enumerate(ring):
  e,f=ring[i-1]
  A=p+[e,f,0];B=p+[a,d,0]
  quad(A-z*Z,B-z*Z,B+z*Z,A+z*Z,k)
  for s in [-1,1]:tri(p+s*z*Z,A+s*z*Z,B+s*z*Z,k)
 unwrap.append((start,len(parts),'box',p,np.array(size)))
# frame, dark blue ceramic paint, silver inlays
box([0,0,0],[3,1.21,1.46],1,.28)
box([0,0,.743],[2.82,.974,.083],2,.16)
box([0,0,.80],[2.71,.86,.047],0,.10)
for s in [-1,1]:
 for k in range(9):
  x=(k-4)*.287
  box([x,s*.522,.61],[.263,.124,.245],3 if k%3 else 2)
  box([x,s*.548,.738],[.16,.012,.02],5 if k in (0,8) else 1)
 for x in [-1.176,-.41,.43,1.176]:
  rod([x,s*.364,.819],[x,s*.364,.83],.022,4,8)
  box([x,s*.364,.832],[.026,.004,.003],1)
 for k in range(14):
  box([s*1.506,0,-.625+.092*k],[.044,.63,.067],2 if k%5 else 3)
 for k in range(3):
  box([s*(.5+.32*k),-.64,0],[.295,.14,1.04],4)
  for h in range(4):box([s*(.5+.32*k),-.713,.32-h*.22],[.235,.015,.12],1)
for h,r,k in [(-.85,.53,1),(-.94,.45,3),(-1.03,.36,2),(-1.14,.28,1),(-1.18,.25,5)]:
 rod([0,h,0],[0,h+.14,0],r,k,32)
for i in range(4):
 rod([0,.58+i*.094,0],[0,.67+i*.094,0],.74-i*.103,1+i%3,24)
# faceted porcelain petals with a shallow parabolic focus
def dish(t,r,h=0):return np.array([cos(t)*r,.93+.096*r*r+h,sin(t)*r])
N=24
for i in range(N):
 a=i*2*pi/N
 stop=2.48-(.14 if i%6 in (0,5) else 0)
 for k in range(5):
  l=a+.004+k*(2*pi/N-.008)/5;w=l+(2*pi/N-.008)/5
  for r,s,paint in [(.29,.54,2),(.54,1.18,4),(1.18,1.2,3),(1.2,1.88,4),(1.88,stop-.105,4),(stop-.105,stop-.07,5),(stop-.07,stop,2)]:
   quad(dish(l,r),dish(w,r),dish(w,s),dish(l,s),paint)
   quad(dish(l,r,-.072),dish(w,r,-.072),dish(w,s,-.072),dish(l,s,-.072),2 if k in (0,4) else 4)
  quad(dish(l,stop),dish(w,stop),dish(w,stop,-.072),dish(l,stop,-.072),1)
 for r,s in [(.45,1.16),(1.16,1.84),(1.84,stop)]:
  rod(dish(a,r,-.103),dish(a,s,-.103),.035,3 if i%3==0 else 1,6)
 if i%6==0:
  rod(dish(a,1.89),[0,3.4,0],.036,2)
  rod(dish(a+.12,1.86),[0,3.25,0],.015,3)
rod([0,.92,0],[0,1.36,0],.31,3,28,.16)
from receiver import build
feed_start,feed_end,feed_uv=build(parts)
# Triangular sensor booms
for s,L,n in [(1,4.4,13),(-1,2.25,7)]:
 def at(k,i):
  d=k/n;t=2*pi*i/3
  return np.array([s*(1.43+L*d),.08-.33*d+.29*cos(t)*(1.-.5*d),.28*sin(t)*(1.-.5*d)])
 for k in range(n):
  for i in range(3):
   rod(at(k,i),at(k+1,i),.032,4,6)
   rod(at(k,i),at(k+1,i+1),.018,3,6)
   rod(at(k,i),at(k,i+1),.019,1,6)
  if k%4==0:box([s*(1.43+L*k/n),.08-.33*k/n,0],[.08,.57,.51],2)
 x=s*(1.43+L)
 box([x,-.26,0],[.59,.61,.66],3,.1)
 for k in range(4):
  rod([x,-.26,.33+.085*k],[x,-.26,.415+.085*k],[.272,.24,.23,.19][k],[1,4,1,6][k],24)
 rod([x,-.55,0],[x,-1.72,.24],.023,2)
 for m in [-1,1]:rod([x,-.36,0],[x+m*.87,-1.47,-.14],.009,3,5)
# golden record and commutator
for i in range(4):rod([0,0,-.74-.038*i],[0,0,-.78-.038*i],[.58,.53,.49,.13][i],[2,1,3,1][i],64)
for i in range(10):
 for k in range(40):
  r=.2+i*.026
  def ring(t):return [r*cos(t),r*sin(t),-.857]
  rod(ring(k*pi/20),ring((k+1)*pi/20),.003,2,4)
data=np.array(parts,'f').reshape(-1,7)
assert np.isfinite(data).all()
np.save('Hull.npy',data)
print(data.shape)
