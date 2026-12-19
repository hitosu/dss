from life8 import *
from pathlib import Path
import os,sys,subprocess as sp,time
from PIL import Image
import moderngl as gl
here=Path(__file__).resolve().parent;os.chdir(here)
code=lambda n:Path(n).read_text(encoding='utf-8-sig')
proof=sys.argv[1] in ('check','windtest')
size=(1920,1080) if sys.argv[1]=='windtest' else (960,540) if proof else (3840,2160)
c=gl.create_standalone_context(require=430)
quad="""#version 430
out vec2 uv;
void main(){uv=vec2(gl_VertexID&1,gl_VertexID>>1)*2.;gl_Position=vec4(2.*uv-1.,0.,1.);}"""
lib='#version 430\n'+code('base.inc')+code('spill17.inc')+code('surf25.inc')
shoreVertex=code('stage.vert').replace('// SURF25',code('surf25.inc'))
mesh=c.program(vertex_shader=shoreVertex,fragment_shader=lib+code('local8.glsl')+code('membrane.glsl')+code('stage.frag').replace('// HIDE27',code('hide27.glsl')))
depth=c.program(vertex_shader=shoreVertex,fragment_shader='#version 430\nvoid main(){}')
sky=c.program(vertex_shader=quad,fragment_shader=lib+code('sky8.frag'))
post=c.program(vertex_shader=quad,fragment_shader=code('develop.frag'))
finish=c.vertex_array(post,[]);dome=c.vertex_array(sky,[])
tex=[]
for i,(name,path) in enumerate([('shell','Ivory.png'),('sky','Dusk.png'),('wall','../Track02/Belt_Minerals.png'),('fiber','Cytoplasm.png'),('salt','../Track04/salt.png'),('moon','../Track03/8k_moon.jpg'),('neb','../Track04/Nebula.png'),('cloud','../Track03/8k_earth_clouds.jpg'),('rock','../Track03/mar1kuu2.jpg'),('council','Council.png'),('nacre','Nacre.png'),('irisMap','Iris.png'),('silicon','Silicon.png'),('scree','Scree.png'),('carapace','Carapace.png'),('oceanLight','PelagicLight.png')]):
 im=Image.open(path).convert('RGB').transpose(Image.Transpose.FLIP_TOP_BOTTOM)
 x=c.texture(im.size,3,im.tobytes());x.build_mipmaps();unit8=i+7 if i>=14 else i+6 if i>=10 else 14 if i==9 else i;x.anisotropy=4 if name=='scree' else 1;x.use(unit8);tex.append(x)
 for program in [sky,mesh]:
  if name in program:program[name]=unit8
with Image.open('Fin17.png') as im:
 fin=c.texture(im.size,3,im.convert('RGB').tobytes())
 fin.build_mipmaps();fin.anisotropy=4;fin.use(24);mesh['fin17']=24
shadow=c.depth_texture((3072,3072));shadow.compare_func='<=';shadow.repeat_x=shadow.repeat_y=False;shadow.use(9)
sh=c.framebuffer(depth_attachment=shadow)
moonDepth=c.depth_texture((2048,2048))
moonDepth.compare_func='<='
moonDepth.repeat_x=moonDepth.repeat_y=False
moonDepth.use(27)
moonFB=c.framebuffer(depth_attachment=moonDepth)
for pr in [mesh,sky]:pr['moonShadows']=27
mesh['shadows']=9;sky['shadows']=9
def grid(nx,ny):
 p=np.stack(np.meshgrid(np.linspace(0,1,nx+1),np.linspace(0,1,ny+1)),axis=-1)
 ids=np.arange(p.shape[0]*p.shape[1]).reshape(p.shape[:2])[:-1,:-1].reshape(-1,1)+np.array([0,1,nx+1,1,nx+2,nx+1])
 b=c.buffer(reserve=64*15000)
 def vao(pr):return c.vertex_array(pr,[(c.buffer(p.astype('f').tobytes()),'2f','q'),(b,'4f 4f 4f 4f /i','A','B','C','E')],c.buffer(ids.astype('i4').tobytes()),skip_errors=True)
 return b,vao(mesh),vao(depth)
groups=[grid(20,16),grid(54,35),grid(184,66)]
hdr=c.texture(size,4,dtype='f2');hdr.repeat_x=hdr.repeat_y=False
fb=c.framebuffer([hdr],c.depth_renderbuffer(size))
clearWater=c.texture(size,4,dtype='f2')
clearWater.repeat_x=clearWater.repeat_y=False
preWater=c.framebuffer([clearWater])
clearWater.use(23);mesh['backdrop8']=23
resolved=c.texture(size,4);end=c.framebuffer([resolved]);resolved.use(10)
post['full']=11
packed=c.texture((960,3240),4);packed.bind_to_image(0,read=False,write=True)
conv=c.compute_shader('#version 430\n'+code('../Track04/pack.comp'));conv['resolved']=10
score=np.load('voices.npy')
percussion17=score[:,12:14].copy()
score[4200:]=np.load('Ensemble24.npz')['lead'][4200:]
def give(program,**kw):
 for k,v in kw.items():
  if k in program:
   if isinstance(v,np.ndarray):program[k].write(v.T.astype('f').tobytes())
   else:program[k].value=v
import memory
gem,stone,scriptTex=memory.create(c,quad,code,here,size)
etched=c.texture(size,4,dtype='f2');etched.repeat_x=etched.repeat_y=False
plate=c.framebuffer([etched])
mirror=c.texture((960,540),4,dtype='f2');mirror.use(13);mirror.repeat_x=mirror.repeat_y=False
reflection=c.framebuffer([mirror],c.depth_renderbuffer((960,540)))
def signalShader(name):
 return code(name).replace('#version 430','#version 430'+chr(10)+code('signal19.inc'))
song=c.program(vertex_shader=signalShader('song.vert'),fragment_shader=signalShader('song.frag'))
rbuf=c.buffer(reserve=128*48)
rbuf.bind_to_storage_buffer(5)
raster17=c.compute_shader(signalShader('aurora17.comp'))
volumes17=[]
for n,name in enumerate(('energy17','dirs17')):
 x=c.texture3d((144,32,112),4,dtype='f2')
 x.repeat_x=x.repeat_y=x.repeat_z=False
 x.bind_to_image(n+1,read=False,write=True);x.use(n+25)
 for pr in (mesh,sky):
  pr[name]=n+25
 volumes17.append(x)
strip=np.stack([np.repeat(np.linspace(0.,1.,128),2),np.tile([-1.,1.],128)],1)
choir=c.vertex_array(song,[(c.buffer(strip.astype('f').tobytes()),'2f','q'),(rbuf,'4f 4f 4f /i','source','flow','info')])
space=code('../Track06/space.inc')
band=space[space.index('vec3 band6('):].split('\n}',1)[0]+'\n}'
adapt=next(line for line in code('../Track07/title7.py').splitlines() if line.startswith(' band=band.replace'))
# Keep the two slower, straighter strands of Synthesis.
band=band.replace('j<6','j<2').replace('x*5.+k*1.2','x*1.25+k*3.14159').replace('.115*sin(p)+.032*cos(8.*x','.037*sin(p)+.003*cos(2.*x').replace('.036*spread*w*sin(6.*x','.009*spread*w*sin(1.5*x')
drift=c.program(vertex_shader=code('drift.vert'),fragment_shader=code('drift.frag').replace('uniform int dust;',code('spill17.inc')+'uniform int dust;').replace('// BAND7',band))
sand28=c.program(vertex_shader=code('sand28.vert'),fragment_shader=lib+code("sand28.frag"))
atlas28=[Image.open(n).convert('RGBA') for n in ('Dust.png','DustLow28.png','DustCurl28.png')]
assert all(im.size==atlas28[0].size for im in atlas28)
puffs=c.texture_array((*atlas28[0].size,len(atlas28)),4,b''.join(im.tobytes() for im in atlas28))
puffs.build_mipmaps();puffs.use(20)
for name,unit28 in dict(atlas28=20,depth28=23,fiber=3,energy17=25,dirs17=26).items():
 if name in sand28:sand28[name]=unit28
drift['puffs']=3;drift['fiber']=3
dustBuf=c.buffer(reserve=640*32)
floaters=c.vertex_array(drift,[(dustBuf,'4f 4f /i','A','B')])
gust28=c.vertex_array(sand28,[(dustBuf,'4f 4f /i','A','B')])
grainsBuf28=c.buffer(reserve=640*32*18)
grain28=c.vertex_array(sand28,[(grainsBuf28,'4f 4f /i','A','B')])
snow=c.program(vertex_shader=code('plankton.vert'),fragment_shader=code('plankton.frag'))
field=np.random.default_rng(1524).uniform([-12,-9,-13,.002],[12,9,9,.015],(19000,4)).astype('f')
marine=c.vertex_array(snow,[(c.buffer(field.tobytes()),'4f /i','particle')])
nerve=c.program(vertex_shader=code('synapse17.vert'),fragment_shader=code('synapse17.frag'))
nbuf=c.buffer(reserve=48*3000)
links=c.vertex_array(nerve,[(c.buffer(np.stack([np.repeat(np.linspace(0.,1.,33),2),np.tile([-1.,1.],33)],1).astype('f').tobytes()),'2f','q'),(nbuf,'4f 4f 4f /i','A','B','D')])
import local8
lightGrid=local8.emitters(c)
def render(i,inner=False,colonyPass=False):
 t=i/24
 notes=score[i]
 exitEye=107.667<=t<109.292 and not inner
 if exitEye and t<109.25:render(i,True)
 # Resolve each shot independently, including its own depth of field and glow.
 match=29.42<=t<31. and not colonyPass
 if match:render(i,colonyPass=True)
 j,p,eye,V,F,items,rays,feet=scene(i,notes,exitEye,match)
 beat19=drum19(t) if j==0 else 0.
 give(sky,hit19=beat19)
 give(mesh,hit19=beat19)
 give(snow,hit19=beat19)
 night=.18+.79*S((t-140)/36)
 sun=unit(A([-.89,.37,.24]))
 lunar=0.
 if 11<=j<=14:
  large,small,star,lunar,night=sky20(t)
  moonDir=unit(large)
  sun=unit(mix(star,moonDir,lunar))
  moonFrame=frame(moonDir,np.zeros(3));moonFrame[2]=moonDir
  for pr in (mesh,sky):
   give(pr,mainMoon=large,secondMoon=small,dayStar=star,lunarFrame=moonFrame)
 if 5<=j<=7:sun=unit(A([.31,.51,-.73]))
 keyDir=star if 11<=j<=14 else sun
 W=frame(keyDir,np.zeros(3));W[2]=keyDir
 for pr in (mesh,depth,sky):
  give(pr,lunar=lunar,active17=int(bool(rays)),drum17=tuple(percussion17[i]),eye=eye,view=V,lens=F,t=t,night=night,age=p,shot=j,solar=W,sun=sun,anchor=np.zeros(3),shadowSpan=26. if 11<=j<=14 else 13.,notes=notes)
 if j>=15:
  give(sky,history8=A([score[max(4200,i-d),:12] for d in [0,2,5,9]]))
 if 1<=j<=4 or 8<=j<=14:
  sources=[(row[0],row[2],row[4],row[10]) for chunk in items for row in chunk if row[3]==6 and row[8]==6]
  if j==14:
   # Local pools follow the creature that casts them.
   sources=[(x,z,s,w+.29*(max(accompaniment24()[i,k-1]) if k else notes[12])) for k,(x,z,s,w) in enumerate(sources)]
  if j in (8,11,12,13,14):give(sky,organs=A((sources+[(0,0,0,0)]*8)[:8]).flatten())
  organs27=[(row[0],row[1],row[2],row[4]) for chunk in items for row in chunk if row[3]==6 and row[8]==6]
  give(mesh,organs27=A((organs27+[(0,0,0,0)]*8)[:8]).flatten())
 if rays:
  rbuf.write(np.asarray(rays,'f').tobytes())
  give(raster17,count17=len(rays),t=t,organisms=A((sources+[(0,0,1,0)]*8)[:8]).flatten())
  raster17.run(18,8,28);c.memory_barrier()
 if j<5 or 8<=j<=14:
  low8,shapeGrid=lightGrid(items,j,notes,accompaniment24()[i] if j==14 else None)
  give(mesh,low8=low8,shapeGrid=shapeGrid)
 if 5<=j<=7:
  nodes=[(*a[:3],a[10]) for a in items[2] if int(a[8]) in (7,8)]
  give(mesh,lights8=A(nodes[:4]+[(0.,0.,0.,0.)]*(4-len(nodes[:4]))))
 if j==2:
  spray=[[row for row in group if row[8]==13] for group in items]
  items=[[row for row in group if row[8]!=13] for group in items]
 for group,arr in zip(groups,items):
  if arr:group[0].write(np.asarray(arr,'f').tobytes())
 c.enable(gl.DEPTH_TEST)
 depth['shadowPass']=True
 if lunar<1.:
  sh.use();sh.clear(depth=1.)
  for group,arr in zip(groups,items):
   if arr:group[2].render(instances=len(arr))
 if lunar>0.:
  give(depth,solar=moonFrame)
  moonFB.use();moonFB.clear(depth=1.)
  for group,arr in zip(groups,items):
   if arr:group[2].render(instances=len(arr))
 if j==2:
  give(sky,steps8=A(feet).flatten(),water8=13)
  reflection.use();reflection.clear(depth=1.)
  give(mesh,view=V*A([1.,-1.,1.]),eye=eye*A([1.,-1.,1.]))
  for group,arr in zip(groups,items):
   if arr:group[1].render(instances=len(arr))
  give(mesh,view=V,eye=eye)
 if j==10:
  reflection.use();reflection.clear(depth=1.)
  mirrorEye=A([0.,.69,-1.4])
  give(mesh,view=frame(mirrorEye,A([0,2.67,5.4])),eye=mirrorEye,lens=1.36)
  for group,arr in zip(groups,items):
   if arr:group[1].render(instances=len(arr))
  give(mesh,view=V,eye=eye,lens=F)
 fb.use();fb.clear(depth=1.)
 dome.render(vertices=3)
 mesh['shadowPass']=False
 for group,arr in zip(groups,items):
  if arr:group[1].render(instances=len(arr))
 if j==2:
  c.copy_framebuffer(preWater,fb)
  fb.use()
  for group,arr in zip(groups,spray):
   if arr:
    group[0].write(np.asarray(arr,'f').tobytes())
    group[1].render(instances=len(arr))
 if 5<=j<=7 and feet:
  give(nerve,view=V,lens=F,eye=eye,t=t,clock20=network20(t))
  nbuf.write(np.array(feet,'f').tobytes())
  fb.depth_mask=False
  c.enable(gl.BLEND);c.blend_func=gl.ONE,gl.ONE
  links.render(gl.TRIANGLE_STRIP,instances=len(feet))
  c.disable(gl.BLEND);fb.depth_mask=True
 if j in (0,3,4,8,9,10,11,12,13,14) and feet:
  give(drift,energy17=25,dirs17=26,active17=int(bool(rays)),night17=night,view=V,lens=F,eye=eye,clock=t,dust=int(j!=0))
  if j:feet.sort(key=lambda f:-np.dot(V[2],f[:3]-eye))
  dustBuf.write(np.array(feet,'f').tobytes())
  fb.depth_mask=False
  c.enable(gl.BLEND);c.blend_func=gl.ONE,gl.ONE_MINUS_SRC_ALPHA,gl.ZERO,gl.ONE
  if j:
   c.copy_framebuffer(preWater,fb)
   give(sand28,view=V,eye=eye,lens=F,t=t,night=night,active17=int(bool(rays)),grains28=False)
   gust28.render(gl.TRIANGLE_STRIP,vertices=4,instances=len(feet))
   particles=np.array([v for v in feet if v[3]>.08 and np.linalg.norm(eye-v[:3])<13.],'f')
   if len(particles):
    grainsBuf28.write(np.repeat(particles,18,axis=0).tobytes())
    give(sand28,grains28=True)
    grain28.render(gl.TRIANGLE_STRIP,vertices=4,instances=len(particles)*18)
  else:floaters.render(gl.TRIANGLE_STRIP,vertices=4,instances=len(feet))
  c.disable(gl.BLEND);fb.depth_mask=True
 if j in (0,1):
  give(snow,eye=eye,t=t,view=V,lens=F,focus=float(np.linalg.norm(eye)))
  fb.depth_mask=False
  c.enable(gl.BLEND);c.blend_func=gl.ONE,gl.ONE_MINUS_SRC_ALPHA,gl.ZERO,gl.ONE
  marine.render(gl.TRIANGLE_STRIP,vertices=4,instances=len(field))
  c.disable(gl.BLEND);fb.depth_mask=True
 if rays:
  give(song,view=V,lens=F,t=t,eye=eye)

  fb.depth_mask=False
  c.enable(gl.BLEND);c.blend_func=gl.ONE,gl.ONE
  choir.render(gl.TRIANGLE_STRIP,instances=len(rays))
  c.disable(gl.BLEND);fb.depth_mask=True
 c.disable(gl.DEPTH_TEST)
 if inner:
  c.copy_framebuffer(preWater,fb)
  clearWater.build_mipmaps(0,5)
  clearWater.use(23)
  return
 base=hdr
 if j in [9,10]:
  base=etched
  hdr.use(12)
  scale=.329
  center=A([1.4,.235,1.9]) if j==9 else A([0.,.235,0.])
  rot=memory.Rotation.from_euler('xyz',[-.29,.0,.089]).as_matrix()
  plate.use()
  give(gem,view=V,lens=F,eye=(eye-center)/scale,basis=rot,scale=scale,decode=S((p-.26)/.27) if j==10 else 0.,closeup=float(j==10),t=t,hit=float(np.argmax(notes[:12]))*1.67,ping=0. if j==10 else float(notes[13]),beat=float(notes[12]))
  stone.render(vertices=3)
 base.build_mipmaps(0,7);base.use(11)
 end.use();give(post,first19=23,blend19=S((t-29.42)/1.58) if match else -1.,t=t,focus=mix(float(np.linalg.norm(eye-A([0,2.71+.066*sin(2.9*t),1.865]))),float(np.linalg.norm(eye)),S((t-109.81)/1.41)) if j==8 else 1.88 if j==10 else float(np.linalg.norm(eye)-.27) if j in (5,6,7) else float(np.linalg.norm(eye)),shot=j)
 finish.render(vertices=3)
 if colonyPass:
  c.copy_framebuffer(preWater,end)
  clearWater.use(23)
  return
 if proof:return Image.frombytes('RGB',size,end.read(components=3)).transpose(Image.Transpose.FLIP_TOP_BOTTOM)
 conv.run(60,135,1);c.memory_barrier()
 return packed.read()
if sys.argv[1]=='windtest':
 # Actual time within each excerpt, matched to the final soundtrack.
 excerpts=[(125,3),(134,3),(139,5),(181,3)]
 cuts30=';'.join(f'[1:a]atrim=start={t}:duration={n},asetpts=PTS-STARTPTS,afade=t=in:d=0.02,afade=t=out:st={n-.02}:d=0.02[a{k}]' for k,(t,n) in enumerate(excerpts))
 cuts30+=';'+''.join(f'[a{k}]' for k in range(len(excerpts)))+f'concat=n={len(excerpts)}:v=0:a=1[mix]'
 ff=sp.Popen(['ffmpeg','-nostdin','-y','-v','error','-f','rawvideo','-s','1920x1080','-r','24','-pix_fmt','rgb24','-i','-','-i','Signals_End_R19.flac','-filter_complex',cuts30,'-map','0:v','-map','[mix]','-c:v','libx264','-crf','15','-pix_fmt','yuv420p','-preset','veryfast','-c:a','aac','-b:a','256k','-movflags','+faststart','Wind_R31.mp4'],stdin=sp.PIPE)
 with ff.stdin:
  for t0,n in excerpts:
   for i in range(t0*24,(t0+n)*24):ff.stdin.write(render(i).tobytes())
   print(t0,n,flush=True)
 assert ff.wait()==0
elif sys.argv[1]=='jointtest':
 # One complete step cycle at the original lens and playback speed.
 startFrame=int(bounds[3])
 ff=sp.Popen(('ffmpeg -nostdin -y -v error -f rawvideo -pix_fmt nv12 -s 3840x2160 -r 24 -i - -ss %.9f -i Signals_End_R19.flac -map 0:v -map 1:a -t 5 -c:v h264_nvenc -preset p5 -b:v 54M -maxrate 66M -bufsize 108M -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:a aac -b:a 320k -movflags +faststart Mantle_R36_4K.mp4' % (startFrame/24)).split(),stdin=sp.PIPE)
 with ff.stdin:
  for i in range(startFrame,startFrame+120):ff.stdin.write(render(i))
 assert ff.wait()==0
elif proof:
 for a in sys.argv[2:]:
  render(round(float(a)*24)).resize((640,360),Image.Resampling.LANCZOS).save('f'+a+'.jpg',quality=93)
else:
 start=time.time()
 for j in range(int(sys.argv[1]),int(sys.argv[2])):
  name=os.getenv('SIGNALS_PREFIX','')+f'shot{j:02}.mp4'
  ff=sp.Popen('ffmpeg -nostdin -v error -y -f rawvideo -pix_fmt nv12 -s 3840x2160 -r 24 -i - -an -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:v h264_nvenc -preset p5 -profile:v high -b:v 42M -maxrate 55M -bufsize 84M -bf 2 -g 48'.split()+[name],stdin=sp.PIPE)
  for i in range(bounds[j],bounds[j+1]):ff.stdin.write(render(i))
  ff.stdin.close();assert ff.wait()==0
  print(j,round(time.time()-start,2),flush=True)
