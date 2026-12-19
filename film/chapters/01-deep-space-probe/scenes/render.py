from shots import *
from pathlib import Path
import numpy as np,moderngl as g,sys,time,subprocess as sp,os
from PIL import Image
from scipy.ndimage import zoom
c=g.create_standalone_context()
mesh=np.load('probe.npy')
crest=mesh[np.argmax(mesh[:,2]),:3]
waves=np.load('waves.npy')
bassEvents=set(np.loadtxt("rings.tsv",usecols=3,dtype=int))
advance=int(open("lead.txt").read())
score=np.load("score.npy")
discs=np.load('discs.npy');cues=np.load('cues.npy')
melody=np.load("melody.npy")
flight=np.load('flight.npz')
xyz=flight['position'];velocity=flight['velocity']
frames=np.load('frames.npy')
thrust=np.load('bass.npy')
assert thrust.shape==(len(frames),)
plume=np.load('NozzleCandidate.npy') if os.environ.get('DSS_TEST_NOZZLE')=='1' else thrust
assert plume.shape==thrust.shape
W=int(sys.argv[1]);H=W*9//16;size=W,H
b="""#version 330
uniform vec3 eye,F,R,U;
uniform int mode;
uniform vec3 echoes,ripples;
uniform float attack,beat,breath,travelTime;
uniform float phase,scene,pulse,shadowing;
uniform float lens,t,sustain,power;uniform vec3 planet;
uniform vec4 trail[25];
uniform mat3 Q;
const vec3 sun=normalize(vec3(.163,.885,.44));
vec3 solar(vec3 v){
 vec3 r=normalize(vec3(sun.y,-sun.x,0.));
 return vec3(dot(r,v)/7.,dot(cross(sun,r),v)/6.,-dot(v,sun)/9.);
}
float ga(float v){return exp(-v*v);}
"""
quad="""#version 330
out vec2 uv;
void main(){uv=vec2(gl_VertexID==1?2:0,gl_VertexID==2?2:0);gl_Position=vec4(uv*2-1,0,1);}
"""
def screen(name):
 p=c.program(vertex_shader=quad,fragment_shader=b+'in vec2 uv;out vec4 frag;\n'+open(name+'.glsl').read())
 return p,c.vertex_array(p,[])
sky,sv=screen('universe')
wash,wv=screen('wash')
finish,fv=screen('finish')
post,pv=screen('print')
ship=c.program(vertex_shader=b+"""
in vec3 pos,norm; in float mat;
out vec3 P,N;flat out int id;
void main(){
 P=pos;N=norm;id=int(mat);
 vec3 v=Q*pos-eye;
 float d=dot(v,F);
 gl_Position=vec4(dot(v,R)*lens,dot(v,U)*lens*1.777778,d-.2,d);
}""",fragment_shader=b+'out vec4 frag;\n'+open('hull.glsl').read())
model=c.vertex_array(ship,[(c.buffer(np.load('probe.npy')),'3f 3f 1f','pos','norm','mat')])
cast=c.program(vertex_shader=b+'in vec3 pos;void main(){gl_Position=vec4(solar(Q*pos),1.);}',fragment_shader='#version 330\nvoid main(){}')
caster=c.vertex_array(cast,[(c.buffer(np.load('probe.npy')),'3f 16x','pos')])
shadow=c.depth_texture((3072,3072));shadow.compare_func='<=';shadow.filter=(g.LINEAR,g.LINEAR)
shadowF=c.framebuffer(depth_attachment=shadow)
ship['shade']=7;shadow.use(7)
def load(path):
 im=Image.open(path).convert('RGB')
 tx=c.texture(im.size,3,im.tobytes());tx.build_mipmaps();tx.anisotropy=8;return tx
clouds=load('Weather.png');neb=load('Nebula.png')
rng=np.random.default_rng(65)
n=sum(zoom(rng.standard_normal((k,k)),1024/k,order=1,mode='grid-wrap',grid_mode=True)*(8/k)**.32 for k in [8,16,32,64,128,256,512,1024])
gr=c.texture((1024,1024),1,np.clip(n*39+128,0,255).astype('u1').tobytes());gr.build_mipmaps()
plate=c.texture(size,4);depth=c.depth_texture(size);depth.compare_func=''
water=c.texture((W//2,H//2),4);drawing=c.texture(size,4)
for tx in (plate,depth,water,drawing):tx.repeat_x=tx.repeat_y=False
depth.filter=(g.NEAREST,g.NEAREST)
scene=c.simple_framebuffer(size,samples=4)
res=c.framebuffer([plate],depth);half=c.framebuffer([water]);board=c.framebuffer([drawing]);art=c.texture(size,4);art.repeat_x=art.repeat_y=False
out=c.framebuffer([art])
developed=c.simple_framebuffer(size)
lensFilter,focusPass=screen("focus")
lensFilter["beforeLens"]=17;lensFilter["sceneZ"]=5
lensImage=c.texture(size,4)
lensImage.repeat_x=lensImage.repeat_y=False
lensFbo=c.framebuffer([lensImage])
def focus_settings(i,j,a,u):
 # Distant approach to a creature, then a dedicated close-up using its true origin.
 shipZ=max(1.,float(-a[:3]@a[3:6]))
 focus=shipZ
 if j in (6,7,10,12,14,15,16,17,18,19,20,23,24,26,27,28,29,30,31,36,39):
  focus=visitors.focus_depth or shipZ
 if j>=40:
  focus=min(shipZ,91.)
 aperture=.87 if j in (9,10,11,21,22,32,33,34,35,36,37,40,41) else .73
 if j>=40:aperture*=float(np.clip((8245-i)/95,0.,1.))
 if j<3 or '--sharp' in sys.argv:aperture=0.
 return float(focus),aperture*W/3840

projector=c.program(vertex_shader=quad,fragment_shader='#version 430\n'+Path('wave.glsl').read_text(encoding='utf-8-sig'))
front=c.vertex_array(projector,[])
projector['imageTex']=0;projector['zTex']=5;projector['layers']=3
statistics=c.buffer(reserve=4*4)
statistics.bind_to_storage_buffer(1)
filmMode=sys.argv[2] in ('film','nozzle-preview') and W==3840
if filmMode:
 packed=c.texture((960,3240),4);packed.bind_to_image(0,read=False,write=True)
 convert=c.compute_shader('#version 430\n#define PACK\n'+Path('wave.glsl').read_text(encoding='utf-8-sig')+Path('nv12.comp').read_text(encoding='utf-8-sig'))
 convert['imageTex']=0;convert['zTex']=5;convert['layers']=3

sky['clouds']=0;sky['nebula']=1;ship['grain']=2
wash['raw']=3;finish['raw']=3;finish['water']=4;finish['treatment']=.68
post['plate']=3;post['depth']=5;post['drawing']=6
for j,tx in enumerate([clouds,neb,gr,plate,water,depth,drawing]):tx.use(j)
letters=load('ProbeEnamel.png')
letters.repeat_x=letters.repeat_y=False
letters.use(8);ship['letters']=8
cover=load('../Covers/Orbit/PNG_6000/00 HITOSU - Deep Space Surveillance.png');cover.repeat_x=cover.repeat_y=False;cover.use(9);post['cover']=9
veil=load("Veil.png");veil.use(11);sky["veil"]=11
atlas=load('Atlas.png');atlas.use(10)
hide=load('Pelagic.png');hide.use(12)
quartz=load('Tourmaline.png');quartz.use(13)
petals=load('IrisBlue.png');petals.use(14)
nacre=load('Nacre.png');nacre.use(15)
mothSilk=load('MothSilk.png');mothSilk.repeat_x=False;mothSilk.repeat_y=False;mothSilk.use(16)
from visitors import Visitors
visitors=Visitors(c,b)
from ice import Ice
ice=None;last=-1
iceShader=c.program(vertex_shader=open("ice.vert").read(),fragment_shader=open("ice.frag").read())
iceShader['resolution'].value=size
iceShader['sceneDepth']=5
grains=c.buffer(reserve=9*4*20000,dynamic=True)
swarm=c.vertex_array(iceShader,[(grains,'2f 2f 1f 1f 1f 1f 1f /i','center','delta','z','size','strength','tint','hot')])
def frame(i):
 global ice,last
 a=frames[i];t=i/24
 j=int(np.searchsorted(ends,i,side='right'))
 start,name,mode,begin,end,shape,lens=shots[j]
 u=(i-start)/(ends[j]-start)
 a0,a1=(7848,8304) if j>=40 else (start,ends[j])
 if j!=last:
  if j!=41 or last!=40:ice=Ice(frames[a0:a1],xyz[a0:a1],W) if j>=3 else None
  last=j
 anchor=next((k for k in [345,300,254,163] if start<k<=i),start) if j in (1,2) else start
 if j>=40:anchor=8042
 axes=frames[anchor,3:12].reshape(3,3)[[1,2,0]]
 current=a[3:12].reshape(3,3)[[1,2,0]]
 # Angular movement relative to the observing camera.
 from scipy.spatial.transform import Rotation
 rot=Rotation.from_matrix(axes.T@current).as_rotvec()
 basis=current@Rotation.from_rotvec(rot*.22).as_matrix().T
 sky['skyMatrix'].write(basis.T.astype('f').tobytes())
 sky['openingPulse'].value=star_curve[i]
 x,y,rad,sx,sy,angle=shape
 if j==2 and anchor>191:
  x,y,rad,sx,sy={254:(-.35,-1.12,1.13,.54,.21),300:(.8,-.82,.81,-.67,.24),345:(.06,-.83,.68,-.62,.31)}[anchor]
 drift=(i-8042)/262 if j>=40 else u
 x+=.055*(drift-.5)*np.cos(41 if j>=40 else j)
 if mode==9 and j==31:sx+=.39*(u-.5)
 sky['world'].value=(x/lens,y/lens,rad/(lens*lens+x*x+y*y)**.5)
 sky['star'].value=(sx/lens,sy/lens)
 light=current@basis.T@np.array([sx/lens,sy/lens,1.])
 visitors.p['starPos'].value=tuple(lens*light[:2]/light[2])
 if j in (14,15,16,23,24,25,26):
  orb=current@basis.T@np.array([x/lens,y/lens,1.])
  visitors.p['bellWorld'].value=(*orb[:2],-orb[2],rad/(lens*lens+x*x+y*y)**.5)
 sky['tilt']=angle
 for l,key in enumerate(('cd','A','B')):post[key].value=tuple(discs[i,l*3:l*3+3])
 tick=score[i]; intensity=float(.76*tick[0]+.24*melody[i].max())

 if j==41:
  def locate(row):
   # Project both the coasting departure point and the true nozzle.
   z,x0,y0=a[3:12].reshape(3,3)@row
   return x0*a[12]/z,y0*a[12]/z
  k=min(i,8245)
  base=xyz[k]+velocity[k]*((i-k)/24)
  p0=locate(base-xyz[i]-a[:3])
  p1=locate(-a[:3])
  post['pathEnds'].value=(*p0,*p1)
 shade=np.exp(-((u-.5)/.21)**2) if mode==2 else 1.-(.8*u**4 if j==31 else 0.)
 sky['notes'].value=tuple(melody[i])
 sustain=float(thrust[i])
 power=.16+.36*sustain
 # Follow plasma released during the last second along its original inertial path.
 lag=np.arange(25);k=np.maximum(i-lag,0)
 forward=frames[k,13:].reshape(-1,3,3)[:,:,1]
 packets=xyz[k]-3.85*forward+(velocity[k]-56.*forward)*(lag[:,None]/24)
 offsets=(packets-xyz[i])@a[13:].reshape(3,3)+[0,3.85,0]
 post['trail'].write(np.column_stack([offsets[:,0],offsets[:,2],-offsets[:,1],plume[k]]).astype('f').tobytes())
 center=np.array([-.42,.9,-1.72])

 for p in [sky,ship,post,cast]:
  for ix,key in enumerate(['eye','F','R','U']):
   if key in p:p[key].value=tuple(a[ix*3:ix*3+3])
  for key,val in dict(attack=tick[0],beat=tick[1],breath=tick[2],travelTime=tick[10],mode=mode,phase=u,scene=float(41 if j==40 else max(j,3)),pulse=intensity,shadowing=shade,lens=a[12],t=t,sustain=sustain,power=power).items():
   if key in p:p[key].value=val
  if 'Q' in p:p['Q'].write(a[13:].reshape(3,3).T.tobytes())
 if plume is not thrust:
  post['sustain']=float(plume[i])
  post['power']=.16+.36*float(plume[i])
 shadowF.use();shadowF.clear();c.enable(g.DEPTH_TEST);caster.render();c.disable(g.DEPTH_TEST)
 scene.use();scene.clear();sv.render(vertices=3)
 c.enable(g.DEPTH_TEST)
 # Clean portrait inserts retain the original pan and subject placement.
 portrait=j in (24,29,36)
 post['showProbe']=not portrait
 if i<8267 and not portrait:model.render()
 visitors.perform(i,j,u,a,intensity,mode,sustain)
 c.disable(g.DEPTH_TEST)
 c.copy_framebuffer(res,scene);plate.build_mipmaps(0,5)
 half.use();wv.render(vertices=3);board.use();fv.render(vertices=3)
 post['scan']=0.;post['reply']=0.
 post['target'].value=(0.,0.,20.)
 if visitors.target is not None:
  v=a[13:].reshape(3,3)[:,1]*5.99-a[:3]
  z,r,h=a[3:12].reshape(3,3)@v
  if z>.5:
   post['emitter'].value=(r*a[12]/z,h*a[12]/z,z)
   post['target'].value=visitors.target
   def ramp(x):
    y=max(0,min(1,x));return y*y*(3-2*y)
   # R5.5: only the refractive waves remain. Beam gain stays zero.
   post['reply']=float(np.any((waves[i]>=0)&(waves[i]<.18))) if j in (9,10,11,14,15,16,24,27,28) else 0.
 # Source is fixed to the observed object, the projection of the stellar core, or the probe.
 def project(v):
  z,r,h=a[3:12].reshape(3,3)@v
  return (r*a[12]/z,h*a[12]/z,z)
 pX,pY,_=project(basis.T@np.array([sx/lens,sy/lens,1.]))
 emitter=(pX,pY,100.,.099 if j==2 else .067)
 if j in (9,10,11,14,15,16,24,27,28) and visitors.target is not None:
  X,Y,Z=visitors.target
  emitter=(X,Y,Z*.52,.082)
 elif j in (3,4,5,6,7,8,12,13,22,23,25,26,32,33,34) or (j==2 and i>=254):
  # Use the actual mesh tip. Do not swap ends halfway through an orbit.
  dorsal=j not in (5,25,33)
  origin=crest if dorsal else np.array([0.,5.96,0.])
  X,Y,Z=project(a[13:].reshape(3,3)@origin-a[:3])
  emitter=(X,Y,.86*Z,0. if dorsal else min(.21,.056+.65*a[12]/max(3,Z)))
 if emitter[3]!=0. and (abs(emitter[0])>.94 or abs(emitter[1])>.50 or emitter[2]<0):
  emitter=(pX,pY,90.,.061)
 lensPass=convert if filmMode else projector
 lensPass['sourceWave'].value=emitter
 lensPass['echoes'].value=tuple(waves[i])
 lensPass['mode']=mode
 lensPass['measure']=int(i in bassEvents and filmMode)
 if i in bassEvents and filmMode:statistics.clear()
 spots=sorted(visitors.glows,reverse=True)[:5]
 post["lights"]=len(spots)
 pos=np.zeros((5,4),'f')
 for n,(level,x,y,d,pitch) in enumerate(spots):
  pos[n]=x,y,d,level*(1. if pitch>.5 else -1.)
 post['lantern'].write(pos.tobytes())
 if spots and sys.argv[2]=='film':
  with open(f'shots/{j:02}.lights','a') as fp:print(i,*spots[0],sep='\t',file=fp)
 out.use();pv.render(vertices=3)
 focus,aperture=focus_settings(i,j,a,u)
 if aperture>0.:
  lensFilter['focus']=focus;lensFilter['aperture']=aperture
  art.use(17);lensFilter['direction']=(1,0)
  lensFbo.use();focusPass.render(vertices=3)
  lensImage.use(17);lensFilter['direction']=(0,1)
  out.use();focusPass.render(vertices=3)
 motes=ice.sample(i-a0) if ice else []
 if len(motes):
  # Ice is additive and owns an independent view-space depth per particle.
  # Defocus at its own depth rather than inheriting the plate behind it.
  if aperture>0.:
   spread=np.hypot(motes[:,5],aperture*3.15*np.clip((focus/motes[:,4]-.95)/2.,0,1))
   motes[:,6]*=(motes[:,5]/spread)**1.35
   motes[:,5]=spread
  grains.write(motes.tobytes())
  iceShader['thrust']=sustain
  c.enable(g.BLEND);c.blend_func=g.ONE,g.ONE
  swarm.render(g.TRIANGLE_STRIP,vertices=4,instances=len(motes))
  c.disable(g.BLEND)
 art.use(0)
 if filmMode:
  convert.run(60,135,1);c.memory_barrier()
  pixels=packed.read()
  if i in bassEvents:
   measured=np.frombuffer(statistics.read(),'u4')
   with open(f'shots/{j:02}.tsv','a') as fp:print(i,*emitter[:3],emitter[3]*.68+.075*(1.-np.exp(-advance/24*22.))+advance/24*(.52 if mode>=11 else .39),*measured,sep='\t',file=fp)
 else:
  developed.use();front.render(vertices=3);pixels=developed.read()
 clouds.use(0)
 return pixels
if sys.argv[2]=='film':
 Path('shots').mkdir(exist_ok=True)
 for j in range(int(sys.argv[3]),int(sys.argv[4])):
  if '--waves' in sys.argv and not np.any(waves[shots[j][0]:ends[j]]>=0) and j not in (29,30,31):continue
  path=Path(f'shots/{j:02}.mp4')
  if path.exists() and '--refresh' not in sys.argv[5:]:continue
  Path(f'shots/{j:02}.tsv').write_text('')
  if j in (18,19,20,25,26,27,28,29,30,31):Path(f'shots/{j:02}.lights').write_text('')
  fmt='nv12' if filmMode else 'rgb24'
  vf='' if filmMode else '-vf vflip,scale=out_color_matrix=bt709:out_range=tv,format=yuv420p'
  proc=sp.Popen(f'ffmpeg -y -v error -f rawvideo -pix_fmt {fmt} -s {W}x{H} -r 24 -i - {vf} -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:v h264_nvenc -profile:v high -preset p6 -rc vbr -b:v 38M -maxrate 45M -bufsize 76M -g 48 -bf 2 -multipass fullres shots/encoding_{j:02}.mp4'.split(),stdin=sp.PIPE)
  begin=time.time()
  for i in range(shots[j][0],ends[j]):
   proc.stdin.write(frame(i))
   if i%120==0:print(j,i,round(time.time()-begin,2),flush=True)
  proc.stdin.close()
  if proc.wait():sys.exit(2)
  Path(f'shots/encoding_{j:02}.mp4').replace(path)
  print(path,'done',time.time()-begin,flush=True)
 sys.exit(0)
for i in map(int,sys.argv[2:] if __name__=='__main__' else []):
 im=Image.frombytes('RGB',size,frame(i)).transpose(Image.Transpose.FLIP_TOP_BOTTOM)
 im.thumbnail((1100,650));im.save(str(i)+'.jpg',quality=97)

