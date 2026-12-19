"""Perspective blocking in units of primary radii. Artistic scale and time."""
from math import sqrt
import numpy as np
# horizontal focal length in half-gate widths, separation, radius, depth sign,
# start and finish directions in image plane. Positive sign goes behind.
plans={
1:(14,60,.27,1,.63,.29,.48,.26),
2:(7,220,3.7,1,-.54,.22,-.38,.21),
3:(6.4,60,.27,1,.41,-.22,.25,-.23),
7:(3.95,5.9,.026,-1,.88,-.22,.73,-.12),
8:(8.7,5.9,.026,-1,-.78,.09,.24,-.12),
9:(2.1,225,39,1,-.78,.33,-.63,.29),
11:(2.42,425,45,1,.68,.27,.53,.29),
12:(7.3,9.4,.022,-1,-.47,.24,.17,.09),
13:(8.4,20,.043,-1,.17,.34,-.26,.2),
15:(4.4,20,.043,1,-.68,.17,-.44,.09),
16:(5.,465,23,1,.59,.24,.45,.27),
17:(3.15,4,.005,-1,.04,-.34,.32,-.27),
19:(10.7,7.5,.023,-1,2.48,.29,-.73,-.19),
22:(2.12,325,43,1,-.63,.24,-.42,.28),
23:(7.7,14.3,.055,-1,.61,.24,.13,.17),
25:(3.9,260,18,1,.68,.26,.48,.33),
26:(7.5,14.3,.055,-1,-.48,-.15,.19,.09)}
def apply(j,u,A,B,L,cam):
 if j not in plans:return B,L,cam,1.82,[0.,0.,0.,0.]
 f,dist,r,side,x,y,X,Y=plans[j]
 v=u
 if j==19:
  w=max(0.,(u-.19)/.81);v=w*w*(3-2*w)
  # Keep the moon beyond the right gate until the planet arrives.
 if j==8:L=[.104,.032,1.]
 # Solve for distance along the secondary's viewing ray. Radius stays fixed.
 primary=np.array([A[0],A[1],f])/A[2]
 ray=np.array([x+(X-x)*v,y+(Y-y)*v,f])
 ray/=np.linalg.norm(ray)
 a=primary@ray
 z=a+side*sqrt(dist**2-sum((primary-a*ray)**2))
 assert z>r,(j,u,z)
 secondary=ray*z
 S=(secondary-primary)*[1.,1.,-1.]
 B=(*map(float,secondary[:2]*f/secondary[2]),float(r*f/secondary[2]),B[3])
 if cam:
  E,R=cam
  depth=(R@(E-[0,.66,0]))[2]
  cam=E+R[2]*depth*(f/1.82-1.),R
 return B,L,cam,f,[*S,r]
