from stages import *
import numpy as np
os.chdir(root/'Track07')
s=read('hall.py')
env={'np':np}
exec('if True:\n'+cut(s,' rng=np.random',' batches='),env)
out=base/'full8/assets'
with (out/'hall.bin').open('wb') as o:
 for gx,gy,objects in [(48,28,[v for v in env['globules'] if v[3]==7]),(7,5,[v for v in env['globules'] if v[3]==8]),(168,5,env['cables']),(5,4,env['dust'])]:
  np.array([gx,gy,len(objects)],'f').tofile(o)
  np.asarray(objects,'f').tofile(o)
hd='''#version 450
layout(binding=0) uniform Params{vec4 data[2];};
#define clock data[0].x
#define mag data[0].y
#define beat data[0].z
#define offset data[1].xyz
'''
for key,ext in [('hallVert','vert'),('hall','frag')]:
 src=clean(read('hall.'+ext)).replace('vec3 pos,local;','vec3 pos;').replace('float type,seed;','float type;')
 if key=='hallVert':
  src=src.replace('in vec4 org,axis,rot;','in vec4 org;in vec4 axis;in vec4 rot;').replace('out vec3 pos;','out vec3 pos;out vec3 local;').replace('flat out float type;','flat out float type;flat out float seed;')
  src=io(io(src,'uv org axis rot','in'),'pos local visibility type seed','out')
  src=src.replace('pos.xy*mag','pos.xy*.76*mag').replace('clamp(-.32*mag*pos.z,-.998,.998)*z','(.5+clamp(-.16*mag*pos.z,-.499,.499))*z')
 else:
  src=src.replace('in vec3 pos;','in vec3 pos;in vec3 local;').replace('flat in float type;','flat in float type;flat in float seed;')
  src=io(io(src,'pos local visibility type seed','in'),'frag','out')
  src='layout(binding=1) uniform sampler S;layout(binding=2) uniform texture2D art;\n'+src.replace('texture(paint,','texture(sampler2D(art,S),')
 save(key,hd+src)
