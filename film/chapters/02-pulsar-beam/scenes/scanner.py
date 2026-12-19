"""Pulsar Beam. Standalone 16-second type and lighting study, not chapter edit."""
import moderngl as gl, numpy as np, subprocess as sp
from pathlib import Path
from PIL import Image,ImageDraw
from scipy.spatial import ConvexHull
from scipy.ndimage import gaussian_filter
import sys
from flight import INTRO_RATE
from pulsar import envelope,phase_at,title_charge,nearest_peak
from math import sin,cos
W,H=3840,2160
length=384
c=gl.create_standalone_context()
score=np.load('../Rhythm/02.npz')
track,=Path('../..').glob('*Remastered/* 02 *.flac')
def glyphs(style=0):
    # Original octagonal single-line lettering in a 10x10 em, engraved breaks.
    letters={
      'P':'0,10 0,0 8,0 10,2 10,4 8,6 2,6',
      'U':'0,0 0,8 2,10 8,10 10,8 10,0',
      'L':'0,0 0,10 10,10',
      'S':'10,0 2,0 0,2 0,4 1,5 9,5 10,6 10,8 8,10 0,10',
      'A':'0,10 4.4,0 5.6,0 10,10/3,7 7,7',
      'R':'0,10 0,0 8,0 10,2 10,3.5 8,5.5 2,5.5/5.7,5.5 10,10',
      'B':'0,10 0,0 8,0 9.5,1.5 9.5,3.5 8,5 2.5,5/8,5 10,6.5 10,8 8,10 0,10',
      'E':'10,0 0,0 0,10 10,10/2,5 8,5',
      'M':'0,10 0,0 1,0 5,5 9,0 10,0 10,10'}
    if style==0:
        # Staves and diagonal branches carved with the same chisel as the side marks.
        letters={
          'P':'1,10 1,0 9,3 1,6',
          'U':'1,0 1,7 5,10 9,7 9,0/9,3 7,1.5',
          'L':'1,0 1,10 9,8/1,2.5 4,4.5',
          'S':'9,0 1,3 9,7 1,10/9,0 9,1.7/1,8.3 1,10',
          'A':'0.7,10 5,0 9.3,10/2.6,5.6 7.8,7.1',
          'R':'1,10 1,0 9,3 1,6 4.1,4.84 9,10',
          'B':'1,10 1,0 8,2.5 1,5 9,7.5 1,10',
          'E':'9,0 1,2 1,10 9,8/1,6 7,4.5',
          'M':'1,10 1,0 5,5 9,0 9,10/5,5 5,7.7'}
    canvas=Image.new('L',(3584,448));pen=ImageDraw.Draw(canvas)
    x=91
    for char in 'PULSAR BEAM':
        if char==' ':
            x+=153
            continue
        for path in letters[char].split('/'):
            pts=[tuple(map(float,p.split(','))) for p in path.split()]
            w=[19,39,21][style]
            dx=[21.8,24.6,19.8][style]
            p=[(int(x+124+dx*(i-5)+(5-j)*[2.2,0,0][style]),int(224+[25,26,21][style]*(j-5))) for i,j in pts]
            pen.line(p,255,width=w,joint='curve')
            if style==0:
                for a,b in p:
                    pen.polygon([(a-10,b),(a,b-15),(a+10,b),(a,b+15)],fill=255)
                continue
            for a,b in p:pen.ellipse((a-w//2,b-w//2,a+w//2,b+w//2),fill=255)
        x+=332
    ink=np.asarray(canvas,dtype='f')
    return np.stack([ink,gaussian_filter(ink,6),gaussian_filter(ink,24)],-1).astype('u1')
def texture(arr,index):
    tx=c.texture((arr.shape[1],arr.shape[0]),3,arr.tobytes());tx.build_mipmaps()
    tx.use(index);return tx
TITLE_CUT=6
text=texture(glyphs(TITLE_CUT if TITLE_CUT<3 else 0),0)
veil=texture(np.asarray(Image.open('../Track01_R5/Veil.png').convert('RGB')),1)
stone=texture(np.asarray(Image.open('../Track01_R5/Weather.png').convert('RGB')),2)
# Long fractured prisms. Each vertex keeps the pigment coordinates of its own rock.
def rocks():
    rng=np.random.default_rng(7317)
    out=[]
    def rock(x,y,z,size,angle,seed):
        tilt=rng.uniform(-.65,.65)
        width=rng.uniform(.14,.36)
        a=rng.uniform(-1,1,(26,3))
        a/=np.linalg.norm(a,axis=1)[:,None]
        a[:,0]+=a[:,1]*.21
        a*=np.array([1.,width,width*1.13])
        a[:,1:]*=(1.-.33*a[:,0,None])
        hull=ConvexHull(a)
        for f,n in zip(hull.simplices,hull.equations):
            for pt in a[f]:
                out.append([*pt,*n[:3],x*z/1.46,y*z/1.46,z,size*z/1.46,angle,tilt,seed])
    for i in range(116):
        x=rng.uniform(-1.75,1.9)
        y=rng.choice([-1,1])*rng.uniform(.19,.81)+.19*x
        if abs(y)<.18:y+=.19*np.sign(y)
        z=rng.uniform(12.,115.)
        size=rng.uniform(.016,.19)*(1. if abs(y)>.28 else .39)
        rock(x,y,z,size,rng.uniform(.25,1.15),i)
    for i,(x,y,z,r,a) in enumerate([(-1.05,.38,8,.55,.72),(-.4,.59,11,.48,.84),(.96,-.43,8,.72,.62),(.38,-.55,14,.44,.79),(-.95,-.35,13,.33,.69),(.8,.7,18,.23,.63),(-.47,-.24,23,.127,.61)]):
        rock(x,y,z,r,a,i+150)
    return np.array(out,'f')
def code(name):return Path(name).read_text(encoding='utf-8-sig')
common='#version 330\nuniform float t,hit,treble;\n'
quad=common+"""out vec2 uv;
void main(){
 uv=vec2((gl_VertexID<<1)&2,gl_VertexID&2);
 gl_Position=vec4(uv*2.-1.,0.,1.);
}"""
def make(vs,frag):return c.program(vertex_shader=vs,fragment_shader=common+code('light.glsl')+code(frag))
# Low frequency 3D pigment, fixed to the belt. No frame-dependent noise.
def glow_materials(film):
    # Only light from coloured minerals, sampled before the volume pass.
    glow_target.use()
    film.use(11)
    glow_draw.render(vertices=3)
    glow.build_mipmaps(0,5)
glow=c.texture((960,540),3,dtype='f2')
glow.repeat_x=glow.repeat_y=False
glow.use(12)
glow_target=c.framebuffer([glow])
glow_shader=c.program(vertex_shader=quad,fragment_shader=common+code('glow.glsl'))
glow_shader['material']=11
glow_draw=c.vertex_array(glow_shader,[])
def cloud_texture():
    rng=np.random.default_rng(2217)
    n=96
    field=rng.standard_normal((n,n,n)).astype('f')
    def channel(sigma):
        a=gaussian_filter(field,sigma,mode="wrap")
        return np.clip(.46+.20*(a-a.mean())/a.std(),0,1)
    data=np.stack([.71*channel(6.)+.29*channel(2.8),channel(1.7)],-1)
    tex=c.texture3d((n,n,n),2,(data*255).astype('u1').tobytes(),alignment=1)
    tex.use(8)
    return tex
cloud=cloud_texture()
mist=c.texture((1280,720),4,dtype='f2')
mist.repeat_x=mist.repeat_y=False;mist.use(9)
mist_target=c.framebuffer([mist])
scatter=make(quad,'scatter.glsl')
scatter['dust']=8
sweep=c.vertex_array(scatter,[])
def intro_power(time):
    # Begin outside the beam, including its history in the crystals.
    # The first maximum stays on the musical grid, as do all later passes.
    start=nearest_peak(0.)
    if time<=0.:return 0.
    if time>=start:return envelope(time)
    u=time/start
    return envelope(time)*u*u*(3.-2.*u)

def atmosphere(time,star,basis,offset,unit,title=False):
    mist_target.use()
    scatter['blockers']=unit
    scatter['focal']=1.46 if title else 1.55
    scatter['beamPower']=intro_power(time) if title else envelope(time)
    scatter['origin']=tuple(offset)
    scatter['lightFrame'].write(basis.T.astype('f').tobytes())
    sweep.render(vertices=3)
sky=c.program(vertex_shader=quad,fragment_shader=common+code('light.glsl')+code('jets.glsl')+code('sky.glsl'))
rock=make(common+code('belt.vert'),'belt.frag')
final=c.program(vertex_shader=quad,fragment_shader=common+code('light.glsl')+code('develop.glsl').replace('// INSCRIPTION',Path('../ScriptDSS.glsl').read_text(encoding='utf-8-sig')+code('inscription.glsl')+code('rune_title.glsl')))
import strata
rubyMesh=strata.build(7)[1][:168,:3].astype(float)@strata.rot((1.3,0,0))
rubyPlanes=ConvexHull(np.unique(rubyMesh,axis=0)).equations.astype('f')
assert rubyPlanes.shape==(56,4)
final['runePlanes'].write(rubyPlanes.tobytes())
final['inclusions']=2
final['cutStyle']=TITLE_CUT
sky['veil']=1
rock['mineral']=2
final['haloMap']=12;final['mist']=9;final['film']=3
final['letters']=0
scriptDSS=texture(np.asarray(Image.open('../Track08/Glyphs.png').convert('RGB')),19);final['scriptDSS']=19

sky_draw=c.vertex_array(sky,[])
mesh=c.buffer(rocks().tobytes())
stellar=np.array([.54*48/1.46,.316*48/1.46,48.])
axis=-stellar;axis/=np.linalg.norm(axis)
right=np.cross([0,1,0],axis);right/=np.linalg.norm(right)
basis=np.stack([right,np.cross(axis,right),axis])
depth=c.depth_texture((2048,2048))
depth.compare_func='<=';depth.repeat_x=depth.repeat_y=False;depth.use(10)
shadows=c.framebuffer(depth_attachment=depth)
caster=c.program(vertex_shader=common+'#define LIGHT_PASS\n'+code('belt.vert'),fragment_shader='#version 330\nvoid main(){}')
for pr in (caster,rock):
    pr['lightFrame'].write(basis.T.astype('f').tobytes())
    if 'lightPos' in pr:pr['lightPos']=tuple(stellar)
rock['blockers']=10
silhouettes=c.vertex_array(caster,[(mesh,'3f 12x 3f 4f','original','home','shape')])
stones=c.vertex_array(rock,[(mesh,'3f 3f 3f 4f','original','normal','home','shape')])
develop=c.vertex_array(final,[])
surface=c.simple_framebuffer((W,H),samples=4,dtype='f2')
plate=c.texture((W,H),4,dtype='f2')
plate.use(3)
flat=c.framebuffer([plate])
from focus30 import Lens
titleFocus=Lens(c,plate,2)
result=c.simple_framebuffer((W,H))
def crystal_pose(time):
    from pulsar import TITLE
    from scipy.spatial.transform import Rotation
    age=(time-TITLE[0])/(TITLE[-1]-TITLE[0])
    lead=max(0.,1.-time/TITLE[0])**2
    center=np.array([-1.86*lead,-.73*lead,1.056+2.57*age-.55*age*age-1.62*lead])
    turn=Rotation.from_euler('zyx',[-.119*age-.51*lead,.19*age+1.34*lead,.21-.32*age])
    return center,turn

def frame(i,probe=False):
    time=i/24
    center,turn=crystal_pose(time)
    final['centerQ'].value=tuple(center)
    final['turnQ'].write(turn.as_matrix().T.astype('f').tobytes())
    power=intro_power(time)
    memory=sum(w*intro_power(time-lag) for w,lag in zip((.39,.31,.20,.10),(.09,.20,.34,.54)))
    for p in [rock,sky,final]:
        for key,val in dict(titleCharge=title_charge(time),spinPhase=phase_at(time),beamPower=power,retained=memory,t=i/24,hit=score['mid'][i],treble=score['bright'][i]).items():
            if key in p:p[key]=float(val)
    shadows.use();shadows.clear(depth=1.)
    dolly=.193*time-.0037*time*time
    caster['pull']=rock['pull']=dolly
    caster['t']=rock['t']=8.+INTRO_RATE*(time-8.)
    c.enable(gl.DEPTH_TEST);silhouettes.render();c.disable(gl.DEPTH_TEST)
    atmosphere(i/24,stellar,basis,np.array([.127,.032,.165])*(time-8.)*INTRO_RATE-np.array([0.,0.,dolly]),10,True)
    surface.use();surface.clear()
    sky_draw.render(vertices=3)
    c.enable(gl.DEPTH_TEST);stones.render();c.disable(gl.DEPTH_TEST)
    c.copy_framebuffer(flat,surface)
    glow_materials(plate)
    titleFocus.apply(titleFocus.capture,-1,plate)
    titleFocus.src.use(3)
    result.use();develop.render(vertices=3)
    plate.use(3)
    if not probe:return result.read(alignment=1)
if __name__=='__main__':
    if len(sys.argv)>1 and not sys.argv[1].endswith('.mp4'):
        for i in map(int,sys.argv[1:]):
            sp.run(['ffmpeg','-y','-v','error','-f','rawvideo','-pix_fmt','rgb24','-s','3840x2160','-i','-','-vf','vflip,scale=840:-2','-frames:v','1','-q:v','2',f'Study_{i}.jpg'],input=frame(i),check=True)
    else:
        out=sys.argv[1] if len(sys.argv)>1 else 'Pulsar_Beam_Scanner_4K.mp4'
        p=sp.Popen('ffmpeg -y -v error -f rawvideo -pix_fmt rgb24 -s 3840x2160 -r 24 -i - -i'.split()+[str(track)]+
          '-map 0:v:0 -map 1:a:0 -map_metadata -1 -t 16 -vf vflip,scale=out_color_matrix=bt709:out_range=tv,format=yuv420p -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:v h264_nvenc -preset p6 -profile:v high -b:v 38M -maxrate 45M -bufsize 76M -g 48 -bf 2 -c:a aac -b:a 384k -movflags +faststart'.split()+[out],stdin=sp.PIPE)
        for i in range(length):
            p.stdin.write(frame(i))
            if i%96==0:print(i,flush=True)
        p.stdin.close()
        if p.wait():sys.exit(1)
        sp.run(['ffprobe','-v','error','-show_entries','stream=width,height,duration,nb_frames,sample_rate',out],check=True)
