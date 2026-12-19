from export import *
import gzip
from scipy.spatial import cKDTree
os.chdir(root/'Track08')
sys.path.insert(0,os.getcwd())
from life8 import *
score=np.load('voices.npy')
lead=np.load('Ensemble24.npz')['lead']

lead[:4200]=score[:4200]
folder=base/'tmp/track'
folder.mkdir(exist_ok=True)
for start in range(3336,4902,96):
 end=min(start+96,4902)
 out=folder/f'{start}.gz'
 if out.exists() and gzip.open(out).read(4):continue
 with gzip.open(folder/'current.tmp','wb',compresslevel=3) as output:
  def put(a):output.write(np.asarray(a,'<f4').tobytes())
  static=None;last={}
  for i in range(start,end):
   notes=lead[i]
   j,p,eye,V,F,items,rays,feet=scene(i,notes,False,False)
   large,small,star,lunar,night=sky20(i/24)
   sun=unit(mix(star,unit(large),lunar))
   W=frame(sun,np.zeros(3));W[2]=sun
   organs=np.array([row for g in items for row in g if row[3]==6 and row[8]==6])
   sources=organs[:,[0,2,4,10]].copy()
   parts=accompaniment24()[i]
   if j==14:
    for k,row in enumerate(sources):row[3]+=.29*(max(parts[k-1]) if k else notes[12])
   a=np.zeros((40,4),'f')
   a[33,0]=lunar; a[0]=i/24,F,p,night
   a[1]=[*eye,j];a[2:5,:3]=V.T;a[5:8,:3]=W.T
   a[8:12,:3]=sun,large,small,star
   a[12]=[*score[i,12:14],len(rays),np.linalg.norm(eye)]
   a[13:17].flat[:14]=notes[:14]
   a[17:17+len(sources)]=sources
   a[25:25+len(sources)]=organs[:,[0,1,2,4]]
   lights=[]
   for g in items:
    for x,y,z,k,r,ry,rz,b,m,hue,w,_,rx,rot,u,seed in g:
     if m==3 and k==0 and r>.012:lights.append((x,y,z,r*1.47,hue,.73+1.11*w,0,0))
     if m==6 and k==6:
      voice=parts[int(seed)-1] if j==14 and seed>0 else notes
      for l in range(6):
       ang=l*np.pi/3
       lights.append((x+.65*r*np.cos(ang),y-.36*ry,z+.66*rz*np.sin(ang),.24*r,.83,.43+.67*max(voice[l*2:l*2+2]) if j==14 else .43 if seed>0 else .43+.67*notes[l*2],0,0))
   lights=np.array(lights)
   tree=cKDTree(lights[:,:3])
   put(a);put(rays);put([len(lights)]);put(lights)
   for level,group in enumerate(items):
    g=np.asarray(group,'f').reshape(-1,16)
    if level==0:
     fixed=g[(g[:,3]==4)]
     g=g[g[:,3]!=4]
     if static is None or not np.array_equal(fixed,static):
      static=fixed.copy()
      put([len(fixed)]);put(np.column_stack((fixed,np.full(len(fixed),-1))))
     else:put([0])
    dist=np.linalg.norm(g[:,:3]-eye,axis=1)
    g=g[(g[:,3]!=4)|(dist<100)]
    ids=tree.query(g[:,:3],k=8)[1]
    assert len(g)<6000 and len(lights)<4096 and len(rays)<=128
    put([len(g)])
    data=np.asarray(np.column_stack((g,np.arange(len(g)))),'<f4').view('u4')
    if level in last and last[level].shape==data.shape:output.write((data^last[level]).tobytes())
    else:output.write(data.tobytes())
    last[level]=data
    output.write(ids.astype('<u2').tobytes())
   if i%48==0:print(i,len(rays),[len(g) for g in items],flush=True)

 (folder/'current.tmp').replace(out)
