import bpy as b,numpy as np,os,sys,bmesh
from mathutils import Matrix,Vector
from math import *
from pathlib import Path
base=Path(__file__).resolve().parent
os.chdir(base)
b.ops.wm.read_factory_settings(use_empty=True)
s=b.context.scene
s.render.engine='CYCLES'
p=b.context.preferences.addons['cycles'].preferences
p.compute_device_type='OPTIX';p.get_devices()
for d in p.devices:d.use=d.type=='OPTIX';print(d.name,d.use)
s.cycles.device='GPU';s.cycles.samples=24;s.cycles.use_denoising=True;s.cycles.max_bounces=8;s.cycles.transmission_bounces=6
s.view_settings.view_transform='Standard'
s.world=b.data.worlds.new('Sky');s.world.color=(.055,.08,.095)
s.render.resolution_x=s.render.resolution_y=1100
s.render.image_settings.file_format='PNG'
def obj(name,data):
 o=b.data.objects.new(name,data);s.collection.objects.link(o);return o
cam=s.camera=obj('First Contact',b.data.cameras.new('35mm'));cam.data.lens=29.7
def mat(n,c,m=.0,r=.32,e=0):
 global tree,bs
 a=b.data.materials.new(n);a.use_nodes=True;tree=a.node_tree;bs=tree.nodes.get('Principled BSDF')
 for k,v in [('Base Color',(*c,1)),('Metallic',m),('Roughness',r),('Emission Color',(*c,1)),('Emission Strength',e)]:bs.inputs[k].default_value=v
 return a
def node(n):return tree.nodes.new('ShaderNode'+n)
def link(a,t):tree.links.new(a,t)
def tex(n):
 t=node('TexImage');t.image=b.data.images.load(str((base/n).resolve()),check_existing=True);return t
def mesh(n,v,f,ma,uv=None):
 g=b.data.meshes.new(n);g.from_pydata(v,[],f);g.update()
 o=obj(n,g);g.materials.append(ma)
 if uv is not None:
  u=g.uv_layers.new();u.data.foreach_set('uv',np.array([uv[i.vertex_index] for i in g.loops],'f').ravel())
 return o
def pos(x,y,d):return Vector(((x-.5)*d/ .825,(.5-y)*d/.825,-d))
def light(name,v,power,col,size,target):
 a=b.data.lights.new(name,'AREA');a.energy=power;a.color=col;a.shape='DISK';a.size=size
 o=obj(name,a);o.location=v;o.rotation_euler=(Vector(target)-Vector(v)).to_track_quat('-Z','Y').to_euler()
sky=mat('Original sky',(0,0,0),e=1);link(tex('sky6000.png').outputs[0],bs.inputs['Emission Color']);bs.inputs['Specular IOR Level'].default_value=0
mesh('Orbit',[pos(x,1-y,80) for x,y in [(0,0),(1,0),(1,1),(0,1)]],[(0,1,2,3)],sky,[(0,0),(1,0),(1,1),(0,1)])
root='../../Track01_R5/'
a=np.load(root+'frames.npy')[3394];F,R,U=a[3:12].reshape(3,3);M=np.array([R,U,-F]);Q=M@a[13:].reshape(3,3);P=-M@a[:3]+np.array([0,-.32,.55])
light('Solar key',(-10,10,-20),2400,(1,.83,.54),5,P)
light('Limb',(6,4,-29),2460,(.36,.9,1),4,P)
light('Bounce',(-7,-6,-15),470,(1,.49,.31),4,P)
v=np.load(root+'probe.npy')
for k,c in enumerate([(.85,.65,.37),(.25,.76,.56),(.055,.032,.042),(.8,.37,.085),(1,.22,.016),(1,.38,.03),(0,0,0),(.16,.085,.042)]):
 q=v[v[:,6]==k]
 if not len(q):continue
 ma=mat('Probe '+str(k),c,.54,.34,2 if k in (4,5) else 0)
 xyz=q[:,:3];x,y,z=xyz.T;uv=np.stack([abs(x)*1.4 if k==1 else np.arctan2(x,z)*3.18,y*1.74+(.23*abs(x) if k==1 else 0)],1)
 if k in [0,1,7]:
  brick=node('TexBrick');link(node('TexCoord').outputs['UV'],brick.inputs[0]);brick.offset=0
  for j,val in [(1,(*c,1)),(2,(*[i*.64 for i in c],1)),(3,(.026,.014,.008,1)),(4,1),(5,.014),(7,0),(8,1),(9,1)]:brick.inputs[j].default_value=val
  link(brick.outputs[0],bs.inputs[0])
  bump=node('Bump');bump.invert=True;bump.inputs['Distance'].default_value=.009;link(brick.outputs[1],bump.inputs['Height']);link(bump.outputs[0],bs.inputs['Normal'])
 o=mesh('Probe '+str(k),xyz.tolist(),np.arange(len(q)).reshape(-1,3).tolist(),ma,uv)
 o.data.polygons.foreach_set('use_smooth',np.ones(len(q)//3,bool));o.data.normals_split_custom_set_from_vertices(q[:,3:6].tolist())
 o.matrix_world=Matrix.Translation(P)@Matrix(Q).to_4x4()
def noise(col):
 t=node('TexNoise');t.inputs['Scale'].default_value=5;t.inputs['Detail'].default_value=8
 ramp=node('ValToRGB');ramp.color_ramp.elements[0].position=.34;ramp.color_ramp.elements[0].color=(.01,0,.003,1);ramp.color_ramp.elements[1].position=.69;ramp.color_ramp.elements[1].color=(*col,1)
 link(t.outputs[0],ramp.inputs[0]);return ramp.outputs[0]
for i,(x,y,h,tilt) in enumerate([(579,497,108,10),(607,480,106,13),(632,483,80,12),(660,473,94,16),(688,468,143,14),(712,482,190,12),(739,474,195,8),(772,501,134,4),(800,482,105,-3),(825,507,118,-10),(849,467,145,-14),(879,479,139,-16),(905,445,95,-19)]):
 d=32+(i%3)*3
 ma=mat('Ruby '+str(i),(.32,.001,.032),.48,.17,1.25 if i==7 else .48)
 exec(Path('ruby.py').read_text(encoding='utf-8-sig'))
 vs=[(.153*w*cos(a+t),z,.17*w*sin(a+t)) for z,w,t in [(-1,.13,.1),(-.63,.86,0),(-.21,.99,.02),(.43,1,.04),(.71,.78,.16),(1,.055,.1)] for a in np.arange(5)*2*pi/5+i]
 g=b.data.meshes.new('Shard');bm=bmesh.new()
 for pt in vs:bm.verts.new(pt)
 bmesh.ops.convex_hull(bm,input=list(bm.verts));bm.to_mesh(g);bm.free()
 o=obj('Visitors',g);g.materials.append(ma);o.location=pos(x/1000,y/1000,d);o.scale=(h*d/1650,)*3;o.rotation_euler.z=radians(tilt)
 bevel=o.modifiers.new('Polished','BEVEL');bevel.width=.003;bevel.segments=3
light('Silver strip',(13,6,-27),820,(1,.77,.9),3,(10,0,-34))
light('Ice strip',(3,-3,-32),730,(.4,.78,1),2,(11,0,-34))
exec(Path('type.py').read_text(encoding='utf-8-sig'))
def render(n):
 s.render.filepath=str(base/(n+'.png'));b.ops.render.render(write_still=True)
exec(Path('finish.py').read_text(encoding='utf-8-sig'))
exec(Path('jet.py').read_text(encoding='utf-8-sig'))
if '--final' in sys.argv:exec(Path('save.py').read_text(encoding='utf-8-sig'))
else:render('Jet')

