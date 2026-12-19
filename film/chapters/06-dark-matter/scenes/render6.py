from cut6 import *
setup=Path('intro3.py').read_text(encoding='utf-8-sig').split('x,r=sf.read')[0]
exec(setup.replace("orbit.inc","orbit6.inc").replace("weave3.vert","dust6.vert").replace("replace(\",'Valley.png','Range.png'\",\"\")","replace(\"'Valley.png','Range.png'\",\"'Cosmos.png','../Track03/8k_saturn.jpg'\")").replace('pen.use(7)','pen.use(12)').replace('dp["pen"]=7','dp["pen"]=12').replace("code('sky3.frag')","code('continuation.frag')"))
assert len(tex)==8
opening=p,draw
with Image.open('Aurora7.png') as atlas7:
 aurora7=c.texture(atlas7.size,1,atlas7.convert('L').tobytes(),alignment=1)
 aurora7.build_mipmaps()
 aurora7.repeat_x=aurora7.repeat_y=False
 aurora7.use(13)
score=np.load('Cues.npy')
first=np.loadtxt('Light.tsv')
def shader(kind):
 w=code('../Track05/worlds.glsl')
 fs=lib+code('../Track05/base.glsl')+'const float TAU=6.2831853;\n'+w[:w.index('vec3 giant')]+code('space.inc')+code('dive12.inc')+code(kind+'.frag')
 pr=c.program(vertex_shader=quad,fragment_shader=fs)
 for i,k in enumerate(['gas','art','world','moon','milky','stone','cosmos','saturn']):
  if k in pr:pr[k]=i
 if "curtains" in pr:pr["curtains"]=13
 return pr,c.vertex_array(pr,[])
def web():
 from network import fibres
 program=c.program(vertex_shader=code('web.vert').replace('void main()',code('dive12.inc')+'void main()'),fragment_shader='#version 430\nin vec3 tint;out vec4 frag;void main(){vec2 v=gl_PointCoord-.5;float r=dot(v,v);frag=vec4(tint*(exp(-36.*r)+.16*exp(-12.*r)),0.);}')
 verts=c.buffer(fibres().tobytes())
 return program,c.vertex_array(program,[(verts,'3f 1f 1f','loc','weight','trail')])
def arm11():
 rng=np.random.default_rng(61011)
 clouds=[]
 for j in range(9):
  level=np.exp(-.97*j)
  centres=rng.normal(size=(138,3))*[.38,.24,.093]
  points=np.repeat(centres,74,axis=0)+rng.normal(size=(138*74,3))*[.042,.042,.018]
  points[:,2]+=.10
  points=points[np.hypot(points[:,0],points[:,1])>.018]
  clouds.append(np.column_stack((points,np.full(len(points),level),rng.random((len(points),2)))))
 data=np.vstack(clouds).astype('f4')
 prog=c.program(vertex_shader=code('arm11.vert').replace('void main()',code('dive12.inc')+'void main()'),fragment_shader=code('arm11.frag'))
 buf=c.buffer(data.tobytes())
 return prog,c.vertex_array(prog,[(buf,'3f 1f 2f','pos','level','seed')])
def frame(j,i):
 t=i/24; u=(i-cuts[j])/(cuts[j+1]-cuts[j])
 a=score[i]
 if j==1:
  m=min(1.,(i-720)/22)
  a=a.copy();a[:4]=(1-m)*first[min(i,len(first)-1)]+m*a[[2,3,2,1]]
 for pr in ([p,dp] if j==1 else [p]):
  for k,v in dict(T=t,clock=t,phase=u,shot=j,drums=tuple(a[:4]),s0=tuple(a[4:8]),s1=tuple(a[8:12]),s2=tuple(a[12:16])).items():
   if k in pr:pr[k]=v
 fb.use();draw.render(vertices=3)
 if j==1:
  c.enable(gl.BLEND);dust.render(mode=gl.POINTS,vertices=108000);c.disable(gl.BLEND)
 if j>=16:
  if 'network' not in cache:cache['network']=web()
  net,vao=cache['network']
  for k,v in dict(clock=t,pixels=size[0]/3840.,drums=tuple(a[:4]),s0=tuple(a[4:8]),s1=tuple(a[8:12]),s2=tuple(a[12:16])).items():
   net[k]=v
  c.enable(gl.BLEND);vao.render(mode=gl.POINTS);c.disable(gl.BLEND)
 if j==18 and 380.<t<398.:
  if 'arm11' not in cache:cache['arm11']=arm11()
  ap,av=cache['arm11']
  ap['age']=t-377
  ap['pixels']=size[0]/3840.
  c.enable(gl.BLEND);av.render(mode=gl.POINTS);c.disable(gl.BLEND)
 hdr.build_mipmaps(0,6);hdr.use(9);end.use();develop.render(vertices=3)
 if proof:return Image.frombytes('RGB',size,end.read(components=3)).transpose(Image.Transpose.FLIP_TOP_BOTTOM)
 conv.run(60,135,1);c.memory_barrier();return packed.read()
ids=list(map(int,sys.argv[2:]))
if proof:board=Image.new('RGB',(1440,270*len(ids)))
cache={}
for n,j in enumerate(ids):
 kind='near' if j<=5 or j in (12,13,14,15) else 'deep'
 if j==1:p,draw=opening
 else:
  if kind not in cache:cache[kind]=shader(kind)
  p,draw=cache[kind]
 if proof:
  for m,u in enumerate((.04,.49,.96)):
   im=frame(j,round(cuts[j]*(1-u)+cuts[j+1]*u))
   board.paste(im.resize((480,270),Image.Resampling.LANCZOS),(480*m,270*n))
  board.save(f'Panel{ids[0]}.jpg',quality=95)
 else:
  dest=Path(f'Part{j:02}.mp4')
  proc=sp.Popen('ffmpeg -v error -y -f rawvideo -pix_fmt nv12 -s 3840x2160 -r 24 -i - -an -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:v h264_nvenc -preset p6 -profile:v high -b:v 43M -maxrate 54M -bufsize 86M -bf 2 -g 48'.split()+['work'+dest.name],stdin=sp.PIPE)
  start=time.monotonic()
  for i in range(cuts[j],cuts[j+1]):proc.stdin.write(frame(j,i))
  proc.stdin.close();assert proc.wait()==0;Path('work'+dest.name).replace(dest)
  print(j,plans[j][-1],round(time.monotonic()-start,2),flush=True)

