import numpy as np
def setup(c,gl,root):
 P=c.program(vertex_shader=(root/'hall.vert').read_text(encoding='utf-8-sig'),fragment_shader=(root/'hall.frag').read_text(encoding='utf-8-sig'))
 P['paint']=6
 def mesh(nx,ny,items):
  points=np.stack(np.meshgrid(np.linspace(0,1,nx+1),np.linspace(0,1,ny+1)),axis=-1)
  ids=np.arange(points.size//2).reshape(ny+1,nx+1)[:-1,:-1].reshape(-1,1)+np.array([0,1,nx+1,1,nx+2,nx+1])
  vao=c.vertex_array(P,[(c.buffer(points.astype('f4').tobytes()),'2f','uv'),(c.buffer(np.array(items,'f4').tobytes()),'4f 4f 4f /i','org','axis','rot')],c.buffer(ids.astype('i4').tobytes()))
  return vao,len(items)
 rng=np.random.default_rng(738)

 cables=[];globules=[];dust=[]
 # logarithmic layers between the molecular view and the nuclear interior
 for level,size in enumerate((160,430,1100,2800,6700)):
  for j in range(11):
   depth=rng.uniform(-1.48,.63)
   centre=(-1 if j%2==0 else 1)*rng.uniform(.42,1.28)
   angle=rng.uniform(-1.4,1.4)
   if level==4:
    centre,depth,angle=[(-.73,.23,.34),(.97,.34,-.21),(-.66,-.42,-.34),(.87,-.6,.45),(-.63,-.84,.92),(.95,.57,.27),(-1.05,.63,-.58),(.95,-.73,-1.),(-.48,-1.47,.04),(.72,-1.32,.82),(-1.02,-.6,-.91)][j]
   phase=rng.uniform(0,6.28)
   for strand in range(7 if level<3 else 13):
    cables.append((centre,depth,angle,6,size,phase,strand,level,rng.uniform(.6,1.3),rng.uniform(0,6.28),0,phase))
  for j in range(490):
   u=rng.uniform(-1.5,1.5,3)
   if np.linalg.norm(u[:2])<.18:continue
   r=size*(.001+.009*rng.random()**7)
   dust.append((*(size*u),4,r,r,r,size*.019,0,0,0,rng.uniform(0,72)))
 for x,y,z,r in [(5720,-880,-2450,1740),(-5600,2400,-6050,1150)]:
  globules.append((x,y,z,7,r,r*.93,r,15,.14,.34,.1,1))
  for j in range(590):
   u=rng.normal(size=3);u/=np.linalg.norm(u)
   a=r*rng.uniform(.008,.032)
   globules.append((*(np.array([x,y,z])+r*u),8,a,a,a,26,0,0,0,rng.uniform(0,96)))
 batches=[mesh(80,44,[x for x in globules if x[3]==7]),mesh(12,8,[x for x in globules if x[3]==8]),mesh(440,7,cables),mesh(10,7,dust)]
 def draw5(t,scale,shift,beat):
  if t<239:return
  P['clock']=t;P['mag']=scale;P['offset']=tuple(shift);P['beat']=beat
  c.enable(gl.DEPTH_TEST|gl.BLEND);c.blend_func=gl.ONE,gl.ONE_MINUS_SRC_ALPHA
  for m,count in batches:m.render(instances=count)
  c.disable(gl.DEPTH_TEST|gl.BLEND)
 return draw5

