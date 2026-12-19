from pathlib import Path
import sys,os,subprocess as sp
def plate():
 dest=Path(__file__).resolve().parent/'Work'
 k=int(sys.argv[1]); w=int(sys.argv[2]); stamps=sys.argv[3:]
 path=dest.parents[2]/('Track01_R5' if k==1 else 'Track%02d'%k)
 os.chdir(path);sys.path.insert(0,str(path))
 f=['','render','voyage','render','render','film','render6','life7','chapter'][k]+'.py'
 sys.argv=[f,'board' if k!=8 else 'check','still']
 if k==1:sys.argv[1]=str(w)
 original=Path.read_text
 def adapt(self,*a,**kw):
  src=original(self,*a,**kw)
  if self.suffix=='.py':
   for old in ('(1152,648)','(3840,2160)','(960,540)'):src=src.replace(old,str((w,w*9//16)))
  if self.name=='molecule.vert':src=src.replace('q.y/.5625,0,1','q.y/.5625-.132,0,1')
  if self.name=='pair.glsl':src=src.replace('vec2 screen=(uv-.5)*vec2(2.,1.125);','vec2 screen=(uv-vec2(.5,.45))*vec2(2.,1.125)*1.52;')
  if self.name=='near.frag':src=src.replace('vec2 q=(uv-.5)*vec2(2.,1.125);','vec2 q=(uv-vec2(.5,.41))*vec2(2.,1.125);')
  return src
 Path.read_text=adapt
 src=Path(f).read_text(encoding='utf-8-sig')
 if k==1:src=src.replace('size,samples=4','size,samples=0') if w>6000 else src
 if k==3:src=src.replace('q.xy*focal*vec2(1.,1.77777778)','q.xy*focal*vec2(1.,1.77777778)*.81+vec2(.145,-.05)*z')
 if k==4:src=src.replace('el,tip=scene(i)','el,tip=scene(i); f*=.76')
 if k==5:src=src.split('\nif proof:')[0]
 if k==6:src=src.split('ids=list(map')[0]
 if k==7:src=src.split('\nif proof:')[0]
 if k==8:src=src.split("if sys.argv[1]=='windtest':")[0]
 g=dict(__file__=str(path/f),__name__='sleeve')
 exec(compile(src,f,'exec'),g)
 from PIL import Image
 import numpy as np
 for st in stamps:
  i=round(float(st)*24)
  if k in [1,3]:im=g['frame'](i)
  if k==2:
   j=int(np.searchsorted(g['edit_bounds'],i,'right')-1)
   im=g['frame'](j,i,g['prepare'](j),True)
  if k==4:im=g['frame'](i,True)
  if k in [5,6]:
   j=int(np.searchsorted(g['cuts'],i,'right')-1)
   mode=g['plans'][j][1]
   name=('array' if mode==11 else 'pair' if mode in (1,7,8,9) else 'worlds') if k==5 else ('near' if j<=5 or j in (12,13,14,15) else 'deep')
   g['p'],g['draw']=g['shader'](name)
   im=g['frame'](j,i)
  if k==7:im=g['frame7'](i/24)
  if k==8:im=g['render'](i)
  if isinstance(im,bytes):im=Image.frombytes('RGB',g['size'],im).transpose(Image.Transpose.FLIP_TOP_BOTTOM)
  print(k,st,im.size,flush=True)
  if w<3000:im.save(dest/f'p{k}_{st}.jpg',quality=95)
  else:im.save(dest/f'art{k}_{st}.png',compress_level=2)
if __name__=='__main__':plate()
