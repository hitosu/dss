import os,sys,json,gzip,re,subprocess
from pathlib import Path
from PIL import Image
import numpy as np
out=Path(__file__).resolve().parent/'Film/04'
out.mkdir(exist_ok=True)
os.chdir(out.parents[2]/'Track04')
sys.path.insert(0,os.getcwd())
from sequence import *
code=lambda n:Path(n).read_text(encoding='utf-8-sig')
src=code('render.py')
lib=code('common.inc').replace('// SUBSTRATE',code('substrate.inc'))
quad=src.split("quad='")[1].split("'")[0].replace('\\n','\n')
shaders={'tower':[lib+code('tower.vert'),lib+code('tower.frag')],'cast':[lib+code('tower.vert'),''],'post':[quad,lib+code('post.frag')]}
for k in ['lake','space']:shaders[k]=[quad,lib+code('binary.inc')+code(k+'.frag').replace('// DAWN',code('dawn.inc'))]
(out/'programs.json').write_text(json.dumps(dict(shaders=shaders,bounds=list(map(int,cuts)))))
if 'shader' in sys.argv:quit()
def save(k,data):(out/(k+'.bin')).write_bytes(gzip.compress(data,4,mtime=0))
meta={'space':list(names),'images':{},'maps':{}}
def image(i,n,s,rep=False):
 if isinstance(s,str):
  im=Image.open(s).convert('RGB').transpose(Image.Transpose.FLIP_TOP_BOTTOM)
  im.thumbnail((3072,3072),Image.Resampling.LANCZOS)
  im.save(out/(n+'.jpg'),quality=95,subsampling=0)
  meta['images'][n]=n+'.jpg'
 else:
  if n=='cmb':s=s[::2,::2]
  save(n,s.astype('<f2').tobytes())
  meta['maps'][n]=[s.shape[1],s.shape[0],1 if s.ndim==2 else s.shape[2]]
exec(src[src.index("image(0,'sky'"):src.index('sh=c.depth')])
im=Image.open('CherryLeaf.png');im.save(out/'cherryLeaf.png');meta['images']['cherryLeaf']='cherryLeaf.png'
geo=np.concatenate([np.load(n+'.npy') for n in ['Lake','Sakura','Drifts']]).reshape(-1,8)
meta['count']=len(geo)
save('mesh',geo.astype('<f4').tobytes());save('landing',np.load('Landing.npy').astype('<f4').tobytes())
exec(src[src.index('leafStart='):src.index("tower['leafStart']")])
meta['leaf']=int(leafStart)
exec(src[src.index("notes=np.load"):src.index('def give')])
frames=[]
def give(p,**kw):
 frames.append(dict(**kw,mirrorPass=int(kw['view'][2,1]<.65)))
part=src[src.index('def frame('):src.index(' objfb.use()')]
exec(re.sub(' for p in .*?:\n',' for p in [None]:\n',part))
for i in range(int(cuts[-1])):frame(i)
data={k:np.array([f[k] for f in frames],'f').reshape(len(frames),-1) for k in frames[0]}
meta['fields']={k:a.shape[1] for k,a in data.items()}
save('timeline',np.column_stack(list(data.values())).tobytes())
(out/'lake.json').write_text(json.dumps(meta))
music=next(Path('../..').glob('*Remastered/*04 Relic*.flac'))
subprocess.run(['ffmpeg','-v','error','-y','-i',str(music),'-map','0:a:0','-c:a','aac','-b:a','256k','-movflags','+faststart',str(out/'04.m4a')],check=True)
