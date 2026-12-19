from export import *
os.chdir(root/'Track08')
pre="""#version 450
layout(binding=0) uniform Scene {vec4 sceneData[40];};
#define t sceneData[0].x
#define lens sceneData[0].y
#define age sceneData[0].z
#define night sceneData[0].w
#define eye sceneData[1].xyz
#define shot int(sceneData[1].w)
#define view mat3(sceneData[2].xyz,sceneData[3].xyz,sceneData[4].xyz)
#define solar mat3(sceneData[5].xyz,sceneData[6].xyz,sceneData[7].xyz)
#define lunarFrame solar
#define sun sceneData[8].xyz
#define mainMoon sceneData[9].xyz
#define secondMoon sceneData[10].xyz
#define dayStar sceneData[11].xyz
#define lunar 1.
#define active17 1
#define hit19 0.
#define anchor vec3(0.)
#define shadowSpan 26.
#define drum17 sceneData[12].xy
#define count17 int(sceneData[12].z)
#define shadowPass false
"""
def io(s,names,mode):
 for ix,n in enumerate(names.split()):
  s=re.sub(r'((?:flat )?'+mode+r' \w+ '+n+r';)',rf'layout(location={ix}) \1',s)
 return s
def clean(s):
 s=re.sub(r'#version 430|uniform\s+\w+\s+[^;]+;','',s)
 s=re.sub(r'\bnotes\[([^\]]+)\]',r'sceneData[13+(\1)/4][(\1)%4]',s)
 for name,pos in [('organs',17),('organisms',17),('organs27',25)]:
  s=re.sub(r'\b'+name+r'\[([^\]]+)\]',rf'sceneData[{pos}+\1]',s)
 return s
vary='P L shape8 st mat smoothN dimensions27'
v=read('stage.vert').replace('// SURF25',read('surf25.inc')).replace('out vec3 P,L;','out vec3 P;out vec3 L;').replace('in vec4 A,B,C,E;','in vec4 A;in vec4 B;in vec4 C;in vec4 E;')
v=io(io(clean(v),'q A B C E','in'),vary,'out')
v=v[:v.rindex(' if(shadowPass)')]+''' vec3 pos8=view*(P-eye);gl_Position=vec4(pos8.xy*vec2(1.125,2.)*lens,-.021+1.00005*pos8.z,pos8.z);
 gl_Position.y*=-1.;
}'''
save('geometryVert',pre+v)
save('shadowVert',pre+v[:v.index('void main()')].replace('layout(location=0) out vec3 P;','vec3 P;').replace('layout(location=1) out vec3 L;','vec3 L;')+'''void main(){vec3 z=solar*surface(q);gl_Position=vec4(vec2(z.x,-z.y)/shadowSpan,.5-z.z*.0105,1.);}''')
signal=read('signal19.inc')
for name,ext in [('song','frag'),('songVert','vert')]:
 s=clean(read('song.'+ext))
 if ext=='vert':
  s=s.replace('in vec4 source,flow,info;','in vec4 source;in vec4 flow;in vec4 info;')
  s=io(io(s,'q source flow info','in'),'C coords strength phase8','out')
  s=s.replace('v.z*1.0001-.042','v.z*1.00005-.021').replace('coords=','gl_Position.y*=-1.;coords=')
 else:s=io(io(s,'C coords strength phase8','in'),'frag','out')
 save(name,pre+signal+s)
s=read('aurora17.comp')
s=s[s.index('layout(local_size'):].replace('binding=1','binding=1').replace('binding=5','binding=3')
s=s.replace('uniform int count17;','').replace('uniform float t;','').replace('uniform vec4 organisms[8];','').replace('organisms[int(r.info.z)]','sceneData[17+int(r.info.z)]')
save('lights',pre+signal+s)
lib=read('base.inc')
lib=lib[:lib.index('float occlusion20')]+'''
float shade8(vec3 P){
 vec3 c=solar*P; vec2 st=c.xy/52.+.5;
 float edge=max(abs(st.x-.5),abs(st.y-.5));
 if(edge>.499)return 1.;
 float ref=.4995-.0105*c.z;
 return mix(textureLod(sampler2D(smap,clampS),st,0.).r>=ref?1.:0.,1.,smoothstep(.435,.499,edge));
}
'''+lib[lib.index('vec2 globe'):]
lib+=read('spill17.inc')+read('surf25.inc')
s=read('sky8.frag')
s=s[:s.index(' if(shot>=15){')]+s[s.index(' vec2 p=vec2(.5+.38*d.x'):]
s=io(io(s,'uv','in'),'pix','out')
loc=read('local8.glsl')
loc=loc[:loc.index('layout(std430')]+'''layout(std430,binding=6) readonly buffer Nearby{ Glow8 lamps[]; };
flat in int nearest;
'''+loc[loc.index('vec3 local27'):]
loc=loc[:loc.index(' ivec3 q=')]+loc[loc.index(' vec3 result='):]
loc=loc.replace('lamps[indices[idx+l]]','lamps[nearest*8+l]').replace('l<12','l<8').replace('vec3 result=vec3(0.);','vec3 result=vec3(0.);if(nearest<0)return result;')
loc='layout(std430,binding=22) readonly buffer Indices{ uint ids[]; };\n'+loc.replace('Glow8 src=lamps[nearest*8+l];','uint pair8=ids[nearest*4+l/2]; Glow8 src=lamps[int((pair8>>uint(16*(l%2)))&65535u)];')
m=loc+read('membrane.glsl')+read('stage.frag').replace('// HIDE27',read('hide27.glsl')).replace('in vec3 P,L;','in vec3 P;in vec3 L;')
m=io(io(m,vary+' nearest','in'),'pix','out')
v=v.replace('void main(){','layout(location=5) in float nearId;layout(location=7) flat out int nearest;void main(){nearest=int(nearId);')
save('geometryVert',pre+v)
sh=read(base/'tmp/shadowVert.glsl')
save('shadowVert',re.sub(r'layout\(location=\d\) (?:flat )?out ','',sh))
for n,f in [('sky',s),('mesh',m)]:
 src=clean(lib+f)
 src=re.sub(r'if\(any\(isnan\(c\)\).*?;pix=', 'pix=',src)
 for name in ['history8','steps8','lights8']:src=re.sub(name+r'\[.*?\]','vec4(0.)',src)
 h=pre+'''layout(binding=1) uniform sampler linearS;
layout(binding=2) uniform sampler clampS;
layout(binding=3) uniform texture2D smap;
layout(binding=4) uniform texture3D energyTex;
layout(binding=5) uniform texture3D dirTex;
'''
 for name,tex in [('energy17','energyTex'),('dirs17','dirTex')]:src=src.replace('textureLod('+name+',','textureLod(sampler3D('+tex+',clampS),')
 keys=['sky','wall','fiber','salt','moon','neb','cloud','rock','scree','carapace','shell','council','silicon','nacre','irisMap']
 for key,alias in dict(oceanLight='sky',water8='sky',fin17='fiber',backdrop8='sky').items():
  src=re.sub(r'\b'+key+r'\b',alias,src)
 for ix,key in enumerate(keys):
  h+=f'layout(binding={7+ix}) uniform texture2D tex{ix};\n'
  src=re.sub(r'(texture(?:Lod|Size)?\s*\(\s*)'+key+r'\s*,',rf'\1sampler2D(tex{ix},linearS),',src)
 save(n,h+src)

