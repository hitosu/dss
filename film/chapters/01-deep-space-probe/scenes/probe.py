import bpy as b, numpy as np, math,os
from math import sin,cos,pi
from mathutils import Vector,Matrix
b.ops.wm.read_factory_settings(use_empty=True)
sc=b.context.scene
sc.render.fps=24;sc.frame_end=360;sc.render.resolution_x=3840;sc.render.resolution_y=2160
colors=['E7C897','328283','332733','AE7B4A','FF9B2A','FFF1BB','C53222','71553A']
mats=[]
for i,h in enumerate(colors):
 m=b.data.materials.new(['Enamel','Cerulean','Ink','Copper','Ignition','Core','Vermilion','Graphite'][i])
 m.diffuse_color=[(int(h[j:j+2],16)/255)**2.2 for j in (0,2,4)]+[1]
 mats.append(m)
root=b.data.objects.new('DSS | Kestrel',None);sc.collection.objects.link(root)
buf=[]
def surface(name,mat,pts,cols,close=True):
 rows=len(pts)//cols
 quads=[]
 for i in range(rows-1):
  for j in range(cols if close else cols-1):
   a=i*cols+j;d=i*cols+(j+1)%cols
   quads.append((a,d,d+cols,a+cols))
 me=b.data.meshes.new(name);me.from_pydata(pts,[],quads);me.update();me.calc_loop_triangles()
 obj=b.data.objects.new(name,me);sc.collection.objects.link(obj);obj.parent=root;me.materials.append(mats[mat])
 for p in me.polygons:p.use_smooth=True
 idx=np.array([p.vertices[:] for p in me.loop_triangles])
 v=np.array(pts);n=np.array([p.normal[:] for p in me.vertices])
 buf.append(np.column_stack([v,n,np.full(len(v),mat)])[idx].reshape(-1,7))
def turn(name,mat,profile,n=128,start=0,span=2*pi):
 wrap=span==2*pi
 surface(name,mat,[(r*cos(a),y,r*sin(a)) for y,r in profile for a in [start+span*i/(n if wrap else n-1) for i in range(n)]],n,wrap)
turn('Porcelain fuselage',0,[(-3.62,1.007),(-3.22,1.09),(-2.84,1.105),(-1.45,1.045),(-.3,.94),(1,.81),(2.1,.67),(3.8,.43),(4.69,.297),(5.06,.226),(5.96,.002)])
turn('Survey needle',3,[(4.68,.304),(4.85,.28),(5.03,.24),(5.99,.001)])
for j,(y,r,w,mat) in enumerate([(-3.92,.914,.32,2),(-3.88,.972,.11,7),(-3.73,1.017,.06,3),(-3.64,1.036,.15,7),(-3.48,1.062,.053,2),(-3.32,1.094,.032,3),(3.72,.451,.07,2),(3.55,.478,.04,3),(4.62,.321,.06,7),(4.92,.273,.02,2)]):
 turn('Ferrule %02d'%j,mat,[(y,r-.057),(y,r),(y+w,r+.006),(y+w,r-.046)])
turn('Nozzle',2,[(-3.92,.916),(-3.94,.68),(-3.49,.45),(-3.5,.01)])
for j in range(6):
 r=.84-j*.073;y=-3.951+.049*j
 turn('Induction %d'%j,3 if j<2 else 4,[(y+.02,r+.026),(y,r),(y,r-.033),(y+.051,r-.05)])
turn('Core',5,[(-3.72,.58),(-3.68,.001)])
for j in range(32):
 a=j*pi/16
 turn('Vane %02d'%j,7 if j%4 else 3,[(-3.94,.962),(-3.83,.998),(-3.65,1.04),(-3.51,1.06)],7,a,.136)
 turn('Petal %02d'%j,2,[(-3.96,.913),(-3.963,.818)],5,a,.042)
# Variable-chord wings, a curved swept leading edge, raised central spine.
for side in [-1,1]:
 pts=[]
 for j in range(97):
  u=j/96;w=.16+6.2*u
  lead=3.75-5.51*u**.47-.85*u
  tail=-3.37+.76*u+.4*sin(pi*u)
  for i in range(80):
   a=2*pi*i/80;v=.5+.5*cos(a)
   z=.03-.13*u+.22*sin(pi*u)-.11*sin(2*pi*u)
   thick=(.035+.23*(1-u)**2.8+.09*(1-u))*sin(a)*(.68+.53*v)
   pts.append((side*w,tail+(lead-tail)*v,z+thick*(1-u**8)))
 surface('Solar sail '+str(side),1,pts,80)
for side in [-1,1]:
 pts=[]
 for j in range(60):
  u=j/59;high=2.89 if side>0 else 2.43
  y0=-3.11+.25*u+.28*u**7
  y1=y0+(3.17*(1-u)**1.72+.51)*(1-u**14)
  for i in range(40):
   a=2*pi*i/40
   pts.append((sin(a)*(.28*(1-u)**2+.026)*(1-u**12),y0+(y1-y0)*(.5+.5*cos(a)),side*(.27+high*u)))
 surface('Dorsal' if side>0 else 'Ventral',0,pts,40)
np.save('probe.npy',np.vstack(buf).astype('f'))
cam=b.data.objects.new('Tracking camera',b.data.cameras.new('Orbit'));sc.collection.objects.link(cam);sc.camera=cam
cam.rotation_mode=root.rotation_mode='QUATERNION'
def smooth(x):
 x=min(1,max(0,x));return x*x*(3-2*x)
exec(open('blender_track.py').read())

