from pathlib import Path
import re
root=Path('../Track01_R5')
s=(root/'render.py').read_text()
base='#version 450\nlayout(set=0,binding=0) uniform Params {vec4 data[54];};\n'
mapping=dict(pathEnds='data[45]',lights='int(data[47].w)',travelTime='data[53].x',beat="data[13].w",attack="data[13].z",showProbe="data[53].y>.5",eye='data[0].xyz',F='data[1].xyz',R='data[2].xyz',U='data[3].xyz',mode='int(data[4].x)',phase='data[4].y',scene='data[4].z',pulse='data[4].w',shadowing='data[5].x',lens='data[5].y',t='data[5].z',sustain='data[5].w',Q='mat3(data[6].xyz,data[7].xyz,data[8].xyz)',skyMatrix='mat3(data[9].xyz,data[10].xyz,data[11].xyz)',world='data[12].xyz',tilt='data[12].w',star='data[13].xy',notes='data[14]',cd='data[15].xyz',A='data[16].xyz',B='data[17].xyz',scan='0.',reply='data[46].w',target='data[47].xyz',emitter='data[46].xyz',treatment='.68')
mapping['openingPulse']='data[0].w'
fn=s[s.index('const vec3 sun'):s.index('"""',s.index('const vec3 sun'))]
for name,tex in dict(universe='clouds nebula veil',wash='raw',finish='raw water',print='plate drawing cover depth',hull='grain letters shade',shipVert='',shadowVert='').items():
 code=base
 if tex:code+='layout(set=0,binding=1) uniform sampler sm;\n'
 for k,v in enumerate(tex.split()):code+=f'layout(set=0,binding={k+2}) uniform texture2D img{k};\n'
 if name.endswith('Vert'):
  body='layout(location=0) in vec3 pos;'
  if name=='shipVert':
   body+='layout(location=1) in vec3 norm;layout(location=2) in float mat;layout(location=0) out vec3 P;layout(location=1) out vec3 N;layout(location=2) flat out int id;'+s.split('flat out int id;')[1].split('"""')[0].replace('d-.2,d','d-.1,d')
  else:body+='void main(){gl_Position=vec4(solar(Q*pos),1.);gl_Position.z=gl_Position.z*.5+.5;}'
  body=body.replace(';}',';}').rstrip()[:-1]+'gl_Position.y=-gl_Position.y;}'
 else:
  body=re.sub(r'uniform [^;]+;','',(root/(name+'.glsl')).read_text())
  body='layout(location=0) out vec4 frag;'+('layout(location=0) in vec2 uv;' if name!='hull' else '')+body.replace('in vec3 P,N;flat in int id;','layout(location=0) in vec3 P;layout(location=1) in vec3 N;layout(location=2) flat in int id;')
  body=body.replace('texture(shade,lookup)','smoothstep(-.00035,.00035,textureLod(shade,lookup.xy,0.).r-lookup.z)').replace('texture(depth,p)','textureLod(depth,p,0.)')
  if name in ('wash','finish'):
   # Keep stroke widths and blur radii in master-image space. Preserve a small
   # smoothing footprint at low resolution to avoid flickering outlines.
   body=body.replace("vec2 px=1./vec2(textureSize(raw,0));","float levelBias=max(0.,log2(3840./float(textureSize(raw,0).x))); vec2 px=1./vec2(3840.,2160.);")
   for lod in ['.78','1.44','1.35','2.98','4.39']:
    body=body.replace(','+lod+').rgb',',max(.0,'+lod+'-.87*levelBias)).rgb')
  for k,v in enumerate(tex.split()):
   body=body.replace('('+v+',',f'(sampler2D(img{k},sm),')
  body=body.replace('trail[','data[18+')
 if name=='print':body=body.replace('vec2 px=1./vec2(textureSize(sampler2D(img0,sm),0));','vec2 px=1./vec2(3840.,2160.);').replace('lantern[k]','data[48+k]').replace('.36*pulse','.36*data[4].w')
 if name=='print':body=re.sub(r'\bsustain\b','data[18].w',body)
 if name in ('print','hull'):body=re.sub(r'\bpower\b','(.16+.36*data[18].w)' if name=='print' else '(.16+.36*sustain)',body)
 body=fn.replace('normalize(vec3(.163,.885,.44))','vec3(.162967,.884826,.439913)')+body
 for v,r in mapping.items():
  if name=='print' and v=='pulse':continue
  body=re.sub(r'\b'+v+r'\b','('+r+')',body)
 Path('tmp/'+name+'.glsl').write_text(code+body)





textures='mothSilk atlas grain hide enamelCloud quartz petals nacre whaleFin scriptDSS'.split()
vm=dict(center='obj[0].xyz',radius='obj[0].w',turn='mat3(obj[1].xyz,vec3(obj[1].w,obj[2].xy),vec3(obj[2].zw,obj[3].x))',species='int(obj[3].y)',localTime='obj[3].z',flowerTime='obj[3].w',keyDir='obj[4].xyz',bearing='obj[4].w',starPos='obj[5].xy',flowerPos='obj[5].zw',bellWorld='obj[6]',tune='obj[7].xy',keyGlow='obj[7].z')
for vert in [True,False]:
 code=base+'layout(set=0,binding=1) uniform Actor {vec4 obj[8];};\n'
 body=(root/'corolla.glsl').read_text()
 if vert:
  code+='layout(location=0) in vec3 P;layout(location=1) in vec2 tex;layout(location=2) in float kind;\n'
  body+=(root/'visitor.vert').read_text()
  body=body.replace('V.y*lens*1.777778,d-.2','-V.y*lens*1.777778,d-.1')
 else:
  code+='layout(location=0) out vec4 frag;layout(set=0,binding=2) uniform sampler sm;\n'
  body+=(root.parent/'ScriptDSS.glsl').read_text(encoding='utf-8-sig')+(root/'visitor.frag').read_text()
  body=body.replace('195.*fwidth(y)','151.*fwidth(y)')
  for k,v in enumerate(textures):
   code+=f'layout(set=0,binding={k+3}) uniform texture2D tex{k};\n'
   body=re.sub(r'\(\s*'+v+r'\s*,',f'(sampler2D(tex{k},sm),',body)
 for k,d in enumerate(['vec3 V','vec3 local','vec3 rest','vec2 coordV','int tag','vec3 folds','vec3 hideNormal']):
  code+=f'layout(location={k}) '+('flat ' if k==4 else '')+('out ' if vert else 'in ')+d+';\n'
 body=re.sub(r'^(?:uniform |(?:flat )?(?:in|out) )[^;]+;','',body,flags=re.M)
 body='float ga(float v){return exp(-v*v);}\n'+body
 for v,r in (mapping|vm).items():
  if not vert and v=='center':continue
  body=re.sub(r'\b'+v+r'\b','('+r+')',body)
 Path('tmp/'+('actorVert' if vert else 'actor')+'.glsl').write_text(code+body)

