from pathlib import Path
import sys,os,math
from math import sin,cos,exp,hypot
root7=Path(__file__).resolve().parent
os.chdir(root7.parent/'Track06')
sys.path.insert(0,str(Path.cwd()))
exec(Path('render6.py').read_text(encoding='utf-8-sig').split('ids=list(map')[0])
orig=code
def code(path):
 s=orig(path)
 if path!='deep.frag':return s
 gas=s[s.index('float fly=age-17.'):s.index('c=mix(c,gas6,plunge);')]
 pair=s[s.index('float intro=smoothstep(23.'):s.index('\n  }\n }\n return c;',s.index('float intro=smoothstep(23.'))]
 pair=pair.replace('vec2 x=(q-centre)/r;', 'centre*=1.-.56*smoothstep(.18,.72,local);centre+=.003*smoothstep(0.,.26,local)*vec2(sin((44.+8.*k)*local+k),cos((53.-10.*k)*local+3.*k));vec2 x=(q-centre)/r;')
 if os.environ.get('DSS_ATOM_LIGHTS','1')!='0':
  pair=pair.replace('c=mix(c,sphere', '''float warm=smoothstep(0.,.36,local);
    sphere+=warm*hue*.59*smoothstep(.29,.82,glow);
    c+=warm*gas6*hue*.25*g(m*.35);
    c=mix(c,sphere''')
 return '''void main(){t=clock;u=1.;id=18.;float age=t-377., local=age-29.875;
 vec2 q=(uv-.5)*vec2(2.,1.125);
 '''+gas+'''vec3 c=gas6;
 '''+pair+'''
 float press=smoothstep(.7,1.51,local);
 float fade=smoothstep(1.34,2.05,local);
 vec2 line=turn(.308)*q;
 c+=vec3(1.,.5,.13)*press*g(line.y*66.)*g(line.x*13.)*2.;
 // Carry the opening plasma through the entire title, compressing the hottest wisps.
 vec3 sky=gas6*(.79/(1.+.61*gas6.r));
 c=mix(c,sky,fade);
 c+=vec3(1.,.38,.086)*g((local-1.505)*5.)*(3.*g(length(q)*5.)+.56*g(q.y*65.));
 frag=vec4(c,1.);}
 '''
p,draw=shader('deep')
def interaction7():
 # Share the stellar bridge material and samplers with the accepted Dark Matter.
 space=code('space.inc')
 base=code('../Track05/base.glsl')
 shared='\n'.join(line for line in lib.splitlines() if line.startswith(('float g(float x){','float hash(vec2 p){','mat2 turn(float t){')))
 pin=base[base.index('float pin('):base.index('vec3 heavens')]
 surface='\n'.join(line for line in space.splitlines() if line.startswith(('vec3 gold=', 'float sq(', 'vec2 fold6(', 'float wisps(')))
 band=space[space.index('vec3 band6('):].split('\n}',1)[0]+'\n}'
 band=band.replace('j<6','j<2').replace('x*5.+k*1.2','x*1.25+k*3.14159').replace('.115*sin(p)+.032*cos(8.*x','.037*sin(p)+.003*cos(2.*x').replace('.036*spread*w*sin(6.*x','.009*spread*w*sin(1.5*x')
 return '\n'.join((shared,pin,surface.replace('cosmos','paint'),band))
obj=c.program(vertex_shader=code(root7/'molecule.vert'),fragment_shader=code(root7/'molecule.frag').replace('// BAND6',interaction7()))
obj['paint']=6
lit=os.environ.get('DSS_ATOM_LIGHTS','1')!='0'
sources=c.buffer(reserve=4096*32)
sources.bind_to_storage_buffer(3)
obj['emission7']=float(lit)
buf=c.buffer(reserve=4096*40)
mesh=c.vertex_array(obj,[(buf,'3f 3f 4f /i','A','B','data')])
scene=c.framebuffer([hdr],depth_attachment=c.depth_renderbuffer(size))
hits=np.loadtxt(root7/'Steps.tsv',skiprows=1,usecols=2)
paths={'S':['46 16 05 04 13 33 42 41 30 00'],'Y':['06 23 46','23 20'],'N':['00 06 40 46'],'T':['06 46','26 20'],'H':['06 00','03 43','46 40'],'E':['46 06 00 40','03 33'],'I':['06 26','16 10','00 20']}
letters=[]
left=0
for char in 'SYNTHESIS':
 pts=[];edges=[]
 for stroke in paths[char]:
  last=None
  for xy in stroke.split():
   x,y=map(int,xy)
   if last is not None:
    count=round(hypot(x-X,y-Y))
    for j in range(1,count+1):
     pt=(left+X+(x-X)*j/count,Y+(y-Y)*j/count-3)
     if pt not in pts:pts.append(pt)
     edges.append((last,pts.index(pt)));last=pts.index(pt)
   else:
    pt=(left+x,y-3)
    if pt not in pts:pts.append(pt)
    last=pts.index(pt)
   X,Y=x,y
 letters.append((pts,edges,left+(1 if char=='I' else 2)))
 left+=4 if char=='I' else 6
def ease(x):
 x=min(1,max(0,x));return x*x*(3-2*x)
# Maximal matching keeps only real neighbour pairs after the second cut.
pairs=[]
for pts,edges,_ in letters:
 groups=list(range(len(pts)))
 used=set()
 for a7,b7 in edges:
  if a7 not in used and b7 not in used:
   groups[b7]=a7
   used.update([a7,b7])
 pairs.append(groups)
def flight(age):
 return max(0.,age)*(.48+.52*ease(age/.3))
def vibrate(pos,seed,t,amplitude):
 # Continuous local modes, well below the 12 Hz Nyquist limit at 24 fps.
 def axis(key):
  phase=seed*key+key
  freq=7.75+1.25*sin(phase*3.713)
  return amplitude*(.74*sin(math.tau*freq*t+phase)+.26*cos(math.tau*(15.5-freq)*t+phase*2.36))
 return (pos[0]+axis(1.73),pos[1]+axis(2.49),pos[2]+axis(4.63))
def geometry(t):
 peel,split,release=t-hits[13:16]
 def thread(age):return 1.-ease((age+.085)/.12)

 out=[]
 def add(a,b,r,k,f,w):out.append((*a,*b,r,k,f,w))
 for i,(pts,edges,centre) in enumerate(letters):
  dt=t-hits[i+2]
  if dt< -1.47:continue
  loc=[];energy=[]
  for j,(x,y) in enumerate(pts):
   seed=37*i+j*2.87
   d=dt+.47*(1-j/len(pts))
   factor=1-ease((d+.99)/.99)
   size7=ease((d+1.)/.57)
   z=.21*sin(seed*1.86+t*.45)+.4*cos(i+t*.6)
   pos=(x+factor*(3*cos(seed)+3.),y+factor*(6*sin(seed)+y),z+factor*3*cos(seed*3))
   f=exp(-((d+.02)/.18)**2)+.93*exp(-(dt/.21)**2)
   for beat in hits[11:13]:f+=.79*exp(-((t-beat+.14-.28*x/50)/.19)**2)
   if peel>-.16:
    f+=.75*sum(exp(-(age/.115)**2) for age in (peel,split,release))
    alpha=2.4*pairs[i][j]+4.7*i
    dist=flight(split)
    drift=flight(release)*(3.9+2.3*sin(seed+.8))
    pos=(pos[0]+dist*(1.67*cos(alpha)+.046*(x-24))+drift*cos(seed*1.71),
         pos[1]+dist*(2.52*sin(alpha)+.43*y)+drift*sin(seed*1.71),
         pos[2]+dist*2.8*cos(alpha*2.1)+drift*sin(.3+seed))
   rest=pos
   pos=vibrate(rest,seed,t,.032*(1.-ease(release/.25)))
   loc.append(pos);energy.append(f)
   if size7<.001:continue
   k=float(j%3==1)
   add(pos,pos,size7*(.238 if k else .278),k,f,seed)
   if j%3==0:
    az=seed+min(t,hits[13])*.47
    drift=flight(peel)*(4.8+sin(seed))
    anchor=rest if peel<0 else (x,y,.21*sin(seed*1.86+hits[13]*.45)+.4*cos(i+hits[13]*.6))
    end7=(anchor[0]+(.55+drift)*cos(az),anchor[1]+(.52+drift)*sin(az),anchor[2]+.44+drift*.76*sin(seed))
    end7=vibrate(end7,seed+13.47,t,.022*(1.-ease(peel/.25)))
    if thread(peel)>.001:add(pos,end7,.113*size7*thread(peel),1,k+f,seed)
    add(end7,end7,.089*size7,1,f,seed)
  for j,(a7,b7) in enumerate(edges):
   x,y=loc[a7],loc[b7]
   s=ease(1+(dt+.47*(1-max(a7,b7)/len(pts)))/.14)
   s*=thread(release if pairs[i][a7]==pairs[i][b7] else split)
   if s<=.001:continue
   k=.22 if j%3 else .78
   add(x,y,s*.208,k,energy[b7],j+.31*i)
 return np.array(out,'f4')
def frame7(t):
 a=score[-1]
 for k,v in dict(clock=406.875+t,phase=1.,shot=18,drums=tuple(a[:4]),s0=tuple(a[4:8]),s1=tuple(a[8:12]),s2=tuple(a[12:16])).items():
  if k in p:p[k]=v
 scene.use();scene.clear(depth=1.);draw.render(vertices=3)
 data=geometry(t)
 if len(data):
  obj['pan']=2+sum((letters[i][2]-letters[i-1][2])*ease((t-hits[i+2]+.62)/.54) for i in range(1,9))*(1-.5*ease((t-6.6)/6.85))
  obj['scale']=.033+.089*(1-ease((t-2.9)/10.65))+.003*ease((t-13.6)/6.4)
  obj['yaw']=.38*cos(.33*t)*(1-.82*ease((t-6)/7))
  obj['roll']=.23*(1-ease((t-2)/11))+.022*sin(t*.44)
  buf.write(data.tobytes())
  obj['seconds']=t
  c.enable(gl.DEPTH_TEST|gl.BLEND);c.blend_func=gl.ONE,gl.ONE_MINUS_SRC_ALPHA
  atoms=data[np.all(data[:,:3]==data[:,3:6],axis=1)]
  obj['lightCount']=len(atoms) if lit else 0
  if lit and len(atoms):
   color=np.array([1.,.2,.04])+atoms[:,7,None]*np.array([0.,.56,.18])
   power=color*(.94+.16*atoms[:,8,None])
   sources.write(np.column_stack((atoms[:,:3],atoms[:,6],power,atoms[:,7])).astype('f4').tobytes())
   scene.depth_mask=False
   c.blend_func=gl.DST_COLOR,gl.ONE
   obj['lightPass']=2
   mesh.render(mode=gl.TRIANGLE_STRIP,vertices=4,instances=len(data))
   scene.depth_mask=True
   c.blend_func=gl.ONE,gl.ONE_MINUS_SRC_ALPHA
  obj['lightPass']=0
  mesh.render(mode=gl.TRIANGLE_STRIP,vertices=4,instances=len(data))
  scene.depth_mask=False
  obj['lightPass']=1
  mesh.render(mode=gl.TRIANGLE_STRIP,vertices=4,instances=len(data))
  scene.depth_mask=True
  c.disable(gl.BLEND|gl.DEPTH_TEST)
 hdr.build_mipmaps(0,6);hdr.use(9);end.use();develop.render(vertices=3)
 if proof:return Image.frombytes('RGB',size,end.read(components=3)).transpose(Image.Transpose.FLIP_TOP_BOTTOM)
 conv.run(60,135,1);c.memory_barrier();return packed.read()
if proof:
 board=Image.new('RGB',(1152,324*4))
 for i,ts in enumerate([2.84,3.5,15.6,18.4,19.68,20.165,20.7,22.45]):
  im=frame7(ts)
  board.paste(im.resize((576,324),Image.Resampling.LANCZOS),(576*(i%2),324*(i//2)))
 board.save(root7/'Board.jpg',quality=96)
else:
 proc=sp.Popen('ffmpeg -v error -y -f rawvideo -pix_fmt nv12 -s 3840x2160 -r 24 -i - -an -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:v h264_nvenc -preset p6 -profile:v high -b:v 43M -maxrate 54M -bufsize 86M -bf 2 -g 48'.split()+[str(root7/'Title.mp4')],stdin=sp.PIPE)
 for i in range(540):proc.stdin.write(frame7(i/24))
 proc.stdin.close();assert proc.wait()==0

