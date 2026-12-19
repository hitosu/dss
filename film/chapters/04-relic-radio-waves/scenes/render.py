from sequence import *
from listen import music
import moderngl as gl,subprocess as sp,sys,time
from PIL import Image
import os
size=(768,432) if os.environ.get('RELIC_CHECK')=='1' else (3840,2160)
def code(n):return Path(n).read_text(encoding='utf-8-sig')
c=gl.create_standalone_context(require=430)
lib='#version 430\n'+code('common.inc').replace('// SUBSTRATE',code('substrate.inc'))
v=lib+code('tower.vert')
tower=c.program(vertex_shader=v,fragment_shader=lib+code('tower.frag'))
depth=c.program(vertex_shader=v,fragment_shader='#version 430\nvoid main(){}')
quad='#version 430\nout vec2 uv;void main(){uv=vec2((gl_VertexID<<1)&2,gl_VertexID&2);gl_Position=vec4(2.*uv-1.,0,1);}'
lake=c.program(vertex_shader=quad,fragment_shader=lib+code('binary.inc')+code('lake.frag'))
space=c.program(vertex_shader=quad,fragment_shader=lib+code('binary.inc')+code('space.frag').replace('// DAWN',code('dawn.inc')))
spaceQuad=c.vertex_array(space,[])
post=c.program(vertex_shader=quad,fragment_shader=lib+code('post.frag'))
geo=c.buffer(np.concatenate([np.load('Lake.npy'),np.load('Sakura.npy'),np.load('Drifts.npy')]).tobytes())
def vao(p):return c.vertex_array(p,[(geo,'3f 3f 1f 1f','pos','normal','material','part')],skip_errors=True)
body=vao(tower);light=vao(depth)
leafStart=3*(len(np.load('Lake.npy',mmap_mode='r'))+np.count_nonzero(np.load('Sakura.npy',mmap_mode='r')[:,0,6]==20))
tower['leafStart']=leafStart
depth['leafStart']=leafStart
landing=c.buffer(np.load('Landing.npy').tobytes())
landing.bind_to_storage_buffer(4)
sceneQuad=c.vertex_array(lake,[]);develop=c.vertex_array(post,[])
tex=[]
def image(i,n,s,rep=False):
 if isinstance(s,str):
  im=Image.open(s).convert('RGB').transpose(Image.Transpose.FLIP_TOP_BOTTOM)
  a=c.texture(im.size,3,im.tobytes())
 else:a=c.texture((s.shape[1],s.shape[0]),1 if s.ndim==2 else s.shape[2],s.astype('f').tobytes(),dtype='f4')
 a.repeat_x=rep;a.repeat_y=rep;a.build_mipmaps()
 tex.append(a);a.use(i)
 for p in [lake,tower,post,space]:
  if n in p:p[n]=i
im=Image.open('CherryLeaf.png').convert('RGBA')
leafTex=c.texture(im.size,4,im.tobytes())
leafTex.repeat_x=leafTex.repeat_y=False
leafTex.build_mipmaps();leafTex.use(19)
tower['cherryLeaf']=19
image(0,'sky','sky.png')
image(1,'alloy','shell.png',True)
image(17,'logo','RadioGold.png')
image(2,'signTex','engraved.png')
image(3,'cmb',np.load('CMB.npy'),True)
image(4,'old','FromVoyager.png')
image(5,'noiseMap',np.random.default_rng(51).random((512,512,2)),True)
image(6,'moon','../Track03/8k_moon.jpg')
image(11,'saltMap','salt.png',True)
image(12,'pylon','pylon.png',True)
image(20,'plasmaAtlas','../Track06/Cosmos.png')
image(13,'gas','Nebula.png',True)
image(16,'strata','Shelf6.png',True)
image(14,'basin','ShelfAtlas.png')
image(15,'allSky','SkyBelt.png')
image(18,'soundTrace',np.load('PathPass04.npy'))
sh=c.depth_texture((4096,4096));sh.compare_func='<=';sh.repeat_x=sh.repeat_y=False;sh.use(7)
shfb=c.framebuffer(depth_attachment=sh);tower['shadow']=7
obj=c.texture(size,4,dtype='f2');obj.filter=(gl.NEAREST,gl.NEAREST);obj.repeat_x=obj.repeat_y=False
objfb=c.framebuffer([obj],c.depth_texture(size));lake['matter']=8;post['matter']=8
hdr=c.texture(size,4,dtype='f2');hdr.repeat_x=hdr.repeat_y=False;fb=c.framebuffer([hdr]);post['full']=9
resolved=c.texture(size,4);end=c.framebuffer([resolved]);resolved.use(10)
packed=c.texture((960,3240),4);packed.bind_to_image(0,read=False,write=True)
conv=c.compute_shader('#version 430\n'+code('pack.comp'));conv['resolved']=10
notes=np.load('Notes.npy')
calls=np.zeros((7752,3),'f')
for group in [(149.59,150.24,150.96),(152.91,153.73,154.44),(165.04,165.91,166.43)]:
 for loc,t in enumerate(group):
  dt=np.arange(7752)-round(t*24)
  calls[:,loc]+=np.exp(-np.maximum(dt,0)/5.4-2.4*np.minimum(dt,0)**2)
score=np.load('Score.npy')
# Six luminous strings, repeat attacks grouped by the played pitch.
strings=np.zeros((7752,6),'f')
for row in code('Riff.tsv').splitlines()[1:]:
 sec,course,level=map(float,row.split())
 dt=np.arange(7752)-round(24*sec)
 strings[:,int(course)]=np.maximum(strings[:,int(course)],level*(dt>=0)*np.exp(-np.maximum(dt,0)/4.7))
magnetic=np.zeros((7752,12),'f')
for sec,midi,loop,hold,release in np.loadtxt('Strings18.tsv',skiprows=1):
   dt=(np.arange(7752)-round(sec*24))/24
   tail=np.clip((dt-hold)/release,0,1)
   level=(dt>=0)*(.76+.24*np.exp(-np.maximum(dt,0)/.105))*(1-tail*tail*(3-2*tail))
   magnetic[:,int(loop)]=np.maximum(magnetic[:,int(loop)],level)
kicks=[-500]*4
for row in code('Hits.tsv').splitlines()[1:]:
 n,t,kind,w=row.split()
 if kind=='kick' and float(w)>.37 and int(n)-kicks[-1]>=13:kicks.append(int(n))
kicks=np.array(kicks)
def give(p,**kwargs):
 for k,v in kwargs.items():
  if k not in p:continue
  if isinstance(v,np.ndarray) and v.ndim==2:p[k].write(v.T.astype('f').tobytes())
  else:p[k].value=tuple(v) if isinstance(v,np.ndarray) else v
def frame(i,proof=False):
 t=i/24
 j,e,V,off,f,el,tip=scene(i)
 a=score[i];b=score[min(i+9,7751)]
 night=gate(t,48,164)*(1-.46*gate(t,247,288))+.38*gate(t,298,317)
 sun=unit(A([-.5+.755*gate(t,104,159),.146+.101*night,-1.]))
 # Sun and moon move in one orbital plane. Quiet windows at the echo, riff and handoff.
 travel=gate(t,4,9)*(1-gate(t,130,140))+gate(t,186,194)*(1-gate(t,259,267))
 winter=gate(t,56,59.5)*(1-gate(t,82,100))+gate(t,196,206)*(1-gate(t,222,236))
 autumn=gate(t,52,55)*(1-gate(t,57,61))+gate(t,184,192)*(1-gate(t,196,205))
 theta=tau*(t-48.6)/8.37
 decl=.22-.52*winter
 daystar=unit(A([sin(theta),.58*cos(theta)+decl,-cos(theta)+.31*decl]))
 solarMix=gate(daystar[1],-.18,.17)
 night=(1-travel)*night+travel*(1-solarMix)
 # Switch to lunar shadows at dusk while sunlight is below the horizon
 sun=unit(sun*(1-travel)+travel*(daystar if daystar[1]>=-.06 else -daystar))
 year=A([travel,winter,autumn,t])
 h=unit(np.cross(Y,sun));solar=np.stack([h,np.cross(sun,h),sun])
 online=1-gate(t,162,166)+gate(t,248,253)
 response=gate(t,110,148)*(1-gate(t,290,301))
 for p in ([space,post] if j in names else [tower,lake,depth,post]):
  give(p,T=t,mag0=magnetic[i,:4],mag1=magnetic[i,4:8],mag2=magnetic[i,8:],riff=strings[i,:4],riffTail=strings[i,4:],year=year,daylight=daystar,call=calls[i],reply=calls[max(i-9,0)]*online,phase=(i-cuts[j])/(cuts[j+1]-cuts[j]),s0=notes[i,:4],s1=notes[i,4:8],s2=notes[i,8:12],note=notes[i,12:],waveAge=(i-kicks[np.searchsorted(kicks,i,side="right")-np.arange(1,5)])/24,shot=j,eye=e,view=V,shift=off,F=f,el=el,source=tip,ant=tip-11.5*Y,sun=sun,solar=solar,night=night,onAir=online,answer=response,drums=a[:4],mel=a[4:8],vox0=a[8:12],vox1=a[12:16],low=a[16:20]*online,high=a[20:24]*online,echo0=b[16:20],echo1=b[20:24])
 objfb.use();objfb.clear(0,0,0,0,depth=1)
 if j in names:
  c.disable(gl.DEPTH_TEST);fb.use();spaceQuad.render(vertices=3)
 else:
  c.enable(gl.DEPTH_TEST)
  shfb.use();shfb.clear(depth=1);give(depth,depthOnly=True);light.render()
  objfb.use()
  give(tower,depthOnly=False,mirror=False);body.render()
  if V[2,1]<.65:
   tower['mirror']=True;body.render()
  c.disable(gl.DEPTH_TEST)
  fb.use();obj.use(8);sceneQuad.render(vertices=3)
 hdr.build_mipmaps(0,6);hdr.use(9)
 end.use();develop.render(vertices=3)
 if proof:return Image.frombytes('RGB',size,end.read(components=3)).transpose(Image.Transpose.FLIP_TOP_BOTTOM)
 conv.run(60,135,1);c.memory_barrier()
 return packed.read()
def board(indices,n,w=400):
 im=Image.new('RGB',(3*w,ceil(len(indices)/3)*w*9//16))
 for j,i in enumerate(indices):
  im.paste(frame(i,True).resize((w,w*9//16),Image.Resampling.LANCZOS),(j%3*w,j//3*(w*9//16)))
 im.save(n,quality=94)
def block(a,b,span=None):
 assert size==(3840,2160)
 out=Path(os.environ.get('RELIC_PREFIX','')+f'Take{a:02}.mp4')
 p=sp.Popen('ffmpeg -v error -y -f rawvideo -pix_fmt nv12 -s 3840x2160 -r 24 -i - -an -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:v h264_nvenc -preset p6 -profile:v high -b:v 42M -maxrate 52M -bufsize 84M -bf 2 -g 48'.split()+['Work'+str(out)],stdin=sp.PIPE)
 start=time.monotonic()
 for j in range(a,b):
  for i in (range(cuts[j],cuts[j+1]) if span is None else range(*span)):p.stdin.write(frame(i))
  print(j,"span" if span else names.get(j,shots[j][1]),i,round(time.monotonic()-start,2),flush=True)
 p.stdin.close();assert p.wait()==0;Path('Work'+str(out)).replace(out)
if __name__=='__main__':
 if sys.argv[1]=='board':board([(a+b)//2 for a,b in zip(cuts,cuts[1:])],'Edit.jpg',352)
 elif sys.argv[1]=='run':
  seq=list(map(int,sys.argv[2:]))
  for a,b in zip(seq,seq[1:]):block(a,b)
 else:board([round(float(v)*24) for v in sys.argv[1:]],'Still.jpg',512)

