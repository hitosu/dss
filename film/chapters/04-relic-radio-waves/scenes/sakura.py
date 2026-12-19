"""Root flowering cherries on the actual summits of the salt terraces."""
from route import *
rng=np.random.default_rng(391)
rand=rng.uniform
mesh=np.load('Lake.npy')
peaks=mesh[mesh[:,0,6]==8,2,:3][2::51]
wood=[]; foliage=[]
def radial(a):return X*cos(a)+Z*sin(a)
def limb(a,b,r,s):
 d=unit(b-a);v=unit(np.cross(d,Z));w=np.cross(d,v)
 ring=[v*cos(q)+w*sin(q) for q in np.arange(7)*tau/7]
 for i,x in enumerate(ring):
  y=ring[i-1]
  wood.extend([(a+x*r,b+x*s,a+y*r),(b+x*s,b+y*s,a+y*r)])
def twig(a,b,r):
 c=(a+b)*.5+radial(rand(0,tau))*np.linalg.norm(b-a)*.105
 limb(a,c,r,.69*r);limb(c,b,.7*r,.35*r)
def spray(c,r):
 # Each blade has a fixed origin, local corners and a release phase.
 for k in range(density):
  d=unit(rng.normal(size=3));p=c+r*d*A([1,.59,1])*rand(.33,1.13)
  a=rand(0,tau);u=radial(a);v=radial(a+pi/2)
  w=rand(.068,.155)*size*(73/density)**.39
  l=w*(Y*rand(-.85,.79)+u*rand(.68,1.24))
  b=v*w*rand(.47,.78)
  h=w*.24*Y
  seed=rand(.001,.999)
  # Two hinged faces along the midrib. The shader interpolates UVs per face.
  for off in (-l,-l+b+h,l,-l+b+h,l+b+h,l,-l,l,-l-b+h,l,l-b+h,-l-b+h):
   foliage.append((*p,*off,21,seed))
def cherry(idx,scale,rot):
 global size
 size=scale
 base=peaks[idx].astype(float)
 tris=mesh[mesh[:,0,6]==8,:,:3].astype(float)
 ab=tris[:,1:]-tris[:,:1]
 basis=ab[:,:,[0,2]].transpose(0,2,1)
 good=abs(np.linalg.det(basis))>1e-9
 uv=(np.linalg.inv(basis[good])@(base[[0,2]]-tris[good,0][:,[0,2]])[:,:,None])[:,:,0]
 hit=(uv.min(axis=1)>=-1e-5)&(uv.sum(axis=1)<=1.00001)
 base[1]=max((tris[good,0,1]+(uv*ab[good,:,1]).sum(axis=1))[hit])
 print(idx,base)
 def pt(x,y,z=0):return base+size*(x*radial(rot)+y*Y+z*radial(rot+pi/2))
 for j in range(6):limb(pt(0,.17),pt(.51*cos(j*1.047),-.17,.51*sin(j*1.047)),.105*size,.018*size)
 a=pt(0,-.32);b=pt(-.18,.68);c=pt(.14,1.37);d=pt(.05,1.99)
 limb(a,b,.22*size,.153*size);limb(b,c,.16*size,.128*size);limb(c,d,.125*size,.084*size)
 for i in range(8):
  angle=rot+i*2.4
  r=radial(angle)
  root=b if i==0 else c if i<4 else d
  end=base+size*(r*rand(1.28,2.09)*(1.-.065*i)+Y*(1.68+.22*i+rand(-.23,.22)))
  elbow=root+.60*(end-root)-Y*.23*size
  twig(root,elbow,.097*size);twig(elbow,end,.059*size)
  for j in range(4):
   h=elbow if j==0 else end
   tip=h+size*(radial(angle+(j-2)*1.41)*rand(.36,.78)+Y*rand(.17,.71))
   twig(h,tip,.032*size)
   for k in (-1,1):
    bud=tip+size*(radial(angle+j+k*1.51)*rand(.18,.45)+Y*rand(.12,.38))
    twig(tip,bud,.014*size)
    spray(bud,size*rand(.32,.60))
from planting import groves
for idx,scale,rot,density in groves:cherry(idx,scale,rot)
v=np.array(wood)
n=np.cross(v[:,1]-v[:,0],v[:,2]-v[:,0]);n/=np.linalg.norm(n,axis=1)[:,None]
w=np.concatenate([v,np.repeat(np.column_stack([n,np.full(len(v),20),np.zeros(len(v))])[:,None,:],3,axis=1)],2)
np.save('Sakura.npy',np.concatenate([w,np.array(foliage).reshape(-1,3,8)]).astype('f'))
