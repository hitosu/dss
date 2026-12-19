// Relic Radio Waves: the original camera, light and instrument timeline.
export async function signal({graphics,d,abort,get,buffer,texture,bind,mod,linear,repeat,draw}){
 const B=GPUBufferUsage,D='depth24plus',F='rgba16float',assets={},pipes={}
 const json=async n=>(await get(n+'.json')).json()
 const data=async n=>new Response((await get(n+'.bin')).body.pipeThrough(new DecompressionStream('gzip'))).arrayBuffer()
 const [meta,{programs,bounds}]=await Promise.all([json('lake'),json('relic')])
 const cmp=d.createSampler({compare:'less-equal',minFilter:'linear',magFilter:'linear'})
 let mesh,landing,timeline
 const offsets={},space=new Set(meta.space)
 let stride=0
 for(const [name,count] of Object.entries(meta.fields)){offsets[name]=stride;stride+=count}
 async function compile([name,o]){
  const geo=o.attrs.length>0,entries=[{binding:0,buffer:{}},{binding:1,sampler:{}},{binding:2,sampler:{}},{binding:3,sampler:{}},{binding:20,sampler:{type:'comparison'}},
   ...Object.values(o.textures).map((x,i)=>({binding:4+i,texture:{sampleType:x==='depth'?'depth':'float'}}))]
  const layout=d.createBindGroupLayout({entries:[...entries.map(x=>({...x,visibility:3})),...(geo?[{binding:21,visibility:1,buffer:{type:'read-only-storage'}}]:[])]})
  const desc={label:name,layout:d.createPipelineLayout({bindGroupLayouts:[layout]}),vertex:{module:mod(o.Vertex)}}
  if(geo){
   desc.vertex.buffers=[{arrayStride:32,attributes:o.attrs.map(([key,n],i)=>({shaderLocation:i,offset:[0,12,24,28][i],format:n===1?'float32':'float32x3'}))}]
   desc.depthStencil={format:D,depthWriteEnabled:true,depthCompare:'less'}
  }
  if(!o.shadow)desc.fragment={module:mod(o.Fragment),targets:[{format:name==='post'?'rgba8unorm':F}]}
  try{pipes[name]=await d.createRenderPipelineAsync(desc)}
  catch(err){
   for(const s of [desc.vertex,desc.fragment])if(s)for(const msg of (await s.module.getCompilationInfo()).messages)if(msg.type==='error')console.error(name,msg.lineNum,msg.message)
   throw err
  }
 }
 async function upload(n,usage){
  const a=await data(n),b=buffer(a.byteLength,usage),batch=2097152
  for(let i=0;i<a.byteLength;i+=batch){
   abort.throwIfAborted()
   d.queue.writeBuffer(b,i,a,i,Math.min(batch,a.byteLength-i))
   d.queue.submit([]);await d.queue.onSubmittedWorkDone()
  }
  return b
 }
 const files=Object.entries(meta.images)
 async function images(){
  while(files.length){
   const [key,file]=files.shift(),blob=await (await get(file)).blob()
   const b=await createImageBitmap(blob,{colorSpaceConversion:'none',premultiplyAlpha:'none'})
   const t=texture(b.width,b.height,'rgba8unorm',1+Math.floor(Math.log2(Math.max(b.width,b.height))))
   d.queue.copyExternalImageToTexture({source:b},{texture:t.tex},[b.width,b.height]);b.close()
   const e=d.createCommandEncoder();t.mip(e);d.queue.submit([e.finish()]);assets[key]=t.tex.createView()
   await d.queue.onSubmittedWorkDone()
  }
 }
 const pipelines=Promise.all(Object.entries(programs).map(compile))
 await Promise.all([pipelines,images(),images(),
  ...(!meta.passes?[upload('mesh',B.VERTEX).then(b=>mesh=b),upload('landing',B.STORAGE).then(b=>landing=b)]:[]),
  data('timeline').then(a=>timeline=new Float32Array(a)),
  ...Object.entries(meta.maps).map(async ([n,[w,h,c]])=>{
   const a=await data(n)
   const tex=d.createTexture({size:[w,h],format:c===1?'r16float':'rg16float',usage:GPUTextureUsage.COPY_DST|GPUTextureUsage.TEXTURE_BINDING})
   d.queue.writeTexture({texture:tex},a,{bytesPerRow:w*c*2},[w,h]);assets[n]=tex.createView()
  })])
 const uniforms={},targets=[]
 let stamp,depth,full,matter
 function resize(w,h){
  const z=graphics.shadows==='low'?1024:2048
  if(stamp===w+':'+z)return
  stamp=w+':'+z;targets.splice(0).forEach(t=>t.destroy())
  function dep(x,y){
   const t=d.createTexture({size:[x,y],format:D,usage:GPUTextureUsage.RENDER_ATTACHMENT|GPUTextureUsage.TEXTURE_BINDING})
   targets.push(t);return t.createView()
  }
  depth=dep(w,h);assets.shadow=dep(z,z)
  full=texture(w,h,F,7);matter=texture(w,h,F,1);targets.push(full.tex,matter.tex)
  assets.full=full.tex.createView();assets.matter=matter.base
 }
 function render(e,target,i,w,h,rig){
  resize(w,h)
  const base=i*stride,isSpace=meta.passes||space.has(timeline[base+offsets.shot])
  function group(name,mirror=0){
   const o=programs[name],key=name+mirror
   const u=uniforms[key]??=buffer(o.slot*16)
   const v=new Float32Array(o.slot*4),ints=new Int32Array(v.buffer)
   v.set([3840/w,2160/h,+(graphics.focus==='high'),+(graphics.light==='high')])
   for(const [k,[at,type]] of Object.entries(o.fields)){
    const j=base+offsets[k]
    if(type==='mat3'){for(let a=0;a<3;a++)for(let b=0;b<3;b++)v[at+a*4+b]=timeline[j+b*3+a]}
    else if(type==='int'||type==='bool')ints[at]=k==='leafStart'?meta.leaf:k==='depthOnly'?+(name==='cast'):k==='mirror'?mirror:timeline[j]
    else v.set(timeline.subarray(j,j+meta.fields[k]),at)
   }
   if(rig&&o.fields.eye&&o.fields.view)rig.matrix(v,o.fields.eye[0],o.fields.view[0])
   d.queue.writeBuffer(u,0,v)
   const items=[{buffer:u},linear,repeat,linear,...Object.keys(o.textures).map(n=>n==='old'&&meta.passes?assets.gas:assets[n])]
   items[20]=cmp
   if(o.attrs.length)items[21]={buffer:landing}
   return bind(pipes[name],items)
  }
  function geometry(name,view){
   const r=e.beginRenderPass({colorAttachments:name==='cast'?[]:[{view:matter.base,loadOp:'clear',storeOp:'store'}],depthStencilAttachment:{view,depthClearValue:1,depthLoadOp:'clear',depthStoreOp:'store'}})
   r.setPipeline(pipes[name]);r.setVertexBuffer(0,mesh)
   r.setBindGroup(0,group(name));r.draw(meta.count)
   if(name==='tower'&&timeline[base+offsets.mirrorPass]){r.setBindGroup(0,group(name,1));r.draw(meta.count)}
   r.end()
  }
  if(isSpace)e.beginRenderPass({colorAttachments:[{view:matter.base,loadOp:'clear',storeOp:'store'}]}).end()
  else{geometry('cast',assets.shadow);geometry('tower',depth)}
  const n=meta.passes?meta.passes[bounds.findIndex(x=>x>i)-1]:isSpace?'space':'lake'
  draw(e,full.base,pipes[n],group(n));full.mip(e);draw(e,target,pipes.post,group('post'))
  return -1
 }
 render.movable=i=>!meta.passes&&!space.has(timeline[i*stride+offsets.shot])
 render.ready=()=>true;render.prepare=async()=>{}
 return render
}
