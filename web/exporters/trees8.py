from pathlib import Path
import numpy as np,gzip
a=np.load('../Track04/Sakura.npy')
b=a[a[:,0,6]==20]
l=a[a[:,0,6]==21].reshape(-1,12,8)[::2].copy()
l[:,:,:3]+=l[:,:,3:6]*1.23
l[:,:,3:6]/=np.maximum(.00001,np.linalg.norm(l[:,:,3:6],axis=2,keepdims=True))
p=Path('Film/08/tower.gz')
p.write_bytes(gzip.compress(gzip.open('full8/assets/tower.gz','rb').read()+b.tobytes()+l.tobytes(),4,mtime=0))
