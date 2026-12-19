"""Run after stages.py to restore both transparent ocean passes."""
from pathlib import Path
import numpy as np
import subprocess
import os
os.chdir(Path(__file__).resolve().parent)
def code(name):
    return (Path('../Track08')/name).read_text(encoding='utf8')
def emit(name,body):
    Path('tmp',name+'.glsl').write_text(body,encoding='utf8')
head=Path('tmp/linkVert.glsl').read_text().split('#define lunarFrame')[0]
for n,src,attrs,vary in [('marine','plankton','layout(location=0) in vec4 particle;', 'layout(location=0) out vec2 coord;layout(location=1) out vec2 blur;'),
                         ('contact','drift','layout(location=0) in vec4 A;layout(location=1) in vec4 B;', 'layout(location=0) out vec2 uv;layout(location=1) flat out vec4 data;')]:
    v=code(src+'.vert').split('void main(){')[1]
    if n=='contact':
        v=v.split('if(dust==1)')[0]+v.split('}else{')[1].replace('}\n place17=eye+transpose(view)*s;','')
    v=v.replace('gl_VertexID','gl_VertexIndex').replace('1.0001-.042','1.00005-.021')
    emit(n+'Vert',head+'#define focus sceneData[12].w\n'+attrs+vary+'void main(){'+v.rsplit('}',1)[0]+'gl_Position.y*=-1.;}')
    f=code(src+'.frag')
    frag=head.split('#define t ')[0]+vary.replace('out ','in ')+'layout(location=0) out vec4 frag;\n'
    if n=='marine':
        frag+='#define hit19 sceneData[33].y\n'+f[f.index('void main()'):]
    else:
        space=code('../Track06/space.inc')
        band=space[space.index('vec3 band6('):].split('\n}',1)[0]+'\n}'
        band=band.replace('j<6','j<2').replace('x*5.+k*1.2','x*1.25+k*3.14159').replace('.115*sin(p)+.032*cos(8.*x','.037*sin(p)+.003*cos(2.*x').replace('.036*spread*w*sin(6.*x','.009*spread*w*sin(1.5*x')
        frag+='layout(binding=1) uniform sampler S;layout(binding=2) uniform texture2D fiber;\n#define clock sceneData[0].x\n'
        frag+=f[f.index('float g('):f.index('// BAND7')].replace('textureLod(fiber,','textureLod(sampler2D(fiber,S),')+band+'\nvoid main(){'+f.split('}else{')[-1].rsplit('}',1)[0]
    emit(n,frag)
subprocess.run(['node','fullconvert.mjs','marineVert','marine','contactVert','contact'],check=True)
np.random.default_rng(1524).uniform([-12,-9,-13,.002],[12,9,9,.015],(19000,4)).astype('<f4').tofile('full8/assets/marine.bin')
