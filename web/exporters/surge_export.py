import subprocess as sp
import os,sys,json,gzip,subprocess,types
from pathlib import Path
import numpy as np
from PIL import Image
out=Path(__file__).resolve().parent/'Film/05'
out.mkdir(exist_ok=True)
root=out.parents[2]/'Track05'
os.chdir(root)
sys.path.insert(0,str(root))
from cut import *
code=lambda n:Path(n).read_text(encoding='utf-8-sig')
lib=code('../Track04/common.inc').replace('// SUBSTRATE',code('../Track04/substrate.inc'))
quad='#version 430\nout vec2 uv;void main(){uv=vec2((gl_VertexID<<1)&2,gl_VertexID&2);gl_Position=vec4(2.*uv-1.,0,1);}'
film=code('film.py')
exec(film[film.index('def shader'):film.index(' p=c.program')]+' return lib+code("base.glsl")+s+code(name+".glsl")')
shaders={n:[quad,shader(n)] for n in ('worlds','pair','array')}
shaders['post']=[quad,lib+code('../Track04/post.frag')]
intro=code('open5.py')
r=types.SimpleNamespace(code=code)
os.chdir(root.parent/'Track04')
exec(intro[intro.index('binary=r.code'):intro.index('program=ctx.program')])
shaders['intro']=[quad,lib+binary+lake]
(out/'programs.json').write_text(json.dumps(dict(shaders=shaders,bounds=cuts)))
exec(intro[intro.index('music=next'):intro.index('def draw(')])
os.chdir(root)
score=np.load('Beat.npy')
exec(film[film.index('ringSolo='):film.index(' for k,v in dict(T=')]+ ' return '+film.split('for k,v in ')[1].split('.items():')[0]+'\n')
source=json.loads((out.parent/'04/lake.json').read_text())
d=np.frombuffer(gzip.decompress((out.parent/'04/timeline.bin').read_bytes()),'f').reshape(7752,-1)[-1]
fields={**source['fields'],'surgeScale':4,'hit':3,'clock':1,'mode':1,'zoom':1,'roll':1}
meta={'fields':fields,'space':[],'maps':{},'images':{},'passes':[]}
rows=np.zeros((cuts[-1],sum(fields.values())),'f')
rows[:552,:len(d)]=d
for j,plan in enumerate(plans):
 meta['passes'].append('intro' if j==0 else 'array' if plan[1]==11 else 'pair' if plan[1] in (1,7,8,9) else 'worlds')
 for i in range(cuts[j],cuts[j+1]):
  a=frame(j,i) if j else dict(T=323+i/24,surgeScale=1+.042*np.array([pulse[i,k]*(1-s)+pulse[max(0,i-1),k]*s for k in (0,1) for s in (0,.336)]),hit=(bass[i],np.exp(-abs(i/24-11.04)*5),high[i]))
  start=0
  for n,num in fields.items():
   if n in a:rows[i,start:start+num]=a[n]
   start+=num
(out/'timeline.bin').write_bytes(gzip.compress(rows.tobytes(),4,mtime=0))
exec(film[film.index('files=['):film.index('for i,file')])
for n,path in zip(['gas','art','world','moon','milky','stone','valley','rangeMap','blanket','optics','plasmaAtlas','letters'],files+['../Track03/Materials.png','../Track03/Receiver.png','../Track06/Cosmos.png','Plasma.png']):
 im=Image.open(path).convert('RGB')
 if n not in ['blanket','optics']:im=im.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
 im.thumbnail((3072,3072),Image.Resampling.LANCZOS)
 im.save(out/(n+'.jpg'),quality=95,subsampling=0);meta['images'][n]=n+'.jpg'
import shutil
for n in ['sky','allSky','basin','strata','saltMap','noiseMap']:
 file=n+('.bin' if n=='noiseMap' else '.jpg')
 shutil.copyfile(out.parent/'04'/file,out/file)
 if n=='noiseMap':meta['maps'][n]=source['maps'][n]
 else:meta['images'][n]=file
(out/'lake.json').write_text(json.dumps(meta))
subprocess.run(['ffmpeg','-v','error','-y','-i',track,'-map','0:a:0','-c:a','aac','-b:a','256k','-movflags','+faststart',str(out/'05.m4a')],check=True)
