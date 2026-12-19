import numpy as np,soundfile as sf
from scipy.signal import correlate,resample_poly,find_peaks
from scipy.ndimage import gaussian_filter1d as blur,percentile_filter
from pathlib import Path
music=next(Path('../..').glob('*Remastered/*04 Relic*.flac'))
def read(p):
 x,r=sf.read(p,dtype='float32')
 return resample_poly(x.mean(1),12000,r)
if __name__=='__main__':
 m=read(music)
 bank={p.stem:read(p) for p in Path('../refs/Relic Radio Waves Stems').glob('*.flac')}
 full=sum(bank.values())
 def match(t,x):
  s=int((t-3)*12000);w=m[s:s+72000];l=max(0,s-60000)
  q=x[l:s+132000]
  v=correlate(q,w,mode='valid')
  i=abs(v).argmax()
  return (i+l-s)/12000,v[i]/max(1e-6,np.linalg.norm(w)*np.linalg.norm(q[i:i+len(w)]))
 keys=np.arange(5,321,7)
 offsets=np.array([match(t,full) for t in keys])
 np.savetxt('Align.tsv',np.c_[keys,offsets],fmt='%.7f',delimiter='\t',header='master_s\tstem_lag_s\tcorrelation')
 print(offsets[::4],flush=True)
 ok=offsets[:,1]>.32
 base=np.arange(len(m))
 data={'mix':m}
 for name,x in bank.items():
  data[name]=np.interp(base+12000*np.interp(base/12000,keys[ok],offsets[ok,0]),np.arange(len(x)),x).astype('f')
 np.savez('analysis.npz',**data)
 for t in range(0,323,5):
  print(t,*[round(1000*np.std(x[t*12000:t*12000+60000])) for x in data.values()])

