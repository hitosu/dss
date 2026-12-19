from pathlib import Path
import re
root=Path('../Track01_R5')
head="""#version 450
layout(set=0,binding=0) uniform Params {vec4 data[54];};
layout(set=0,binding=1) uniform sampler sm;
layout(set=0,binding=2) uniform texture2D image0;
layout(set=0,binding=3) uniform texture2D layers0;
layout(set=0,binding=4) uniform texture2D depth0;
layout(location=0) in vec2 uv;
layout(location=0) out vec4 frag;
"""
wave=(root/'wave.glsl').read_text()
wave=wave[wave.index('float depthAt'):wave.index('#ifndef PACK')]
wave=re.sub(r' if\(sampleFront\)\{.*?\n \}', '',wave,flags=re.S)
wave=re.sub('.*sampleFront.*','',wave)
wave=wave.replace('sourceWave','data[43]').replace('echoes','data[44]').replace('mode>=11','data[4].x>=11.')
focus=(root/'focus.glsl').read_text()
focus=focus[focus.index('float inverseZ'):]
focus=focus.replace('focus*','data[44].w*').replace('*focus;','*data[44].w;').replace('aperture','(data[53].z*float(textureSize(beforeLens,0).x)/3840.)').replace('beforeLens','imageTex').replace('sceneZ','zTex')
for name,body in [('wave',wave+'void main(){frag=vec4(ink(uv),1.);}'),('focusX',focus.replace('direction','ivec2(1,0)')),('focusY',focus.replace('direction','ivec2(0,1)'))]:
 for n,k in [('imageTex','image0'),('layers','layers0'),('zTex','depth0')]:body=body.replace('('+n+',','(sampler2D('+k+',sm),')
 Path('tmp/'+name+'.glsl').write_text(head+body)
import re
for p in Path('first/assets').glob('*.wgsl'):
 if p.stem not in ['wave','focusX','focusY']:continue
 s=p.read_text().replace('depth0_: texture_2d<f32>','depth0_: texture_depth_2d')
 s=re.sub(r'textureLoad\(depth0_, (\w+), 0i\)',r'vec4f(textureLoad(depth0_, \1, 0i))',s)
 s=re.sub(r'textureSampleLevel\(depth0_, sm, (\w+), 0f\)',r'vec4f(textureLoad(depth0_,clamp(vec2i(\1*vec2f(textureDimensions(depth0_))),vec2i(0),vec2i(textureDimensions(depth0_))-1),0))',s)
 p.write_text(s)
