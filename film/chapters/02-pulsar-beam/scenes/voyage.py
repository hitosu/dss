"""Render a measured section, or a contact sheet of camera exposures."""
from timeline import *
from pulsar import from_phase
from coda import sprays
import moderngl as gl, subprocess as sp, sys, time
from PIL import Image
import strata, arcs, relay, confluence, snare27
c=gl.create_standalone_context(require=430)
size=(3840,2160)
def tex(im,n):
    a=Image.open(im).convert("RGB")
    tx=c.texture(a.size,3,a.tobytes());tx.build_mipmaps();tx.use(n)
    return tx
assets=[tex('../Track01_R5/Veil.png',0),tex('../Track01_R5/Nebula.png',1),tex('Belt_Minerals.png',2),tex('../Track01_R5/Weather.png',3),tex('Basins.png',9)]
terrain=np.load('BasinHeight.npy')
heights=c.texture(terrain.shape[::-1],1,terrain.tobytes(),dtype='f4')
heights.build_mipmaps();heights.use(10)
def target(sz,n,d=False,comp=4):
    t=c.texture(sz,comp,dtype='f2')
    t.repeat_x=t.repeat_y=False;t.use(n)
    return t,c.framebuffer([t],depth_attachment=c.depth_texture(sz) if d else None)
layer,canvas=target(size,4,True)
copy,ref=target(size,5)
halo,bloom=target((960,540),6)
shade=c.depth_texture((4096,4096));shade.compare_func='<=';shade.repeat_x=shade.repeat_y=False;shade.use(7)
shadow=c.framebuffer(depth_attachment=shade)
def code(s):return Path(s).read_text(encoding='utf-8-sig')
common='#version 430\n'+code('space.inc')
quad="""out vec2 uv;void main(){uv=vec2((gl_VertexID<<1)&2,gl_VertexID&2);gl_Position=vec4(2.*uv-1.,0.,1.);}"""
def program(v,f):
    p=c.program(vertex_shader=common+v,fragment_shader=common+f)
    for i,k in enumerate(['veil','clouds','atlas','sea','film','plate','halo','keyMap','sunMap','moonMap','heights','canyon','groundMap','curtains','glassMap']):
        if k in p:p[k]=i
    return p
bg=program(quad,code('jets.glsl')+code('rimfire.glsl')+code('orbit.glsl')+code('distance.frag'))
arc=program("""
in vec3 bolt;in float width,power,side;in vec2 crossDir;
out float y,gain;
void main(){
 vec3 q=view*(bolt-eye);
 q.xy+=(view*vec3(crossDir,0.)).xy*side*.176*width;
 gl_Position=vec4(q.xy*vec2(1.47,2.61333),q.z*1.001-.16,q.z);
 y=side;gain=power;
}""","""
in float y,gain;out vec4 col;
void main(){
 vec3 glow=vec3(.20,.28,1.24)*ga(2.25*y)+vec3(.23,1.02,1.46)*ga(6.5*y);
 if(shot==21){
    vec3 plasma=vec3(1.24,.159,.042)*ga(1.79*y)+vec3(1.19,.50,.064)*ga(3.4*y)+vec3(1.42,1.21,.77)*ga(7.4*y);
    col=vec4(plasma*gain,0.);return;
 }
 if(shot==19||shot==32)glow=vec3(.12,.66,.86)*ga(2.4*y)+vec3(.28,1.07,1.53)*ga(6.3*y);
 if(shot==38)glow=vec3(.07,.56,1.04)*ga(2.9*y)+vec3(.41,1.19,1.67)*ga(7.6*y);
 if(shot==22)glow=vec3(.64,.17,1.07)*ga(2.5*y)+vec3(1.,.49,1.22)*ga(6.7*y);
 col=vec4((glow+vec3(3.9,3.75,4.)*ga(14.*y))*gain,0.);
}""")
filaments=c.buffer(reserve=256*1024)
lightning=c.vertex_array(arc,[(filaments,'3f 1f 1f 1f 2f','bolt','width','power','side','crossDir')])
mirrorSky=c.texture(size,4,dtype='f2');mirrorSky.use(15)
mirrorTarget=c.framebuffer([mirrorSky])
geo=program(code('flight.vert'),code('silver.glsl')+code('firewalk.glsl')+code('polar.glsl')+code('radiance.glsl')+code('sweep.glsl')+Path('../ScriptDSS.glsl').read_text(encoding='utf-8-sig')+code('ruby.glsl')+code('mineral.frag'))
scriptDSS=tex('../Track08/Glyphs.png',23);geo['scriptDSS']=23
geo['skyMirror']=15
cast=program('#define CAST\n'+code('flight.vert'),'void main(){}')
glow=program(quad,"""in vec2 uv;out vec4 outC;
void main(){vec3 v=vec3(0.);
for(int i=-1;i<=1;i++)for(int j=-1;j<=1;j++)v+=max(vec3(0),texture(film,uv+vec2(i,j)/vec2(2460,1390)).rgb-.58);
outC=vec4(v/9.,1.);}""")
post=program(quad,code('print.frag'))
sky,blur,develop=[c.vertex_array(p,[]) for p in [bg,glow,post]]
sun=c.depth_texture((3072,3072));sun.compare_func='<=';sun.repeat_x=sun.repeat_y=False;sun.use(8)
eclipse=c.framebuffer(depth_attachment=sun)
pane=c.depth_texture((1536,1536));pane.compare_func='<=';pane.repeat_x=pane.repeat_y=False;pane.use(14)
filter_map=c.framebuffer(depth_attachment=pane)
# Convert to limited range BT.709 NV12 on GPU to keep the readback small.
packed=c.texture((960,3240),4);packed.bind_to_image(0,read=False,write=True)
convert=c.compute_shader(common+code('pack.comp'))
from focus30 import Lens
lens30=Lens(c,layer,0)
resolved,resolveFB=target(size,19)
convert['resolved']=19
out=c.simple_framebuffer(size)
canyon=c.texture((881,482),2,dtype="f4");canyon.use(11)
ground=c.texture((500,382),1,dtype="f4");ground.use(12)
ground.repeat_x=ground.repeat_y=False
curtains=c.texture((347,6),3,dtype="f4");curtains.use(13)
curtains.repeat_x=curtains.repeat_y=False
def prepare(j):
    solid,glass,wind=strata.build(j)
    if j==7:
        # Unrotate one instance. All twelve have the same local convex cut.
        p=glass[:168,:3].astype(float)@strata.rot((1.3,0,0))
        hull=strata.ConvexHull(np.unique(p,axis=0))
        planes=hull.equations.astype('f')
        assert planes.shape==(56,4),planes.shape
        geo['cutPlane'].write(planes.tobytes())
    if j in (14,20,34):
        banks=2 if j==14 else 1
        plane=solid.reshape(banks,190,499,6,16)
        grid=np.zeros((2,191,500),'f')
        for corner,dx,dz in [(0,0,0),(1,1,0),(2,0,1),(5,1,1)]:
            grid[:banks,dx:190+dx,dz:499+dz]=plane[:,:,:,corner,1]
        ground.write(grid.tobytes())
    if j in (12,17,20,34,35):
        # Wind sheets retain stable local coordinates. Column 8 is the luminous fold.
        layers=wind.reshape(-1,346,22,6,16)
        knots=np.concatenate((layers[:,:,8,0,:3],layers[:,-1:,8,1,:3]),axis=1)
        curtains.write(knots.copy(order='C').tobytes(),viewport=(0,0,347,len(layers)))
    if j in (13,21):
        terrain=solid.reshape(2,240,880,6,16)
        grid=np.empty((2,241,881,2),'f')
        for corner,dy,dz in [(0,0,0),(1,1,0),(2,0,1),(5,1,1)]:
            grid[:,dy:240+dy,dz:880+dz,0]=-np.abs(terrain[:,:,:,corner,0])
            grid[:,dy:240+dy,dz:880+dz,1]=terrain[:,:,:,corner,15]
        canyon.write(grid.tobytes())
    def va(data):
        if not len(data):return None
        b=c.buffer(data.astype('f').tobytes())
        return (c.vertex_array(geo,[(b,'3f 3f 3f 3f 4f','pos','norm','origin','spin','info')]),
                c.vertex_array(cast,[(b,'3f 12x 3f 3f 4f','pos','origin','spin','info')]))
    return va(solid),va(glass),va(wind)
def frame(j,i,objects,proof=False,pulse=1.):
    u=(i-bounds[j])/(bounds[j+1]-bounds[j]);t=i/24
    name,back,heat,edge,tilt,x,y,dist=cues[j]
    eye,view,src=camera(j,u)
    L=key(j);basis=lightframe(L)
    direction=sky_axis(j).copy()
    direction/=np.linalg.norm(direction)
    sunF=lightframe(direction)
    lune,r=orbit(j,u,src)
    transit=float(np.clip(.5+33*(np.linalg.norm(src-lune[:2])-lune[2]),0,1))
    values=dict(pulseScale=float(pulse),moon=lune,slope=r,transit=transit,t=t,u=u,dt=flight_seconds(j,u) if 26<=j<=29 or j>=40 else (i-.5*(bounds[j]+bounds[j+1]))/24,shot=j,beat=tuple(beats[i]),eye=tuple(eye),source=tuple(src),starDir=tuple(direction),beamPower=from_phase(pole_phase(i)),skyRoll=sky_roll(j,u),jetAngle=pole_phase(i)-np.arctan2((camera(j,.5)[2])[0],1.47),sunF=sunF,keyF=basis,view=view,hue=tuple(rgb(back)),hot=tuple(rgb(heat)),cold=tuple(rgb(edge)))
    for p in [geo,cast,bg,post,convert,arc]:
        for k,v in values.items():
            if k in p:
                if isinstance(v,np.ndarray):p[k].write(v.T.astype('f').tobytes())
                else:p[k].value=1. if k=="pulseScale" and p is not geo else v
    geo["beatArc"].value=j in relay.backbeat
    ribbons=None
    if j==8:
        import tide
        geo["arcLight"].write(tide.lamps(i).tobytes())
    added=snare27.active(j,i)
    if added and j in relay.notes and j!=21:
        geo['arcLight'].write(np.zeros((5,4),'f').tobytes())
    elif j in (13,38) or j in relay.notes:
        lamps,ribbons=arcs.bolts(i) if j==13 else relay.relay(j,i)
        geo['arcLight'].write(lamps.tobytes())
    bolts=None
    if added:
        lamps,bolts=relay.relay(j,i,added)
        geo['sideLight'].write(lamps.tobytes())
    geo['sideActive'].value=bool(added)
    solid,glass,wind=objects
    transient=None
    if j in (16,17):
        lamps,data=confluence.drops(i) if j==16 else confluence.fold(i)
        geo['arcLight'].write(lamps.tobytes())
        buf=c.buffer(data) if data is not None else None
        if buf is not None:transient=c.vertex_array(geo,[(buf,'3f 3f 3f 3f 4f','pos','norm','origin','spin','info')])
        if j==16:mask=c.vertex_array(cast,[(buf,'3f 12x 3f 3f 4f','pos','origin','spin','info')])
    c.enable(gl.DEPTH_TEST)
    for k,d in enumerate([shadow,eclipse]):
        d.use();d.clear(depth=1.);cast['kind']=k
        if solid:solid[1].render()
    filter_map.use();filter_map.clear(depth=1.)
    if glass:glass[1].render()
    if j==16:mask.render();mask.release()
    c.disable(gl.DEPTH_TEST)
    canvas.use();canvas.clear(depth=1.)
    bg['wavelet'].write(sprays(i).tobytes())
    sky.render(vertices=3)
    if j in (1,3,5,7,17,22,33,35):
        c.copy_framebuffer(mirrorTarget,canvas)
        mirrorSky.build_mipmaps(0,4)
        canvas.use()
    c.enable(gl.DEPTH_TEST)
    if solid:solid[0].render()
    if glass:
        c.copy_framebuffer(ref,canvas)
        canvas.use();glass[0].render()
        if j==16:
            c.copy_framebuffer(ref,canvas)
            canvas.use();transient.render()
    for ribbons,is_side in [(ribbons,False),(bolts,True)]:
        if ribbons is None:continue
        arc['shot'].value=-1 if is_side else j
        c.enable(gl.BLEND);c.blend_func=(gl.ONE,gl.ONE)
        canvas.depth_mask=False
        filaments.write(ribbons.tobytes());lightning.render(vertices=len(ribbons))
        canvas.depth_mask=True;c.disable(gl.BLEND)
    if wind:
        c.enable(gl.BLEND);c.blend_func=(gl.ONE,gl.ONE)
        canvas.depth_mask=False;wind[0].render()
        if j==17 and transient:transient.render()
        canvas.depth_mask=True
        c.disable(gl.BLEND)
    c.disable(gl.DEPTH_TEST)
    if transient:transient.release();buf.release()
    bloom.use();blur.render(vertices=3);halo.build_mipmaps(0,6)
    lens30.capture.use();develop.render(vertices=3)
    lens30.apply(out if proof else resolveFB,j)
    if proof:return out.read(alignment=1)
    convert.run(60,135,1);c.memory_barrier()
    return packed.read()
def proof(seq,name,w=512,n=3):
    assert len(seq)%n==0
    cmd=['ffmpeg','-v','error','-y','-f','rawvideo','-s','3840x2160','-pix_fmt','rgb24','-i','-','-frames:v','1','-vf',f'vflip,scale={w}:-2,tile={n}x{len(seq)//n}:padding=2','-q:v','2',name]
    pipe=sp.Popen(cmd,stdin=sp.PIPE);prev=-1
    for i in seq:
        j=int(np.searchsorted(edit_bounds,i,'right')-1)
        if prev!=j:objects=prepare(j);prev=j
        pipe.stdin.write(frame(j,i,objects,True))
    pipe.stdin.close();assert pipe.wait()==0
def block(a,b,destination=None,window=None):
    f=Path(destination or f'Run_{a:02d}.mp4')
    pipe=sp.Popen('ffmpeg -y -v error -f rawvideo -s 3840x2160 -pix_fmt nv12 -r 24 -i - -an -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:v h264_nvenc -preset p6 -profile:v high -b:v 42M -maxrate 52M -bufsize 84M -g 48 -bf 2'.split()+[str(f.with_suffix('.tmp.mp4'))],stdin=sp.PIPE)
    stamp=time.monotonic()
    for j in range(a,b):
        objects=prepare(j)
        lo,hi=edit_bounds[j:j+2]
        if window:
            lo,hi=max(lo,window[0]),min(hi,window[1])
            if lo>=hi:continue
        for i in range(lo,hi):pipe.stdin.write(frame(j,i,objects))
        print(j,cues[j][0],i,round(time.monotonic()-stamp,1),flush=True)
    pipe.stdin.close();assert pipe.wait()==0
    f.with_suffix('.tmp.mp4').replace(f)
if __name__=='__main__':
    a,b=map(int,sys.argv[2:4])
    if sys.argv[1]=='test':proof([round(bounds[j]+k*(bounds[j+1]-bounds[j])) for j in range(a,b) for k in (.12,.43,.71)],'Test.jpg',416)
    else:block(a,b)


