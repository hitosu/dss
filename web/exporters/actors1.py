from visitors import Visitors
from types import SimpleNamespace
import textwrap
class Uniform:
 def __init__(self):self.value=0
 def write(self,b):self.value=np.frombuffer(b,'f')
class Program(dict):
 def __missing__(self,k):self[k]=Uniform();return self[k]
 def __setitem__(self,k,v):
  if not isinstance(v,Uniform):v=SimpleNamespace(value=v)
  super().__setitem__(k,v)
class Recorder:
 def program(self,**kw):return Program()
 def texture(self,*args,**kw):return SimpleNamespace(build_mipmaps=lambda:None,use=lambda i:None)
 def buffer(self,v):return v
 def vertex_array(self,p,bindings):
  v=bindings[0][0]
  # Preserve triangle winding and all UV/material splits
  pts,ix=np.unique(v,axis=0,return_inverse=True)
  print('mesh',len(geo),len(pts),len(v))
  geo.append((pts.astype('<f4'),ix.astype('<u4').flatten()))
  return SimpleNamespace(render=record)
geo=[];records=[];counts=[0];post=Program()
def record():
 v=lambda name:visitors.p[name].value
 r=[*v('center'),v('radius'),*v('turn'),v('species'),v('localTime'),v('flowerTime'),*v('keyDir'),v('bearing'),*v('starPos'),*v('flowerPos'),*v('bellWorld'),*v('tune'),v('keyGlow'),0]
 assert len(r)==32,len(r)
 records.append(r)
visitors=Visitors(Recorder(),'')
for k,n in [('flowerPos',2),('bellWorld',4)]:visitors.p[k].value=[0]*n
for key in ('emitter','target'):post[key].value=(0,0,20)
post['pathEnds'].value=(0,0,0,0)
def section(a,b):return compile(textwrap.dedent(s[s.index(a):s.index(b,s.index(a))]),'render.py','exec')
skycode=section(' light=current'," sky['tilt']")
departure=section(' if j==41:\n  def locate',' shade=np.exp')
scan=section(' if visitors.target is not None:', ' # Source is fixed')
spotscode=section(' spots=sorted'," post['lantern']")
exec(s[s.index('def focus_settings'):s.index('projector=c.program')])
W=3840
with gzip.open(out/'life.gz','wb',compresslevel=3) as g:
 for verts,ix in geo:
  g.write(np.array([verts.size,ix.size],'<u4').tobytes());g.write(verts.tobytes());g.write(ix.tobytes())
