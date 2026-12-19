import bpy,json,numpy as np
from pathlib import Path
from bpy_extras.object_utils import world_to_camera_view
d=Path(__file__).resolve().parent/'tmp/covers'
s=bpy.context.scene
bpy.data.collections['Lettering'].hide_render=True
s.render.resolution_x=s.render.resolution_y=1600
s.render.resolution_percentage=100
s.cycles.samples=8
pr=bpy.context.preferences.addons['cycles'].preferences
pr.compute_device_type='OPTIX';pr.get_devices()
for a in pr.devices:a.use=a.type=='OPTIX'
s.cycles.device='GPU'
parts=[]
for o in s.objects:
 if o.name.startswith('Visitors'):o.hide_render=True
 if o.name.startswith(('Thrust','Plasma strands')):
  o.hide_render=True
  if o.name.startswith('Thrust'):
   data=[]
   for v in o.data.vertices:
    x,y,z=world_to_camera_view(s,s.camera,o.matrix_world@v.co)
    data.append([x,1-y,z])
   np.save(d/'jet.npy',data)
 if o.name.startswith('Probe '):
  o.data.calc_loop_triangles()
  vs=np.array([world_to_camera_view(s,s.camera,o.matrix_world@v.co)[:] for v in o.data.vertices])
  parts.append(vs[np.array([f.vertices[:] for f in o.data.loop_triangles])])
np.save(d/'probe.npy',np.concatenate(parts))
for name in ['full','back']:
 if name=='back':
  for o in s.objects:
   if o.name.startswith('Probe '):o.hide_render=True
 s.render.filepath=str(d/('1'+name+'.png'))
 bpy.ops.render.render(write_still=True)
