import bpy as b,numpy as np,sys,os
from pathlib import Path
base=Path(__file__).resolve().parent
os.chdir(base)
atlasRoot=base.parent/'FirstContact'
args=sys.argv[sys.argv.index('--')+1:]
N=int(args[0])
names=['','Deep Space Probe','Pulsar Beam','Voyager','Relic Radio Waves','Gravitational Surge','Dark Matter','Synthesis','Unidentified Signals']
centers=[0,.599,.5,.457,.417,.495,.5,.5,.506]
headings=[[],[('DEEP SPACE',.72),('PROBE',.464)],[('PULSAR BEAM',.84)],[('VOYAGER',.74)],[('RELIC',.41),('RADIO WAVES',.79)],[('GRAVITATIONAL',.876),('SURGE',.413)],[('DARK MATTER',.835)],[('SYNTHESIS',.774)],[('UNIDENTIFIED',.835),('SIGNALS',.533)]]
T=atlasRoot/'type.py'
atlas=b.data.images.load(str(atlasRoot/'Atlas.png'))
src=T.read_text(encoding='utf-8-sig')
exec(src[src.index('arr='):src.index('for line,width')])
old=glyph
def polygon(*pts):return np.array(pts,dtype=float)
def glyph(ch):
 if ch=='M':return [polygon((0,1),(0,0),(.206,0),(.5,.57),(.794,0),(1,0),(1,1),(.80,1),(.80,.438),(.58,1),(.42,1),(.20,.438),(.20,1))]
 if ch=='W':return [polygon((0,0),(.206,0),(.315,.60),(.438,0),(.562,0),(.685,.60),(.794,0),(1,0),(.79,1),(.607,1),(.50,.55),(.393,1),(.21,1))]
 if ch=='Y':return [polygon((0,0),(.299,0),(.5,.407),(.704,0),(1,0),(.622,.649),(.622,1),(.378,1),(.378,.649))]
 if ch=='K':return [polygon((0,0),(.262,0),(.262,.397),(.65,0),(1,0),(.501,.476),(1,1),(.63,1),(.262,.594),(.262,1),(0,1))]
 if ch=='F':return [polygon((0,0),(1,0),(.86,.226),(.285,.226),(.285,.414),(.877,.414),(.735,.637),(.285,.637),(.285,1),(0,1))]
 if ch=='B':
  def half(y,h,x,w):return [(x+w*np.cos(t),y+h*np.sin(t)) for t in np.linspace(-np.pi/2,np.pi/2,42)]
  return [np.array([(0,0)]+half(.26,.26,.699,.257)[:34]+half(.74,.26,.741,.259)[8:]+[(0,1)]),*[np.array([(.245,y-.097)]+half(y,.097,.60+u,.116)+[(.245,y+.097)])[::-1] for y,u in ((.307,0),(.693,.045))]]
 if ch=='G':
  # open bowl with a horizontal spur
  v=old('C')[0].copy()
  return [v,polygon((.54,.431),(1,.431),(1,.91),(.794,.91),(.794,.625),(.54,.625))]
 return old(ch)
def ink(name,col):
 m=b.data.materials.new(name);m.use_nodes=True
 tree=m.node_tree
 e=tree.nodes.new('ShaderNodeEmission');e.inputs[0].default_value=(*col,1)
 tree.links.new(e.outputs[0],tree.nodes.get('Material Output').inputs[0])
 return m,tree,e
def textline(line,width,cy,ht,space,material):
 x=0;items=[]
 for i,ch in enumerate(line):
  if ch==' ':x+=.53;continue
  x+={'LA':-.10,'RV':-.14,'PA':-.168,'AC':-.068,'VA':-.29,'VE':-.015,'SS':-.03,'AT':-.16,'TA':-.155,'RA':-.016,'VO':-.072,'OY':-.069,'WA':-.18,'AV':-.26,'YA':-.24}.get(line[i-1:i+1],0)
  w={'I':.43,'[':.38,']':.38,'L':1.12,'R':1.38,'A':1.39,'V':1.36,'M':1.56,'W':1.68,'K':1.26,'G':1.26,'F':1.13}.get(ch,1.25)
  items.append((ch,x,w));x+=w+space
 for ch,off,w in items:
  for ix,loops in enumerate([[c] for c in glyph(ch)] if ch=='G' else [glyph(ch)]):
   g=b.data.curves.new(ch,'CURVE');g.dimensions='2D';g.fill_mode='BOTH';g.materials.append(material)
   for loop in loops:
    spline=g.splines.new('POLY');spline.use_cyclic_u=True;spline.points.add(len(loop)-1)
    h=ht*({'[':1.21,']':1.21,'R':1.115,'V':1.045}.get(ch,1));dy=(h-ht)/2 if ch in 'RV' else 0
    for pt,(u,v) in zip(spline.points,loop):pt.co=(((off+u*w)/(x-space)-.5)*width,.5-cy-dy-(v-.5)*h,.03+ix*.001,1)
   o=b.data.objects.new(ch,g);s.collection.objects.link(o)
for ch in 'DSEPACURVILNHTO[]':glyph(ch)
for k in map(int,args[1:]):
 b.ops.wm.read_factory_settings(use_empty=True)
 s=b.context.scene;s.render.engine='CYCLES'
 p=b.context.preferences.addons['cycles'].preferences;p.compute_device_type='OPTIX';p.get_devices()
 for d in p.devices:d.use=d.type=='OPTIX'
 s.render.filter_size=1.12;s.cycles.device='GPU';s.cycles.samples=12 if N>=6000 else 16;s.cycles.use_denoising=False;s.cycles.max_bounces=0;s.cycles.use_adaptive_sampling=False
 s.render.resolution_x=s.render.resolution_y=N;s.render.resolution_percentage=100
 s.view_settings.view_transform='Standard';s.render.image_settings.color_mode='RGB';s.render.image_settings.file_format='PNG'
 s.render.image_settings.compression=30
 b.ops.object.camera_add(location=(0,0,1));s.camera=b.context.object;s.camera.data.type='ORTHO';s.camera.data.ortho_scale=1
 b.ops.mesh.primitive_plane_add(size=1)
 o=b.context.object;o.name=names[k]
 ma,tr,e=ink('Cinemascope',(1,1,1));o.data.materials.append(ma)
 plate=next((base/'Work').glob('art%d_*.png'%k))
 im=b.data.images.load(str(plate))
 node=tr.nodes.new;link=tr.links.new;tex=node('ShaderNodeTexImage');tex.image=im;tex.extension='EXTEND'
 for uv in o.data.uv_layers.active.data:uv.uv.x=centers[k]+(uv.uv.x-.5)*im.size[1]/im.size[0]
 link(tex.outputs[0],e.inputs[0])
 coord=node('ShaderNodeTexCoord');sep=node('ShaderNodeSeparateXYZ');link(coord.outputs['Generated'],sep.inputs[0])
 ramp=node('ShaderNodeValToRGB');link(sep.outputs[1],ramp.inputs[0]);r=ramp.color_ramp;r.interpolation='EASE'
 r.elements.remove(r.elements[1])
 for y,value in [(0,.095),(.064,.17),(.225,1),(.66,1),(.837 if len(headings[k])==2 else .87,.135 if k in (4,8) else .32),(1,.083)]:
  el=r.elements.new(y) if y else r.elements[0];el.color=(value,value,value,1)
 link(ramp.outputs[0],e.inputs[1])
 gold=ink('Champagne',(1,.84,.52))[0]
 textline('[DSS]',.154,.058 if k in (4,8) else .071,.024,.099,gold)
 for index,(line,width) in enumerate(headings[k]):
  ht=.065 if len(headings[k])==1 else .047 if k==5 and index==0 else .054
  textline(line,width,(.128+index*.062 if k in (4,8) else .147+index*.071),ht,.118,gold)
 textline('HITOSU',.35,.942 if k==3 else .927,.028,1.28,gold)
 if N>=6000:
  stem='%02d HITOSU - %s'%(k,names[k])
  s.render.filepath=str(base/(stem+'.png'))
  b.ops.wm.save_as_mainfile(filepath=str(base/'Work'/(stem+'.blend')),relative_remap=True)
 else:s.render.filepath=str(base/'Work'/('look%d.png'%k))
 b.ops.render.render(write_still=True)

