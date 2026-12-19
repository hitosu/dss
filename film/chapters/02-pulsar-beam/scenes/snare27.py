"""Snare contacts in local mesh coordinates. Run from Track02 to rebuild."""
from relay import *
import formations,flight
hits=[int(f) for _,f,k,*_ in np.loadtxt('drums.tsv',dtype=str) if k=='snare']
def take(f):
    return (-2 if f<858 else -1) if f<1005 else int(np.searchsorted(edit_bounds,f,'right')-1)
def view(j,f):
    if j>=0:return (*viewAt(j,f)[:2],1.47)
    a,b=formations.bounds[j+5:j+7]
    return flight.route(j+5,(f-a)/(b-a),flight.belt_time(j+5,f))[1],np.eye(3),1.55
def transform(j,f,ob):
    c,s=ob
    if j>=0:return np.array(c),Rotation.from_rotvec(np.array(s)*timing(j,f))
    a,r,seed=s
    dt=flight.belt_time(j+5,f)
    return np.array(c)+.07*dt*np.array([cos(seed),sin(seed),.45]),Rotation.from_euler('xz',[.1*seed+.14*dt,a+dt*r])
def lines(j,i,item):
    f,amp,A,B,seed,lift=item
    def end(o):
        c,R=transform(j,i,o[:2])
        return c+R.apply(o[2])
    a,b=end(A),end(B)
    rng=np.random.default_rng(seed)
    axis=unit(b-a)
    side=unit(np.cross(axis,[0,0,1]))
    L=np.linalg.norm(b-a)
    t=np.linspace(0,1,65)
    g=np.sin(pi*t)
    noise=arcs.jag(np.zeros(3),np.zeros(3),64,rng,L*.56)
    path=np.linspace(a,b,65)+g[:,None]**.65*(np.outer(noise[:,1]+.012*L*np.sin(38*t+2*(i-f)),side)+np.outer(noise[:,2]*.32,np.cross(side,axis)))
    path+=np.outer(g**.73,lift)
    yield path,1.
    for k,idx in enumerate([18,27,38,47]):
        target=path[idx]+L*(side*(-1)**k*rng.uniform(.08,.18)+axis*rng.uniform(-.1,.17))
        yield arcs.jag(path[idx],target,16,rng,L*.14),rng.uniform(.34,.56)
@lru_cache(None)
def extra():
    return {x[0]:x for name in ['snare27.json','rim28.json'] for x in json.loads(Path(name).read_text())}
def active(j,i):
    for f in range(i+1,i-6,-1):
        if f in extra() and take(f)==j:
            return extra()[f]
def generate(j,needed,edge=False):
    import strata,moderngl as gl
    if j<0:
        from flyby import speeds
        mesh=formations.scene(j+5)
        mesh=mesh[mesh[:,12]==0]
        mesh=mesh[speeds(j,mesh[:,6:9])==0]
    else:
        mesh=np.vstack([m for m in strata.build(j)[:2] if len(m)])
        mesh=mesh[mesh[:,15]>=-100]
    cuts=np.r_[0,np.flatnonzero((np.diff(mesh[:,6:12],axis=0)!=0).any(1))+1,len(mesh)]
    obs=[(m[6:9].tolist(),m[9:12].tolist()) for m in mesh[cuts[:-1]]]
    P=np.empty((len(mesh),4),'f')
    ctx=gl.create_standalone_context(require=430)
    w,h=800,450
    fb=ctx.simple_framebuffer((w,h),dtype='f4')
    prog=ctx.program(vertex_shader="""#version 430
    in vec4 p;out vec4 m;uniform mat3 R;uniform vec3 eye;uniform float focal;
    void main(){m=p;vec3 q=R*(p.xyz-eye);gl_Position=vec4(focal*q.xy*vec2(1.,1.7777778),q.z-.16,q.z);}""",fragment_shader="""#version 430
    in vec4 m;out vec4 col;void main(){col=m;}""")
    buf=ctx.buffer(reserve=P.nbytes)
    vao=ctx.simple_vertex_array(prog,buf,'p')
    fb.use();ctx.enable(gl.DEPTH_TEST)
    for f in needed:
        eye,R,F=view(j,f)
        for k,(l,r) in enumerate(zip(cuts,cuts[1:])):
            c,M=transform(j,f,obs[k])
            P[l:r,:3]=M.apply(mesh[l:r,:3])+c
            P[l:r,3]=k+1
        prog['R'].write(R.T.astype('f').tobytes());prog['eye'].value=tuple(eye);prog['focal']=F
        fb.clear();buf.write(P);vao.render()
        D=np.frombuffer(fb.read(components=4,dtype='f4'),dtype='f').reshape(h,w,4)
        z=(D[:,:,:3]-eye)@R[2]
        y,x=np.where((D[:,:,3]>.5)&(z>6)&(z<48)&(abs(np.arange(w)-400)<368)&(abs(np.arange(h)[:,None]-225)<199))
        rng=np.random.default_rng(f)
        M=40000
        a,b=rng.integers(len(x),size=(2,M))
        dx,dy=(x[a]-x[b])/400,(y[a]-y[b])/400
        length=np.hypot(dx,dy)
        az,bz=z[y[a],x[a]],z[y[b],x[b]]
        cx,cy=(x[a]+x[b])/800-1,(y[a]+y[b]-450)/800
        sign=[1,-1,-1,1,-1,1,1,-1][hits.index(f)%8]
        rank=abs(length-rng.uniform(.31,.57))+abs(cx-sign*rng.uniform(.44,.69))*.85+abs(cy-rng.uniform(-.32,.32))*.39+.041*abs(az-bz)+.012*abs((az+bz)/2-rng.uniform(10,24))
        rank+=(length<.18)*10+(abs(az-bz)>8)*5
        if edge:
            # Prefer either side, with occasional upper/lower rim discharges.
            reach=np.maximum(abs(cx),abs(cy)/.5625)
            rank=(.29*rank+abs(reach-rng.uniform(.63,.79))+.19*(cx*sign<0)
                  +.4*np.maximum(0.,.27-length)+.035*abs(az-bz))
        def endpoint(n):
            p=D[y[n],x[n]]
            ob=obs[round(float(p[3]))-1]
            c,T=transform(j,f,ob)
            return [*ob,T.inv().apply(p[:3]-c).tolist()]
        best=None
        for t in np.argsort(rank)[:180]:
            if best and rank[t]>best[0]:break
            A,B=endpoint(a[t]),endpoint(b[t])
            mid=(D[y[a[t]],x[a[t]],:3]+D[y[b[t]],x[b[t]],:3])*.5
            L=length[t]*(az[t]+bz[t])/(2*F)
            lift=unit(eye-mid)*L*rng.uniform(.16,.32)
            if j in (11,16,20,34):lift[1]+=-np.sign(mid[1])*L*.22
            if j==21:lift[0]+=-np.sign(mid[0])*L*.22
            item=[f,rng.uniform(.81,1.14),A,B,int(rng.integers(100000)),lift.tolist()]
            path=next(lines(j,f,item))[0]
            q=(path-eye)@R.T
            uv=q[:,:2]*F/q[:,2:]
            u,v=np.floor(uv*400+[400,225]).astype(int).T
            if max(abs(u-400))>380 or max(abs(v-225))>211:continue
            occluded=(D[v,u,3]>.5)&(z[v,u]<q[:,2]-.02)
            score=rank[t]+np.mean(occluded[1:-1])*6
            if edge:
                radius=np.max(abs(uv)/[1,.5625],axis=1)
                score+=max(0.,.46-radius.min())*4+np.mean(radius<.38)*2
                score+=max(0.,.58-max(abs(uv.mean(0))/[1,.5625]))*2
            if best is None or score<best[0]:best=score,item,occluded.sum(),uv.mean(0)
        print(j,f,best[2],best[3].round(2),flush=True)
        yield best[1]
    ctx.release()
if __name__=='__main__':
    import gate_arc
    old=set(gate_arc.notes+arcs.snare+[x[0] for j in notes if j!=21 for x in entries(j)]+[x[0] for x in entries(38)])
    todo=[f for f in hits if f not in old]
    data=[]
    for j in sorted(set(map(take,todo))):
        data.extend(generate(j,[f for f in todo if take(f)==j]))
        Path('snare27.json').write_text(json.dumps(data))
