// Dark Matter and Synthesis share the source film's HDR and material passes.
function expandMolecules({data:raw}){
 const rows=[],transfer=[],a=new Uint8Array(raw)
 let at=0
 while(at<a.length){
  const info=new Float32Array(raw,at,69).slice();at+=276
  function read(n,stride){
   const v=new Uint8Array(n*stride)
   for(let b=0;b<stride;b++)for(let j=b;j<v.length;j+=stride)v[j]=a[at++]
   transfer.push(v.buffer);return new Float32Array(v.buffer)
  }
  rows.push([info,read(info[0],40),read(info[1],32)])
 }
 postMessage(rows,transfer)
}
export async function signal({graphics,d,abort,get,buffer,image,texture,bind,mod,linear,repeat,draw}){
 const B=GPUBufferUsage,F='rgba16float',assets={},pipes={},uniforms={},bank=new Map()
 const json=async n=>(await get(n+'.json')).json()
 const data=async n=>new Response((await get(n+'.bin')).body.pipeThrough(new DecompressionStream('gzip'))).arrayBuffer()
 const {programs,bounds}=await json('relic'),synth=!!programs.atoms
 const cmp=d.createSampler({compare:'less-equal'})
 const workerURL=URL.createObjectURL(new Blob(['onmessage=',expandMolecules.toString()],{type:'text/javascript'}))
 abort.addEventListener('abort',()=>URL.revokeObjectURL(workerURL),{once:true})
 function ensure(k){
  if(!synth||k>=67)return
  if(bank.has(k))return bank.get(k).job
  const item={};bank.set(k,item)
  item.job=data('take'+k).then(raw=>new Promise((ok,bad)=>{
   abort.throwIfAborted()
   const worker=new Worker(workerURL)
   const cancel=()=>{worker.terminate();bad(abort.reason)}
   abort.addEventListener('abort',cancel,{once:true})
   const finish=()=>{worker.terminate();abort.removeEventListener('abort',cancel)}
   worker.onmessage=e=>{finish();item.frames=e.data;ok()}
   worker.onerror=e=>{finish();bad(Error(e.message))}
   worker.postMessage(raw,[raw])
  }))
  item.job.catch(()=>{})
  return item.job
 }
 const plus={operation:'add',srcFactor:'one',dstFactor:'one'}
 const over={...plus,dstFactor:'one-minus-src-alpha'}
 const lights=buffer(4096*32,B.STORAGE)
 const add=n=>['dust0','dust1','web','arm','strip','field'].includes(n)
 async function compile(n,o,pass=0){
  const mol=n==='atoms'||n==='dna',depth=mol||['field','hall','strip'].includes(n)
  const entries=[{binding:0,buffer:{}},{binding:1,sampler:{}},{binding:2,sampler:{}},{binding:3,sampler:{}},{binding:20,sampler:{type:'comparison'}},...Object.keys(o.textures).map((_,i)=>({binding:i+4,texture:{}}))]
  if(mol)entries.push({binding:21,buffer:{type:'read-only-storage'}})
  const layout=d.createBindGroupLayout({entries:entries.map(x=>({...x,visibility:3}))})
  const buffers=[]
  for(const [[key,size],loc] of o.attrs.map((a,i)=>[a,i])){
   const j=+(n==='hall'&&loc>0)
   const b=buffers[j]??={arrayStride:0,stepMode:n==='strip'||n==='hall'&&!j?'vertex':'instance',attributes:[]}
   b.attributes.push({shaderLocation:loc,offset:n==='strip'?[0,20,12][loc]:b.arrayStride,format:size===1?'float32':'float32x'+size})
   b.arrayStride+=size*4
  }
  const target={format:n==='post'?'rgba8unorm':F}
  if(add(n))target.blend={color:plus,alpha:plus}
  if(n==='hall'||mol)target.blend={color:pass===2?{...plus,srcFactor:'dst'}:over,alpha:over}
  const desc={label:n,layout:d.createPipelineLayout({bindGroupLayouts:[layout]}),vertex:{module:mod(o.Vertex),buffers},fragment:{module:mod(o.Fragment),targets:[target]}}
  if(depth)desc.depthStencil={format:'depth24plus',depthCompare:'less',depthWriteEnabled:n==='hall'||mol&&pass===0}
  if(n!=='hall'&&(depth||add(n)))desc.primitive={topology:'triangle-strip'}
  try{pipes[n+pass]=await d.createRenderPipelineAsync(desc)}catch(err){
   for(const s of [desc.vertex,desc.fragment])for(const m of (await s.module.getCompilationInfo()).messages)if(m.type==='error')console.error(n,m.lineNum,m.message)
   throw err
  }
 }
 async function upload(n,type=B.VERTEX){
  const a=await data(n),b=buffer(a.byteLength,type)
  for(let at=0;at<a.byteLength;at+=2097152){
   d.queue.writeBuffer(b,at,a,at,Math.min(a.byteLength-at,2097152))
   d.queue.submit([]);await d.queue.onSubmittedWorkDone();abort.throwIfAborted()
  }
  return b
 }
 let score,web,arm,field,hall,mesh,strip
 async function init(){
  if(synth){
   score=await json('last')
   mesh=buffer(20000*40,B.VERTEX);strip=buffer(32*128*32,B.VERTEX)
   field=await upload('field')
   hall=await Promise.all((await json('hall')).map(async([count,num],j)=>[count,num,await upload('uv'+j),await upload('inst'+j),await upload('idx'+j,B.INDEX)]))
  }else{
   score=new Float32Array(await data('score'))
   const pen=d.createTexture({size:[8192,3],format:F,usage:GPUTextureUsage.TEXTURE_BINDING|GPUTextureUsage.COPY_DST})
   d.queue.writeTexture({texture:pen},await data('pen'),{bytesPerRow:8192*8},[8192,3]);assets.pen=pen.createView()
   web=await upload('fibres');arm=await upload('arm')
  }
 }
 const names=['gas','art','milky','stone','cosmos',...(synth?[]:['moon','world','curtains','saturn'])]
 await Promise.all([ensure(0),init(),...names.map(async n=>assets[n]=await image(n)),...Object.entries(programs).flatMap(([n,o])=>(['atoms','dna'].includes(n)?[0,1,2]:[0]).map(j=>compile(n,o,j)))])
 assets.paint=assets.cosmos
 let full,z,width
 function render(e,target,i,w,h,rig){
  if(width!==w){
   full?.tex.destroy();z?.destroy();width=w;full=texture(w,h,F,7);assets.full=full.tex.createView()
   z=d.createTexture({format:'depth24plus',size:[w,h],usage:GPUTextureUsage.RENDER_ATTACHMENT})
  }
  const t=i/24,j=bounds.findIndex(x=>x>i)-1,a=synth?score:score.subarray(i*16,i*16+16)
  const params={clock:synth&&j===0?406.875+t:t,shot:synth?18:j,T:400,phase:synth?1:(i-bounds[j])/(bounds[j+1]-bounds[j]),drums:a.slice(0,4),s0:a.slice(4,8),s1:a.slice(8,12),s2:a.slice(12),pixels:w/3840,age:t-377}
  function group(n,pass=0,extra={}){
   const o=programs[n],key=n+pass,b=uniforms[key]??=buffer(o.slot*16)
   const v=new Float32Array(o.slot*4),ints=new Int32Array(v.buffer)
   v.set([3840/w,2160/h,1,1])
   for(const [k,val] of Object.entries({...params,...extra})){
    if(!o.fields[k])continue
    const [at,type]=o.fields[k]
    if(type==='int')ints[at]=val
    else if(typeof val==='number')v[at]=val
    else v.set(val,at)
   }
   d.queue.writeBuffer(b,0,v)
   const res=[{buffer:b},linear,repeat,linear,...Object.keys(o.textures).map(k=>assets[k]||assets.gas)]
   res[20]=cmp
   if(n==='atoms'||n==='dna')res[21]={buffer:lights}
   return bind(pipes[key],res)
  }
  function plane(n){draw(e,full.base,pipes[n+0],group(n))}
  const colors=[{view:full.base,loadOp:'load',storeOp:'store'}]
  if(!synth){
   plane(j===0?'opening':j===1?'continuation':j<=5||j>=12&&j<=15?'near':'deep')
   function points(n,b,count){
    const p=e.beginRenderPass({colorAttachments:colors});p.setPipeline(pipes[n+0]);p.setBindGroup(0,group(n))
    if(b)p.setVertexBuffer(0,b)
    p.draw(4,count);p.end()
   }
   if(j<2)points('dust'+j,null,108000)
   if(j>=16)points('web',web,web.size/20)
   if(j===18&&t>380&&t<398)points('arm',arm,arm.size/24)
  }else{
   const k=Math.floor(i/96)
   for(const key of bank.keys())if(key<k-1||key>k+1)bank.delete(key)
   ensure(k+1)
   const [r,rawAtoms,rawRibbons]=bank.get(k).frames[i%96],scale=r[3]
   const atoms=rig?rawAtoms.slice():rawAtoms,ribbons=rig?rawRibbons.slice():rawRibbons
   const shift=r.slice(11,14)
   if(rig){
    const dist=.65/Math.max(scale,.000001),eye=1/(.42*scale)
    const cy=Math.cos(r[4]),sy=Math.sin(r[4]),cr=Math.cos(r[5]),sr=Math.sin(r[5])
    // The particle passes take input in camera space. Apply the view before upload.
    function project(a,k){
     const x=a[k]-r[2],y=a[k+1],z=a[k+2],u=cy*x-sy*z
     a[k]=cr*u-sr*y;a[k+1]=sr*u+cr*y;a[k+2]=sy*x+cy*z-eye
     rig.local(a,k,dist)
     a[k+2]+=eye
    }
    for(let b=0;b<atoms.length;b+=10){project(atoms,b);project(atoms,b+3)}
    for(let b=0;b<ribbons.length;b+=8)project(ribbons,b)
    for(let j=0;j<3;j++)shift[j]-=dist*rig.p[j]*(j===2?-1:1)
   }
   const pow=new Float32Array(40)
   for(let l=0;l<10;l++)pow[l*4]=r[59+l]
   Object.assign(params,{act:r[6],music7:r.subarray(7,11),zoom5:scale,pan5:shift.subarray(0,2),impact:r.subarray(19,59),pow7:pow})
   plane(['start','furnace','carbon','tide','vault'][j])
   const p=e.beginRenderPass({colorAttachments:colors,depthStencilAttachment:{view:z.createView(),depthClearValue:1,depthLoadOp:'clear',depthStoreOp:'discard'}})
   function use(n,extra,pass=0){p.setPipeline(pipes[n+pass]);p.setBindGroup(0,group(n,pass,extra))}
   if(atoms.length){
    d.queue.writeBuffer(mesh,0,atoms);p.setVertexBuffer(0,mesh)
    const src=new Float32Array(512*8)
    let count=0
    for(let l=0;l<atoms.length&&count<512;l+=10)if(atoms[l]===atoms[l+3]&&atoms[l+1]===atoms[l+4]&&atoms[l+2]===atoms[l+5]){
     const c=atoms[l+7],power=.94+.16*atoms[l+8],ix=count++*8
     src.set(atoms.subarray(l,l+3),ix);src.set([atoms[l+6],power,power*(.2+c*.56),power*(.04+c*.18),c],ix+3)
    }
    d.queue.writeBuffer(lights,0,src)
    for(const pass of [2,0,1]){
     use(j<4?'atoms':'dna',{pan:rig?0:r[2],scale,yaw:rig?0:r[4],roll:rig?0:r[5],seconds:t,emission7:1,lightCount:count,lightPass:pass,visible7:r[14]},pass)
     p.draw(4,r[0])
    }
   }
   if(r[15]){
    use('field',{zoom:scale,t,pan:shift,cycle:r[16],beat:r[17],visible7:r[14]+r[18]/(.86-.65*(Math.max(0,Math.min(1,(t-250.7)/3.3))**2)*(3-2*Math.max(0,Math.min(1,(t-250.7)/3.3))))})
    p.setVertexBuffer(0,field);p.draw(50,r[15])
   }
   if(ribbons.length){
    use('strip',{zoom:scale,beat:r[17],opacity:r[18]})
    d.queue.writeBuffer(strip,0,ribbons);p.setVertexBuffer(0,strip)
    for(let b=0;b<r[1];b+=128)p.draw(Math.min(128,r[1]-b),1,b)
   }
   if(t>=239){
    use('hall',{mag:scale,offset:shift,beat:r[8]})
    for(const [count,num,v,inst,idx] of hall){p.setVertexBuffer(0,v);p.setVertexBuffer(1,inst);p.setIndexBuffer(idx,'uint32');p.drawIndexed(count,num)}
   }
   p.end()
  }
  full.mip(e);draw(e,target,pipes.post0,group('post',0,{shot:1}))
  return -1
 }
 render.movable=()=>synth
 render.ready=i=>!synth||!!bank.get(Math.floor(i/96))?.frames
 render.prepare=i=>ensure(Math.floor(i/96))
 return render
}
