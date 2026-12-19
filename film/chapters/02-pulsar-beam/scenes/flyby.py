"""Reblock only the near rubble. Visibility comes from perspective, never from a timed mask."""
import numpy as np
from scipy.spatial import cKDTree
from scipy.spatial.transform import Rotation
from timeline import camera,bounds,run_length
from flight import route
from pathlib import Path
import json
from functools import lru_cache

# -2 and -1 are the last two opening takes. Keep hero-only passages quiet.
shots=(-2,-1,1,2,4,5,6,7,9,15,18,19,22,23,24,25,30,32,33,36,37,39)
def limits(j):
    return { -2:(739,858),-1:(858,1011) }[j] if j<0 else tuple(map(int,bounds[j:j+2]))
def pose(j,i):
    a,b=limits(j)
    u=(i-a)/(b-a)
    if j>=0:return camera(j,u)
    src,eye,*_=route(j+5,u,(i-.5*(a+b))/24)
    return eye,np.eye(3),src
@lru_cache(None)
def layout():
    return json.loads(Path('flybys.json').read_text())
def apply(j,groups):
    if j not in shots:return
    for event in layout()[str(j)]:
        q=groups[event['group']][event['index']]
        assert np.allclose(q[0,6:9],event['from'],atol=1.e-5)
        q[:,6:9]=event['origin']
        q[:,:3]*=event['scale']
        if j>=0:
            q[:,14]*=event['scale']
            q[:,15]=-100.-event['speed']

def speeds(j,origins):
    v=np.zeros(len(origins))
    if j in shots:
        for entry in layout()[str(j)]:
            rows=(origins==np.array(entry['origin'],dtype='f')).all(1)
            assert rows.any()
            v[rows]=entry['speed']
    return v

def plan(j,groups):
    a,b=limits(j)
    hits=[(int(f),kind,float(t)) for t,f,kind,score,flux in np.loadtxt('drums.tsv',dtype=str)
          if a+2<=int(f)<b-1 and (j!=-1 or int(f)<905)]
    rng=np.random.default_rng(14270+j)
    times=np.arange(733 if j==-2 else a,b+.25,.5)
    poses=[pose(j,i) for i in times]
    eyes=np.array([p[0] for p in poses])
    focal=1.55 if j<0 else 1.47
    rays=np.array([v.T@np.r_[src,focal] for _,v,src in poses])
    rays/=np.linalg.norm(rays,axis=1)[:,None]
    span=(times-(a+b)*.5)/24
    step=np.linalg.norm(np.diff(eyes,axis=0),axis=1).max()
    # Existing electrodes and the whole path of each discharge stay reserved.
    anchors=[];channels=[]
    if j in (19,22,32):
        import relay
        for item in relay.entries(j):
            anchors.extend([item[2][0],item[3][0]])
            for age in range(-1,6):
                channels.extend([p for p,_ in relay.curve(j,item[0]+age,item)])
    bolts=cKDTree(np.vstack(channels)) if channels else None
    stones=[];boxes=[];shapes=[]
    drift=.07*np.sqrt(1+.45**2)*max(abs(span)) if j<0 else 0.
    for g,group in enumerate(groups[:2]):
        for k,q in enumerate(group):
            h=q[0,6:9].astype(float)
            r=np.max(np.linalg.norm(q[:,:3],axis=1))
            loose=q[0,12]==0 if j<0 else abs(q[0,15]-.13)<1.e-6 and len(q)<120
            if not loose and (j<0 or r>2.1):
                tri=q[:,:3].reshape(-1,3,3).astype(float)
                mid=tri.mean(axis=1)
                pad=np.linalg.norm(tri-mid[:,None],axis=2).max()
                if j<0:
                    _,_,h,R,*_=route(j+5,0.,0.)
                    mid*=R;pad*=R;r*=R
                    spins=np.array([route(j+5,(i-a)/(b-a),t)[4] for i,t in zip(times[::4],span[::4])])
                else:spins=Rotation.from_rotvec(span[::4,None]*q[0,9:12]).as_matrix()
                pad+=max(np.linalg.norm(np.diff(spins,axis=0),axis=(1,2)),default=0.)*r*.55
                shapes.append((h,r,cKDTree(mid),pad,spins))
                continue
            idx=len(boxes)
            boxes.append([*h,r+drift])
            if not loose or any(np.linalg.norm(h-h0)<.001 for h0 in anchors):continue
            closest=abs(eyes[:,2]-h[2]).argmin()
            if h[2]<eyes[0,2]+.75 or h[2]>eyes[-1,2]+4.:continue
            d=np.linalg.norm(h[:2]-eyes[closest,:2])
            # Rank foreground by apparent size, with priority for actual near misses.
            priority=r/max(d,.1)/(1.+.15*d)
            stones.append((priority,g,k,idx,float(r)))
    boxes=np.array(boxes)
    assert len(stones)>=len(hits),(j,len(stones),len(hits))
    stones.sort(reverse=True)
    # One near silhouette per attack. Keep the other rocks in the belt.
    schedule=[(*h,False) for h in hits]
    chosen=[]
    moving=np.zeros(len(boxes))
    cruise=(eyes[-1,2]-eyes[0,2])/(span[-1]-span[0])
    prism=np.array([route(4,(i-a)/(b-a),t)[-2] for i,t in zip(times,span)]) if j==-1 else None
    for _,_,_,idx0,_ in stones[:len(hits)]:boxes[idx0,3]=-100.

    for (frame,kind,seconds,twin),(_,g,k,idx,r) in zip(schedule,stones):
        q=groups[g][k]
        eye,view,src=pose(j,frame)
        base=.07*np.array([np.cos(q[0,11]),np.sin(q[0,11]),.45]) if j<0 else np.zeros(3)
        dt=(frame-(a+b)*.5)/24
        # Project onto two invisible lanes. Instrument determines side.
        # The beat is the centre crossing the same horizontal level, with
        # the rest of the flyby continuing below the frame under perspective.
        sign=-1 if kind=='kick' else 1
        for attempt in range(2400):
            speed=cruise*rng.uniform(.72,1.06)*(.68 if attempt>110 else 1.)*(.5 if attempt>350 else 1.)*(.44 if attempt>800 else 1.)*(.23 if attempt>1200 else 1.)
            velocity=base.copy()
            velocity[2]-=speed
            if attempt>1200 or attempt in (45,105,160,240,355,450,625,750,900,1080):sign=-sign
            # Preserve beat height but distribute azimuth; avoid repeated lanes.
            sx=sign*rng.uniform(.15,.495)
            if attempt<180 and any(abs(sx-e['screen'][0])<.094 for e in chosen[-2:]):continue
            sy=-.302
            z=rng.uniform(3.85,5.55) if attempt<32 else rng.uniform(2.9,6.45) if attempt<350 else rng.uniform(3.,9.)
            p=eye+view.T@np.array([sx*z/focal,sy*z/focal*9/16,z])-velocity*dt
            ratio=rng.uniform(.147,.179) if kind=='kick' else rng.uniform(.12,.15)
            if attempt>85:ratio*=.82
            if attempt>230:ratio*=.78
            if attempt>1200:ratio*=.8
            size=ratio*z/focal
            gap=size+drift+.055
            # Continuously swept spheres, including moving/moving encounters.
            delta=boxes[:,:3]-p
            dz=np.maximum(0.,abs(delta[:,2])-abs(moving-speed)*max(abs(span)))
            if np.any((boxes[:,3]>0)&((dz*dz+np.sum(delta[:,:2]**2,1))<(boxes[:,3]+gap)**2)):continue
            world=p+span[:,None]*velocity
            if bolts and bolts.query(world)[0].min()<size+.22+speed/96:continue
            path=p+span[:,None]*velocity-eyes
            camera_gap=np.linalg.norm(path,axis=1).min()-size-.51*step-speed/96
            if j==-2:
                # Exact closest point on each half-frame segment; acceleration
                # contributes <.004 units of sagitta at the fastest part of the ramp.
                seg=np.diff(path,axis=0)
                f=np.clip(-np.sum(path[:-1]*seg,axis=1)/np.sum(seg*seg,axis=1),0.,1.)
                camera_gap=np.linalg.norm(path[:-1]+f[:,None]*seg,axis=1).min()-size-.004
            if camera_gap<.39:continue
            length=(path*rays).sum(1)
            if np.any((length>0)&(np.linalg.norm(path-length[:,None]*rays,axis=1)<size+.04+length*.014)):continue
            blocked=False
            for h,bound,tree,pad,spin in shapes:
                distance=np.linalg.norm(world[::4]-h,axis=1)
                reach=gap+speed/24
                which=distance<bound+reach
                if not which.any():continue
                pts=np.einsum('ij,ijk->ik',world[::4][which]-h,spin[which])
                if tree.query(pts)[0].min()<pad+reach:
                    blocked=True;break
            if blocked:continue
            if j<0:
                # Never cut through the moving prism or the virtual light.
                if j==-1:
                    if (np.linalg.norm(path-prism,axis=1)<size+1.4+.11+speed/96).any():continue
                if np.min(np.linalg.norm(path-np.r_[src*48/1.55,48],axis=1))<size+1.8:continue
            break
        else:raise ValueError(('no safe lane',j,frame))
        boxes[idx]=[*p,size+drift]
        moving[idx]=speed
        chosen.append(dict(frame=frame,seconds=seconds,kind=kind,paired=twin,group=g,index=k,side=sign,
                           origin=p.tolist(),speed=float(speed),ratio=float(speed/cruise),scale=float(size/r),radius=float(size),camera_gap=float(camera_gap),
                           screen=[float(sx),float(sy)],**{'from':q[0,6:9].tolist()}))
    print(j,len(stones),len(hits),len(chosen),flush=True)
    return chosen

if __name__=='__main__':
    import strata,formations
    data={}
    for j in shots:
        if j<0:
            formations.scene(j+5,arrange=lambda chunks:data.update({j:plan(j,[chunks])}))
        else:
            strata.build(j,arrange=lambda m:data.update({j:plan(j,m.blocks)}))
    Path('flybys.new.json').write_text(json.dumps(data,indent=1))
    Path('flybys.new.json').replace('flybys.json')
