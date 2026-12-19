from pathlib import Path
import numpy as np, subprocess as sp,sys,time
from PIL import Image
from cut import *
import moderngl as gl
c=gl.create_standalone_context(require=430)
proof=sys.argv[1]=='board'
size=(1152,648) if proof else (3840,2160)
def code(n):return Path(n).read_text(encoding='utf-8-sig')
quad='#version 430\nout vec2 uv;void main(){uv=vec2((gl_VertexID<<1)&2,gl_VertexID&2);gl_Position=vec4(2.*uv-1.,0,1);}'
lib='#version 430\n'+code('../Track04/common.inc').replace('// SUBSTRATE',code('../Track04/substrate.inc'))
post=c.program(vertex_shader=quad,fragment_shader=lib+code('../Track04/post.frag'))
develop=c.vertex_array(post,[])
tex=[]
files=['../Track04/Nebula.png','Flow.png','../Track03/8k_jupiter.jpg','../Track03/8k_moon.jpg','../Track04/SkyBelt.png','../Track02/Belt_Minerals.png','Valley.png','Range.png']
for i,file in enumerate(files):
 im=Image.open(file).convert('RGB').transpose(Image.Transpose.FLIP_TOP_BOTTOM)
 x=c.texture(im.size,3,im.tobytes());x.build_mipmaps();x.use(i);tex.append(x)
hdr=c.texture(size,4,dtype='f2');hdr.repeat_x=hdr.repeat_y=False;fb=c.framebuffer([hdr]);post['full']=9
resolved=c.texture(size,4);end=c.framebuffer([resolved]);resolved.use(10)
packed=c.texture((960,3240),4);packed.bind_to_image(0,read=False,write=True)
conv=c.compute_shader('#version 430\n'+code('../Track04/pack.comp'));conv['resolved']=10
blank=c.texture((1,1),4,bytes(4));blank.use(8);post['matter']=8;post['old']=8
post['T']=400.;post['shot']=1
score=np.load('Beat.npy')
with Image.open('../Track06/Cosmos.png') as atlas:
 im=atlas.convert('RGB').transpose(Image.Transpose.FLIP_TOP_BOTTOM)
 plasma=c.texture(im.size,3,im.tobytes())
 plasma.build_mipmaps();plasma.use(20)
for unit,asset in enumerate(('Materials','Receiver'),11):
 with Image.open('../Track03/'+asset+'.png') as atlas:
  im=atlas.convert('RGB')
  m=c.texture(im.size,3,im.tobytes());m.build_mipmaps();m.use(unit);tex.append(m)
def shader(name):
 s=code('../Track04/binary.inc')
 s=s[:s.index('vec3 systemView')]
 s=s.replace('float az=.27*s','float az=spin+.27*s').replace('float tilt=.245','float tilt=incline+.245')
 s=s.replace('return vec3(f.r,f.b,.5+.32*spiral+.18*filament);','''vec3 lava=flowAt(.5+.105*r*flow,lod);
 return mix(vec3(f.r,f.b,.5+.32*spiral+.18*filament),vec3(lava.r,lava.g+.16,lava.b+.42*filament),textureGain);''')
 if name=='pair':
  s=s.replace('float omega=s*.88*pow(1.55/r,1.5);','''float tidalMotion=(shot==8||(shot==1&&mode==5))?smoothstep(185.68,187.,clock)*(1.-smoothstep(202.,205.,clock)):0.;
  float omega=s*(.88+1.51*tidalMotion)*pow(1.55/r,1.5);''')
  s=s.replace('return mix(vec3(f.r,f.b,.5+', '''if(tidalMotion>0.){
    vec2 advect=turn(.82*s*log(r))*flow;
    vec3 clumps=flowAt(.5+.103*r*advect,lod+.22);
    float arc=atan(advect.y,advect.x);
    float braid=sin(34.*r+6.*arc+clumps.r*8.);
    float stream=pow(.5+.5*cos(79.*r+5.*arc+braid*1.8+6.*clumps.g),3.);
    float density=.38+.68*clumps.r+.85*stream+.46*pow(.5+.5*cos(3.*arc+4.*r),4.);
    lava=mix(lava,lava*density+clumps*.24*stream,tidalMotion);
  }
  return mix(vec3(f.r,f.b,.5+''')
 p=c.program(vertex_shader=quad,fragment_shader=lib+code('base.glsl')+s+code(name+'.glsl'))
 for i,k in enumerate(['gas','art','world','moon','milky','stone','valley','rangeMap']):
  if k in p:p[k]=i
 if 'blanket' in p:p['blanket']=11
 if 'optics' in p:p['optics']=12
 if "plasmaAtlas"  in p:p["plasmaAtlas"]=20
 return p,c.vertex_array(p,[])
ringSolo=np.zeros((len(score),7))
for attack,lane,hold in np.loadtxt('RingSolo.tsv'):
 if not cuts[7]<=round(24*attack)<cuts[8]: continue
 dt=(np.arange(len(score))-round(24*attack))/24
 env=np.where(dt>=0,(.50+.50*np.exp(-np.maximum(dt,0)/.106))*np.exp(-np.maximum(dt-hold,0)/.09),0.)
 ringSolo[:,int(lane)]=np.maximum(ringSolo[:,int(lane)],env)
# Only Midnight limb follows the solo. All other planetary rings follow drums.
for at,channel,level in np.loadtxt('Events.tsv'):
 if channel not in (0,1): continue
 n=round(at*24)
 if not any(cuts[j]<=n<cuts[j+1] for j in (2,10,13)): continue
 dt=np.arange(len(score))-n
 weights=(.60,1.,.34,0.,0.,0.,0.) if channel==0 else (0.,0.,0.,0.,.33,1.,.62)
 fade=np.exp(-np.maximum(dt,0)/(1.86 if channel==0 else 2.78))*(dt>=0)
 np.maximum(ringSolo,level*fade[:,None]*np.array(weights),out=ringSolo)
def frame(j,i):
 t=i/24;u=(i-cuts[j])/(cuts[j+1]-cuts[j])
 _,kind,x,y,roll,style,_=plans[j]
 a=score[i]
 if kind==2:
  a=a.copy();a[4:11]=ringSolo[i]
 for k,v in dict(T=323+t,clock=t,phase=u,shot=kind,mode=style,zoom=x+(y-x)*u,roll=roll,drums=tuple(a[:4]),s0=tuple(a[4:8]),s1=tuple(a[8:12]),s2=tuple(a[4:8]),note=(a[3],a[-1])).items():
  if k in p:p[k]=v
 fb.use();draw.render(vertices=3)
 hdr.build_mipmaps(0,6);hdr.use(9);end.use();develop.render(vertices=3)
 if proof:return Image.frombytes('RGB',size,end.read(components=3)).transpose(Image.Transpose.FLIP_TOP_BOTTOM)
 conv.run(60,135,1);c.memory_barrier();return packed.read()
if proof:
 ids=list(map(int,sys.argv[2:]));board=Image.new('RGB',(1152,216*len(ids)))
cache={}
for n,j in enumerate(ids if proof else map(int,sys.argv[2:])):
 name='array' if plans[j][1]==11 else 'pair' if plans[j][1] in (1,7,8,9) else 'worlds'
 if name not in cache:cache[name]=shader(name)
 p,draw=cache[name]
 if proof:
  for m,u in enumerate((.03,.51,.96)):
   im=frame(j,round(cuts[j]*(1-u)+cuts[j+1]*u))
   board.paste(im.resize((384,216),Image.Resampling.LANCZOS),(384*m,216*n))
  board.save('Look'+name+'.jpg',quality=94)
 else:
  dest=Path(f'Part{j:02}.mp4')
  proc=sp.Popen('ffmpeg -v error -y -f rawvideo -pix_fmt nv12 -s 3840x2160 -r 24 -i - -an -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:v h264_nvenc -preset p6 -profile:v high -b:v 43M -maxrate 54M -bufsize 86M -bf 2 -g 48'.split()+['work'+dest.name],stdin=sp.PIPE)
  start=time.monotonic()
  for i in range(cuts[j],cuts[j+1]):proc.stdin.write(frame(j,i))
  proc.stdin.close();assert proc.wait()==0;Path('work'+dest.name).replace(dest)
  print(j,plans[j][-1],round(time.monotonic()-start,2),flush=True)
