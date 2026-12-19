"""Export camera takes from the film's Python renderer without recording rendered pixels."""
from pathlib import Path
import sys,numpy as np,os,gzip,json,re,subprocess as sp,struct
import moderngl as gl
from PIL import Image
root=Path(__file__).resolve().parent
dest=root/'Film/02'
dest.mkdir(parents=True,exist_ok=True)
os.chdir(root.parent/'Track02')
sys.path.insert(0,os.getcwd())
programs=[]
class Uniform:
 def __init__(self,p,k):self.p,self.k=p,k
 def write(self,b):self.p[self.k]=np.frombuffer(b,'f')
 value=property(None,lambda self,v:self.p.__setitem__(self.k,v))
class Prog:
 def __init__(self,vertex_shader='',fragment_shader=''):
  self.v,self.f,self.val=vertex_shader,fragment_shader,{}
  self.idx=len(programs)
  programs.append(self)
 def __contains__(self,k):return bool(re.search(r'\b'+k+r'\b',self.v+self.f))
 def __getitem__(self,k):return Uniform(self,k)
 def __setitem__(self,k,v):self.val[k]=np.asarray(v,'f').reshape(-1)
 def release(self):pass
 def run(self,*a):pass
class Slot:
 def __init__(self,size=None,*args,**kw):
  self.size=size;self.b=args[1] if len(args)>1 else None
 def use(self,*a):pass
 def release(self):pass
 def bind_to_image(self,*a,**k):pass
 def build_mipmaps(self,*a):pass
 def clear(self,**k):pass
 def read(self,**k):pass
 def write(self,b,**k):self.b=b
class Buffer(Slot):
 def __init__(self,b=None,**kw):self.b=b
class VA:
 def __init__(self,p,attrs):self.p=p;self.buf=attrs[0][0] if attrs else None
 def render(self,**kw):
  if recording:
   label=names.get(self.p,'rim')
   if label in ('arc','strike'):meshes.append((label,np.frombuffer(self.buf.b,'f').reshape(-1,8 if label=='arc' else 5)))
   if label in ('geo','cast') and j in [16,17] and self.buf not in fixed and not any(t=='trans' for t,_ in meshes):
    meshes.append(('trans',np.frombuffer(self.buf.b,'f').reshape(-1,16)))
   if label=='rim' and 'projection' not in self.p.val:return
   draws.append((label,self.p.val.copy()))
 def release(self):pass
class Context:
 texture=texture3d=framebuffer=simple_framebuffer=depth_texture=Slot
 buffer=Buffer
 vertex_array=VA
 program=Prog
 def compute_shader(self,*a):return Prog()
 def enable(self,*a):pass
 disable=memory_barrier=copy_framebuffer=enable
gl.create_standalone_context=lambda **kw:Context()
recording=False
import passage as p,scanner as s,voyage as v
names={pr:n for n,pr in dict(titleSky=s.sky,stone=s.rock,title=s.final,stoneShadow=s.caster,glow=s.glow_shader,mist=s.scatter,beltSky=p.sky,belt=p.rock,beltShadow=p.caster,prism=p.lens,strike=p.strike,sky=v.bg,arc=v.arc,geo=v.geo,cast=v.cast,bloom=v.glow,post=v.post,focus=s.titleFocus.p).items()}
shader={n:[pr.v,pr.f] for pr,n in names.items()}
names[p.beltFocus.p]=names[v.lens30.p]='focus'
bounds=[0]+list(p.belt_edit[:-1])+list(map(int,v.edit_bounds))
def js(a):return json.dumps(a,separators=(',',':'),allow_nan=False).encode()
def save(file,b):
 path=dest/file
 tmp=path.with_suffix('.part')
 tmp.write_bytes(gzip.compress(b,3))
 tmp.replace(path)
 print(file,round(len(b)/1e6,1),round(path.stat().st_size/1e6,2),flush=True)
def export():
 for name,tx in [('mineral',s.stone),('veil',s.veil),('silk',p.silk),('atlas',p.atlas),('glyph',v.scriptDSS),('letters',s.text),('clouds',v.assets[1]),('moon',v.assets[4])]:
  im=Image.frombytes('RGB',tx.size,tx.b)
  if name in ('letters','glyph'):im.save(dest/(name+'.png'))
  else:im.save(dest/(name+'.jpg'),quality=94,subsampling=0)
 save('cloud.bin',s.cloud.b)
 h=v.terrain
 save('terrain.bin',np.asarray(h,'<f2').tobytes())
 (dest/'programs.json').write_bytes(js(dict(shaders=shader,bounds=bounds,terrain=list(h.shape),noise=s.cloud.size)))
 sp.run(['ffmpeg','-y','-v','error','-i',str(v.track),'-map','0:a:0','-c:a','aac','-b:a','320k',str(dest/'02.m4a')],check=True)
def block(k):
 global recording,draws,j,meshes,fixed
 j=k-6
 recording=False
 data=bytearray()
 def raw(b):
  b=bytes(b);offset=len(data);data.extend(b)
  return [offset,len(b)]
 def mesh(a,rotary=False,terrain=False):
  a=np.asarray(a,dtype='<f4')
  if not a.size:return None
  rows,cols=a.shape
  # Common film sheets share quad corners. Remove duplicates without changing normals.
  if terrain:
   h,w,smooth=(84,20,.84) if j==17 else (240,880,.87) if j in (13,21) else (190,499,.78)
   g=a.reshape(-1,h,w,6,cols)
   grid=np.empty((len(g),h+1,w+1,cols),'f')
   for corner,dy,dz in [(0,0,0),(1,1,0),(2,0,1),(5,1,1)]:
    grid[:,dy:h+dy,dz:w+dz]=g[:,:,:,corner]
   grid[:,:,:,3:6]=0
   a=grid.reshape(-1,cols)
   quad=[h,w,smooth]
  elif rotary:
   b=a.reshape(-1,40,68,6,cols)[:,[0,10,20]]
   a=np.concatenate([b[:,:,:,0],b[:,:,[-1],2]],axis=2).reshape(-1,cols)
   quad='lathe'
  elif rows%6==0 and np.array_equal(a[2::6],a[3::6]) and np.array_equal(a[1::6],a[4::6]):
   a=a.reshape(-1,6,cols)[:,[0,1,2,5]].reshape(-1,cols);quad=True
  else:quad=False
  return [cols,quad,*raw(a.view('u1').reshape(len(a),-1).T.tobytes())]
 geom={};tex={}
 def add(label,buf,n):
  if buf:geom[label]=mesh(np.frombuffer(buf.b,'f').reshape(-1,n),terrain=label=='a' and j in (13,14,20,21,34))
 if k==0:add('a',s.mesh,13)
 elif k<6:
  va=p.chunks(k-1)[0];add('a',va.buf,16)
  if k==5:
   for pr in programs:
    if 'uniform vec4 lamp;' in pr.v:shader['vent']=[pr.v,pr.f]
    if 'uniform mat3 projection;' in pr.v:shader['rim']=[pr.v,pr.f]
   add('rim',next(x.cell_contents for x in p.rim_pass.__closure__ if isinstance(x.cell_contents,VA)).buf,3)
   (dest/'rim.json').write_bytes(js({n:shader[n] for n in ('rim','vent')}))
 else:
  obj=v.prepare(j);fixed=set()
  for n,group in zip('agw',obj):
   if group:fixed.add(group[0].buf);add(n,group[0].buf,16)
  if j in (14,20,34):tex['ground']=raw(v.ground.b)
  if j in (12,17,20,34,35):tex['curtains']=raw(v.curtains.b)
  if j in (13,21):tex['canyon']=raw(v.canyon.b)
 recording=True
 frames=[];layouts=[];keys={}
 for i in range(bounds[k],bounds[k+1]):
  draws=[];meshes=[]
  if k<6:p.take(i)
  else:v.frame(j,i,obj)
  frame=[]
  for n,values in draws:
   layout=(n,tuple((q,len(z)) for q,z in values.items()))
   if layout not in keys:keys[layout]=len(layouts);layouts.append(layout)
   frame.append([keys[layout],*raw(np.concatenate(list(values.values())).astype('f').tobytes() if values else b'')])
  dynamic=[[n,mesh(z,k==22 and n=="trans",k==23 and n=="trans")] for n,z in meshes]
  frames.append([frame,dynamic])
 header=js(dict(layouts=layouts,frames=frames,geom=geom,tex=tex))
 save(f'take{k}.bin',struct.pack('<I',len(header))+header+data)
if __name__=='__main__':
 if sys.argv[1]=='init':export()
 for k in range(int(sys.argv[2]),int(sys.argv[3])):
  if sys.argv[1]=='resume' and (dest/f'take{k}.bin').exists():continue
  block(k)
