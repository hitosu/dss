from pathlib import Path
import numpy as np, subprocess as sp,sys,time,soundfile as sf
from scipy.ndimage import gaussian_filter1d
from PIL import Image
import moderngl as gl
def code(n):return Path(n).read_text(encoding='utf-8-sig')
# Keep the same HDR, bloom and Rec.709 conversion as the approved last shot.
pipeline=code('../Track05/film.py')
exec(pipeline[pipeline.index('c=gl.create'):pipeline.index('score=np.load')].replace("'Flow.png'","'../Track05/Flow.png'").replace(",'Valley.png','Range.png'",""))
raw=code('../Track05/worlds.glsl')
src=lib+code('../Track05/base.glsl')+raw[:raw.index('float atlas')]+raw[raw.index('vec3 two('):raw.index('void main()')]+code('orbit.inc')+code('sky3.frag')
p=c.program(vertex_shader=quad,fragment_shader=src)
for i,k in enumerate(['gas','art','world','moon','milky','stone']):
 if k in p:p[k]=i
draw=c.vertex_array(p,[])
from currents import path
pen=c.texture((8192,3),4,path().tobytes(),dtype='f4')
pen.repeat_x=False
pen.use(7)
dp=c.program(vertex_shader='#version 430\nuniform float clock;uniform vec4 drums;\n'+code('orbit.inc')+code('weave3.vert'),fragment_shader='#version 430\nin vec3 tint;out vec4 frag;void main(){vec2 v=gl_PointCoord-.5;float r=dot(v,v);frag=vec4(tint*(exp(-22.*r)+.08*exp(-10.*r)),0.);}')
dp["pixels"]=size[0]/3840.;dp["pen"]=7;dust=c.vertex_array(dp,[])
c.enable(gl.PROGRAM_POINT_SIZE)
c.blend_func=gl.ONE,gl.ONE
x,r=sf.read(next(next(Path('../..').glob('*Remastered')).glob('*06 Dark*.flac')),frames=31*48000)
assert r==48000
s=np.abs(np.fft.rfft(np.lib.stride_tricks.sliding_window_view(np.pad(x.mean(1),(4000,4000)),8000)[::2000]*np.hanning(8000),n=9600))
def env(a,b):
 y=gaussian_filter1d(np.linalg.norm(s[:,a//5:b//5],axis=1),2.3)
 return np.minimum(1,(y/(np.percentile(y,96)+1e-8))**.66)
score=np.stack([env(215,405),env(410,850),env(100,1700),env(900,3000)],axis=1)
np.savetxt('Light.tsv',score,fmt='%.5f',delimiter='\t',header='24fps warm cold total air')
def frame(i):
 for pr in [p,dp]:
  pr['clock']=i/24
  pr['drums']=tuple(score[i])
 fb.use();draw.render(vertices=3)
 c.enable(gl.BLEND);dust.render(mode=gl.POINTS,vertices=108000);c.disable(gl.BLEND)
 hdr.build_mipmaps(0,6);hdr.use(9);end.use();develop.render(vertices=3)
 if proof:return Image.frombytes('RGB',size,end.read(components=3)).transpose(Image.Transpose.FLIP_TOP_BOTTOM)
 conv.run(60,135,1);c.memory_barrier();return packed.read()
if proof:
 board=Image.new('RGB',(1440,1080))
 for j,t in enumerate([11,12,13,14,15,16,18,21,22,23,24,25]):
  board.paste(frame(round(t*24)).resize((480,270),Image.Resampling.LANCZOS),(480*(j%3),270*(j//3)))
 board.save('Board3.jpg',quality=94)
else:
 proc=sp.Popen('ffmpeg -v error -y -f rawvideo -pix_fmt nv12 -s 3840x2160 -r 24 -i - -an -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:v h264_nvenc -preset p6 -profile:v high -b:v 43M -maxrate 54M -bufsize 86M -bf 2 -g 48 Opening3.mp4'.split(),stdin=sp.PIPE)
 for i in range(720):
  proc.stdin.write(frame(i))
  if i%120==119:print(i+1,flush=True)
 proc.stdin.close();assert proc.wait()==0
 exec(code('join3.py'))
