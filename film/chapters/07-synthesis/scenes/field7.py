import numpy as np
from scipy.spatial import cKDTree
from forge import batch,hits
def field():
 rng=np.random.default_rng(485)
 out=[];cells={};extra={}
 for p in rng.uniform(-660,660,(46000,3)):
  if np.linalg.norm(p)>650 or np.linalg.norm(p)<105:continue
  if p[2]>0 and np.linalg.norm(p[:2])<67:continue
  x,y,z=np.floor(p/44).astype(int)
  if any(np.linalg.norm(p-q)<44 for i in range(x-1,x+2) for j in range(y-1,y+2) for k in range(z-1,z+2) for q in cells.get((i,j,k),())):continue
  cells.setdefault((x,y,z),[]).append(p)
  out.append([*p,rng.uniform(0,62),rng.uniform(0,6.28),rng.uniform(-.66,.66),rng.uniform(22,38),rng.uniform(-6.,5.)])
  if len(out)==4800:break
 for p in rng.uniform(-300,300,(7600,3)):
  if np.linalg.norm(p)>293 or np.linalg.norm(p)<95:continue
  if p[2]>0 and np.linalg.norm(p[:2])<44:continue
  x,y,z=np.floor(p/44).astype(int)
  if any(np.linalg.norm(p-q)<(36 if long else 26) for i in range(x-1,x+2) for j in range(y-1,y+2) for k in range(z-1,z+2) for long,grid in [(True,cells),(False,extra)] for q in grid.get((i,j,k),())):continue
  extra.setdefault((x,y,z),[]).append(p)
  out.append([*p,rng.uniform(0,62),rng.uniform(0,6.28),rng.uniform(-.54,.54),rng.uniform(16,21),rng.uniform(-7.,4.)])
 a=np.array(out,'f4')
 assert cKDTree(a[:,:3]).query(a[:,:3],k=2)[0][:,1].min()>25.99
 return a[np.argsort(np.linalg.norm(a[:,:3],axis=1))]
from visibility7 import visibility,detail
from cell7 import ribbons
def setup(c,gl,root):
 data=field()
 dist=np.linalg.norm(data[:,:3],axis=1)
 pr=c.program(vertex_shader=(root/'field7.vert').read_text(encoding='utf-8-sig'),fragment_shader=(root/'field.frag').read_text(encoding='utf-8-sig'))
 v=c.vertex_array(pr,[(c.buffer(data.tobytes()),'4f 4f /i','root','params')])
 close=c.program(vertex_shader=(root/'near7.vert').read_text(encoding='utf8'),fragment_shader=(root/'field.frag').read_text(encoding='utf-8-sig'))
 buffer=c.buffer(reserve=32*64*2*8*4)
 strip=c.vertex_array(close,[(buffer,'3f 2f 3f','pos','tex','meta')])
 def draw(t,s,p):
  visible,accent=visibility(s)
  if visible<=0:return
  pr["visible7"]=visible
  if t<=236 or t>=260:return
  n=int(np.searchsorted(dist,3.51/s))
  if not n:return
  pr['cycle']=batch(t);pr['zoom']=s;pr['t']=t;pr['pan']=tuple(p)
  pr['beat']=accent*float(np.exp(-(np.min(abs(hits-t))/.17)**2))
  c.enable(gl.BLEND|gl.DEPTH_TEST);c.blend_func=gl.ONE,gl.ONE
  c.fbo.depth_mask=False
  v.render(mode=gl.TRIANGLE_STRIP,vertices=50,instances=n)
  alpha=visible*(1-detail(s))
  if alpha>0:
   close['zoom']=s;close['beat']=pr['beat'].value
   close['opacity']=alpha*(.86-.65*min(1.,max(0.,(t-250.7)/3.3))**2*(3.-2.*min(1.,max(0.,(t-250.7)/3.3))))
   chunks=[]
   for mid,phase,seed,weight in ribbons:
    direction=np.gradient(mid[:,:2],axis=0)
    cross=np.column_stack((-direction[:,1],direction[:,0],np.zeros(len(mid))))
    cross*=4.7/np.maximum(.01,np.linalg.norm(cross,axis=1,keepdims=True))
    pos=np.stack((mid-cross,mid+cross),axis=1).reshape(-1,3)
    u=np.arange(len(mid))*.5984/.577
    st=np.column_stack((np.repeat(u,2),np.tile([-4.7,4.7],len(mid))))
    chunks.append(np.column_stack((pos,st,np.full(len(pos),phase),np.full(len(pos),seed),np.repeat(weight,2))))
   buffer.write(np.vstack(chunks).astype('f4').tobytes())
   start=0
   for chunk in chunks:
    strip.render(mode=gl.TRIANGLE_STRIP,vertices=len(chunk),first=start)
    start+=len(chunk)
  c.fbo.depth_mask=True
  c.disable(gl.BLEND|gl.DEPTH_TEST)
 return draw
if __name__=='__main__':
 a=field()
 print(len(a),np.sum(np.linalg.norm(a[:,:3],axis=1)<220))
