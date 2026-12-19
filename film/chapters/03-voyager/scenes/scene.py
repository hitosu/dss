"""Run with Blender in Track03. Imports the same object-space facets and camera keys as render.py."""
import bpy,numpy as np
from pathlib import Path
from mathutils import Matrix
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
atlas=bpy.data.images.load(str(Path('Materials.png').resolve()));atlas.pack()
receiver=bpy.data.images.load(str(Path('Receiver.png').resolve()));receiver.pack()
sc=bpy.context.scene
sc.render.resolution_x=3840;sc.render.resolution_y=2160;sc.render.resolution_percentage=100;sc.render.fps=24;sc.frame_end=5833
data=np.load('Hull.npy')
points,idx=np.unique(data[:,:3],axis=0,return_inverse=True)
me=bpy.data.meshes.new('Surveyor • assembled')
me.from_pydata(points.tolist(),[],idx.reshape(-1,3).tolist())
ob=bpy.data.objects.new('VOYAGER',me);sc.collection.objects.link(ob)
for name,rgb in zip(('Cobalt','Graphite','Titanium','Kapton','Porcelain','Telemetry','Optics','Receiver'),[(.014,.029,.08),(.022,.031,.046),(.11,.15,.23),(.85,.39,.044),(.8,.76,.65),(.03,.64,1.),(.01,.17,.3),(.25,.42,.55)]):
 mat=bpy.data.materials.new(name);mat.diffuse_color=(*rgb,1.);mat.use_nodes=True
 bs=mat.node_tree.nodes.get('Principled BSDF');bs.inputs['Base Color'].default_value=(*rgb,1.)
 bs.inputs['Metallic'].default_value=.68 if name in ('Titanium','Kapton') else .17
 if name=='Cobalt':
  tex=mat.node_tree.nodes.new('ShaderNodeTexImage');tex.image=bpy.data.images.load(str(Path('Print.png').resolve()));tex.image.pack()
  mat.node_tree.links.new(tex.outputs[0],bs.inputs['Base Color'])
 else:
  tex=mat.node_tree.nodes.new('ShaderNodeTexImage');tex.image=receiver if name=='Receiver' else atlas
  mat.node_tree.links.new(tex.outputs[0],bs.inputs['Base Color'])
 me.materials.append(mat)
uv=me.uv_layers.new()
mapping=np.load('UV.npy')
for f,row in zip(me.polygons,data[::3]):
 f.material_index=int(row[-1])
 if f.material_index==0:
  for l in f.loop_indices:
   x,y,z=me.vertices[me.loops[l].vertex_index].co
   uv.data[l].uv=(x/2.71+.5,y/.86+.5)
 else:
  for l in f.loop_indices:
   u,v=mapping[l];uv.data[l].uv=(float(u),1.-float(v))
c=bpy.data.cameras.new('36 mm gate');c.lens=32.76;c.clip_start=.03
cam=bpy.data.objects.new('Camera',c);sc.collection.objects.link(cam);sc.camera=cam;cam.rotation_mode='QUATERNION'
for n,mm in enumerate(np.load("Focal.npy")):
 if n==0 or mm!=last:
  if n:c.keyframe_insert(data_path='lens',frame=n)
  c.lens=float(mm);c.keyframe_insert(data_path='lens',frame=n+1)
 last=mm
c.clip_end=5000.
prev=None
for row in np.load('Camera.npy'):
 i=int(row[0]);cam.location=row[1:4];q=Matrix(row[4:].reshape(3,3).tolist()).transposed().to_quaternion()
 if prev:q.make_compatible(prev)
 prev=q;cam.rotation_quaternion=q
 cam.keyframe_insert(data_path='location',frame=i+1);cam.keyframe_insert(data_path='rotation_quaternion',frame=i+1)
for line in Path('Voyage.tsv').read_text().splitlines()[1:]:
 i,name=line.split('\t');sc.timeline_markers.new(name,frame=int(i)+1)
bpy.ops.object.light_add(type='SUN',location=(1,4,4),rotation=(-.47,.63,.14));bpy.context.object.data.energy=4.
sc.frame_set(158)
bpy.ops.wm.save_as_mainfile(filepath=str(Path('Voyager.blend').resolve()))
