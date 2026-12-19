from pathlib import Path
import os,sys,time,subprocess as sp
import numpy as np,moderngl as gl,soundfile as sf
from scipy.ndimage import gaussian_filter
from scipy.signal import find_peaks
from scipy.spatial.transform import Rotation
from PIL import Image
here=Path(__file__).resolve().parent
os.chdir(here.parent/'Track02')
sys.path.insert(0,os.getcwd())
import strata
run=strata.Run(7)
run.crystal((0,0,0),[1.15,1.3,4.1],6,sides=5)
v=run.blocks[1][0][:,[2,0,1]]
v=v@Rotation.from_euler('x',-.324).as_matrix().T
planes=strata.ConvexHull(np.unique(v,axis=0)).equations.astype('f')
# Intersect the pentagonal body with a shallow polished longitudinal face.
from scipy.optimize import linprog
height=.862
nx,ny,nz,w=planes.T
# largest centred 10:2.15 rectangle in the actual cross section
fit=linprog([0,0,-1],A_ub=np.stack([nx,ny,abs(nx)+.215*abs(ny)],1),b_ub=-w-height*nz,bounds=[(-.14,.14),(-.16,.16),(0,None)])
assert fit.success
cx,cy,half=fit.x
# Centre lettering on the actual face, allowing independent bevel widths.
def limits(axis):
 return [sign*linprog(sign*np.eye(2)[axis],A_ub=planes[:,:2],b_ub=-w-height*nz,bounds=(None,None)).fun for sign in (1,-1)]
cx=np.mean(limits(0));cy=np.mean(limits(1))
half=min(2.62,np.min((-w-height*nz-cx*nx-cy*ny)/np.maximum(abs(nx)+.145*abs(ny),1e-7)))
print("face",cx,cy,half)
assert half>2.23
for dx in [-.87,.87]:
 for dy in [-.115,.115]:
  assert (nx*(cx+half*dx)+ny*(cy+half*dy)+nz*height+w).max()<-.005
planes=np.vstack((planes,[0,0,1,-height])).astype('f')
os.chdir(here)
code=lambda p:Path(p).read_text(encoding='utf-8-sig')
c=gl.create_standalone_context(require=430)
print(c.info['GL_RENDERER'])
W=int(sys.argv[1]);H=W*9//16
size=(W,H)
quad="""#version 430
out vec2 uv;
void main(){uv=vec2(gl_VertexID&1,gl_VertexID>>1)*2.;gl_Position=vec4(2.*uv-1.,0.,1.);}"""
lib=code('sea.glsl')
ruby=code('ruby_reference.glsl')
ruby=ruby[ruby.index('vec3 ruby('):ruby.index(' float d=(-p.y')]+ ' return body; }'
ruby=ruby.replace('i<56','i<57').replace('uncut(V,a)','V.yzx').replace('uncut(spinRuby(refract(-D,N,.732),-dt),a)','refract(-D,N,.835).yzx').replace('vec4 f=cutPlane[i];','vec4 f=cutPlane[i].yzxw;').replace('lamp.yz=turn(1.3)*lamp.yz;','').replace('lamp.xy=turn(a)*lamp.xy;','').replace('spinRuby(lamp,dt)','lamp')
prog=c.program(vertex_shader=quad,fragment_shader=lib+code('ocean.frag').replace('// MATERIAL',ruby))
prog['panel']=(cx,cy,half)
prog['cutPlane'].write(planes.tobytes())
alphabet=dict(zip('UNIDETFSGAL',range(11)))
prog['letters'].write(np.array([alphabet.get(ch,-1) for ch in 'UNIDENTIFIED SIGNALS'],'i4').tobytes())
scriptImage=Image.open(here/'Glyphs.png').convert('L')
scriptTex=c.texture(scriptImage.size,1,scriptImage.tobytes(),alignment=1)
scriptTex.build_mipmaps();scriptTex.use(15);prog['script8']=15
sea=c.vertex_array(prog,[])
cell=c.program(vertex_shader=code('swim.vert'),fragment_shader=lib+code('swim.frag').replace('// CROSSING',code('crossing.glsl')))
buf=c.buffer(reserve=19000*24)
swim=c.vertex_array(cell,[(buf,'4f 2f /i','loc','id')])
finish=c.program(vertex_shader=quad,fragment_shader="""#version 430
in vec2 uv;uniform sampler2D pic;out vec4 frag;
void main(){
 vec3 a=textureLod(pic,uv,0.).rgb;
 vec3 b=textureLod(pic,uv,3.4).rgb;
 vec3 d=textureLod(pic,uv,5.7).rgb;
 a+=.24*max(vec3(0),b-.24)+.34*max(vec3(0),d-.21);
 a=a/(1.+.58*max(a-.66,vec3(0)));
 frag=vec4(pow(max(vec3(0.),a),vec3(.91)),1.);
}""")
show=c.vertex_array(finish,[])
bg=c.texture(size,4,dtype='f2');scene=c.texture(size,4,dtype='f2')
for tx in [bg,scene]:tx.repeat_x=tx.repeat_y=False
A=c.framebuffer([bg]);B=c.framebuffer([scene]);out=c.simple_framebuffer(size)
rng=np.random.default_rng(88)
def noise():
 a=sum(gaussian_filter(rng.normal(size=(768,768)),s,mode='wrap')*s**1.36 for s in [1,2,5,13,29,60])
 return np.uint8(np.clip(a/a.std()*44+127,0,255))
fog=c.texture((768,768),3,np.stack([noise() for _ in range(3)],-1).tobytes())
fog.use(0);bg.use(1);scene.use(2)
art=Image.open('Cytoplasm.png').convert('RGB')
fiber=c.texture(art.size,3,art.tobytes());fiber.build_mipmaps();fiber.use(4)
cell['fiber']=4
cell['world']=1;cell['insideTex']=3;finish['pic']=2
sys.path.insert(0,str(here.parent/'Track07'))
import hall
inside=c.texture(size,4,dtype='f2');inside.repeat_x=inside.repeat_y=False
interior=c.framebuffer([inside],c.depth_renderbuffer(size))
class HallShaders:
 def __truediv__(self,name):
  self.name=name
  return self
 def read_text(self,**kw):
  src=(here.parent/'Track07'/self.name).read_text(**kw)
  if self.name=='hall.vert':
   src=src.replace('gl_Position=vec4(pos.xy*mag','gl_Position=vec4(pos.xy*.76*mag')
  return src
drawHall=hall.setup(c,gl,HallShaders())
fiber.use(6)
inside.use(3)
dust=rng.uniform([-16,-9,-19,.004,-1,0],[16,9,4,.034,-1,1],(3300,6))
flakes=np.random.default_rng(1508).uniform([-13,-7,-13,.002,-2,0],[13,7,10,.016,-2,1],(13400,6))
r=np.load('../Rhythm/08.npz')
ids=find_peaks(r['mid'][:545]+.5*r['bright'][:545],distance=5,prominence=.18)[0]
ids=np.unique(np.r_[np.argmax(r['bright'][:30]),ids])
notes=r['seconds'][ids]
np.savetxt('attacks.tsv',np.c_[notes,r['mid'][ids]],fmt='%.5f')
def smooth(a,b,t):
 x=np.clip((t-a)/(b-a),0,1)
 return x*x*(3-2*x)
attacks=np.loadtxt('voices.tsv')
attacks=attacks[(attacks[:,0]>=8.24)&(attacks[:,0]<22)]
def draw(t):
 onset=t-attacks[:,0]
 weight=attacks[:,3]*np.exp(-np.maximum(0,onset)*8.7)*(onset>=-.0001)
 drum=float(min(.89,weight.max()**1.45*1.42))
 
 j=max(0,np.searchsorted(notes,t+.021)-1)
 ping=np.exp(-abs(t-notes[j])*6.5) if t>=notes[0]-.021 else 0.
 beat=float(np.interp(t,r['seconds'],r['bass']))
 rot=Rotation.from_euler('xyz',[.135*np.sin(.51*t),.37*np.cos(.32*t)+.09,.19*np.sin(.26*t-.38)]).as_matrix()
 pts=[]
 for a in range(7):
  for b in range(10):
   i=10*a+b
   angle=b*.62831853+.185*np.sin(78*i)+t*(.34+.022*a)+.94*a
   radius=2.1+.69*(.5-.5*np.cos(i*15.7+i*.37))+.15*np.sin(angle*2+a)
   x=-(.105 if i==69 else 0.)-3.49+1.14*a+.24*np.sin(angle*3+a)
   pos=rot@np.array([x,radius*np.sin(angle),radius*np.cos(angle)])
   pts.append([*pos,.37 if i==0 else .075+.108*(.5+.5*np.cos(i*38)),i,(i*.618)%1])
 # A loose group is carried away from the outer tip by the current.
 for k in range(4):
  a=k*2.094+.23*t
  u=smooth(14.,22.,t)
  pos=np.array([5.2+.51*np.cos(a)-1.1*u,.53*np.sin(a)+.45-.48*u,1.25+.74*u+.12*k])
  if k==3:pos=np.array([5.2-1.1*u,.43-.48*u,1.45+.74*u])
  pts.append([*pos,.137 if k!=3 else .24,73+k,.6])
 pts=np.array(pts)
 if os.getenv("AUDIT"):
  from scipy.spatial.distance import pdist,squareform
  ds=squareform(pdist(pts[:,:3]))-pts[:,3,None]-pts[None,:,3]+np.eye(len(pts))*100
  clash=np.argwhere(np.triu(ds<0,1))
  assert not len(clash),(t,clash,ds.min())
  assert np.all(((pts[:,:3]@rot)@planes[:,:3].T+planes[:,3]).max(1)>pts[:,3])
  return
 lead=pts[0,:3]
 u=smooth(.015,3.9,t)
 e=smooth(14.,22.8,t)
 eye=(1-u)*(lead+[0,0,.228])+u*np.array([-1.4+1.68*smooth(2.,10.,t)+3.93*e,.1+.24*np.cos(t*.51),10.5-3.8*smooth(3.5,12.,t)-3.06*e])
 particles=dust.copy()
 particles[:,1]+=.045*t+.17*np.sin(dust[:,0]+t*.45)
 particles[:,0]+=.34*np.sin(t*.24+dust[:,2])
 snow=flakes.copy()
 snow[:,0]+=.17*np.sin(snow[:,2]+.72*t)
 snow[:,1]+=.065*t+.19*np.cos(snow[:,0]*.88+.37*t)
 allp=np.vstack([particles,snow,pts])
 allp=allp[allp[:,2]<eye[2]-.08]
 allp=allp[np.argsort(allp[:,2])].astype('f')
 buf.write(allp.tobytes())
 for p in (prog,cell):
  for k,val in dict(eye=tuple(eye),res=size,t=t,beat=beat,drum=drum,ping=ping,hit=float((j*7)%20)).items():
   if k in p:p[k]=val
 prog['basis'].write(rot.T.astype('f').tobytes())
 if t<4. or abs(t-4.)<.001:
  interior.use();interior.clear(depth=1.)
  clock=6385/24+t
  mag=.062*np.exp(-1.9-3.94*smooth(247,267,clock))*.228/(eye[2]-lead[2])
  shift=np.array([-1600*smooth(254,268,clock),-490*smooth(255,268,clock),0])
  drawHall(clock,mag,shift,float(beat))
 A.use();sea.render(vertices=3)
 c.copy_framebuffer(B,A)
 B.use();c.enable(gl.BLEND);c.blend_func=gl.SRC_ALPHA,gl.ONE_MINUS_SRC_ALPHA
 swim.render(gl.TRIANGLE_STRIP,vertices=4,instances=len(allp));c.disable(gl.BLEND)
 scene.build_mipmaps(0,7)
 out.use();show.render(vertices=3)
 return out.read(components=3)
old='../Track07/Synthesis_R8_4K.mp4'
test=len(sys.argv)>2
start=time.time()
if os.getenv("AUDIT"):
 for i in range(-14,528):draw(i/24)
 sys.exit()
if test:

 for s in sys.argv[2:]:
  Image.frombytes('RGB',size,draw(float(s))).transpose(Image.Transpose.FLIP_TOP_BOTTOM).resize((640,360)).save(s+'.jpg',quality=94)
 print(time.time()-start)
 sys.exit()

# Exact join on the 48k stereo master. Last 4 seconds of 07 + 22 seconds of 08.
def flac(k):
 return str(next(Path('../..').glob(f'*Remastered/* {k} *.flac')))
cmd=['ffmpeg','-v','error','-nostdin']
read=sp.Popen(cmd+['-ss',str((6385-96)/24),'-i',old,'-vf',f'scale={W}:{H},vflip','-frames:v','96','-pix_fmt','rgb24','-f','rawvideo','-'],stdout=sp.PIPE)
dest=f'Signals_07-08_R15_{W}.mp4'
outcmd=cmd+['-y','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r','24','-i','-','-i',flac('07'),'-i',flac('08'),'-filter_complex','[1:a]atrim=start_sample=12578306,asetpts=PTS-STARTPTS[a];[2:a]atrim=end_sample=1056000,asetpts=PTS-STARTPTS[b];[a][b]concat=n=2:v=0:a=1[m]','-map','0:v','-map','[m]','-vf','vflip,scale=out_color_matrix=bt709,format=yuv420p','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-c:v','h264_nvenc','-preset','p5','-rc','vbr','-cq','15','-b:v','0','-c:a','aac','-b:a','320k','-movflags','+faststart',dest]
enc=sp.Popen(outcmd,stdin=sp.PIPE)
for i in range(-96,528):
 if i<0:
  data=read.stdout.read(W*H*3)
  assert len(data)==W*H*3

 if i>=-14:
  buf2=draw(i/24)
  if i<0:
   s=smooth(-.23,.0,i/24)
   data=Image.blend(Image.frombytes('RGB',size,data),Image.frombytes('RGB',size,buf2),s).tobytes()
  else:data=buf2
 enc.stdin.write(data)
 if i%48==0:print(i,round(time.time()-start,2),flush=True)
enc.stdin.close()
assert read.wait()==0 and enc.wait()==0

