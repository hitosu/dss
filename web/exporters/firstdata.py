import os,sys,re,subprocess,gzip
from pathlib import Path
out=Path("first/assets").resolve();out.mkdir(exist_ok=True,parents=True)
capture=Path('actors1.py').read_text()
os.chdir('../Track01_R5');sys.path.insert(0,os.getcwd())
os.environ['DSS_TEST_NOZZLE']='1'
s=Path('render.py').read_text()
exec(s[:s.index('c=g.create')].replace(',moderngl as g','')+s[s.index('mesh=np.load'):s.index('W=int')])
from ice import Ice
from scipy.spatial.transform import Rotation
exec(capture)
data=[];motes=[];idx=[0]
for i in range(8304):
 a=frames[i];j=int(np.searchsorted(ends,i,side='right'))
 start,name,mode,begin,end,shape,lens=shots[j];u=(i-start)/(ends[j]-start)
 exec(s[s.index(' anchor=next'):s.index(" sky['skyMatrix']")].replace('\n ','\n').strip())
 exec(s[s.index(' x,y,rad'):s.index(" sky['world']")].replace('\n ','\n').strip())
 intensity=float(.76*score[i,0]+.24*melody[i].max());sustain=float(thrust[i])
 exec(s[s.index(' lag=np'):s.index(" post['trail']")].replace('\n ','\n').strip())
 exec(skycode);exec(departure)
 visitors.perform(i,j,u,a,intensity,mode,sustain)
 counts.append(len(records))
 post['reply']=0.
 exec(scan);planetXY=x,y;exec(spotscode);x,y=planetXY
 portrait=j in (24,29,36)
 shade=np.exp(-((u-.5)/.21)**2) if mode==2 else 1.-(.8*u**4 if j==31 else 0.)
 pad=lambda ar:np.pad(ar.reshape(-1,3),((0,0),(0,1))).flatten()
 row=np.r_[pad(a[:12]),mode,u,41 if j==40 else max(j,3),intensity,shade,a[12],i/24,sustain,pad(a[13:].reshape(3,3).T),pad(basis.T),x/lens,y/lens,rad/(lens*lens+x*x+y*y)**.5,angle,sx/lens,sy/lens,score[i,0],score[i,1],melody[i],pad(discs[i][:9]),np.column_stack([offsets[:,0],offsets[:,2],-offsets[:,1],plume[np.maximum(i-lag,0)]]).flatten()]
 assert row.size==172,row.shape
 row[3]=star_curve[i]
 exec(s[s.index(' def project(v):'):s.index(' lensPass=convert')].replace('\n ','\n').strip())
 focus,aperture=focus_settings(i,j,a,u)
 data.append(np.r_[row,emitter,waves[i],focus,
  post['pathEnds'].value,post['emitter'].value,post['reply'].value,post['target'].value,len(spots),
  pos.flatten(),score[i,10],float(not portrait),aperture,float(i<8267 and not portrait)])
 if j>=3:
  a0,a1=(7848,8304) if j>=40 else (start,ends[j])
  if i==a0:ice=Ice(frames[a0:a1],xyz[a0:a1],1280)
  m=ice.sample(i-a0)
  if len(m):
   spread=np.hypot(m[:,5],aperture/3*3.15*np.clip((focus/m[:,4]-.95)/2.,0,1))
   m[:,6]*=(m[:,5]/spread)**1.35
   m[:,5]=spread
  if len(m):motes.append(m);idx.append(idx[-1]+len(m));continue
 idx.append(idx[-1])
print('max draw',max(np.diff(counts)),np.shape(data),np.shape(records),max(np.diff(idx)))
for n,v in [('calls',records),('counts',counts),('params',data),('probe',np.load('probe.npy')),('dust',np.vstack(motes)),('offset',idx)]:
 b=np.array(v,dtype='<f4').tobytes();print(n,len(b));(out/(n+'.gz')).write_bytes(gzip.compress(b,4))
exec(s[s.index('rng=np'):s.index('gr=c.texture')])
import shutil
shutil.copyfile('ProbeEnamel.png',out/'letters.png')
Image.fromarray(np.clip(n*39+128,0,255).astype('u1')).save(out/'grain.png')
for name in ('MothSilk','Atlas','Pelagic','Tourmaline','IrisBlue','Nacre','WhaleFin','../Track08/Glyphs'):
 im=Image.open(name+'.png').convert('RGB');im.thumbnail((2048,2048));im.save(out/(Path(name).name+'.jpg'),quality=96,subsampling=0)
for f,k in [('Weather','clouds'),('Nebula','nebula'),('Veil','veil'),('../Covers/Orbit/PNG_6000/00 HITOSU - Deep Space Surveillance','cover')]:
 im=Image.open(f+'.png').convert('RGB');im.thumbnail((3072,3072));im.save(out/(k+'.jpg'),quality=96,subsampling=0)
subprocess.run(['ffmpeg','-v','error','-y','-i',str(next(Path('../..').glob('*Remastered/*01 Deep*.flac'))),'-map','0:a','-t','346','-c:a','aac','-b:a','320k',str(out/'01.m4a')],check=True)


