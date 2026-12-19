import bpy as b
from pathlib import Path
s=b.context.scene
for o in list(b.data.collections['Lettering'].objects)[-6:]:o.hide_render=True
s.render.resolution_percentage=100
s.render.resolution_x=s.render.resolution_y=6000
s.render.filepath=str(Path.cwd()/'Covers/FirstContact/art.png')
s.render.image_settings.file_format='PNG'
p=b.context.preferences.addons['cycles'].preferences
p.compute_device_type='OPTIX';p.get_devices()
for d in p.devices:d.use=d.type=='OPTIX'
s.cycles.device='GPU'
import sys
if 'preview' in sys.argv:
    s.render.resolution_percentage=10
    s.cycles.samples=2
b.ops.render.render(write_still=True)

