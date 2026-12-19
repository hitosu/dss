import numpy as np,gzip, pathlib
folder=pathlib.Path('tmp/complete')
assert len(list(folder.glob('*.gz')))==50
for path in sorted(folder.glob('*.gz')):
 a=np.frombuffer(gzip.decompress(path.read_bytes()),'<f4')
 out=pathlib.Path('full8/assets')/(path.stem+'.gz')
 if out.exists():continue
 at=0;blocks=[];last={}
 def read(n,cols=1,key=None):
  global at
  v=a[at:at+n*cols].view('u4').reshape(n,cols);at+=n*cols
  if key!=None:
   if key in last and last[key].shape==v.shape:z=v^last[key]
   else:z=v
   last[key]=v
  else:z=v
  blocks.append(z.T.copy().ravel())
  return v.view('f')
 def count():return int(read(1)[0,0])
 for i in range(int(path.stem),min(int(path.stem)+96,5280)):
  a0=read(208)
  read(int(a0[50,0]),12)
  n=count();read(n//(12 if 5<=a0[7,0]<=7 else 8),12 if 5<=a0[7,0]<=7 else 8,'fx')
  read(count(),8,'lamps')
  n=count()
  if n>=0:read(n,17)
  for k in range(3):
   n=count();read(n,17);read(n,4,k)
 assert at==len(a)
 data=np.concatenate(blocks).view('u1').reshape(-1,4).T.tobytes()
 out.write_bytes(gzip.compress(data,compresslevel=4))
 print(out.name,len(data),out.stat().st_size,flush=True)
