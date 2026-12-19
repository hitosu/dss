const quad=`
struct VS{@builtin(position) pos:vec4f,@location(0) uv:vec2f}
@vertex fn vs(@builtin(vertex_index) i:u32)->VS{
 let uv=vec2f(f32((i<<1u)&2u),f32(i&2u));
 return VS(vec4f(uv*vec2f(2,-2)+vec2f(-1,1),0,1),uv);
}`
const sampler=`
@group(0) @binding(0) var sourceTex:texture_2d<f32>;
@group(0) @binding(1) var linearS:sampler;
`
const down=quad+sampler+`
@fragment fn fs(in:VS)->@location(0) vec4f{return textureSampleLevel(sourceTex,linearS,in.uv,0.);}`
const finish=quad+sampler+`
@group(0) @binding(2) var<uniform> settings:vec4f;
@group(0) @binding(3) var<uniform> moment:vec4f;
fn tap(p:vec2f,l:f32)->vec4f{return textureSampleLevel(sourceTex,linearS,p,l);}
@fragment fn fs(in:VS)->@location(0) vec4f{
 let p=(in.uv-.5)*settings.xy*vec2f(1,-1)+.5;
 let q=clamp(p,vec2f(0),vec2f(1));
 if(any(p!=q)){
  if(settings.w<.5){return vec4f(0,0,0,1);}
  let edge=min(length(p-q)*1.65,1.);
  let nearEdge=clamp(q,vec2f(.02),vec2f(.98));
  var ambient=vec3f(0.);
  for(var j=-2;j<=2;j++){
   let d=f32(j)*.035*vec2f(f32(p.x==q.x),f32(p.y==q.y));
   ambient+=tap(nearEdge+d,6.8).rgb/5.;
  }
  let strong=settings.w>1.5;
  let falloff=select(5.5,3.2,strong);
  let gain=select(.38,.64,strong);
  ambient=ambient/(ambient+select(.53,.42,strong))*gain*exp(-falloff*edge);
  return vec4f(ambient,1);
 }
 let a=tap(p,0.);
 var c=a.rgb;
 return vec4f(c+moment.w,1.);
}`
const signalFinish=mobile=>finish.slice(0,finish.indexOf(' return vec4f(c+moment.w'))+`
 if(moment.x<22.){
  let lod=log2(3840./f32(textureDimensions(sourceTex,0).x));
  c+=.24*max(vec3f(0),tap(p,max(0.,3.4-lod)).rgb-.24)+.34*max(vec3f(0),tap(p,max(0.,5.7-lod)).rgb-.21);
  c/=1.+.58*max(c-.66,vec3f(0));
  return vec4f(pow(max(c,vec3f(0)),vec3f(.91)),1.);
 }
 let last=settings.z>=0.;
 if(last){c=mix(c,tap(p,min(2.5,abs(a.a-settings.z)*.13)).rgb,.64);}
 for(var j=2;j<=select(6,7,last);j+=${mobile?2:1}){
  c+=max(tap(p,f32(j)).rgb-select(.71,.52,last),vec3f(0))*select(${mobile?".265,.345":".16,.182"},last);
 }
 if(abs(moment.x-74.29)<.43){
  let v=(p-.5)*vec2f(1.778,1.);let r=length(v);let angle=atan2(v.y,v.x);
  let tube=smoothstep(.14,.6,r)*(.54+.27*sin(26.*angle+4.*r)+.13*cos(75.*angle-9.*r));
  c=mix(c,vec3f(2.4,1.01,.32)*(.84+tube),1.-smoothstep(.04,.43,abs(moment.x-74.29)));
 }
 let vignette=dot(p-.5,p-.5);
 if(last){c*=1.-.265*vignette;}
 let k=select(.76,.68,last);
 c=min(c,vec3f(k))+(1.-k)*(1.-exp(-max(c-k,vec3f(0))/(1.-k)));
 if(last){c=pow(max(c,vec3f(.0001)),vec3f(.84));}
 else{c*=1.-.13*vignette;}
 return vec4f(c,1.);
}`
const T=globalThis.GPUTextureUsage,B=globalThis.GPUBufferUsage,fmt='rgba8unorm'
export async function init(canvas,onerror,graphics,get,sceneModule,signal,chapter){
 const last=chapter==='08',fmt=last?'rgba16float':'rgba8unorm'
 const mobile=graphics.shadows==='low'||graphics.light==='low'
 const adapter=await navigator.gpu.requestAdapter({powerPreference:'high-performance'})
 if(!adapter)throw Error('No WebGPU adapter available')
 const d=await adapter.requestDevice({requiredLimits:{maxSampledTexturesPerShaderStage:Math.min(20,adapter.limits.maxSampledTexturesPerShaderStage)}})
 if(signal.aborted){d.destroy();signal.throwIfAborted()}
 signal.addEventListener('abort',()=>{ctx.unconfigure();d.destroy()},{once:true})
 d.onuncapturederror=e=>onerror(e.error)
 d.lost.then(info=>!signal.aborted&&onerror(Error('GPU disconnected. Reload to resume. '+info.message)))
 const ctx=canvas.getContext('webgpu'),format=navigator.gpu.getPreferredCanvasFormat()
 ctx.configure({device:d,format,alphaMode:'opaque'})
 const mod=code=>d.createShaderModule({code})
 const vertex={module:mod(quad),entryPoint:'vs'}
 const pipe=(code,f=fmt)=>d.createRenderPipeline({layout:'auto',vertex,fragment:{module:mod(code),targets:[{format:f}]}})
 const final=pipe(last?signalFinish(mobile):finish,format),mips={'rgba8unorm':pipe(down,'rgba8unorm'),'rgba16float':pipe(down,'rgba16float')}
 const linear=d.createSampler({minFilter:'linear',magFilter:'linear',mipmapFilter:'linear'})
 const repeat=d.createSampler({minFilter:'linear',magFilter:'linear',mipmapFilter:'linear',addressModeU:'repeat',addressModeV:'repeat'})
 const bind=(p,resources)=>d.createBindGroup({layout:p.getBindGroupLayout(0),entries:resources.flatMap((resource,binding)=>resource?[{binding,resource}]:[])})
 const buffer=(size,usage=B.UNIFORM)=>d.createBuffer({size,usage:usage|B.COPY_DST})
 const info=buffer(16),stamp=buffer(16)
 function draw(enc,target,pipeline,group){
  const pass=enc.beginRenderPass({colorAttachments:[{view:target,loadOp:'clear',storeOp:'store'}]})
  pass.setPipeline(pipeline);pass.setBindGroup(0,group);pass.draw(3);pass.end()
 }
 function texture(width,height,format,levels,extraUsage=0){
  const tex=d.createTexture({size:[width,height],format,mipLevelCount:levels,usage:extraUsage|T.RENDER_ATTACHMENT|T.TEXTURE_BINDING|T.COPY_DST})
  const views=Array.from({length:levels},(_,i)=>tex.createView({baseMipLevel:i,mipLevelCount:1}))
  const p=mips[format],groups=views.slice(0,-1).map(v=>bind(p,[v,linear]))
  return {tex,base:views[0],mip(enc){groups.forEach((g,i)=>draw(enc,views[i+1],p,g))}}
 }
 const images=new Map()
 async function image(n){
  if(!images.has(n))images.set(n,(async()=>{
   const blob=await (await get(n+(['grain','letters','glyph','dust'].includes(n)?'.png':'.jpg'))).blob()
   const b=await createImageBitmap(blob,{imageOrientation:!last||['glyph','dust','mat2','mat16','land','cities','arms'].includes(n)?'from-image':'flipY',premultiplyAlpha:'none',colorSpaceConversion:'none'})
   const t=texture(b.width,b.height,'rgba8unorm',Math.floor(Math.log2(Math.max(b.width,b.height)))+1)
   d.queue.copyExternalImageToTexture({source:b},{texture:t.tex},[b.width,b.height]);b.close()
   const e=d.createCommandEncoder();t.mip(e);d.queue.submit([e.finish()])
   return t.tex.createView()
  })())
  return images.get(n)
 }
 const shader=async n=>{
  return mod(await (await get(n+(last&&mobile&&['mesh','sky'].includes(n)?'.mobile':'')+'.wgsl')).text())
 }
 let hdr,output,w,h
 function resize(width){
  if(width!==w){
   hdr?.tex.destroy();w=width;h=width*9/16;hdr=texture(w,h,fmt,8)
   output=bind(final,[hdr.tex.createView(),linear,{buffer:info},{buffer:stamp}])
  }
 }
 async function load(){
  return sceneModule.signal({mobile,graphics,d,abort:signal,vertex,shader,image,bind,buffer,mod,fmt,linear,repeat,get,draw,texture})
 }
 // Share an already filtered mip with the ambient-light media layer.
 // Never capture the GPU presentation surface or stall the rendering queue.
 function frame(scene,i,width,amb,rig){
  if(!scene.ready(i))return false
  resize(width)
  const e=d.createCommandEncoder(),focus=scene(e,hdr.base,i,w,h,rig)
  if(amb||last)hdr.mip(e)
  const ratio=canvas.width/canvas.height*9/16
  d.queue.writeBuffer(info,0,new Float32Array([Math.max(1,ratio),Math.max(1,1/ratio),focus,+amb]))
  d.queue.writeBuffer(stamp,0,new Float32Array([i/24,0,0,0]))
  draw(e,ctx.getCurrentTexture().createView(),final,output)
  d.queue.submit([e.finish()]);return true
 }
 return {frame,load,device:d,adapter:adapter.info}
}


