import numpy as np
from scipy.spatial import cKDTree
def fibres():
 rng=np.random.default_rng(618)
 points=rng.uniform([-4.8,-3.,-4.],[4.8,3.,3.],(1900,3))
 points=points[np.linalg.norm(points,axis=1)>.59]
 points[0]=0
 edges=np.array(list(cKDTree(points).query_pairs(.63)))
 a,b=points[edges[:,0]],points[edges[:,1]]
 # Seeds at junctions, plus folded sheets of galaxies near intercluster ridges
 count=226
 v=np.linspace(0.,1.,count)[None,:,None]
 tube=b[:,None]-a[:,None]
 p=a[:,None]+v*tube
 shape=(len(a),1,3)
 bend=rng.normal(0,.043,shape)
 dev=rng.normal(0,1,p.shape)
 taper=np.sin(np.pi*v)
 path=p+taper*bend+.014*np.sin(v*8)*taper*rng.normal(size=shape)
 sample=path+dev*(.004+.014*taper)*rng.exponential(.86,p.shape[:2]+(1,))
 rows=sample.reshape(-1,3)
 streams=np.c_[rows,rng.random(len(rows)),np.tile(v.ravel(),len(a))]
 nodes=np.c_[points,1+rng.random(len(points)),np.zeros(len(points))]
 return np.vstack([streams,nodes]).astype('f4')

