import fs from 'node:fs'
import {initSync,GlslFrontend,ShaderStage} from 'web-naga'
initSync({module:fs.readFileSync('node_modules/web-naga/web_naga_bg.wasm')})
const voyager=false,dir=process.argv.includes('--stars')?'Film/'+process.argv.at(-1)+'/':process.argv.includes('--surge')?'Film/05/':'Film/04/',p=JSON.parse(fs.readFileSync(dir+'programs.json')),out={bounds:p.bounds,programs:{}}
for(let [name,[v,f]] of Object.entries(p.shaders)){
 const norm=s=>s.replace('float g(float x);','float g(float x){return exp(-x*x);}').replace(/float g\(float x\)\{return exp\(-x\*x\);\}([\s\S]+)float g\(float x\)\{return exp\(-x\*x\);\}/,'float g(float x){return exp(-x*x);}$1').replace('std430,binding=4','std430,binding=21')
 v=norm(v).replaceAll('gl_VertexID','int(gl_VertexID)').replace('const vec2 corners','vec2 corners');f=norm(f)
 if(name==='lake')f=f.replace('edge*.84','edge*clamp(1.35/dimsPB.x,.27,.84)')
 if(name==='post')f=f.replace('float(j)).rgb','max(0.,float(j)-log2(dimsPB.x))).rgb').replace('uv,1.65','uv,max(.24,1.65-log2(dimsPB.x))')
 if(process.argv.includes('--stars')||['worlds','array','pair'].includes(name))f=f.replace(/\b(?:allSky|strata|basin|saltMap)\b/g,'gas')
 const refs=(v+f).replace(/uniform sampler\w+\s+[^;]+;/g,'')
 const shadow=['cast','beltShadow','stoneShadow','rim','vent'].includes(name)
 const fields={},textures={},vary=[],attrs=[]
 let slot=1,block='vec4 dimsPB;',tx='',defs=''
 const clean=s=>s.replace(/\/\/.*|#version.*/g,'').replace(/uniform (\w+)\s+([^;]+);/g,(_,type,list)=>{
 for(let key of list.split(',')){
 let [,k,count]=key.trim().match(/^(\w+)(?:\[(\d+)\])?$/)
 if(fields[k]||textures[k])continue
 if(type.startsWith('sampler')){
 if(!new RegExp('\\b'+k+'\\b').test(refs))continue
 let ix=4+Object.keys(textures).length,cmp=type.endsWith('Shadow'),dim=type.includes('3D')?'3D':'2D'
 textures[k]=cmp?'depth':dim
 tx+='layout(binding='+ix+') uniform texture'+dim+' tex_'+k+';\n'
 if(cmp){
 defs+='float cmp_'+k+'(vec3 a){return step(a.z,textureLod(sampler2D(tex_'+k+',sClamp),a.xy,0.).x);}\nfloat cmp_'+k+'(vec3 a,float b){return cmp_'+k+'(a);}\n'
 }else defs+='#define '+k+' sampler'+dim+'(tex_'+k+','+(voyager?(/^(p[0-3]|weatherInk|valles|earthCloud|nightMap|ringMap|jove|atlasA|atlasB|receiver)$/.test(k)?'sVolume':/^(frame|dustMap|sceneZ|sharpImage|horizontal)$/.test(k)?'sClamp':'sWrap'):dim==='3D'?'sVolume':/^(alloy|cmb|noiseMap|saltMap|pylon|gas|strata|art|world|milky|stone|valley|rangeMap|blanket|optics|cosmos|paint|saturn)$/.test(k)?'sWrap':'sClamp')+')\n'
 }else{
 fields[k]=[slot*4,type,Number(count||1)]
 block+=(type==='bool'?'int':type)+' '+(type==='bool'?'pb_'+k:key)+';'
 if(type==='bool')defs+='#define '+k+' (pb_'+k+'!=0)\n'
 if(!count&&type!=='mat3')for(let j=Number(type.at(-1))||1;j<4;j++)block+='float pad'+slot+'_'+j+';'
 slot+=type==='mat3'?3:Number(count||1)
 }
 }
 return ''})
 if(name==='glow')f=f.replace('out vec3 result','out vec4 result').replace('result=sum*(1./16.);','result=vec4(sum/16.,1.);')
 v=clean(v);f=clean(f)
 const head='#version 450\nlayout(std140,binding=0) uniform Scene{'+block+'};\nlayout(binding=1) uniform sampler sClamp;\nlayout(binding=2) uniform sampler sWrap;\nlayout(binding=3) uniform sampler sVolume;\n'+tx+defs
 const obj=out.programs[name]={fields,textures,attrs,slot,shadow}
 for(let [stage,s] of [['Vertex',v],['Fragment',f]]){
 const vert=stage==='Vertex'
 if(!vert&&shadow)continue
 s=s.replace(/\b(flat\s+)?(in|out)\s+(\w+)\s+([\w,\s]+);/g,(_,flat,io,type,list)=>list.split(',').map(a=>{
 a=a.trim()
 let ix=vert?(io==='in'?attrs.push([a,+type.at(-1)||1])-1:vary.push(a)-1):io==='out'?0:vary.indexOf(a)
 return 'layout(location='+ix+') '+(flat||'')+io+' '+type+' '+a+';\n'
 }).join(''))
 for(let [k,t] of Object.entries(textures))if(t==='depth'&&k!=='sceneZ')s=s.replaceAll(new RegExp('texture(?:Lod)?\\('+k+',','g'),'cmp_'+k+'(')
 s=s.replaceAll('gl_VertexID','gl_VertexIndex').replaceAll('gl_FragCoord.xy','(gl_FragCoord.xy*dimsPB.xy)')
 if(vert)s=s.replace(/void main\s*\(\s*\)/,'void origMain()')+'\nvoid main(){origMain();gl_Position.y=-gl_Position.y; gl_Position.z=(gl_Position.z+gl_Position.w)*.5;}'
 if(name==='post')s=s.replace(/textureLod\(halo,uv,([\d.]+)\)/g,'textureLod(halo,uv,max(0.,$1-log2(dimsPB.x)))')
 if(name==='focus')s=s.replace('1./vec2(textureSize(colour,0))','1./vec2(3840.,2160.)')
 const prefix=head.replace(/^#define (\w+) (sampler[23]D\(.+\))$/gm,(_,k,value)=>{s=s.replaceAll(new RegExp('((?:texture\\w*|texelFetch)\\(\\s*)'+k+'\\b','g'),'$1'+value);return ''});s=prefix+s.replace('-turnQ*centerQ','-(turnQ*centerQ)')
 
 try{
 s=s.replaceAll('-rot6(-bearing())*a','rot6(-bearing())*(-a)')
 fs.writeFileSync('tmp/'+name+stage+'.glsl',s);let m=GlslFrontend.new().parse(s,ShaderStage[stage]),w=m.to_wgsl()
 for(let [k,t] of Object.entries(textures))if(t==='depth'){
 w=w.replace('tex_'+k+': texture_2d<f32>','tex_'+k+': texture_depth_2d').replaceAll(new RegExp('textureSampleLevel\\(tex_'+k+', sClamp, ([^,]+), 0f?\\.?0*\\)','g'),'vec4f(textureSampleLevel(tex_'+k+', sClamp, $1, 0))')
 }
 w=w.replace(/fn cmp_(\w+)\((\w+): vec3<f32>\) -> f32 \{[^}]+\}/g,'fn cmp_$1($2:vec3f)->f32{return textureSampleCompareLevel(tex_$1,sCmp,$2.xy,$2.z);}')
 w='@group(0) @binding(20) var sCmp:sampler_comparison;\n'+w
 if(name==='lens'){
  textures.sceneZ='depth'
  w=w.replace('tex_sceneZ: texture_2d<f32>','tex_sceneZ: texture_depth_2d').replace(/= textureLoad\(tex_sceneZ, ([^)]+)\);/g,'= vec4f(textureLoad(tex_sceneZ, $1));')
 }
 obj[stage]='diagnostic(off, derivative_uniformity);\n'+w
 }catch(e){console.log(name,stage,String(e).slice(0,160));let pos=Number(String(e).match(/start: (\d+)/)?.[1]);if(pos)console.log(s.slice(pos-45,pos+55));process.exitCode=1}
 }
}
fs.writeFileSync(dir+'relic.json',JSON.stringify(out))



