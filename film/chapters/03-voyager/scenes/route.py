import numpy as np
from scipy.spatial.transform import Rotation
from math import *
def s(x):x=min(1,max(0,x));return x*x*(3.-2.*x)
def pose(pt,d,yaw,pitch,roll,x=0,y=0):
 R=Rotation.from_euler('YXZ',[yaw,-pitch,roll]).as_matrix()
 eye=np.array(pt)+R@[-d*x/1.82,-d*y/1.82,d]
 return eye,R.T
# start, world, companion, initial and final position, radius, tilt, vehicle
cuts=[
(0,0,-1,1.4,-.82,.94,-.69,.82,.22,1),
(18,0,4,-.6,-.65,-.33,-.84,1.05,.33,0),
(26,4,0,.76,-.77,.26,-.69,.91,-.16,2),
(34,0,4,-.25,.02,-.67,.16,.32,-.3,3),
(42,2,-1,.81,.22,.24,.06,.57,.21,0),
(49,2,-1,.22,-1.22,-.24,-1.16,1.65,.1,4),
(57,10,11,.86,-.72,1.43,-.94,1.,-.52,0),
(64,1,4,.14,.18,.59,.06,.35,.08,2),
(72,1,8,-.75,-.14,-.48,.16,.91,-.29,0),
(80,8,1,.56,.17,.96,.45,.49,.38,3),
(87,1,-1,.61,.49,-.45,.45,1.26,.29,0),
(94,3,1,-.71,-.76,-.12,-.97,1.29,-.19,4),
(102,1,3,-.22,.02,-.69,.04,.54,-.41,0),
(109,5,4,.68,.1,.34,.05,.29,.47,3),
(117,5,-1,-.63,.25,-.29,.13,.6,-.29,0),
(124,5,9,.46,-.48,.86,-.16,.79,.18,2),
(131,9,5,-.69,-.8,-.43,-.72,.93,-.48,0),
(138,5,15,-.67,.26,-.43,.34,.46,.68,4),
(145,5,-1,.34,.08,1.6,-.88,.62,.39,0),
(152,-1,-1,0,0,0,0,1,0,3),
(161,6,14,-.89,.12,-.29,.1,.29,1.39,0),
(169,6,-1,.64,-.37,.66,-.68,.8,1.19,2),
(176,14,6,.36,-1.,-.38,-1.06,1.25,.26,0),
(184,7,13,.18,.05,-.52,.12,.37,-.31,3),
(192,7,-1,.73,.18,.53,.34,.81,.47,0),
(199,13,7,-.7,-.93,-.15,-.86,1.1,-.38,4),
(207,7,13,.42,.02,.7,-.18,.37,.2,0),
(215,-1,-1,-.68,.41,-.45,.13,.49,-.67,2),
(222,-1,-1,.6,-.24,.86,-.68,.51,.44,0),
(229,-1,-1,0,0,0,0,1,0,5)]
rh=np.load('../Rhythm/03.npz')
flux=rh['low_attack']+.48*rh['mid']+.25*rh['bright']
# Phrasing in seconds, then snap to an actual local transient.
timing=[0,18.25,22.2,33.69,44.1,48.78,58.74,62.91,71.25,79.60,83.78,94.21,102.55,106.73,117.17,121.34,131.78,135.95,140.13,152.125,162,171,181.86,186.04,194.38,205.166666667,209,213.17,221.52,227.78]
frames=[]
for index,t in enumerate(timing):
 f=round(t*24)
 if index not in (0,19,20,21,25):  # Hold the final F until its release.
  a=np.arange(f-4,f+5)
  f=int(a[(flux[a]-.012*(a-f)**2).argmax()])
 frames.append(f)
frames.append(5833)
def staging(i):
 j=int(np.searchsorted(frames,i,side='right')-1)
 start,m,b,x,y,X,Y,r,a,mode=cuts[j]
 t=i/24;u=(i-frames[j])/(frames[j+1]-frames[j])
 q=.5-.5*cos(pi*u)
 A=(x+(X-x)*u,y+(Y-y)*u,r*(.93+.16*u),m)
 B=(-.72+1.48*u,.26-.38*u,.092+.075*u,b)
 if b in (0,1,2,5,6,7):
  B=(-.52 if x>0 else .51,.16+.14*u,.21+.045*u,b)
 if j==7:B=(.88-.26*u,-.21+.14*u,.083,8)
 if j==9:A=(.54-.48*u,-.61+.08*q,.74,8);a=.08
 if j==10:A=(.45-1.02*u,-2.08+.47*q,2.48,1);a=-.16+.28*q
 if j==16:A=(-.64+.47*u,-.81,.97,9)
 if j==11:A=(A[0],A[1]-.116,A[2],3)
 if j==13:B=(.12-.72*u,.17-.33*u,.07,9)
 if j==24:A=(.68-.76*u,-.83+.25*q,1.29,7);a=.19
 if j==1:B=(.66-.49*u,.3-.25*u,.098,b)
 if j==3:B=(.64+.35*u,-.59,.42,b)
 if j==18:
  a=.34-.48*q
  angle=a+.05*u
  # Track through the inner ring plane then look back along the outgoing arc.
  R=.69+.47*sin(pi*u)-.18*q
  dx=R*(-.38+2.28*q)
  dy=1.82*.11-.41+.80*u
  A=(dx*cos(angle)-dy*sin(angle),dx*sin(angle)+dy*cos(angle),R,5)
 L=[-.72 if j%3==1 else .81,.43,.47 if j%4 in (0,1) else -.34]
 if j in (2,10,11,17,21,26):L=[-.85,.46,.61]
 if j==9:L=[-.69,.44,.14]
 if j==24:L=[.71,.4,-.19]
 if j==12:L=[-.88,.41,.30]
 if j==8:L=[.47,.24,.91]
 if j==19:L=[.54,.33,.64]
 if j==0:L=[.52,.56,.93]
 if j in (5,6):L=[.65,.54,.59]
 if j==27:L=[.85,.23,.36]
 if j==28:L=[-.81,.35,.42]
 glimpse=(.65*s((t-152.04)/.10)+.74*s((t-152.14)/.56))*(1-s((t-165)/17.))+.67*s((t-228)/13.)
 camera=None
 if 19<=j<=21:
  u=(i-frames[19])/(frames[22]-frames[19]); q=s(u)
  sweep=s((u-.19)/.81)
  A=(2.31-2.64*sweep,-.48+.56*sweep,.36+.64*sweep,6)
  B=(2.61-3.55*sweep,.42-.72*sweep,.078+.062*sweep,14)
  L=[.54-1.44*q,.33+.08*q,.64-.89*q]
  camera=pose([0,.66,0],12+22*sin(pi*u)**2+6*u,2.74+1.57*q,.15+.35*sin(pi*u),-.24+.61*q,-.34-.31*sin(pi*u)+.86*q,-.27+.49*q)
  return 19,u,A,B,L,1.21+.24*q,glimpse,camera
 if mode==1:
  p=s((t-2.55)/4.05);h=s((t-6.05)/11.95)
  d=.946*.91*exp(1.30*p+2.22*h)
  camera=pose([-.865+.865*p,.64*h,.8235*(1-h)],d,.075*p+.64*h,.045*p+.48*h,-.028*p+.35*h,-.23*h+.34*exp(-((t-10.4)/1.53)**2),.01*h)
 elif mode:
  yaw,pitch,z,d,dx,dy={2:(-1.19+.69*u,.34,.45-.53*u,15-4*u,-.61+.82*u,-.24+.28*u),3:(2.35+.48*u,.44,-.41+.21*u,10+19*u,.33-.69*u,-.19+.37*u),4:(.58+.68*u,-.12+.6*u,-.46,17.-4.*u,-.81+1.49*u,.22-.04*u),5:(2.7+.54*q,.35+.36*q,.3-.47*u,9*exp(2.8*q),.47-.61*q,-.2+.22*q)}[mode]
  if j==7:yaw,pitch,z,d,dx,dy=1.05+.6*u,.77,-.34,13+6*u,-.06-.46*u,.29-.5*u
  if j==9:yaw,pitch,z,d,dx,dy=3.43-.53*u,-.14,.28,21+15*u,-.46-.12*u,-.24+.13*u
  if j==11:yaw,pitch,z,d,dx,dy=-.72+.51*u,.14,.68,9+16*u,.72-.66*u,.11+.19*u
  if j==13:yaw,pitch,z,d,dx,dy=2.69+.47*u,.84,-.23,26-11*u,-.73+.35*u,.21-.37*u
  if j==15:yaw,pitch,z,d,dx,dy=-.24+.86*u,.56,-.46,15+6*u,.42-.96*u,.27-.51*u
  if j==17:yaw,pitch,z,d,dx,dy=1.64+.81*u,.19,-.82,11+9*u,.81-.8*u,-.11+.23*u
  if j==19:yaw,pitch,z,d,dx,dy=2.74+.51*u,.15,-.24,12+15*q,-.34-.37*q,-.27-.04*q
  if j==21:yaw,pitch,z,d,dx,dy=-2.49+.72*u,-.31,.7,13-3*u,-.32-.12*u,.13-.35*u
  if j==23:yaw,pitch,z,d,dx,dy=-.73+.54*u,.37,-.42,17+8*u,.33+.39*u,.09-.41*u
  if j==25:yaw,pitch,z,d,dx,dy=3.26+.69*u,.14,.18,9+10*u,.14-.77*u,-.14+.09*u
  if j==27:yaw,pitch,z,d,dx,dy=1.04-.53*u,.59,.41,15-5*u,-.61+.83*u,-.19-.12*u
  if j==29:yaw,pitch,z,d,dx,dy=.94-.77*q,.36+.14*q,.26-.51*q,11*exp(5.1*(.48*q+.52*u)),.27-.51*q,-.17+.565*q
  camera=pose([0,.66,0],d,yaw,pitch,z,dx,dy)
  if j==29 and i>5650:
   # Put the actual beacon at the projected feed before the chapter boundary.
   # Shift the camera in its local plane, preserving distance and roll.
   E,M=camera
   distance=-(M@([5.83,-.26,.67]-E))[2]
   target=np.array([-.33976281,.50171258])
   shift=target-np.array([-.23417484410557,.39505476515983])
   w=s((i-5650)/(5832-5650))
   camera=E-M[:2].T@shift*(distance*w/1.82),M
 return j,u,A,B,L,a+.05*u,glimpse,camera

from optics import apply
def scene(i):
 j,u,A,B,L,a,g,p=staging(i)
 B,L,p,f,S=apply(j,u,A,B,L,p)
 return j,u,A,B,L,a,g,f,S,p
