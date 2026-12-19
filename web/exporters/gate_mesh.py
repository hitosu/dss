import bpy,json
from pathlib import Path
s=bpy.context.scene
dest=Path(__file__).resolve().parent
shards=[]
for o in sorted(s.objects,key=lambda o:o.name):
 if o.name.startswith('Visitors'):
  o.hide_render=True
  g=o.data;g.calc_loop_triangles()
  shards.append([[round(c,6) for c in o.location],[[round(c,6) for c in (o.matrix_world@v.co-o.location)] for v in g.vertices],[list(f.vertices) for f in g.loop_triangles]])
assert len(shards)==13
(dest/'Film/shards.js').write_text('export const shards='+json.dumps(shards,separators=(',',':'))+';')
bpy.data.collections['Lettering'].hide_render=True
s.render.resolution_x=s.render.resolution_y=2048
s.render.resolution_percentage=100
s.cycles.samples=10
p=bpy.context.preferences.addons['cycles'].preferences
p.compute_device_type='OPTIX';p.get_devices()
for d in p.devices:d.use=d.type=='OPTIX'
s.cycles.device='GPU'
s.render.filepath=str(dest/'tmp/gatebase.png')
bpy.ops.render.render(write_still=True)
