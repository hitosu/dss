"""Travelling lights in Frozen tide, in the rotating frame of Run.torrent."""
from timeline import bounds,edit_bounds,camera
from pathlib import Path
import numpy as np
from math import sin,cos,pi
notes=[]
side=1
for row in Path(__file__).with_name('drums.tsv').read_text().splitlines()[1:]:
    sec,f,kind,*_=row.split()
    f=int(f)
    if not edit_bounds[8]<=f<edit_bounds[9]: continue
    lane=0 if kind=='kick' else side
    if lane:side=3-side
    notes.append((f,lane))
def lamps(i):
    out=np.zeros((5,4),'f')
    dt=(i-.5*(bounds[8]+bounds[9]))/24
    h=0
    for f,k in notes:
        age=(i-f)/24
        if not -.12<age<1.32:continue
        eye=camera(8,(f-bounds[8])/(bounds[9]-bounds[8]))[0]
        z=eye[2]+(19 if f in (2123,2170,2220) else (17,16.7,17.3)[k])+age*(39,45,42)[k]
        if z>=101:continue
        d=-1.15*2*pi*((z-48)/107+.5)+2*pi*k/3
        r=5.71+.38*sin(2*d)
        a=d-.06*dt
        power=min(1,1+age/.12,(101-z)/8,(1.32-age)/.43)*np.exp(-.88*max(age,0))
        out[h]=(r*cos(a),r*sin(a),z,power)
        h+=1
    return out
