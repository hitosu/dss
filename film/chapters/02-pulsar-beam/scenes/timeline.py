"""02 / camera runs and track-local attacks. Time always runs forward."""
import numpy as np
from pathlib import Path
from math import sin,cos,pi
from scipy.spatial.transform import Rotation
cuts=[42.12,47.75,53.40,59.025,64.67,70.345,75.95,81.605,87.26,92.895,
98.515,104.175,109.83,115.46,121.11,126.74,132.38,138.025,143.685,149.32,
154.965,160.59,166.23,171.88,177.505,183.155,188.795,194.445,200.095,205.73,
211.37,217.02,222.665,228.315,233.945,239.61,245.235,250.88,256.52,262.18,267.86,
273.445,279.075,284.725,290.5]
bounds=np.rint(np.array(cuts)*24).astype(int)
assert bounds[0]==1011 and bounds[-1]==6972
# Camera and simulation keep their clocks. Use pre-roll at the edit.
edit_bounds=bounds.copy()
edit_bounds[:-1]-=6
edit_bounds[40]-=1
events=np.loadtxt('accents.tsv')
track,=Path('../..').glob('*Remastered/* 02 *.flac')
score=np.load('../Rhythm/02.npz')
music=np.zeros((6972,5))
for time,i,album,band,k in events:
    i,b=int(i),int(band)
    if k<.51 and b>1: continue
    for d in range(-1,11):
        v=min(k*1.16,1)*np.exp(-((d/(.94 if d<0 else [3.15,3,2,1.63,1.48][b]))**2))
        music[i+d,b]=max(v,music[i+d,b])
beats=np.stack([np.maximum(music[:,0],.8*music[:,1]),np.maximum(music[:,2],.57*music[:,3]),np.maximum(music[:,3],music[:,4]),score['bass']],1)
# Background grade, fluorescence, secondary reflection, roll, pulsar sky position, depth travelled
cues=[
('Cinders','ee3858','ff7337','84dfff',.32,.59,.16,46),
('Hollow quartz','7168de','64faff','ed6bce',-.41,-.48,.16,40),
('Tidal knots','ad284a','ff4772','ffcf6f',.17,.23,.09,52),
('Blue fault','156fa8','19ebdb','f5b185',-.65,.51,-.08,48),
('Silver rain','804794','ffd37a','ff616c',.58,-.7,.26,58),
('Vitreous','6942a9','5ce6ff','d588ff',-.23,.36,.15,37),
('Coronas','b92a55','ffac5f','66ffff',.4,.19,-.105,53),
('Rutile','313cc0','ff62ab','89faff',-.84,-.45,.13,42),
('Frozen tide','177996','66fbff','337bff',.11,.015,.038,50),
('Haloes','4726ab','c17aff','ff7040',-.15,.02,.04,55)]
def rgb(x):return np.array(list(bytes.fromhex(x)))/255.
def run_length(j):
    # Don't convert the breakdown or the end dissolve into a racing shot.
    scale=1.31 if 26<=j<30 or j>=40 else 1.66 if j>=30 else 1.56
    return cues[j][-1]*scale
# Fixed distant sky in the coordinate system of each take.
# Cues describe its framing at mid-shot. The observer only rolls, so the
# star and the sky receive the same rotation without any translation.
from functools import lru_cache
@lru_cache(None)
def sky_axis(j):
    tilt,x,y=cues[j][4:7]
    axis=Rotation.from_rotvec([0,0,-tilt]).apply([x,y,1.47])
    if j in (13,14,16,21):
        axis[int(j==14)]=-.009 if j==21 else .009
    return axis
def flight_phase(j,u):
    if j>=40:
        # Integral of smoothstep speed. Keep the eclipse and final galaxy alignment.
        x=(bounds[j]+u*(bounds[j+1]-bounds[j])-edit_bounds[j])/(edit_bounds[j+1]-edit_bounds[j])
        start,end=[(1.,.28),(.28,.21),(.21,.15),(.15,.065)][j-40]
        phase=start*x+(end-start)*x**3*(1.-.5*x)
        return phase+((1. if j==43 else .5)*(1.-.5*(start+end)))
    if not 26<=j<=29:return u
    # Integral of smoothstep speed. Retain the middle of the eclipse.
    def ramp(x,w):
        y=np.clip(x/w,0.,1.)
        return w*y**3*(1.-.5*y)+max(0.,x-w)
    x=u+(bounds[j]-edit_bounds[j])/(bounds[j+1]-bounds[j])
    if j==26:return -.04+.22*x+2.1*(x-ramp(x,.395))
    if j==29:return .40+.22*x+2.36*ramp(x-.72,.28)
    return .5+.22*(x-.5)
def flight_seconds(j,u):
    return (flight_phase(j,u)-.5)*(bounds[j+1]-bounds[j])/24
def sky_roll(j,u):
    u=flight_phase(j,u)
    if j in (6,7,8):return 0.
    return .15*(u-.5)*(-1 if j%2 else 1)
def camera(j,u):
    tilt,dist=cues[j][4],cues[j][-1]
    pose=u
    u=flight_phase(j,u)
    eye=np.array([.22*sin(3.5*u+j),.135*cos(4*u-j),run_length(j)*u-.095*dist])
    view=Rotation.from_rotvec([0,0,tilt+sky_roll(j,pose)]).as_matrix()
    return eye,view,(view@sky_axis(j))[:2]
# Camera composition cannot change the musical phase.
from pulsar import phase_at
def pole_phase(i):return phase_at(i/24)
def key(j):
    return np.array([.76*(-1 if j%2 else 1),.58,-.32])/np.linalg.norm([.76,.58,.32])
def lightframe(L):
    x=np.cross([0,1,0],L);x/=np.linalg.norm(x)
    return np.stack([x,np.cross(L,x),L])

cues.extend([
('Umbra','2e447f','476fff','85ceff',-.85,.22,.19,49),
('Impact','883e47','f69737','e7c19c',.24,-.49,.29,56),
('Magnetic wind','136d89','62ffba','929fff',-.36,.57,.29,52),
('Firewalk','9f284a','ff4e25','ffca5d',.46,-.05,.22,55),
('Caldera','882662','ff382c','ffb963',-.22,.32,.03,44),
('Parallel','8259b2','ffd393','f678af',.52,-.59,.22,60),
('Sapphire','11578a','1ee5ff','98acee',-.27,.34,.26,49),
('Polar curtains','22407a','54ffd1','9e73ff',.07,-.21,.26,48),
('Perilune','9e264d','e07253','6aacff',-.57,.59,-.1,53),
('Mercury','302679','efa2ff','5ffaff',.24,-.62,.14,45),
('Dark shore','195c92','589bff','ebb4ff',-.24,.43,.18,53),
('Geysers','752037','ff6939','ffce66',.35,-.33,.24,54),
('Bismuth','422d81','6bffe1','ff96c1',-.48,.5,-.13,49),
('Traces','993977','ff9ac2','55edff',.23,-.62,.21,59),
('Blue event','352485','ff8ad1','48dbff',.38,.52,.08,47),
('Fall line','73263e','ffc488','73bbff',-.35,.3,.2,45),
('Stillness','391f47','ffaa75','6beaff',.19,.35,.11,23),
('Dust moon','273966','ffcb9d','87dcff',-.36,-.27,.07,24),
('Occultation','432b60','f681a3','91d4ff',-.18,.24,.12,27),
('Diamond','7b294d','fc5672','98cdff',.36,.44,.19,28),
('Daybreak','9a2050','ffa261','55f5ff',-.23,.37,.15,57),
('Fractals','692c8b','ff689c','a879ff',.41,-.54,.29,54),
('Lagrange','126889','70e5ff','4c99ff',-.65,.18,.19,59),
('Prismatic','66267b','ffbe5b','95e7ff',.59,-.51,.14,55),
('Scarlet sea','a32146','ff462c','ffcb72',-.49,.15,.25,62),
('Borealis','194595','2dfdda','d149f5',.48,-.46,.31,59),
('Magnetar','691f53','ff77a3','73e6ff',-.12,.15,-.05,48),
('Ringshine','192472','69e4ff','bb84ff',.39,.53,.21,56),
('Subduction','83333a','ff993e','be65ee',-.53,-.35,.04,54),
('Corona','723366','ffdfbe','73cbff',.29,.24,.18,45),
('Twilight','56234d','f38d59','7ddcff',-.32,.27,.04,31),
('Penumbra','31255d','ff8073','82bcff',.2,.06,.06,24),
('Far side','1e2557','e398c2','66daff',.17,-.1,.02,19),
('To Voyager','24244d','ffb66e','79ccff',.16,-.27,.02,17)])
# Projected centre, radius and ring inclination for a distant orthographic orbit.
def orbit(j,u,src):
    u=flight_phase(j,u)
    a,b,z,i,r={
      18:(-.87,.48,.57,.17,.34),20:(.67,.70,.67,.29,-.41),21:(-.24,-.63,.52,.02,.17),
      23:(.56,-.62,.46,.115,-.32),25:(.14,1.16,.94,.135,-.14),
      26:(-.13,.035,.217,.106,.27),27:(.51,-.18,.412,.31,-.39),
      28:(.17,.07,.359,.185,.21),29:(.025,.015,.442,.067,-.23),
      30:(-.155,-.05,.278,.26,.24),31:(.72,.54,.56,.13,.19),
      32:(-.71,-.11,.29,.45,-.46),33:(.34,-.64,.55,.29,.19),
      34:(.57,.42,.24,.245,.23),35:(-.51,.29,.168,.19,-.23),
      37:(-.31,.12,.325,.43,-.55),38:(-.05,.07,.14,.2,.44),
      39:(.14,.015,.35,.32,-.28),40:(-.21,-.02,.33,.31,.29),
      41:(.026,.019,.35,.21,.14),42:(.02,.03,.29,.185,.29),
      43:(-.09,.03,.231,.145,.29)
    }.get(j,(0.,0.,0.,0.,0.))
    x=a+(.5-u)*.165*(-1 if j%2 else 1)
    y=b+.056*(u-.5)
    z*=.88+.27*u
    i+=.095*(u-.5)
    if j==26:i=.033+.146*u
    if j==28:x=src[0]+.43*(u-.53);y=src[1]-.074
    if j==29:x=src[0]-.26-.34*u;y=src[1]-.06
    if j==41:x=src[0]+.53*(u-.5);y=src[1]+.06
    if j==42:
        x=-.3+.28*u;y=.72-.11*u
        z=.79+.16*u
        i=.071+.055*u;r=-.31
    if j==43:
        v=(j-42+u)*.5
        x=.08-.32*v;y=.015
        z=.24+.08*v
        i=.24-.14*v;r=.29
    return (x,y,z,i),r

