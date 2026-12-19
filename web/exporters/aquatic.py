from stages import *
import numpy as np
from PIL import Image
import gzip
out=base/'full8/assets'
import export
export.assets=out
for name,file in [('mat15','PelagicLight.png'),('mat16','Fin17.png'),('land','../Track03/8k_earth_daymap.jpg'),('cities','../Track03/8k_earth_nightmap.jpg'),('arms','../Track06/Cosmos.png')]:
 img(name,file,1536 if name in ('land','cities','arms') else 1024)
if not (out/'dust.png').exists():
 atlas=Image.new('RGBA',(3072,1024))
 for k,n in enumerate(('Dust.png','DustLow28.png','DustCurl28.png')):atlas.paste(Image.open(n).convert('RGBA').resize((1024,1024)),(1024*k,0))
 atlas.save(out/'dust.png')
Image.open('Glyphs.png').convert('L').save(out/'glyph.png')
env={'__file__':str(Path.cwd()/'intro.py')}
src=read('intro.py')
exec(src[:src.index('c=gl.create')]+cut(src,"lib=code('sea.glsl')","prog=c.program")+cut(src,"r=np.load('../Rhythm","np.savetxt")+cut(src,'def smooth',' particles=dust')+''' return eye,pts,rot,beat,ping,drum,float((j*7)%20)
''',env)
x=env
np.random.seed(88)
dots=np.random.uniform([-14,-7,-14,.003,-2,0],[14,7,3,.015,-2,1],(2600,6)).astype('f')
rows=[]
for i in range(528):
 eye,pts,rot,beat,ping,drum,hit=x['draw'](i/24)
 rows.append(np.r_[eye,i/24,rot.T.ravel(),beat,ping,drum,hit,np.array(pts).ravel()])
print('entry',np.shape(rows))
title=np.zeros((20,2),'f')
for i,ch in enumerate('UNIDENTIFIED SIGNALS'):title[i]=dict(zip('UNIDETFSGAL',range(11))).get(ch,-1),999
for n,k in enumerate([6,15,2,10,19,4,14,8,0,17,3,11,5,18,13,7,16,9,1]):title[k,1]=(3210+n*2)/24
R=x['Rotation'].from_euler('xyz',[-.29,.0,.089]).as_matrix()
np.save(base/'tmp/rot.npy',R)
np.concatenate([x['planes'].ravel(),title.ravel(),[x['cx'],x['cy'],x['half'],0],dots.ravel(),np.array(rows).ravel()]).astype('<f4').tofile(out/'entry.bin')
def regular(name,src,keys,head):
 src=clean(src)
 for j,key in enumerate(keys):
  head+='layout(binding='+str(j+2)+') uniform texture2D pic'+str(j)+';\n'
  src=re.sub(r'(texture(?:Lod|Size)?\s*\(\s*)'+key+r'\s*,',rf'\1sampler2D(pic{j},linearS),',src)
 src=io(io(src,'uv','in'),'frag','out')
 save(name,head+src)
head="""#version 450
layout(binding=0) uniform Entry{vec4 data8[76];};
layout(binding=1) uniform sampler linearS;
#define eye data8[68].xyz
#define t data8[68].w
#define basis mat3(data8[69].xyz,data8[70].xyz,data8[71].xyz)
#define beat data8[69].w
#define ping data8[70].w
#define drum data8[71].w
#define hit data8[72].x
#define res data8[72].yz
#define panel data8[67].xyz
#define scale data8[73].w
#define view mat3(data8[73].xyz,data8[74].xyz,data8[75].xyz)
#define lens data8[74].w
#define decode data8[75].w
#define closeup float(t>133.16)
"""
def gem(s):
 return re.sub(r'cutPlane\[(\w+)\]',r'data8[\1]',clean(s)).replace('letters[i]','int(data8[57+i/2][2*(i%2)])').replace('reveal[i]','data8[57+i/2][2*(i%2)+1]')
regular('ocean',gem(x['lib']+read('ocean.frag').replace('// MATERIAL',x['ruby'])),['fog','script8'],head)
m=read('memory.py')
env.update(code=read,env=env,seaLib=x["lib"])
exec('if True:\n'+cut(m," lib=env['lib']"," env['shader']="),env)
regular('relic8',gem(env['lib']+env['shader']).replace('float delay=t-reveal[clamp(int(floor(v.x)),0,19)];','int kk=clamp(int(floor(v.x)),0,19);float delay=t-data8[57+kk/2][2*(kk%2)+1];'),['fog','script8','world','reflected'],head)
v=io(io(clean(read('swim.vert')),'loc id','in'),'q sph key','out').replace('gl_VertexID','gl_VertexIndex')
v=v.replace('sph=loc;', 'sph=loc;if(id.x< -1.5)sph.xyz+=vec3(.17*sin(loc.z+.72*t),.065*t+.19*cos(loc.x*.88+.37*t),0.);else if(id.x<0.)sph.xyz+=vec3(.34*sin(t*.24+loc.z),.045*t+.17*sin(loc.x+t*.45),0.);').replace('a=loc.xyz','a=sph.xyz')
save('cellVert',head+v)
f=read('swim.frag').replace('// CROSSING',read('crossing.glsl'))
# Hall is rendered to a top-left-origin WebGPU texture. Only flip this lookup.
f=f.replace('insideTex,optical,','insideTex,vec2(optical.x,1.-optical.y),')
regular('cell',io(x['seaLib']+f,'q sph key','in'),['fog','world','fiber','insideTex'],head.split('#define scale')[0])
regular('fly',read('departure.frag').replace('// SOURCES',read('transmit.inc')),['lake8','land8','cities8','cloud8','arms8','neb8'],head.split('#define eye')[0]+'#define sec data8[0].x\n#define height8 data8[0].y\n')


