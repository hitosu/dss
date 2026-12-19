from pathlib import Path
import sys,numpy as np,moderngl as gl,subprocess as sp
from scipy.spatial.transform import Rotation
from PIL import Image,ImageFont,ImageDraw
from math import *
c=gl.create_standalone_context(require=430)
def norm(x):return np.array(x)/np.linalg.norm(x)
def basis(v):
 z=norm(v);x=norm(np.cross([0,1,0],z));return np.stack([x,np.cross(z,x),z])
def smooth(a,b,t):
 x=min(1,max(0,(t-a)/(b-a)));return x*x*(3-2*x)
def code(f):return Path(f).read_text()
def program(v,f):return c.program(vertex_shader='#version 430\n'+v,fragment_shader='#version 430\n'+f)
quad="""out vec2 uv;void main(){uv=vec2((gl_VertexID<<1)&2,gl_VertexID&2);gl_Position=vec4(2.*uv-1.,0.,1.);}"""
sky=program(quad,code('sky.glsl').replace('// Pitched light',code('mars_dust.glsl')+'\n// Pitched light').replace('float ringsOpacity(',code('maps.glsl')+'\n'+code('detail.glsl')+code('io_dust.glsl')+'\nfloat ringsOpacity('))
hull=program("""in vec3 point,normal;in float mat;in vec2 mapUV;out vec2 surfaceUV;uniform float focal;uniform mat3 camera;uniform vec3 E;
 out vec3 n,P;flat out int id;
 void main(){surfaceUV=mapUV;P=point;n=normal;id=int(mat+.5);vec3 q=camera*(point-E);float z=-q.z;gl_Position=vec4(q.xy*focal*vec2(1.,1.77777778),z-.06,z);}""",code('hull.glsl'))
cast=program("""in vec3 point;uniform mat3 sunview;void main(){vec3 s=sunview*point;gl_Position=vec4(s.xy/7.5,-s.z/9.,1.);}""","void main(){}")
final=program(quad,"""in vec2 uv;out vec4 frag;uniform sampler2D frame,last,emblem;uniform float t;
void main(){
 vec4 a=texture(frame,uv);
 vec3 color=a.rgb;
 vec2 px=1./vec2(3840.,2160.);
 float edge=0.;vec3 bloom=vec3(0.);
 for(int k=0;k<8;k++){
    vec2 o=vec2(cos(.785398*float(k)),sin(.785398*float(k)))*px;
    float b=texture(frame,uv+o*1.5).a;
    edge=max(edge,smoothstep(.01,.13,abs(a.a-b)));
    bloom+=max(vec3(0.),textureLod(frame,uv+o*11.,4.).rgb-.64);
 }
 color=mix(color,vec3(.015,.01,.036),edge*.88);
 color+=bloom*.05;
 color=color/(1.+max(vec3(0.),color-.78)*.69);
 if(t<2.8){
   vec3 art=texture(emblem,uv).rgb;
   vec3 end=texture(last,uv).rgb;
   float mask=smoothstep(.05,1.63,t+(.49-length(uv-vec2(.41,.5)))*.47-.20);
   color=mix(mix(end,art,mask),color,smoothstep(1.58,2.8,t));
 }
 frag=vec4(color,1.);
}""")
mesh=c.buffer(np.column_stack([np.load('Hull.npy'),np.load('UV.npy')]).astype('f').tobytes())
va=c.vertex_array(hull,[(mesh,'3f 3f 1f 2f','point','normal','mat','mapUV')])
depth=c.vertex_array(cast,[(mesh,'3f 24x','point')])
bg=c.vertex_array(sky,[]);post=c.vertex_array(final,[])
size=(3840,2160)
layer=c.texture(size,4,dtype='f2');layer.repeat_x=layer.repeat_y=False;layer.use(0)
scene_z=c.depth_texture(size);scene_z.compare_func='';scene_z.use(24)
target=c.framebuffer([layer],depth_attachment=scene_z)
sharp_image=c.texture(size,4);sharp_image.use(25)
sharp_fb=c.framebuffer([sharp_image])
lens_program=program(quad,code('lens.glsl'))
lens_program['sharpImage']=25;lens_program['sceneZ']=24
lens_buffer=c.texture(size,4,dtype='f2')
lens_fb=c.framebuffer([lens_buffer])
lens_program['horizontal']=28
lens_pass=c.vertex_array(lens_program,[])
output=c.simple_framebuffer(size,components=3)
shadow=c.depth_texture((2048,2048));shadow.compare_func='<=';shadow.use(9);shadow.repeat_x=shadow.repeat_y=False
shadowfb=c.framebuffer(depth_attachment=shadow)
from marking import marking
label=marking()
tex=[]
for i,(name,file) in enumerate([('emblem','Emblem.png'),('label',None),('last','Last.png'),('worlds','Worlds.png'),('weather','../Track01_R5/Weather.png'),('cloud','../Track01_R5/Veil.png'),('rock','../Track02/Basins.png'),('skyTex','../Track01_R5/Nebula.png')],1):
 im=Image.open(file).convert('RGB') if file else label
 if name!='worlds':im=im.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
 tx=c.texture(im.size,3,im.tobytes());tx.build_mipmaps();tx.use(i);tex.append(tx)
 for p in [sky,hull,final]:
  if name in p:p[name]=i
hull['shadow']=9
im=Image.open('Materials.png').convert('RGB')
tiles=c.texture(im.size,3,im.tobytes());tiles.build_mipmaps(0,4);tiles.use(10)
hull['tiles']=10
receiver_img=Image.open('Receiver.png').convert('RGB')
receiver=c.texture(receiver_img.size,3,receiver_img.tobytes())
receiver.build_mipmaps(0,5);receiver.anisotropy=4.;receiver.repeat_y=False;receiver.use(23)
hull['receiver']=23
import debris,maps
dustImage=Image.open('IoDust.png').convert('RGB')
dust=c.texture(dustImage.size,3,dustImage.tobytes())
dust.build_mipmaps();dust.repeat_x=False;dust.repeat_y=False
dust.use(26);sky['dustMap']=26
bind=maps.setup(c,sky)
responses=np.load('Responses.npy')
leads=np.load('Lead.npy')
voices=np.load('Voice.npy')
melody=np.load("Melody.npy")
ring_keys=np.load("RingKeys.npy")
arms=np.load('Arms.npy')
leads[3651:4366]=voices[3651:4366]
def planet_score():
 # Short attack, separate decays for three independently excited latitudes.
 env=np.zeros_like(responses)
 for row in code('Responses.tsv').splitlines()[1:]:
  _,i,band,tone,w=row.split()
  i=int(i); w=float(w)
  k=0 if band=='low' else 1+int(tone)%3
  if k and w<.54: continue
  for j in range(-1,25):
   if 0<=i+j<len(env):
    gain=.26 if j<0 else exp(-j/(4.5 if k else 5.4))
    env[i+j,k]=max(env[i+j,k],gain*min(1,w)**1.55)
 return env
ion=planet_score()
# Accent stays on the transient. Round the attack and extend only the release.
hits=np.load('Drums.npy')
percussion=np.load('Percussion.npy')
# Keep the kick separated from snare on Jupiter.
hits[1511:1711]=percussion[1511:1711,0]
drum=np.clip(hits,0.,1.)
for f in range(1,len(hits)):
 drum[f]=max(drum[f],drum[f-1]*exp(-1/5.8))
# Short shoulder before impact, full value on the note; no delay.
for dt,gain in [(1,.73),(2,.37),(3,.12)]:
 drum[:-dt]=np.maximum(drum[:-dt],gain*hits[dt:])
ion[:,0]=.09+.22*drum
ion[:,1:]*=.64
# Outer planets, from the limb of Uranus through blue dusk.
outer=np.load("Outer.npy")
melody[3984:5117,:2]=outer[3984:5117]
ion[3984:5117,1:]=0.
ion[3984:5117,0]=.09+.19*percussion[3984:5117,0]
# Same pitch and envelope as Neptune. Only the diffuse tail is softened.
comet=outer[5117:5468]
tail=np.convolve(np.pad(comet[:,0],(4,4),mode="edge"),np.array([1,2,3,5,7,4,2,1,0])/25.,mode="valid")
leads[5117:5468]=np.column_stack((tail,tail,comet[:,1],comet[:,0]))
mars_keys=np.zeros((5833,8),'f')
mars_hz=[261.6,277.2,311.1,349.2,392.,415.3,466.2,523.3]
storm_ids=np.zeros_like(mars_keys)
for line in code('MarsPhrase.tsv').splitlines()[1:]:
 _,frame0,hz,weight,role=line.split()
 k=mars_hz.index(float(hz))
 f0=int(frame0)
 storm_ids[f0:,k]=f0
 for dt in range(-1,17):
  decay=1.55 if role=='turn' else 2.42
  v=(.24+.76*float(weight))*(.09 if dt<0 else exp(-dt/decay))
  mars_keys[f0+dt,k]=max(mars_keys[f0+dt,k],v)
# Preserve the exact entrance to the approved following phrase.
for frame in range(1248,1262):
 mars_keys[frame]=0
 for t,h,w in [(51.342609,415.3,.698),(51.473043,349.2,.954),(51.733913,311.1,.783),(51.864348,349.2,.667),(52.125217,349.2,.936),(52.386087,415.3,.47),(52.516522,349.2,.797)]:
  dt=frame-round(t*24)
  if -1<=dt<17:
   k=mars_hz.index(h)
   mars_keys[frame,k]=max(mars_keys[frame,k],(.24+.76*w)*(.09 if dt<0 else exp(-dt/2.42)))
hats=np.load('Hats.npy')
beacons=np.load('Beacon.npy')
albedo=np.array([[.15,.49,1],[1,.57,.34],[1,.24,.075],[.46,.74,1],[.59,.59,.65],[1,.68,.32],[.1,.91,1],[.1,.29,1],[1,.24,.035],[1,.5,.18],[.4,.4,.4],[.4,.4,.4],[.2,.57,.89],[.39,.6,1],[.45,.69,1],[.62,.83,1]])
field,rocks=debris.init(c,program)
rh=np.load('../Rhythm/03.npz')
def setvals(prog,**kw):
 for k,x in kw.items():
  if k not in prog:continue
  if isinstance(x,np.ndarray) and x.ndim==2:prog[k].write(x.T.astype('f').tobytes())
  else:prog[k].value=tuple(x) if isinstance(x,(np.ndarray,list)) else x
from route import scene
def frame(i,vent_light=1.,dof=True):
 sky["ventLight"]=float(vent_light)
 t=i/24
 j,u,A,B,L,roll,glimpse,focal,satellite,pose=scene(i)
 pulse=float(rh['bass'][i]+.51*rh['low_attack'][i]);top=float(.56*rh['bright'][i]+rh['mid'][i])
 if j in (27,28):pulse=0.;top=.38
 L=norm(L)
 bind(A[3],B[3])
 setvals(sky,snare=float(percussion[i,1]),phrase=melody[i,:2],innerKeys=ring_keys[i,:3],outerKeys=ring_keys[i,3:])
 setvals(sky,stormLow=storm_ids[i,:4],stormHigh=storm_ids[i,4:],marsLow=mars_keys[i,:4],marsHigh=mars_keys[i,4:],lanes=arms[i],hat=float(hats[i]),ion=ion[i],lead=leads[i],satellite=satellite,signal=responses[i],T=t,local=u,primary=A,secondary=B,roll=roll,pulse=pulse,treble=top,shot=j,light=L,glimpse=glimpse)
 setvals(sky,beacon=float(beacons[i]),echo=[9.,9.])
 if pose:
  E,cam=pose
  if j==29:
   lens=cam@([5.83,-.26,.67]-E)
   setvals(sky,echo=1.82*lens[:2]/-lens[2])
  sun=cam.T@L
  sv=basis(sun)
  center=cam@([0,.66,0]-E)
  delta=np.array(A[:2])-focal*center[:2]/-center[2]
  bounce=cam.T@norm([*delta,-.48])
  amount=min(.85,A[2]/(.41+np.linalg.norm(delta)))*(.58 if A[3]>=0 else 0.)
  emitter=np.zeros(3)
  if j==9:
   offset=delta+A[2]*np.array([-sin(roll),cos(roll)])*1.06
   emitter=cam.T@norm([*offset,-.48])*(.34*vent_light/(.6+np.dot(offset,offset)))
  setvals(hull,vent=emitter,lead=leads[i],focal=focal,bounce=bounce,lightTint=albedo[A[3]]*amount*(1.+(.54*ion[i,0] if A[3] in (0,1,2,5,6,7,9) else 0.)),testGlass=True,beacon=float(beacons[i]),signal=responses[i],camera=cam,E=E,L=sun,sunview=sv,t=t,beat=top)
  setvals(cast,sunview=sv)
  shadowfb.use();shadowfb.clear(depth=1.);c.enable(gl.DEPTH_TEST);depth.render();c.disable(gl.DEPTH_TEST)
 target.use();target.clear();bg.render(vertices=3)

 if pose:
  c.enable(gl.DEPTH_TEST);va.render();c.disable(gl.DEPTH_TEST)
 if j in (14,18):
  setvals(field,planet=A[:3],stage=float(j),u=u,bank=roll,L=L,hit=pulse,ice=j!=6)
  c.enable(gl.DEPTH_TEST);rocks.render();c.disable(gl.DEPTH_TEST)
 # Keep the hull illustration and opening match cut sharp.
 active=dof and j!=0 and (pose is not None or j in (14,18))
 layer.build_mipmaps(0,5)
 (sharp_fb if active else output).use();final['t']=t;post.render(vertices=3)
 if active:
  lens_program['focus']=float(-center[2]) if pose else 0.
  # Unbind the intermediate sampler while writing to it.
  sharp_image.use(28);lens_program['second']=False
  lens_fb.use();lens_pass.render(vertices=3)
  lens_buffer.use(28);lens_program['second']=True
  output.use();lens_pass.render(vertices=3)
 return output.read(components=3)
def proof(indices):
 images=Image.new('RGB',(3*416,234*ceil(len(indices)/3)))
 for n,i in enumerate(indices):
  im=Image.frombytes('RGB',size,frame(i)).transpose(Image.Transpose.FLIP_TOP_BOTTOM)
  images.paste(im.resize((416,234),Image.Resampling.LANCZOS),(n%3*416,n//3*234))
 images.save('Study.jpg',quality=94)
def run(count=5833,start_frame=0):
 import time
 music=next(Path('../..').glob('*Remastered/*03 Voyager.flac'))
 dest=Path('Voyager_4K.mp4')
 cmd='ffmpeg -y -v error -f rawvideo -pix_fmt rgb24 -s 3840x2160 -r 24 -i - -i'.split()+[music]+'-map 0:v -map 1:a -map_metadata -1 -vf vflip,scale=out_color_matrix=bt709:out_range=tv,format=yuv420p -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:v h264_nvenc -preset p6 -profile:v high -b:v 42M -maxrate 50M -bufsize 84M -g 48 -bf 2 -c:a aac -b:a 384k -movflags +faststart VoyagerFocus.tmp.mp4'.split()
 p=sp.Popen(cmd,stdin=sp.PIPE)
 start=time.monotonic()
 for i in range(start_frame,count):
  p.stdin.write(frame(i))
  if i%300==0:print(i,round(time.monotonic()-start,1),flush=True)
 p.stdin.close()
 assert p.wait()==0
 if count==5833:Path('VoyagerFocus.tmp.mp4').replace(dest)
if __name__=='__main__':
 if 'movie' in sys.argv:run()
 elif 'r8' in sys.argv:run(5493,3651)
 elif 'brass' in sys.argv:run(4372,3651)
 elif 'io' in sys.argv:run(2034,1890)
 elif 'mars' in sys.argv:run(1554,1056)
 elif 'earth' in sys.argv:run(1104)
 else:proof([int(i) for i in sys.argv[1:]])
