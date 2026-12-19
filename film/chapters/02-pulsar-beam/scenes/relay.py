"""Discharges between triangulated banks and moving minerals. World coordinates, frames from zero."""
from timeline import *
import json
from functools import lru_cache
import arcs
# Use the measured kick to start the transfer, and the following snare
# to hit the other bank. No re-quantization against pulsar rotation.
def plasma_pairs():
    launch=None
    pairs={}
    for t,f,kind,match,power in np.loadtxt('drums.tsv',dtype=str):
        f=int(f)
        if not bounds[21]<=f<bounds[22]:continue
        if kind=='kick':launch=f
        elif launch is not None:
            assert 5<=f-launch<=15
            pairs[f]=launch
            launch=None
    return pairs
departures=plasma_pairs()
notes={14:[2915,2931,2948,2965,2982,2999,3016,3033],
       19:[3592,3626,3642,3659,3676,3693,3710],
       22:[3998,4015,4032,4049,4065,4082,4099],
       32:[5352,5369,5386,5403,5420,5437,5454,5471],
       21:list(departures)}
backbeat=(0,1,2,3,4,5,6,7,9,10,12,15,18,23,24,25,30,31,33,35,36,37,39)
for j in backbeat:
    hits=[int(f) for _,f,kind,*_ in np.loadtxt('drums.tsv',dtype=str)
          if kind=='snare' and edit_bounds[j]+1<=int(f)<edit_bounds[j+1]-1]
    notes[j]=hits
def unit(v):return v/max(np.linalg.norm(v),1e-7)
def timing(j,i):return (i-.5*(bounds[j]+bounds[j+1]))/24
def viewAt(j,i):return camera(j,(i-bounds[j])/(bounds[j+1]-bounds[j]))
def pos(obj,j,i):
    base,p,spin=obj
    return np.array(base)+Rotation.from_rotvec(np.array(spin)*timing(j,i)).apply(p)
def plan():
    return json.loads(Path('contacts.json').read_text())
@lru_cache(None)
def entries(j):
    if j==38:
        return json.loads(Path('tips.json').read_text())
    return plan()[str(j)]
def curve(j,i,item):
    frame,amp,A,B,seed=item
    a,b=pos(A,j,i),pos(B,j,i)
    axis=unit(b-a)
    side=unit(np.cross([0,0,1],axis))
    normal=np.cross(axis,side)
    l=np.linalg.norm(b-a)
    x=np.linspace(0,1,65)
    gate=np.sin(pi*x)**2
    age=i-frame
    if j==21:
        phase=seed*.26+age*.23
        s=gate*(.66*np.sin(5*x+phase)+.74*np.cos(seed))
        z=gate*(.49*np.sin(7*x-phase))
    else:
        rng=np.random.default_rng(seed)
        err=arcs.jag(np.zeros(3),np.zeros(3),64,rng,1.)
        s=(err[:,1]+.015*np.sin(32*x+age*2.1))*gate**.56*l*.79
        z=err[:,2]*gate*l*.43
    path=np.linspace(a,b,65)+s[:,None]*side+z[:,None]*normal
    paths=[(path,1.)]
    if j==21:
        for k in range(1,10):
            phase=k*2.4-13*x+.31*age
            radius=gate**.46*(.16+.027*k)*(.79+.24*np.cos(16*x+seed-k))
            paths.append((path+radius[:,None]*(np.cos(phase)[:,None]*side+np.sin(phase)[:,None]*normal),.26 if k>5 else .41))
    else:
        for k in range(4):
            idx=int(rng.integers(18,47))
            end=path[idx]+l*(side*(-1)**k*rng.uniform(.078,.20)+axis*rng.uniform(-.14,.14))
            paths.append((arcs.jag(path[idx],end,16,rng,l*.14),rng.uniform(.37,.63)))
    if j==38:
        # All five inward tips share the same local depth. Keep every offshoot in their plane.
        for p,_ in paths:
            p[:,2]=a[2]
    return paths
def relay(j,i,supplement=None):
    lamps=np.zeros((5,4),'f');ribbons=[]
    for item in ([supplement] if supplement else entries(j)):
        frame,amp,A,B,seed=item[:5]
        age=i-frame
        plasma=j==21 and not supplement
        if plasma:
            duration=frame-departures[frame]
            next_start=min((s for s in departures.values() if s>frame),default=frame+7)
            if i<departures[frame] or i>=min(next_start,frame+7):continue
        elif not -1<=age<=5:continue
        if j==38 and age==5:continue
        if supplement:
            import snare27
            paths=list(snare27.lines(j,i,item))
        else:paths=curve(j,i,item)
        if plasma:
            front=1.+age/duration
            head=np.clip(front,0.,1.)
            launch=np.exp(-(i-departures[frame])*1.8)
            # Sample the arc behind its moving front. The target only receives the pulse on arrival.
            ix=np.rint(64*np.clip(head-np.array([.56,.39,.24,.12,.021]),.018,.982)).astype(int)
            lamps[:,:3]=paths[0][0][ix]
            # A sharp contact at the receiver keeps the arrival audible through the stellar flash.
            # Trailing filaments are still free to decay along the channel.
            discharge=np.exp(-max(age,0)*np.array([.42,.42,.49,.82,1.22]))
            lamps[:,3]=amp*np.array([.23,.39,.58,.8,1.37])*discharge*(.46+.54*head)
            # A brief source spark on the kick. Keep the receiving wall dark
            # until the actual last step of the flight.
            lamps[:,3]*=.47+.53*head
            lamps[0,3]+=3.8*launch**2*amp
            if age==0:lamps[-1,3]*=1.28
        else:
            power=amp*[.16,1.,.53,.29,.14,.06,.019][age+1]
            lamps[:,:3]=paths[0][0][[4,15,32,49,60]]
            lamps[:,3]=power*np.array([1.,.68,.49,.68,1.])
        for k,(pts,width) in enumerate(paths):
            x=np.linspace(0,1,len(pts))
            if plasma:
                tail=np.clip(1.-(front-x)*.92,0.,1.)
                mask=np.clip((front-x+.05)*19,0.,1.)
                gain=amp*mask*(.15+.66*tail+1.06*np.exp(-((x-front)*9)**2))*np.exp(-max(age,0)*(.31+.59*x**4))
                gain*=.67+.33*head+2.7*launch**2
                if age==0:gain*=1.+.65*x**3
                radius=(1.+1.28*launch**2)*(2.75 if not k else 1.32)*(.56+.47*tail+.26*np.cos(17*x+k+age*.49))
            else:
                if age>3 or (age<0 and k):continue
                gain=np.full(len(pts),power)
                if age<0:gain*=np.clip(2.-3.3*x,0.,1.)
                radius=(1.-.87*x**2 if k else .9+.12*np.sin(26*x+age))*(1.07 if j==14 else .78)
            tangent=np.gradient(pts[:,:2],axis=0)
            tangent/=np.maximum(1e-7,np.linalg.norm(tangent,axis=1,keepdims=True))
            across=np.stack((-tangent[:,1],tangent[:,0]),1)
            edge=np.column_stack((pts,width*radius,gain*width**.76)).repeat(2,axis=0)
            edge=np.column_stack((edge,np.tile([-1.,1.],len(pts)),across.repeat(2,axis=0)))
            idx=np.arange(len(pts)-1)[:,None]*2+[0,1,2,1,2,3]
            ribbons.append(edge[idx.ravel()])
    return lamps,np.vstack(ribbons).astype('f') if ribbons else None

