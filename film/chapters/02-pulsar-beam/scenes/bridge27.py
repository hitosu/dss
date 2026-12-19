"""Separate 12-second album splice test. Both released chapters stay intact."""
from timeline import *
import moderngl as gl,subprocess as sp
ctx=gl.create_standalone_context(require=430)
size=(3840,2160)
fb=ctx.simple_framebuffer(size)
fb.use()
prog=ctx.program(vertex_shader="""#version 430
out vec2 uv;
void main(){uv=vec2((gl_VertexID<<1)&2,gl_VertexID&2);gl_Position=vec4(2.*uv-1.,0.,1.);}
""",fragment_shader="""#version 430
uniform sampler2D oldSky,newSky;
uniform float f;
in vec2 uv;
out vec4 C;
void main(){
 vec2 wh=vec2(3840,2160);
 float t=clamp((f-99.)/44.,0.,1.);
 float move=smoothstep(.02,.91,t);
 float theta=.219*move;
 mat2 R=mat2(cos(theta),-sin(theta),sin(theta),cos(theta));
 vec2 star=vec2(2632.,1099.)-vec2(.39,.44)*(143.-f);
 vec2 target=mix(star,vec2(2956.,473.),move);
 vec2 d=uv*wh-target;
 float z=1.+.67*move+3.1*pow(t,4.);
 vec3 c=vec3(0.);
 float speed=smoothstep(.23,.79,t)*(1.-smoothstep(.78,1.,t));
 for(int k=0;k<19;k++){
   vec2 p=(star+R*d/(z*(1.+.31*speed*(float(k)/18.-.5))))/wh;
   c+=texture(oldSky,p).rgb/19.;
 }
 float r=length(d)/2160.;
 float blend=smoothstep(.68,1.012,t+.05*min(1.,r*1.4));
 vec3 incoming=texture(newSky,(vec2(2956.,473.)+d/(1.+.52*(1.-smoothstep(.67,1.,t))))/wh).rgb;
 c=mix(c,incoming,blend);
 c+=vec3(.44,.61,.82)*speed*(.52*exp(-7.*r)+.48*exp(-23.*r));
 C=vec4(c,1.);
}""")
quad=ctx.vertex_array(prog,[])
prog['newSky']=1
trails=ctx.program(vertex_shader="""#version 430
uniform float f;out float power,side;
float h(float x){return fract(sin(x)*4124.72);}
void main(){
 float t=clamp((f-99.)/44.,0.,1.);
 float id=float(gl_InstanceID)+11.;
 float move=smoothstep(.02,.91,t);
 vec2 star=vec2(2632.,1099.)-vec2(.39,.44)*(143.-f);
 vec2 target=mix(star,vec2(2956.,473.),move);
 float speed=smoothstep(.23,.79,t)*(1.-smoothstep(.78,1.,t));
 float a=6.2831853*h(id*7.);
 vec2 dir=vec2(cos(a),sin(a));
 float edge=float(gl_VertexID%2);
 float z=1.1+5.2*h(id*11.)-5.4*t*t+edge*(.015+.49*speed);
 float rad=(.1+1.8*h(id*3.))/max(.04,z);
 side=2.*float(gl_VertexID/2)-1.;
 vec2 p=target+dir*(1180.*rad)+vec2(-dir.y,dir.x)*side*(1.+2.6*rad);
 power=speed*(1.-.91*edge)*(.18+.72*h(id*14.))*smoothstep(.04,.22,rad)*smoothstep(.05,.19,z);
 gl_Position=vec4(p/vec2(1920,1080)-1.,0.,1.);
}""",fragment_shader="""#version 430
in float power,side;out vec4 C;
void main(){C=vec4(vec3(.94,.92,.89)*power*exp(-4.*side*side),0.);}""")
rays=ctx.vertex_array(trails,[])
a,b=[ctx.texture(size,3) for _ in range(2)]
for k,tex in enumerate([a,b]):
    tex.repeat_x=tex.repeat_y=False
    tex.use(k)
def video(p,start):
    return sp.Popen(['ffmpeg','-v','error','-ss',str(start),'-i',p,'-frames:v','144','-pix_fmt','rgb24','-f','rawvideo','-'],stdout=sp.PIPE)
old=video('../Track01_R5/Deep_Space_Probe_R5_14_4K.mp4',340)
new=video('Pulsar_Beam_R36_4K.mp4',0)
dest='Probe_to_Pulsar_Jump_4K.mp4'
out=sp.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s','3840x2160','-r','24','-i','-','-i',next(track.parent.glob('*01 Deep*.flac')),'-i',track,'-filter_complex','[1:a]atrim=start_sample=16320000,asetpts=PTS-STARTPTS[x];[2:a]atrim=end_sample=288000,asetpts=PTS-STARTPTS[y];[x][y]concat=n=2:v=0:a=1[music]','-map','0:v','-map','[music]','-map_metadata','-1','-vf','scale=out_color_matrix=bt709:out_range=tv,format=yuv420p','-color_primaries','bt709','-color_trc','bt709','-colorspace','bt709','-c:v','h264_nvenc','-preset','p6','-b:v','48M','-c:a','aac','-b:a','384k','-movflags','+faststart',dest],stdin=sp.PIPE)
n=3840*2160*3
first=new.stdout.read(n)
b.write(first)
for i in range(144):
    raw=old.stdout.read(n)
    if i>99:
        a.write(raw)
        prog['f'].value=i
        quad.render(vertices=3)
        ctx.enable(gl.BLEND)
        ctx.blend_func=gl.ONE,gl.ONE
        trails['f'].value=i
        rays.render(gl.TRIANGLE_STRIP,vertices=4,instances=760)
        ctx.disable(gl.BLEND)
        raw=fb.read(components=3)
    out.stdin.write(raw)
assert old.wait()==0
out.stdin.write(first)
for i in range(143):out.stdin.write(new.stdout.read(n))
out.stdin.close()
assert new.wait()==out.wait()==0
sp.run(['ffmpeg','-v','error','-xerror','-y','-i',dest,'-vf',"select='between(n,100,147)*eq(mod(n,4),2)',scale=320:180,tile=3x4",'-frames:v','1','Bridge27.jpg'],check=True)
sp.run(['ffprobe','-v','error','-show_entries','stream=duration,nb_frames,start_time',dest],check=True)
