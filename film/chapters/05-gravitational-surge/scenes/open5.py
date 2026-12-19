from pathlib import Path
import numpy as np, subprocess as sp,os,sys
from PIL import Image,ImageDraw
root=Path(__file__).resolve().parent
os.chdir(root.parent/'Track04')
sys.path.insert(0,os.getcwd())
import render as r
import moderngl as gl
mask=Image.open(root/'Plasma.png').convert('RGB').transpose(Image.Transpose.FLIP_TOP_BOTTOM)
ctx=r.c
letters=ctx.texture(mask.size,3,mask.tobytes());letters.repeat_x=letters.repeat_y=False;letters.build_mipmaps()
binary=r.code('binary.inc')
binary=binary[:binary.index(' float a=.49+')]+''' float t=max(0.,T-323.);
 float w=max(t-15.,0.);
 float a=12.55858+.039*t+1.047*(1.-exp(-.369*t))+.24*(w-1.9*(1.-exp(-w/1.9)));
'''+binary[binary.index(' vec3 b=vec3(cos(a),.55'):]
binary=binary.replace('vec3 systemView',r.code(root/'surge.inc')+'\nvec3 systemView').replace('c+=streamLight(p,a,b,T,.34+.35*note.x);','''c+=streamLight(p,a,b,T,(.34+.35*note.x)*(1.-.88*smoothstep(325.,330.,T)+.52*smoothstep(340.,346.,T)));
 c+=arcs(p,a,b,bend);
''').replace('c=c*trans+light;', 'c=c*trans+light*(1.+.21*hit.x+.54*hit.y);')
# Scale both physical disk radii and both sky deflection fields, including shutter history.
binary=binary.replace('float ra=.078/(1.+A.z),rb=.061/(1.+B.z);','float ra=.078*surgeScale.x/(1.+A.z),rb=.061*surgeScale.x/(1.+B.z);').replace('.078/(1.+pa.z)', '.078*surgeScale.y/(1.+pa.z)').replace('.061/(1.+pb.z)', '.061*surgeScale.y/(1.+pb.z)').replace('arcs(p,a,b,bend)','arcs(p,a,b,bend,ra,rb)')
assert binary.count('surgeScale.')==4
beats=np.loadtxt(root/'KickIntro.tsv',skiprows=1)
def size_at(frame):
 dt=(frame-beats[:,1])/24
 return 1.+.042*np.max(beats[:,2]*np.exp(-np.square(dt/np.where(dt<0,.041,.115))))
binary=binary.replace('vec2 surgeScale','vec4 surgeScale').replace('.061*surgeScale.x','.061*surgeScale.z').replace('.061*surgeScale.y','.061*surgeScale.w')
pulse=np.load(root/'Beat.npy')
lake=r.code('lake.frag').replace('float deep=.81*smoothstep(302.,320.,T);','float deep=.81+.19*smoothstep(323.,326.,T);').replace('vec2 field=(screen-centre)/mag;','vec2 field=travel(screen-centre);').replace('vec3 ray=normalize(transpose(view)*vec3(screen-shift,F));','''if(T>=326.){frag=vec4(systemView(travel(screen)),1.);return;}
 vec3 ray=normalize(transpose(view)*vec3(screen-shift,F));''')
program=ctx.program(vertex_shader=r.quad,fragment_shader=r.lib+binary+lake)
for k in program:
 if k in r.lake and program[k].gl_type==35678:program[k].value=r.lake[k].value
program['letters']=21
r.lake=program;r.sceneQuad=ctx.vertex_array(program,[])
orig=r.give
music=next(Path('..','..').glob('*Remastered'))
track=next(music.glob('*05 Grav*.flac'))
x=np.frombuffer(sp.check_output(['ffmpeg','-v','error','-i',track,'-t','25','-vn','-ar','12000','-ac','1','-f','f32le','-']),np.float32)
s=np.abs(np.fft.rfft(np.lib.stride_tricks.sliding_window_view(np.pad(x,(600,601)),1200)[::500]*np.hanning(1200)))
bass=np.linalg.norm(s[:,2:11],axis=1);bass=np.minimum(1,bass/300)
high=np.linalg.norm(s[:,120:490],axis=1);high=np.minimum(1,high/125)
def draw(i,proof=False):
 t=i/24
 def give(p,**kw):
  if 'T' in kw:kw['T']=323+t
  orig(p,**kw)
 r.give=give
 letters.use(21)
 program['surgeScale'].value=tuple(1+.042*np.array([pulse[i,k]*(1-s)+pulse[max(0,i-1),k]*s for k in (0,1) for s in (0,.336)]))
 program['hit'].value=(bass[i],np.exp(-abs(t-11.04)*5),high[i])
 return r.frame(7751,proof)
if __name__=='__main__':
 if len(sys.argv)>1:
  board=Image.new('RGB',(1440,1080))
  for j,t in enumerate([0,2,5,7.5,9.75,10.6,11.04,13,16,17.75,19,22]):
   im=draw(round(t*24),True)
   board.paste(im.resize((480,270),Image.Resampling.LANCZOS),(480*(j%3),270*(j//3)))
  board.save(root/'Board.jpg',quality=96)
 else:
  p=sp.Popen('ffmpeg -v error -y -f rawvideo -pix_fmt nv12 -s 3840x2160 -r 24 -i - -an -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:v h264_nvenc -preset p6 -profile:v high -b:v 43M -maxrate 54M -bufsize 86M -bf 2 -g 48'.split()+[root/'Part00.mp4'],stdin=sp.PIPE)
  for i in range(552):
   p.stdin.write(draw(i))
   if i%96==0:print(i,flush=True)
  p.stdin.close();assert p.wait()==0
