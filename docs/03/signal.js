// Voyager. Original timeline at 24 fps. Textures are resident for the current
// encounter and the following one. Sky and ship share the same linear HDR pass.
export async function signal({graphics,d,abort,get,buffer,texture,bind,mod,linear,repeat}){
 const F='rgba16float',D='depth24plus',T=GPUTextureUsage
 const unzip=async key=>new Response((await get(key+'.bin')).body.pipeThrough(new DecompressionStream('gzip')))
 const binary=async n=>(await unzip(n)).arrayBuffer()
 const [{programs,bounds},{layouts,frames,bodies},raw,hull,rocks]=await Promise.all([
  get('voyager.json').then(r=>r.json()),unzip('frames').then(r=>r.json()),binary('score'),binary('hull'),binary('rocks')])
 const score=new Float32Array(raw),vs={}
 for(let [key,bytes,stride] of [['ship',hull,9],['debris',rocks,11]]){
  const b=buffer(bytes.byteLength,GPUBufferUsage.VERTEX)
  d.queue.writeBuffer(b,0,bytes);vs[key]={b,count:bytes.byteLength/(4*stride)}
 }
 vs.cast=vs.ship
 const compare=d.createSampler({compare:'less-equal',minFilter:'linear',magFilter:'linear'})
 const globe=d.createSampler({minFilter:'linear',magFilter:'linear',mipmapFilter:'linear',addressModeU:'repeat'})
 const pipelines={}
 async function compile(name,o,low=false){
  let stride=0
  const attributes=o.attrs.map(([key,n],shaderLocation)=>{
   let offset=stride*4;stride+=n
   return {shaderLocation,offset,format:'float32'+(n===1?'':'x'+n)}
  })
  const entries=[{binding:0,buffer:{}},...[1,2,3].map(binding=>({binding,sampler:{}})),{binding:20,sampler:{type:'comparison'}},
   ...Object.values(o.textures).map((type,i)=>({binding:4+i,texture:{sampleType:type==='depth'?'depth':'float'}}))]
  const layout=d.createBindGroupLayout({entries:entries.map(x=>({...x,visibility:3}))})
  const spec={label:name,layout:d.createPipelineLayout({bindGroupLayouts:[layout]}),vertex:{module:mod(o.Vertex),buffers:stride?[{arrayStride:name==='cast'?36:stride*4,attributes}]:[]}}
  if(stride)spec.depthStencil={format:D,depthWriteEnabled:true,depthCompare:'less'}
  if(!o.shadow){
   let code=o.Fragment
   if(low)code=code.replace('-10i;','-5i;').replace('<= 10i','<= 5i')
   spec.fragment={module:mod(code),targets:[{format:['develop','lens'].includes(name)?'rgba8unorm':F}]}
  }
  try{pipelines[name+(low?'Low':'')]=await d.createRenderPipelineAsync(spec)}
  catch(err){
   for(let stage of [spec.vertex,spec.fragment])if(stage)for(let msg of (await stage.module.getCompilationInfo()).messages)if(msg.type==='error')console.error(name,msg.lineNum,msg.message)
   throw Error(name+' '+err.message)
  }
 }
 const pool=new Map()
 async function upload(n,it){
  const ext=['label','ringMap'].includes(n)?'.png':'.jpg'
  const blob=await (await get(n+ext)).blob()
  const bmp=await createImageBitmap(blob,{colorSpaceConversion:'none',premultiplyAlpha:'none'})
  try{
   if(pool.get(n)!==it||abort.aborted)return
   const levels=1+Math.floor(Math.log2(Math.max(bmp.width,bmp.height)))
   const t=texture(bmp.width,bmp.height,'rgba8unorm',levels)
   d.queue.copyExternalImageToTexture({source:bmp},{texture:t.tex},[bmp.width,bmp.height])
   const e=d.createCommandEncoder();t.mip(e);d.queue.submit([e.finish()])
   it.tex=t.tex;it.view=t.tex.createView()
  }finally{bmp.close()}
 }
 // Limit simultaneous bitmap decoding on phones.
 let decoding=0
 const waiting=[]
 async function schedule(n,it){
  if(decoding>=2)await new Promise(r=>waiting.push(r))
  decoding++
  try{if(!abort.aborted&&pool.get(n)===it)await upload(n,it)}
  finally{decoding--;waiting.shift()?.()}
 }
 const fixed='skyTex cloud rock weather tiles receiver label emblem p0 p1 p2 p3 weatherInk'.split(' ')
 const sets=bounds.slice(0,-1).map((i,k)=>{
  const [a,b]=bodies[i],s=new Set(fixed)
  for(const id of [a,b])if(id>=0)s.add('planet'+id)
  if(k===0)s.add('last')
  if(k<=3){s.add('nightMap');s.add('earthCloud')}
  if(k===6)s.add('planet2')
  if(k>=4&&k<=6)s.add('valles')
  if(k>=7&&k<=12){s.add('jove');s.add('dustMap')}
  if(k>=13&&k<=21)s.add('ringMap')
  return [...s]
 })
 const shot=i=>bounds.findIndex(b=>b>i)-1
 let last=-1
 function load(k){
  return Promise.all(sets[k].map(n=>{
   if(!pool.has(n)){const it={};pool.set(n,it);it.promise=schedule(n,it)}
   return pool.get(n).promise
  }))
 }
 function warm(k){
  if(last===k)return
  last=k
  const keep=new Set([...sets[k],...(sets[k+1]||[])])
  for(let [n,it] of pool)if(!keep.has(n)){it.tex?.destroy();pool.delete(n)}
  if(sets[k+1])load(k+1).catch(()=>{})
 }
 await Promise.all([load(0),...Object.entries(programs).map(([n,o])=>compile(n,o)),compile('horizontal',programs.lens),compile('horizontal',programs.lens,true),compile('lens',programs.lens,true)])
 const buffers=Array.from({length:8},()=>buffer(2048))
 const depth=(w,h)=>d.createTexture({size:[w,h],format:D,usage:T.RENDER_ATTACHMENT|T.TEXTURE_BINDING})
 let layer,z,sharp,tmp,shadow
 function resize(w,h){
  if(layer?.tex.width!==w){
   for(const t of [layer?.tex,sharp?.tex,tmp?.tex,z])t?.destroy()
   layer=texture(w,h,F,6);sharp=texture(w,h,'rgba8unorm',1);tmp=texture(w,h,F,1);z=depth(w,h)
  }
  const size=graphics.shadows==='high'?2048:1024
  if(shadow?.width!==size){shadow?.destroy();shadow=depth(size,size)}
 }
 function frame(e,target,i,w,h,rig){
  const k=shot(i);warm(k);resize(w,h)
  const [a,b]=bodies[i],cmd=frames[i],lens=layouts[cmd.at(-1)[0]][0]==='lens'
  const maps=Object.fromEntries([...pool].map(([n,v])=>[n,v.view]))
  maps.atlasA=maps['planet'+a];maps.atlasB=maps['planet'+b]
  if(k===6)maps.jove=maps.planet2
  maps.atlas=maps.cloud
  maps.frame=layer.tex.createView();maps.sharpImage=sharp.base;maps.sceneZ=z.createView();maps.shadow=shadow.createView()
  let depthUsed=false
  for(let j=0;j<cmd.length;j++){
   const [l,at]=cmd[j],[name,keys]=layouts[l],o=programs[name]
   const first=name==='lens'&&j!==cmd.length-1
   const pipeline=pipelines[(first?'horizontal':name)+(name==='lens'&&graphics.focus==='low'?'Low':'')]
   const f=new Float32Array(4*o.slot),ints=new Int32Array(f.buffer)
   f.set([3840/w,2160/h,graphics.light==='low'?4:8,0])
   let p=at
   for(const [field,count] of keys){
    if(o.fields[field]){
     const [off,type]=o.fields[field]
     if(type==='int'||type==='bool')ints[off]=score[p]
     else if(type==='mat3')for(let r=0;r<3;r++)f.set(score.subarray(p+r*3,p+r*3+3),off+r*4)
     else f.set(score.subarray(p,p+count),off)
    }
    p+=count
   }
   if(rig&&o.fields.camera&&o.fields.E)rig.matrix(f,o.fields.E[0],o.fields.camera[0],-1)
   d.queue.writeBuffer(buffers[j],0,f)
   maps.horizontal=first?sharp.base:tmp.base
   const res=[{buffer:buffers[j]},linear,repeat,globe,...Object.keys(o.textures).map(n=>maps[n]||maps.rock)]
   res[20]=compare
   if(name==='develop')layer.mip(e)
   let dest=name==='develop'?(lens?sharp.base:target):name==='lens'?(first?tmp.base:target):layer.base
   const geo=vs[name],depthStencilAttachment=geo?{view:o.shadow?maps.shadow:maps.sceneZ,depthClearValue:1,depthLoadOp:o.shadow||!depthUsed?'clear':'load',depthStoreOp:'store'}:undefined
   if(geo&&!o.shadow)depthUsed=true
   const pass=e.beginRenderPass({label:name,colorAttachments:o.shadow?[]:[{view:dest,loadOp:geo?'load':'clear',storeOp:'store'}],depthStencilAttachment})
   pass.setPipeline(pipeline);pass.setBindGroup(0,bind(pipeline,res))
   if(geo)pass.setVertexBuffer(0,geo.b)
   pass.draw(geo?.count??3);pass.end()
  }
  return -1
 }
 frame.movable=i=>frames[i].some(([l])=>layouts[l][0]==='ship')
 frame.ready=i=>sets[shot(i)].every(n=>pool.get(n)?.view)
 frame.prepare=i=>{const k=shot(i);warm(k);return load(k)}
 return frame
}
