from route import *
from render import label
from PIL import Image
from pathlib import Path
from scipy.ndimage import map_coordinates
rows=[];lenses=[]
for i in range(5833):
 settings=scene(i);p=settings[-1];lenses.append(18*settings[7])
 if p:rows.append([i,*p[0],*p[1].ravel()])
np.save('Focal.npy',lenses)
np.save('Camera.npy',np.array(rows))
names='Voyager|Earthrise|Moon|Farewell|Mars|Valles Marineris|Phobos and Deimos|Jupiter|Io transit|Volcano|Red Spot|Europa|Jovian night|Saturn|Rings|Titan|Haze|Enceladus|Exit|Brass|Brass - Uranus enters|Brass - occultation|Ariel|Neptune|Storm|Triton|Blue dusk|Comet tail|Comet nucleus|Interstellar'.split('|')
Path('Voyage.tsv').write_text('frame0\tshot\n'+''.join(f'{i}\t{name}\n' for i,name in zip(frames,names)))
# Bake the unlit decal shader from the two source textures for the Blender viewport.
import render as r
prog=r.program(r.quad,"""in vec2 uv;out vec4 color;uniform sampler2D emblem,label,tiles;
void main(){
 vec2 p=(uv-.5)*vec2(2.71,.86);
 vec2 a=(p-vec2(-.865,0.))/vec2(.946,.532125)+.5;
 vec2 b=(p-vec2(.43,0.))/vec2(1.58,.321)+.5;
 vec3 c=texture(tiles,vec2(uv.x,1.-uv.y)*.491+.0045).rgb*vec3(.79,.79,.71);
 if(all(lessThan(abs(a-.5),vec2(.5)))){
   vec3 m=texture(emblem,a).rgb;
   c=mix(c,m,smoothstep(.18,.36,max(m.b,m.r)));
 }
 if(all(lessThan(abs(b-.5),vec2(.5))))c=mix(c,vec3(1.,.899,.67),texture(label,b).r);
 if(abs(abs(p.y)-.29)<.005)c=vec3(.64,.412,.169);
 color=vec4(c,1.);
}""")
prog['tiles']=10;prog['emblem']=1;prog['label']=2
f=r.c.simple_framebuffer((4065,1290));f.use();r.c.vertex_array(prog,[]).render(vertices=3)
Image.frombytes('RGB',f.size,f.read()).transpose(Image.Transpose.FLIP_TOP_BOTTOM).save('Print.png')
