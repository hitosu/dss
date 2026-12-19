"""Replay the chapter's original camera, score and draw decisions without a rasterizer."""
from pathlib import Path
import os,sys,numpy as np,moderngl as gl,json,re,gzip,subprocess
from PIL import Image
root=Path(__file__).resolve().parent
out=root/'Film/03'
out.mkdir(exist_ok=True)
os.chdir(root.parent/'Track03')
sys.path.insert(0,os.getcwd())
class Uni:
 def __init__(self,p,k):self.p,self.k=p,k
 def write(self,b):self.p[self.k]=np.frombuffer(b,'f')
 value=property(None,lambda self,v:self.p.__setitem__(self.k,v))
class Prog:
 def __init__(self,vertex_shader,fragment_shader):
  self.src=[vertex_shader,fragment_shader];self.values={}
  self.keys=set(re.findall(r'\b\w+\b',vertex_shader+fragment_shader))
 def __contains__(self,k):return k in self.keys
 def __getitem__(self,k):return Uni(self,k)
 def __setitem__(self,k,v):self.values[k]=np.asarray(v,'f').reshape(-1)
class VA:
 def __init__(self,p,attrs):self.p=p;self.data=attrs[0][0] if attrs else None
 def render(self,**kw):commands.append((names[self.p],self.p.values.copy()))
class Slot:
 def __init__(self,*args,**kw):self.args=args
 def use(self,*a):pass
 def clear(self,**kw):pass
 def read(self,**kw):pass
 def build_mipmaps(self,*a):pass
class Context:
 texture=depth_texture=framebuffer=simple_framebuffer=Slot
 buffer=staticmethod(lambda b:b)
 vertex_array=VA
 program=Prog
 def enable(self,*a):pass
 disable=enable
gl.create_standalone_context=lambda **kw:Context()
import render as r,route
names={r.sky:'space',r.cast:'cast',r.hull:'ship',r.field:'debris',r.final:'develop',r.lens_program:'lens'}
def js(f,data):(out/f).write_text(json.dumps(data,separators=(',',':')),encoding='utf8')
js('programs.json',dict(shaders={v:k.src for k,v in names.items()},bounds=list(map(int,route.frames))))
def save(f,data): (out/(f+'.bin')).write_bytes(gzip.compress(data,5))
save('hull',r.mesh);save('rocks',r.rocks.data)
def picture(n,im,limit=2048):
 if im.width>limit:im=im.resize((limit,round(im.height*limit/im.width)),Image.Resampling.LANCZOS)
 if n=='ringMap':im=im.getchannel('A')
 if n in ('label','ringMap'):im.save(out/(n+'.png'))
 else:im.save(out/(n+'.jpg'),quality=95,subsampling=0)
def fromtex(n,t):
 sz,c,b=t.args[:3]
 picture(n,Image.frombytes({1:'L',3:'RGB',4:'RGBA'}[c],sz,b),4096 if n in ('ringMap','earthCloud','nightMap') else 2048)
for n,t in zip(['emblem','label','last',None,'weather','cloud','rock','skyTex'],r.tex):
 if n:fromtex(n,t)
for n,t in zip(['tiles','receiver','dustMap'],[r.tiles,r.receiver,r.dust]):fromtex(n,t)
for n,t in zip(['p0','p1','p2','p3','weatherInk','valles','earthCloud','nightMap','ringMap','jove'],r.bind.__defaults__[0]):fromtex(n,t)
import ast
node=next(n for n in ast.walk(ast.parse(Path('maps.py').read_text())) if isinstance(n,ast.Assign) and getattr(n.targets[0],'id',None)=='names')
for j,n in enumerate(ast.literal_eval(node.value)):
 picture('planet'+str(j),Image.open(n+'.jpg').convert('RGB'),4096)
r.bind=lambda *a:None
frames=[];layouts=[];payload=bytearray();bodies=[]
for i in range(route.frames[-1]):
 commands=[];r.frame(i);ops=[]
 for name,vals in commands:
  if name=='space':
   bodies.append([int(vals[v][3]) for v in ['primary','secondary']])
  layout=(name,tuple((k,len(v)) for k,v in vals.items()))
  if layout not in layouts:layouts.append(layout)
  ops.append([layouts.index(layout),len(payload)//4])
  payload.extend(np.concatenate(list(vals.values())).astype('f').tobytes())
 frames.append(ops)
save('score',payload)
save('frames',json.dumps(dict(frames=frames,layouts=layouts,bodies=bodies),separators=(',',':')).encode())
music=next(Path('../..').glob('*Remastered/*03 Voyager.flac'))
subprocess.run(['ffmpeg','-v','error','-y','-i',str(music),'-map','0:a:0','-af','apad,atrim=end=243.041666667','-c:a','aac','-b:a','320k',str(out/'03.m4a')],check=True)
print(len(frames),len(layouts),len(payload))
