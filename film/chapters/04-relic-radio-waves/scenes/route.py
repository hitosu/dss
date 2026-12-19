import numpy as np
from math import *
from pathlib import Path
A=lambda q:np.asarray(q,float)
Y=A([0,1,0]);Z=A([0,0,1]);X=A([1,0,0])
def unit(a):return a/np.linalg.norm(a)
def smooth(u):
 u=max(0,min(1,u));return u*u*(3-2*u)
def gate(t,a,b):return smooth((t-a)/(b-a))
def orbit(a,r,h):return A([r*sin(a),h,r*cos(a)])
def buoy(i):return orbit(pi/2-2.39996*i,16+i*2.35,0)
def point(t):
 return .86-.58*gate(t,141,149)+.58*gate(t,157,164)+.26*gate(t,19,44)-.51*gate(t,51,83)+.57*gate(t,96,137)-.37*gate(t,146,165)+.08*gate(t,180,201)+.32*gate(t,215,233)-.76*gate(t,240,263)+.77*gate(t,271,300)
# seconds, staging, camera azimuth radius height, target xyz, half-width focal scale
shots=[
(0,'Spiral',(-1.18,103,13),(-.84,59,6),(0,11,0),(0,11,0),2.18),
(10.26,'Call sign',(-.13,9.7,4.47),(.16,7.62,4.88),(0,4.6,3.85),(0,4.62,3.85),1.21),
(18.11,'Voice',(-1.23,11,21.),(-.54,8.2,22.),None,None,2.1),
(23.58,'Silence',(-1.62,46,4.1),(-1.85,34,3.6),(0,6,0),(0,8,0),1.29),
(28.88,'First return',(-.16,34,37),(.64,29,31),(0,13,1),(0,14,1),2.00),
(37.98,'Pilot',(-.83,13,3.7),(-1.62,10,2.2),0,0,2.02),
(45.66,'Relay',(.45,49,3.),(.78,28,1.7),(0,5,0),(0,5,0),1.25),
(54.05,'Wings',(-1.14,73,9.),(-.84,55,5.),(10,7,-13),(5,5,-10),2.65),
(63.06,'Shadow',(-2.01,17,5),(-2.69,23,9),(0,12,0),(0,14,0),1.16),
(73.46,'Downlink',(.09,19,1.2),(.62,12,.83),(0,2,0),(0,1,0),1.55),
(80.46,'Interference',(-1.5,14,48),(-.7,7,59),(0,0,0),(0,0,0),1.18),
(88.84,'Lattice',(-2.83,19,13.2),(-3.59,16.8,16),(0,14,0),(0,15,0),1.73),
(96.53,'Harmonics',(.44,12,34),(.37,6,30),(0,13,3),(0,13,3),1.04),
(105.59,'Foam',(.4,17,1.5),(1.45,9,.96),2,2,2.06),
(114.04,'Tidal rise',(1.89,46,3.6),(1.45,66,11.),(-4,9,-3),(-5,16,-5),1.37),
(123.76,'Occultation',(-.77,82,10),(-.34,92,8),(0,14,0),(0,15,0),3.67),
(132.82,'Archive',(.22,7.45,4.94),(-.32,9.8,4.15),(.69,4.42,3.85),(-.64,4.57,3.85),1.68),
(140.53,'Answer',(.72,8.4,25),(1.8,12,21),None,None,2.35),
(148.8,'Echo',(-1.16,46,5.),(-1.38,39,3.5),(0,-5,0),(0,1,0),1.65),
(157.14,'Loss',(-1.75,30,13),(-1.43,56,6),(0,13,1),(0,10,1),1.31),
(165.01,'Black water',(-1.31,39,9),(-1.18,45,14),(0,-9,0),(0,-13,0),2.42),
(175.1,'Sounding',(-.6,36,21),(.42,29,31),(12,0,0),(17,0,1),1.63),
(184.55,'Pulse train',(-.28,24,5.6),(-1.45,9,3.9),1,1,1.49),
(193.58,'Crossing',(.54,9,72),(1.64,12,93),(0,0,0),(0,0,0),1.16),
(203.31,'Dark port',(2.95,17.3,2.65),(3.96,10.5,1.67),(0,2,0),(0,1,0),1.34),
(212.37,'The other sky',(-1.04,74,7),(-.86,61,3),(0,-4,0),(0,4,0),1.54),
(221.42,'Convergence',(-.98,13,33),(.93,15,43),(0,5,0),(0,3,2),1.08),
(231.17,'Tuning',(-2.01,23,13),(-1.54,18,17),(0,13,0),(0,16,1),1.39),
(241.62,'Listening',(-1.27,12,24),(-.93,13,17),None,None,1.93),
(251.98,'Reversal',(-1.56,48,3),(-1.22,34,5),(0,-4,0),(0,9,0),1.49),
(260.5,'Crown',(.25,37,14),(.78,35,20),(0,14,0),(0,15,0),1.38),
(267.54,'Transmission',(-.24,9,38),(-1.2,18,32),(0,12,1),(0,13,3),1.21),
(274.11,'Riff',(-1.26,51,1.75),(-.86,63,5),(0,14,0),(7,23,-5),1.17),
(282.47,'Two suns',(-.68,62,6),(-.51,86,5),(0,23,0),(0,34,0),1.47),
(290.74,'Overtones',(-1.05,30,11),(-.78,47,4),(0,15,0),(0,18,0),1.09),
(299.78,'Afterimage',(-.86,76,6),(-.73,84,6),(0,11,0),(0,24,0),1.68),
(309.0,'Gravity',(-.73,84,6),(-.64,94,8),(0,24,0),(0,36,0),1.68)]
cuts=[round(q[0]*24) for q in shots]+[7752]
# Place a cut inside a quiet interval before a strong attack when possible.
attacks=np.loadtxt('SourceR2/Notes.tsv',comments=None,skiprows=1,usecols=(0,5))
for j in range(1,len(shots)):
 k=cuts[j]
 if j in (20,29,36):continue
 h=attacks[(attacks[:,0]>=k-2)&(attacks[:,0]<=k)&(attacks[:,1]>.3)]
 if len(h):
  a=int(h[0,0])
  cuts[j]=min(range(a-6,a-2),key=lambda f:sum(w*np.exp(-abs(f-x-1)*1.1) for x,w in attacks[(attacks[:,0]>a-12)&(attacks[:,0]<a+3)])+.018*abs(f-a+4))
cuts[11]=2124
cuts[12]=2408  # resolve the final E after G before the edge-on galaxy
cuts[27]=5664
cuts[33]=286*24  # end of guitar phrase
def scene(i):
 j=int(np.searchsorted(cuts,i,side='right')-1)
 t=i/24
 _,name,a,b,p,q,f=shots[j]
 u=(i-cuts[j])/(cuts[j+1]-cuts[j]);u=.66*u+.34*smooth(u)
 lens=point(t);axis=Y*sin(lens)+Z*cos(lens)
 tip=11.5*Y+axis*12.32
 eye=orbit(*(A(a)*(1-u)+A(b)*u))
 shift=A([0,0])
 if p==None:target=tip-axis*1.55
 elif isinstance(p,int):
  loc=buoy(p);eye+=loc;target=loc+1.45*Y
 else:target=A(p)*(1-u)+A(q)*u
 if j in (5,6,14,18,25,29,32,33):eye+=Y*1.65
 if j==0:
  v=gate(t,2.7,10.26)
  target=(1-v)*(11.5*Y+4.67*axis)+v*target
  shift=A([-.551,.24])*(1-v)+A([-.29,-.013])*v
  eye=orbit(-1.18+.34*v,103-44*v,16.-10*v);f=4.53-2.83*v
 if j==18:
  eye=orbit(-.42+.021*(t-149),65.-4.*u,6.)
  target=A([0.,-1.,0.])
  f=1.31
 if j==20:
  target=A([-4.,0.,44.])
  h=16.+40.*(1.-gate(t,164.,175.083333))
  eye=target+Y*h+.0001*Z
  f=1.26
 if j==20 and i<4059:
  v=(i-3960)/99
  eye=buoy(0)+orbit(.78+.49*v,5.3+2.6*v,1.51+2.6*v)
  target=buoy(0)+Y*(1.22-.57*v)+Z*(.81+.41*v)
  f=1.74
 if j==32:
  eye=orbit(-.44-.37*u,39+16*u,12.-7.*u)
  target=A([0.,13.+9.*gate(t,277.,282.),1.])
  f=1.47
 if j>=33:
  aim=A([-31.,0.,68.])
  target=aim
  h=54.-33.*gate(t,285.16,320.)
  eye=aim+Y*h+.0001*Z
  f=1.23
 forward=unit(target-eye);right=unit(np.cross(forward,Y));up=np.cross(right,forward)
 return j,eye,np.stack([right,up,forward]),shift,f,lens,tip
if __name__=='__main__':
 Path('Shots.tsv').write_text('frame0\tseconds\tshot\n'+''.join(f'{n}\t{n/24:.4f}\t{q[1]}\n' for n,q in zip(cuts,shots)))

