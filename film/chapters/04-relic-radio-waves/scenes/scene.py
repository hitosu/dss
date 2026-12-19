import sys,bpy
from pathlib import Path
sys.path.insert(0,str(Path.cwd()))
from sequence import *
from mathutils import Matrix
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
sc=bpy.context.scene
sc.render.resolution_x=3840;sc.render.resolution_y=2160;sc.render.resolution_percentage=100;sc.render.fps=24;sc.frame_end=7752
C=A([[1,0,0],[0,0,-1],[0,1,0]])
data=np.load('Lake.npy')
tex={}
for name in ['shell','salt','pylon']:
 im=bpy.data.images.load(str(Path(name+'.png').resolve()));im.pack();tex[name]=im
mats=[]
for i,name in enumerate(['Enamel','Oxide','Steel','Lamp','Beacon','Recess','Mesh','Dial','Salt','Brine']+['Band '+str(k) for k in range(8)]):
 m=bpy.data.materials.new(name);m.use_nodes=True
 nodes=m.node_tree.nodes;link=m.node_tree.links.new
 bs=nodes.get('Principled BSDF')
 uv=nodes.new('ShaderNodeTexCoord');u=nodes.new('ShaderNodeVectorMath');u.operation='SCALE';u.inputs['Scale'].default_value=.26
 pic=nodes.new('ShaderNodeTexImage');pic.projection='BOX';pic.projection_blend=.22;pic.image=tex['salt' if i in (8,9) else 'pylon' if i<3 else 'shell']
 link(uv.outputs['Object'],u.inputs[0]);link(u.outputs[0],pic.inputs[0])
 tint=nodes.new('ShaderNodeMixRGB');tint.blend_type='MULTIPLY';tint.inputs[0].default_value=1.
 col=[(1,.92,.84),(.58,.37,.16),(.12,.14,.22),(1,.54,.12),(1,.11,.02),(.05,.06,.12),(.51,.42,.33),(.07,.14,.21),(.96,.92,1),(.44,.24,.23)][i] if i<10 else (.06,.69,1)
 m.diffuse_color=(*col,1);tint.inputs[2].default_value=(*col,1)
 link(pic.outputs[0],tint.inputs[1]);link(tint.outputs[0],bs.inputs['Base Color'])
 if i in (3,4) or i>=10:bs.inputs['Emission Color'].default_value=(*col,1);bs.inputs['Emission Strength'].default_value=1.5
 mats.append(m)
def make(name,rows):
 a=data[rows]
 pts,idx=np.unique(a[:,:,:3].reshape(-1,3),axis=0,return_inverse=True)
 me=bpy.data.meshes.new(name);me.from_pydata((pts@C.T).tolist(),[],idx.reshape(-1,3).tolist())
 for m in mats:me.materials.append(m)
 me.polygons.foreach_set('material_index',a[:,0,6].astype('i'))
 ob=bpy.data.objects.new(name,me);sc.collection.objects.link(ob)
 return ob
grove=np.load('Sakura.npy')
def orchard(name,tris,col,blade=False):
 xyz=tris[:,:,:3].copy()
 if blade:xyz+=tris[:,:,3:6]
 me=bpy.data.meshes.new(name)
 me.from_pydata((xyz.reshape(-1,3)@C.T).tolist(),[],np.arange(xyz.shape[0]*3).reshape(-1,3).tolist())
 ob=bpy.data.objects.new(name,me);sc.collection.objects.link(ob)
 mat=bpy.data.materials.new(name);mat.diffuse_color=(*col,1);me.materials.append(mat)
 if blade:
  uv=me.uv_layers.new()
  corners=np.array([(0,.5),(0,1),(1,.5),(0,1),(1,1),(1,.5),(0,.5),(1,.5),(0,0),(1,.5),(1,0),(0,0)],dtype='f')
  coords=np.tile(corners,(len(tris)//4,1));coords[:,1]=.75+.25*coords[:,1]
  uv.data.foreach_set('uv',coords.ravel())
  mat.use_nodes=True
  pic=mat.node_tree.nodes.new('ShaderNodeTexImage')
  pic.image=bpy.data.images.load(str(Path('CherryLeaf.png').resolve()));pic.image.pack()
  bs=mat.node_tree.nodes.get('Principled BSDF')
  for channel in ('Base Color','Alpha'):
   mat.node_tree.links.new(pic.outputs['Color' if channel=='Base Color' else 'Alpha'],bs.inputs[channel])
  for i,hidden in [(1,False),(1393,True),(2377,False)]:
   ob.hide_render=hidden;ob.hide_viewport=hidden
   for attr in ('hide_render','hide_viewport'):ob.keyframe_insert(data_path=attr,frame=i)
 return ob
orchard('Sakura | bark',grove[grove[:,0,6]==20],(.17,.046,.037))
orchard('Sakura | seasonal foliage proxy',grove[grove[:,0,6]==21],(.99,.48,.53),True)
# The compositing renderer uses a per-blade landing table. Keep the winter
# relief available in Blender as a keyed proxy for camera/layout checks.
snowRows=np.load('Drifts.npy')
cap=orchard('Sakura | snow drifts',snowRows,(.79,.87,1.))
cap.shape_key_add(name='Snow')
melt=cap.shape_key_add(name='Ground')
low=snowRows[:,:,:3].copy()
low[:,:,1]-=snowRows[:,:,7]
melt.data.foreach_set('co',np.asarray(low.reshape(-1,3)@C.T,dtype='f').ravel())
for sec,value in [(58.15,1.),(60.18,0.),(83.,0.),(94.,1.)]:
 melt.value=value;melt.keyframe_insert(data_path='value',frame=1+round(sec*24))
for sec,hidden in [(0,True),(58.15,False),(94,True)]:
 cap.hide_render=hidden;cap.hide_viewport=hidden
 for attr in ('hide_render','hide_viewport'):cap.keyframe_insert(data_path=attr,frame=1+round(sec*24))
group=data[:,0,7]
make('Observatory and listening buoys',group==0)
dish=make('Parabolic receiver',group==1);dish.location.z=11.5
bpy.ops.mesh.primitive_plane_add(size=1600)
lake=bpy.context.object;lake.name='Water reference plane'
mat=bpy.data.materials.new('Lake');mat.diffuse_color=(.018,.061,.105,1);mat.metallic=.94;mat.roughness=.09;lake.data.materials.append(mat)
c=bpy.data.cameras.new('36 mm');c.sensor_fit='HORIZONTAL';c.sensor_width=36;c.clip_start=.04;c.clip_end=1500
cam=bpy.data.objects.new('Camera',c);sc.collection.objects.link(cam);sc.camera=cam;cam.rotation_mode='QUATERNION'
prev=None
for j,(a,b) in enumerate(zip(cuts,cuts[1:])):
 sc.timeline_markers.new(names.get(j,shots[j][1]),frame=a+1)
 if j==26:sc.timeline_markers.new('Green limb',frame=5519)
 if j==20:sc.timeline_markers.new('Basin overhead',frame=4060)
 for i in sorted(set(range(a,b,3))|{b-1}|({4058,4059} if j==20 else set())):
  _,eye,V,shift,f,el,tip=scene(i)
  cam.location=C@eye;q=Matrix((C@V.T@np.diag([1,1,-1])).tolist()).to_quaternion()
  if prev:q.make_compatible(prev)
  prev=q;cam.rotation_quaternion=q
  c.shift_x,c.shift_y=-.5*shift;c.lens=f*18;dish.rotation_euler.x=pi/2-el
  for ob,k in [(cam,'location'),(cam,'rotation_quaternion'),(c,'lens'),(c,'shift_x'),(c,'shift_y'),(dish,'rotation_euler')]:ob.keyframe_insert(data_path=k,frame=i+1)
bpy.ops.object.light_add(type='SUN',rotation=(-.55,-1.06,.22));bpy.context.object.data.energy=3.
sc.frame_set(236)
bpy.ops.wm.save_as_mainfile(filepath=str(Path('LakeR26.blend').resolve()))

