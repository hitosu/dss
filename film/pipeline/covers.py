"""Recreate cover artwork from Blender sources and the chapter renderers."""
from pathlib import Path
import os,sys,subprocess as sp,shutil
root=Path(__file__).resolve().parents[1]
album=root/'Covers/FirstContact'
tracks=root/'Covers/Tracks'
times=['19','89','154','279','194','309','201','177.8']
def render(n,preview=False):
 blender=os.getenv('DSS_BLENDER') or shutil.which('blender') or r'C:\Program Files\Blender Foundation\Blender 5.3\blender.exe'
 scene=next((tracks/'Work').glob(f'{n:02} *.blend')) if n else album/'FirstContact.blend'
 dest=(tracks/(scene.stem+'.png') if n else album/'HITOSU_DSS_6000.png')
 if preview:dest=dest.with_name('preview_'+dest.name)
 if not dest.exists():
  code="""import bpy,sys
s=bpy.context.scene
s.render.filepath=sys.argv[-1]
s.render.resolution_percentage=100
s.render.resolution_x=s.render.resolution_y=int(sys.argv[-2])
s.render.image_settings.file_format='PNG'
if s.render.resolution_x<6000:
 s.cycles.samples=2
 s.cycles.device='CPU'
if any(i.source=='FILE' and not i.packed_file and not __import__('os').path.isfile(bpy.path.abspath(i.filepath)) for i in bpy.data.images):raise RuntimeError('Missing texture')
bpy.ops.render.render(write_still=True)"""
  tmp=dest.with_suffix('.working.png')
  sp.run([blender,'-b',scene,'-Y','--python-exit-code','1','--python-expr',code,'--','384' if preview else '6000',tmp],check=True,cwd=scene.parent)
  tmp.rename(dest)
 from PIL import Image
 with Image.open(dest) as im:
  size=384 if preview else 6000
  assert im.size==(size,size)
  im.verify()
 print('OK',dest,flush=True)
if __name__=='__main__':
 # The film pipeline already renders the album with the new wordmark.
 if '--tracks' in sys.argv:
  for n,t in enumerate(times,1):
   if not (tracks/'Work'/f'art{n}_{t}.png').exists():
    sp.run([sys.executable,'plates.py',str(n),'10672',t],cwd=tracks,check=True)
   render(n)

