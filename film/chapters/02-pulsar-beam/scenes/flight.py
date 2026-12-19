"""Camera distances, anchor points and ice paths in local belt coordinates."""
import numpy as np
from scipy.spatial.transform import Rotation
# Increase forward speed about the moments of contact, keeping the music edit fixed.
old_travel=np.array([18.6,23.4,23.0,26.5,30.2])
travel=old_travel*np.array([1.38,1.38,1.41,1.48,1.48])
start=(old_travel-travel)*np.array([.41,.45,.43,.56,.35])
# The first ice encounter and the 38.000 s agate composition keep their
# original distance at contact. The extra run takes place past the obstacle.
anchor=np.array([.39,.44,.415,.49,(912-858)/(1011-858)])
extra=travel*np.array([.28,.29,.31,.34,.29])
start-=anchor*extra
travel+=extra
# Ember stays clear of the frame edge throughout 28.000-28.999 s.
centers=np.array([[0.,0.,0.],[-6.39,-.73,20.6],[6.47,.41,44.5],[.1,-.02,22.],[0.,0.,22.6]])
radii=[0.,4.61,4.81,7.38,6.72]
# Different depth slabs for ice and the main formation. The ice passes
# outside the camera's swept cylinder well before the ship-sized cleft.
icepaths=[(-2.35,20.1,1.46),(2.05,28.05,1.29),(0.,0.,0.),(0.,0.,0.),(1.98,14.8,.92)]
INTRO_RATE=.22
def motion_frame(j,i):
    if j>=3:return i
    mark=(409,545,680)[j]
    frame=mark+INTRO_RATE*(i-mark)
    return frame

def belt_time(j,i):
    from formations import bounds
    a,b=bounds[j:j+2]
    return (motion_frame(j,i)-.5*(a+b))/24

def route(j,u,dt):
    if j<3:
        from formations import bounds
        a,b=bounds[j:j+2]
        frame=motion_frame(j,a+u*(b-a))
        u=(frame-a)/(b-a)
        dt=(frame-.5*(a+b))/24
    return geometry_route(j,u,dt)

def geometry_route(j,u,dt):
    # Keep the lateral arc of the approved through-arch take.
    eye=np.array([0.,0.,start[j]+travel[j]*u])
    if j==3:
        eye[:2]=[-.46+1.02*u,.45-.73*u]
        # Accelerate across the downbeat at 739, then hold twice the old entry rate.
        # Integral of smoothstep over twelve frames; keep the throat on frame 824.
        frame=739+119*u
        x=frame-733
        k=np.clip(x/12.,0.,1.)
        ramp=12.*k**3*(1.-.5*k)+max(0.,x-12.)
        eye[2]=centers[3,2]+1.56*travel[3]/119*(x+ramp-176.)
    spin=[[0,0,0],[.09+.105*dt,-.28-.12*dt,.24+.064*dt],
      [-.06-.12*dt,.32+.095*dt,-.41+.084*dt],[.14,.20,.41+.09*dt],
      [.32*(.72-u),.12*dt,.41-.22*u]][j]
    rot=Rotation.from_euler('xyz',spin).as_matrix()
    y=(.23,.21,.105,.195,.23)[j]
    # The belt camera translates without rotating. Lock its source at the
    # original maximum of the respective contact, throughout each take.
    src=np.array([(.578458333333,.760270833333,.485,.447520833333,.684104166667)[j],y])
    xx,z,r=icepaths[j]
    zz=z-eye[2]
    gem=np.array([xx,src[1]*zz/1.55,zz])
    if zz<.35 or r==0:gem=np.array([xx,0.,1.]);r=0.
    return src,eye,centers[j],radii[j],rot,gem,r


