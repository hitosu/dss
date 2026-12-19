"""Continuity test: carry the title take into five through-lit asteroid shots."""
import scanner as s
from formations import bounds,scene,belt_edit
from flight import route,belt_time
from pathlib import Path
import numpy as np,subprocess as sp,sys
from math import sin,cos,pi
from scipy.spatial.transform import Rotation
from scipy.spatial import ConvexHull
from functools import lru_cache
c=s.c
common=s.common+"""uniform vec2 source;
uniform float snare,residue;
"""
light='#define BELT\n'+s.code('light.glsl').replace('return vec2(.54,.316);','return source;')
def program(vert,frag):
    return c.program(vertex_shader=vert,fragment_shader=common+light+frag)
sky=program(s.quad,s.code('jets.glsl')+s.code('sky.glsl'))
rock=program(common+s.code('drift.vert'),s.code('drift.frag').replace('// CLEF',s.code('agate.glsl')+'\n'+s.code('shell.glsl')))
rock['ventDepth']=7;rock['rimDepth']=7
caster=c.program(vertex_shader=common+'#define SHADOW_PASS\n'+s.code('drift.vert'),fragment_shader='#version 330\nvoid main(){}')
shadow=c.depth_texture((3072,3072))
shadow.compare_func='<='
shadow.repeat_x=shadow.repeat_y=False
shadow.use(7)
shade=c.framebuffer(depth_attachment=shadow)
atlas=s.texture(np.asarray(s.Image.open('Belt_Minerals.png').convert('RGB')),6)
rock['atlas']=6;rock['shades']=7
lens=program(s.quad,s.code('prism.glsl').replace('// VOLUME',s.code('volume.glsl')))
sky['veil']=1;rock['mineral']=2;rock['silk']=4
lens['skyVeil']=1;lens['dustField']=8;lens['haloMap']=12;lens['mist']=9;lens['atlas']=6;lens['film']=5;lens['fracture']=2
silk=s.texture(np.asarray(s.Image.open('../Track01_R5/Tourmaline.png').convert('RGB')),4)
sky_draw=c.vertex_array(sky,[]);develop=c.vertex_array(lens,[])
size=(s.W,s.H)
surface=c.simple_framebuffer(size,samples=4,dtype='f2')
plate=c.texture(size,4,dtype='f2')
plate.use(5);flat=c.framebuffer([plate])
from focus30 import Lens
beltFocus=Lens(c,plate,1)
@lru_cache(None)
def chunks(j):
    mesh=scene(j)
    if j==4:
        import agate
        global cleft_map,rim_pass
        agate.rounded_ridges(mesh)
        rim_pass=agate.make_rim(c,rock,mesh)
        cleft_map=agate.bake(c,rock,mesh)
        rock['ventDepth']=15
    if j>=3:
        from flyby import speeds
        mesh[:,12]-=speeds(j-5,mesh[:,6:9])
    buf=c.buffer(mesh.tobytes())
    return (c.vertex_array(rock,[(buf,'3f 3f 3f 4f 3f','point','normal','home','form','grainUV')]),
            c.vertex_array(caster,[(buf,'3f 12x 3f 4f 12x','point','home','form')]))
# Frames are zero-based, matching the attack table in the first chapter.
music=np.zeros((bounds[-1]+10,5))
for time,i,album,band,k in np.loadtxt('accents.tsv'):
    i,band=int(i),int(band)
    if i>=bounds[-1]:continue
    if band==1 and time>30.75:continue
    if band in (3,4) and k<.57:continue
    for z in range(-2,9):
        a=min(1.,k*1.28)*np.exp(-((z/(1.05 if z<0 else [3.6,2.3,1.92,1.4,1.4][band]))**2))
        music[i+z,band]=max(music[i+z,band],a)
from optics import trace,project
from pulsar import envelope,phase_at
import gate_arc
strike=c.program(vertex_shader=common+"""
in vec3 vertex;in float side,amp;out float v,power;
void main(){v=side;power=amp;gl_Position=vec4(1.55*vertex.x,2.755556*vertex.y,vertex.z-.15,vertex.z);}
""",fragment_shader=common+"""
in float v,power;out vec4 color;
void main(){color=vec4(power*(vec3(.24,.46,1.36)*exp(-6.*v*v)+vec3(3.7,4.,4.)*exp(-158.*v*v)),0.);}
""")
def take(i):
    if i<384:return s.frame(i)
    t=i/24
    j=int(np.searchsorted(belt_edit,i,side='right'))-1
    u=(i-bounds[j])/(bounds[j+1]-bounds[j])
    dt=belt_time(j,i)
    src,eye,center,radius,rot,gem,rad=route(j,u,dt)
    star=np.r_[src*48/1.55,48]
    kick,body,mid,high,hiss=music[i]
    hit=max(body,mid)
    snare=max(mid,high*.43)
    top=max(high,hiss)
    lightpath=trace(j,t,dt,star,eye,center,radius,rot,gem,rad,diagnostic=False)
    lens['iceLocal'].write(lightpath['iceLocal'].tobytes())
    rock['ember'].value=float(j==2)
    # Fluorescence integrates the recent angular power of the same distant star.
    history=[]
    for frames in (2,4,6,9,13,18):
        ago=frames/24
        history.append(envelope(t-ago))
    retained=float(np.dot(history,[.28,.23,.19,.14,.1,.06]))
    lens['iceMemory'].value=lightpath['memory'] if rad else retained*.78
    # Energy decays in the mineral after each attack, never before the onset.
    recent=music[max(0,i-42):i+1]
    hold=float(np.max((recent[:,0] if j==4 else np.maximum(recent[:,1],recent[:,2]))*np.exp(-np.arange(len(recent))[::-1]/9.5)))
    fire=lightpath['contact']*(.76+.38*hit+.28*top)+.57*lightpath['memory']
    fanPower=(1.11*lightpath['contact']+1.28*lightpath['memory'])*(1.+.08*hit)
    forward=-star
    forward/=np.linalg.norm(forward)
    right=np.cross([0,1,0],forward);right/=np.linalg.norm(right)
    basis=np.stack([right,np.cross(forward,right),forward])
    for program0 in (sky,lens,rock,caster):
        for key,val in dict(spinPhase=phase_at(t),beamPower=lightpath["sensor"],retained=retained,t=t,dt=dt,kick=kick,hit=hit,treble=top,source=tuple(src),eye=tuple(eye),
             star=tuple(star),center=tuple(center),radius=radius,gem=tuple(gem),fire=fire,fanPower=fanPower,rad=rad,shot=j,snare=snare,residue=hold).items():
            if key in program0:program0[key]=val
        if 'streak' in program0:
            for param in ('streak','tones','extent'):
                program0[param].write(lightpath[param].tobytes())
    lens['planes'].write(lightpath['planes'].tobytes())
    aperture=center-eye
    lens['aperture'].value=tuple([*project(aperture),1.55*radius/aperture[2]]) if aperture[2]>.3 else (0.,0.,-1.)
    for pr in (rock,caster,lens):
        if 'rotation' in pr:pr['rotation'].write(rot.T.astype('f').tobytes())
        if 'sunFrame' in pr:pr['sunFrame'].write(basis.T.astype('f').tobytes())
    draw,cast=chunks(j)
    lamps,strips=gate_arc.flash(j,i,rot,center-eye,radius)
    rock['gateLight'].write(lamps.tobytes())
    if j==4:rim_pass(rot)
    shade.use();shade.clear(depth=1.)
    c.enable(s.gl.DEPTH_TEST);cast.render();c.disable(s.gl.DEPTH_TEST)
    s.atmosphere(t,star,basis,eye+np.array([j*7.,j*3.,0.]),7)
    surface.use();surface.clear()
    sky_draw.render(vertices=3)
    c.enable(s.gl.DEPTH_TEST);draw.render();c.disable(s.gl.DEPTH_TEST)
    if strips is not None:
        buf=c.buffer(strips.tobytes())
        bolt=c.vertex_array(strike,[(buf,'3f 1f 1f','vertex','side','amp')])
        c.enable(s.gl.BLEND|s.gl.DEPTH_TEST)
        c.blend_func=s.gl.ONE,s.gl.ONE
        surface.depth_mask=False
        bolt.render()
        surface.depth_mask=True
        c.disable(s.gl.BLEND|s.gl.DEPTH_TEST)
        bolt.release();buf.release()
    c.copy_framebuffer(flat,surface)
    s.glow_materials(plate)
    beltFocus.capture.use();develop.render(vertices=3)
    beltFocus.apply(s.result,j)
    return s.result.read(alignment=1)
def study(seq,cols,name):
    p=sp.Popen(['ffmpeg','-y','-v','error','-f','rawvideo','-pix_fmt','rgb24','-s','3840x2160','-i','-',
       '-vf',f'vflip,scale=572:-2,tile={cols}x{len(seq)//cols}:padding=2','-frames:v','1','-q:v','2',name],stdin=sp.PIPE)
    for i in seq:p.stdin.write(take(i))
    p.stdin.close()
    if p.wait():sys.exit(1)
if __name__=='__main__':
    if len(sys.argv)>1:study([int(i) for i in sys.argv[1:]],2,'Passage_Study.jpg')
    else:
        out='Passage_New.mp4'
        p=sp.Popen('ffmpeg -y -v error -f rawvideo -pix_fmt rgb24 -s 3840x2160 -r 24 -i - -i'.split()+[str(s.track)]+
          '-map 0:v:0 -map 1:a:0 -map_metadata -1 -t 41.875 -vf vflip,scale=out_color_matrix=bt709:out_range=tv,format=yuv420p -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:v h264_nvenc -preset p6 -profile:v high -b:v 38M -maxrate 45M -bufsize 76M -g 48 -bf 2 -c:a aac -b:a 384k -movflags +faststart'.split()+[out],stdin=sp.PIPE)
        for i in range(belt_edit[-1]):
            p.stdin.write(take(i))
            if i%96==0:print(i,flush=True)
        p.stdin.close()
        if p.wait():sys.exit(1)
        sp.run([sys.executable,'verify_passage.py',out],check=True)
        Path(out).replace('Pulsar_Beam_Opening_4K.mp4')

