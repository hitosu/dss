const T=GPUTextureUsage,B=GPUBufferUsage
export async function signal({mobile,graphics,d,vertex,shader,image,bind,buffer,mod,fmt,linear,repeat,get,draw,texture}){
 const floats=async name=>new Float32Array(await new Response((await get(name+'.gz')).body.pipeThrough(new DecompressionStream('gzip'))).arrayBuffer())
 const [data,mesh,dust,offset,...maps]=await Promise.all(['params','probe','dust','offset'].map(floats).concat(['clouds','nebula','veil','grain','letters','cover'].map(image)))
 const initV=a=>{const b=buffer(a.byteLength,B.VERTEX);d.queue.writeBuffer(b,0,a);return b}
 const probe=initV(mesh),snow=initV(dust),ub=buffer(864),u={buffer:ub}
 const code=async name=>(await get(name+'.wgsl')).text()
 const fix=(src,id)=>src.replace('var img'+id+'_: texture_2d<f32>','var img'+id+'_: texture_depth_2d').replace(/textureSampleLevel\(img[23]_, sm, ([^,]+), 0f\)/,(_,uv)=>{
 const img='img'+id+'_',dim='vec2i(textureDimensions('+img+'))'
 return 'vec4f(textureLoad('+img+',clamp(vec2i('+uv+'*vec2f('+dim+')),vec2i(0),'+dim+'-1),0))'
 })
 const frag=async n=>({module:n==='print'?mod(fix(await code(n),3)):n==='hull'?mod(fix(await code(n),2)):await shader(n),targets:[{format:fmt}]})
 const flat=async n=>d.createRenderPipelineAsync({layout:'auto',vertex,fragment:await frag(n)})
 const attr=(shaderLocation,offset,format='float32x3')=>({shaderLocation,offset,format})
 const depthStencil={format:'depth24plus',depthWriteEnabled:true,depthCompare:'less'}
 const geo=async shadow=>d.createRenderPipelineAsync({layout:'auto',depthStencil,vertex:{module:await shader(shadow?'shadowVert':'shipVert'),buffers:[{arrayStride:28,attributes:shadow?[attr(0,0)]:[attr(0,0),attr(1,12),attr(2,24,'float32')]}]},fragment:shadow?undefined:await frag('hull')})
 const [sky,paint,ink,post,ship,cast]=await Promise.all(['universe','wash','finish','print'].map(flat).concat([geo(false),geo(true)]))
 const depth=(w,h=w)=>d.createTexture({format:'depth24plus',size:[w,h],usage:T.TEXTURE_BINDING|T.RENDER_ATTACHMENT})
 const settings=graphics||{focus:'high',shadows:mobile?'low':'high',light:'high'}
 let shadowTexture,sh,hull,lightMode,focusMode
 const enamel=d.createSampler({minFilter:"linear",magFilter:"linear",mipmapFilter:"linear",addressModeU:"repeat",addressModeV:"repeat",maxAnisotropy:8})
 const space=bind(sky,[u,repeat,...maps.slice(0,3)]),shadow=bind(cast,[u])
 const [calls,counts,life,av,af,...surfaces]=await Promise.all([
  floats('calls'),floats('counts'),floats('life'),shader('actorVert'),shader('actor'),
  ...['MothSilk','Atlas','grain','Pelagic','clouds','Tourmaline','IrisBlue','Nacre','WhaleFin','Glyphs'].map(image)])
 const actor=await d.createRenderPipelineAsync({layout:'auto',depthStencil,
  vertex:{module:av,buffers:[{arrayStride:24,attributes:[attr(0,0),attr(1,12,'float32x2'),attr(2,20,'float32')]}]},
  fragment:{module:af,targets:[{format:fmt}]}})
 const models=[],words=new Uint32Array(life.buffer)
 for(let k=0;k<words.length;){
  const nv=words[k++],ni=words[k++]
  const vb=initV(life.subarray(k,k+nv));k+=nv
  const ib=buffer(ni*4,B.INDEX);d.queue.writeBuffer(ib,0,words.subarray(k,k+ni));k+=ni
  models.push({vb,ib,ni})
 }
 if(counts.length!==8305||calls.length!==32*counts[8304]||data.length!==216*8304)throw Error('Invalid flight data')
 const capacity=counts.reduce((m,n,i)=>i?Math.max(m,n-counts[i-1]):0,0)
 const params=buffer(capacity*256),staging=new Float32Array(capacity*64)
 const instances=Array.from({length:capacity},(_,j)=>bind(actor,[u,{buffer:params,offset:j*256,size:128},repeat,...surfaces]))
 function encounter(p,i,rig){
  const start=counts[i],n=counts[i+1]-start
  if(!n)return
  p.setPipeline(actor)
  for(let j=0;j<n;j++){
   const o=32*(start+j),m=models[calls[o+13]]
   staging.set(calls.subarray(o,o+32),64*j)
   if(rig){
    const b=j*64
    rig.local(staging,b)
    for(const at of [4,7,10,16])rig.local(staging,b+at,0)
   }
   p.setBindGroup(0,instances[j]);p.setVertexBuffer(0,m.vb);p.setIndexBuffer(m.ib,'uint32');p.drawIndexed(m.ni)
  }
  d.queue.writeBuffer(params,0,staging.subarray(0,64*n))
 }

 const ice=mod(`
 struct V{@builtin(position) pos:vec4f,@location(0) uv:vec2f,@location(1) shape:vec4f,@location(2) col:vec3f}
 @group(0) @binding(0) var<uniform> data:array<vec4f,43>;
 @group(0) @binding(1) var zbuf:texture_depth_2d;
 @vertex fn vs(@builtin(vertex_index) i:u32,@location(0) a:vec4f,@location(1) b:vec4f,@location(2) hot:f32)->V{
 let l=length(a.zw);
 let r=select(vec2f(1,0),a.zw/max(l,.01),l>.01);
 let uv=(vec2f(f32(i%2),f32(i/2))*2.-1.)*vec2f(.5*l+2.9*b.y,2.9*b.y);
 let at=a.xy+r*uv.x+vec2f(-r.y,r.x)*uv.y;
 let c=mix(vec3f(.47,.798,1.),vec3f(1.,.908,.683),smoothstep(.31,.94,b.w));
 return V(vec4f(at/vec2f(640,-360),0,1),uv,vec4f(.5*l,b.y,b.z,b.x),mix(c,vec3f(1,.538,.16),hot*data[5].w));
 }
 @fragment fn fs(i:V)->@location(0) vec4f{
 let surface=.1/max(.00001,1.-textureLoad(zbuf,vec2i(i.pos.xy),0));
 if(surface<i.shape.w){discard;}
 let u=clamp(i.uv.x/(i.shape.x+i.shape.y),-1.,1.);
 let st=vec2f(max(0.,abs(i.uv.x)-i.shape.x),i.uv.y)/(i.shape.y*(.83+.2*u));
 let l=dot(st,st);
 return vec4f(i.col*(.89*exp(-1.4*l)+.18*exp(-.25*l))*i.shape.z*(.81+.26*u-.26*u*u)*select(1.,.22,surface<200.),0);
 }`)
 const add={srcFactor:'one',dstFactor:'one'}
 const flakes=await d.createRenderPipelineAsync({layout:'auto',vertex:{module:ice,buffers:[{arrayStride:36,stepMode:'instance',attributes:[attr(0,0,'float32x4'),attr(1,16,'float32x4'),attr(2,32,'float32')]}]},primitive:{topology:'triangle-strip'},fragment:{module:ice,targets:[{format:fmt,blend:{color:add,alpha:add}}]}})
 const optics=await Promise.all(['wave','focusX','focusY',...(graphics?['focusX.mobile','focusY.mobile']:[])].map(async n=>d.createRenderPipelineAsync({layout:'auto',vertex,fragment:{module:await shader(n),targets:[{format:fmt}]}})))
 const [bridge,landing]=await Promise.all([shader('jump'),image('pulsar')])
 const tick=buffer(16),timing={buffer:tick}
 const jump=await d.createRenderPipelineAsync({layout:'auto',vertex,fragment:{module:bridge,entryPoint:'jump',targets:[{format:fmt}]}})
 const streak=await d.createRenderPipelineAsync({layout:'auto',vertex:{module:bridge,entryPoint:'streak'},primitive:{topology:'triangle-strip'},fragment:{module:bridge,entryPoint:'trail',targets:[{format:fmt,blend:{color:add,alpha:add}}]}})
 const rays=bind(streak,[timing])
 let transfer,art,lens,bend,fx,fy
 let plate,half,board,z,dep,wash,finish,print,flake
 function frame(e,v,i,w,h,rig){
 const shadowSize=settings.shadows==='low'?1536:3072
 if(shadowTexture?.width!==shadowSize){
  shadowTexture?.destroy();shadowTexture=depth(shadowSize);sh=shadowTexture.createView()
  hull=bind(ship,[u,enamel,maps[3],maps[4],sh])
 }
 const axis=settings.focus==='low'?3:1
 if(!z||z.width!==w||settings.light!==lightMode){
  lightMode=settings.light;focusMode=null
  const scale=lightMode==='low'?4:2
  for(const t of [plate?.tex,half?.tex,board?.tex,art?.tex,lens?.tex,z])t?.destroy()
  plate=texture(w,h,fmt,6);half=texture(Math.ceil(w/scale),Math.ceil(h/scale),fmt,1);board=texture(w,h,fmt,1);z=depth(w,h);dep=z.createView()
  const raw=plate.tex.createView()
  art=texture(w,h,fmt,1);lens=texture(w,h,fmt,1)
  transfer=bind(jump,[timing,linear,lens.base,landing])
  bend=bind(optics[0],[u,linear,art.base,raw,dep])

  wash=bind(paint,[null,linear,raw]);finish=bind(ink,[null,linear,raw,half.base]);print=bind(post,[u,linear,raw,board.base,maps[5],dep]);flake=bind(flakes,[u,dep])
 }
 if(focusMode!==axis){
  focusMode=axis
  fx=bind(optics[axis],[u,null,art.base,null,dep]);fy=bind(optics[axis+1],[u,null,lens.base,null,dep])
 }
 const row=data.subarray(i*216,i*216+216),v1=rig?row.slice():row
 if(rig)rig.transform(v1,0,[[8,9,10],[12,13,14],[4,5,6]])
 d.queue.writeBuffer(ub,0,v1)
 function model(pipe,group,view,target){
 const p=e.beginRenderPass({colorAttachments:target?[{view:target,loadOp:'load',storeOp:'store'}]:[],depthStencilAttachment:{view,depthLoadOp:'clear',depthClearValue:1,depthStoreOp:'store'}})
 if(!target||data[i*216+215]){p.setPipeline(pipe);p.setBindGroup(0,group);p.setVertexBuffer(0,probe);p.draw(mesh.length/7)}
 if(target)encounter(p,i,rig)
 p.end()
 }
 model(cast,shadow,sh);draw(e,plate.base,sky,space);model(ship,hull,dep,plate.base);plate.mip(e)
 draw(e,half.base,paint,wash);draw(e,board.base,ink,finish);draw(e,art.base,post,print)
 if(data[i*216+214]>0){draw(e,lens.base,optics[axis],fx);draw(e,art.base,optics[axis+1],fy)}
 if(offset[i+1]>offset[i]){
 const p=e.beginRenderPass({colorAttachments:[{view:art.base,loadOp:'load',storeOp:'store'}]})
 p.setPipeline(flakes);p.setBindGroup(0,flake);p.setVertexBuffer(0,snow);p.draw(4,offset[i+1]-offset[i],0,offset[i]);p.end()
 }
 if(i<8260)draw(e,v,optics[0],bend)
 else{
  d.queue.writeBuffer(tick,0,new Float32Array([(i-8259)/44,0,0,0]))
  draw(e,lens.base,optics[0],bend);draw(e,v,jump,transfer)
  const p=e.beginRenderPass({colorAttachments:[{view:v,loadOp:'load',storeOp:'store'}]})
  p.setPipeline(streak);p.setBindGroup(0,rays);p.draw(4,760);p.end()
 }
 return -1
 }
 frame.movable=i=>i<8259
 frame.ready=()=>true
 return frame
}
