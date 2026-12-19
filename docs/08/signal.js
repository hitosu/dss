async function unpack(r){
 const raw=await r.arrayBuffer()
 const bin=new Uint8Array(raw)[0]===31?await new Response(new Blob([raw]).stream().pipeThrough(new DecompressionStream('gzip'))).arrayBuffer():raw
 return bin
}
async function decode(r,start){
 const bytes=new Uint8Array(await unpack(r)),N=bytes.length/4
 let at=0,rocks,prev=[]
 const tmp=new Uint32Array(1),flt=new Float32Array(tmp.buffer)
 function get(i){return bytes[i]|bytes[i+N]<<8|bytes[i+2*N]<<16|bytes[i+3*N]<<24}
 function count(){tmp[0]=get(at++);return flt[0]}
 function take(n,cols=1,id=-1){
  const data=new Uint32Array(n*cols)
  for(let j=0;j<cols;j++)for(let k=j;k<data.length;k+=cols)data[k]=get(at++)
  if(id>=0){
   const old=prev[id]
   if(old?.length===data.length)for(let k=0;k<data.length;k++)data[k]^=old[k]
   prev[id]=data
  }
  return new Float32Array(data.buffer)
 }
 const result=Array.from({length:start===707?37:start===2585?38:Math.min(96,5280-start)},()=>{
  const u=take(208),rays=take(u[50],12),links=u[7]>=5&&u[7]<=7,cols=links?12:8
  const fx=take(count()/cols,cols,6),lamps=take(count(),8,7)
  const nr=count()
  if(nr>=0)rocks=take(nr,17)
  const groups=[0,1,2].map(k=>{const n=count();return [take(n,17,k),take(n,4,k+3)]})
  if(links)for(let j=0;j<Math.min(groups[2][0].length/17,4);j++){
   const row=groups[2][0].subarray(j*17)
   u.set([row[0],row[1],row[2],row[10]],68+j*4)
  }
  return {u,rays,fx,lamps,rocks,groups}
 })
 if(at!==N)throw Error('Bad animation block '+start)
 return result
}
export async function signal({mobile,abort,d,vertex,shader,image,bind,buffer,mod,fmt,linear,repeat,get,draw,texture}){
 const B=GPUBufferUsage,T=GPUTextureUsage
 const put=(buf,v)=>d.queue.writeBuffer(buf,0,v)
 const init=(arr,usage)=>{let b=buffer(arr.byteLength,usage);put(b,arr);return b}
 const [inputs,tex,scenes]=await Promise.all([
  Promise.all(['geometryVert','shadowVert','mesh','sky','songVert','song','lights'].map(shader)),
  Promise.all(Array.from({length:17},(_,j)=>image(j===4?'moon':j===5?'nebula':'mat'+j))),
  Promise.resolve(null)])
 const [geo,shadow,body,bg,songV,songF,lights]=inputs
 const attr=(size,shaderLocation,offset=0)=>({format:'float32'+(size>1?'x'+size:''),shaderLocation,offset})
 const grid={arrayStride:8,attributes:[attr(2,0)]}
 const inst={arrayStride:68,stepMode:'instance',attributes:[1,2,3,4].map(i=>attr(4,i,16*(i-1)))}
 const depthStencil={format:'depth24plus',depthWriteEnabled:true,depthCompare:'less-equal'}
 const stage=(v,f,target,extra={})=>d.createRenderPipelineAsync({layout:'auto',vertex:v,fragment:{module:f,targets:[target]},depthStencil,...extra})
 const plus={operation:'add',srcFactor:'one',dstFactor:'one'}
 const [floor,mesh,silhouette,beams,compute]=await Promise.all([
  stage(vertex,bg,{format:fmt}),
  stage({module:geo,buffers:[grid,{...inst,attributes:[...inst.attributes,attr(1,5,64)]}]},body,{format:fmt}),
  stage({module:shadow,buffers:[grid,inst]},mod('@fragment fn main(@builtin(position) p:vec4f)->@location(0) f32{return p.z;}'),{format:'r16float'}),
  stage({module:songV,buffers:[grid,{...inst,arrayStride:48,attributes:inst.attributes.slice(0,3)}]},songF,{format:fmt,blend:{color:plus,alpha:plus}},{primitive:{topology:'triangle-strip'},depthStencil:{...depthStencil,depthWriteEnabled:false}}),
  d.createComputePipelineAsync({layout:'auto',compute:{module:lights}})])
 const u=buffer(832),r=buffer(128*48,B.STORAGE|B.VERTEX),lamps=buffer(4096*32,B.STORAGE)
 const ub={buffer:u}
 const gridSize=mobile?[48,12,40]:[72,16,56]
 const volume=()=>d.createTexture({size:gridSize,dimension:'3d',format:fmt,usage:T.STORAGE_BINDING|T.TEXTURE_BINDING}).createView()
 const energy=volume(),dir=volume()
 const target=(format,w,h)=>d.createTexture({size:[w,h],format,usage:T.RENDER_ATTACHMENT|T.TEXTURE_BINDING})
 const side=mobile?768:1536
 const sm=target('r16float',side,side).createView(),sd=target('depth24plus',side,side).createView()
 const cs=bind(compute,[ub,energy,dir,{buffer:r}]),sh=bind(silhouette,[ub]),sg=bind(beams,[ub])
 const strip=init(Float32Array.from({length:512},(_,i)=>i%2?((i>>1)&1?1:-1):(i>>2)/127),B.VERTEX)
 const common=[ub,repeat,linear,sm,energy,dir]
 const select=ids=>tex.map((x,i)=>ids.includes(i)?x:null)
 const mw=mobile?480:960,mh=mw*9/16
 const reflected=target(fmt,mw,mh).createView(),reflectedZ=target('depth24plus',mw,mh).createView()
 const skyMaps=select([0,1,2,3,4,5,6,7,8,13,14,15])
 const sky=bind(floor,[...common,null,...skyMaps])
 skyMaps[15]=reflected
 const shore=bind(floor,[...common,null,...skyMaps])
 function group(nx,ny){
  const vertices=[],indices=[]
  for(let y=0;y<=ny;y++)for(let x=0;x<=nx;x++){
   vertices.push(x/nx,y/ny)
   const k=y*(nx+1)+x
   if(x<nx&&y<ny)indices.push(k,k+1,k+nx+1,k+1,k+nx+2,k+nx+1)
  }
  const near=buffer(8192*16,B.STORAGE)
  const sources=[...common,{buffer:lamps},...select([0,1,2,6,8,9,10,11,12,13,14,15,16]),{buffer:near}]
  const g=bind(mesh,sources);let mirror
  const vb=init(new Float32Array(vertices),B.VERTEX),ib=init(new Uint16Array(indices),B.INDEX),objects=buffer(8192*68,B.VERTEX)
  return {inside(v){const q=sources.slice();q[7]=v;mirror=bind(mesh,q)},draw(pass,shadow){
   pass.setVertexBuffer(0,vb);pass.setVertexBuffer(1,objects);pass.setIndexBuffer(ib,'uint16')
   pass.setBindGroup(0,shadow?sh:usingEye?mirror:g);if(this.count)pass.drawIndexed(indices.length,this.count)
  },set(v,ids){put(objects,v);this.count=v.length/17;if(ids)put(near,ids)}}
 }
 const rock=group(6,4),levels=mobile?[group(8,6),group(20,14),group(60,28)]:[group(10,8),group(26,18),group(84,36)]
 const groups=[rock,...levels]
 let depth,staticData
 function begin(enc,view,z,white){
  return enc.beginRenderPass({colorAttachments:[{view,clearValue:[white,white,white,1],loadOp:'clear',storeOp:'store'}],depthStencilAttachment:{view:z,depthClearValue:1,depthLoadOp:'clear',depthStoreOp:'discard'}})
 }
 let camera
 function pose(a){
  if(!camera)return a
  const v=a.u.slice()
  camera.matrix(v,4,8,1,v[7]<2?.8:v[7]<8?.67:v[7]>=15?5:2)
  return {...a,u:v}
 }
 const world=(enc,view,i,w,h,other=null)=>{
  const a=pose(other||sample(i));put(u,a.u);put(r,a.rays);put(lamps,a.lamps)
  if(staticData!==a.rocks){rock.set(a.rocks);staticData=a.rocks}
  levels.forEach((v,k)=>v.set(...a.groups[k]))
  if(depth?.width!==w){depth?.destroy();depth=target('depth24plus',w,h)}
  if(a.rays.length){let cp=enc.beginComputePass();cp.setPipeline(compute);cp.setBindGroup(0,cs);cp.dispatchWorkgroups(gridSize[0]/8,gridSize[1]/4,gridSize[2]/4);cp.end()}
  const reflect=a.u[7]===2||a.u[7]===10
  const shadows=reflect?d.createCommandEncoder():enc
  let pass=begin(shadows,sm,sd,1);pass.setPipeline(silhouette)
  if(a.u[7]>=2&&a.u[7]<15)for(const m of groups)m.draw(pass,true)
  pass.end()
  if(reflect){
   d.queue.submit([shadows.finish()])
   const m=a.u.slice()
   if(m[7]===2){
    m[5]*=-1
    for(let j=12;j<15;j++)m[j]*=-1
   }else{
    const y=1.98/Math.hypot(1.98,6.8),z=6.8/Math.hypot(1.98,6.8)
    m[1]=1.36;m.set([0,.69,-1.4],4)
    m.set([-1,0,0],8);m.set([0,z,y],12);m.set([0,-y,z],16)
   }
   put(u,m)
   const mirror=d.createCommandEncoder()
   const pass2=mirror.beginRenderPass({colorAttachments:[{view:reflected,loadOp:'clear',storeOp:'store'}],depthStencilAttachment:{view:reflectedZ,depthClearValue:1,depthLoadOp:'clear',depthStoreOp:'discard'}})
   pass2.setPipeline(mesh)
   for(const group of groups)group.draw(pass2,false)
   pass2.end();d.queue.submit([mirror.finish()]);put(u,a.u)
  }
  pass=begin(enc,view,depth.createView(),0)
  pass.setPipeline(floor);pass.setBindGroup(0,a.u[7]===2?shore:sky);pass.draw(3)
  pass.setPipeline(mesh);for(const m of groups)m.draw(pass,false)
  if(a.u[7]===0 && a.fx.length){
   put(extra,a.fx);pass.setPipeline(contact);pass.setBindGroup(0,contactGroup)
   pass.setVertexBuffer(0,extra);pass.draw(4,a.fx.length/8)
  }else if(a.fx.length){
   const isLink=a.u[7]>=5&&a.u[7]<=7
   put(extra,a.fx);pass.setPipeline(isLink?link:dust);pass.setBindGroup(0,isLink?links:puffs);pass.setVertexBuffer(0,extra)
   if(isLink){pass.setVertexBuffer(1,threads);pass.draw(68,a.fx.length/12)}
   else if(a.u[7]>0)pass.draw(4,a.fx.length/8)
  }
  if(a.u[7]<=1){
   pass.setPipeline(marine);pass.setBindGroup(0,marineGroup)
   pass.setVertexBuffer(0,field);pass.draw(4,fieldData.length/4)
  }
  pass.setPipeline(beams);pass.setBindGroup(0,sg);pass.setVertexBuffer(0,strip);pass.setVertexBuffer(1,r)
  if(a.rays.length)pass.draw(256,a.rays.length/12);pass.end()
  return a.u[7]===10?1.88:a.u[51]
 }
 const chunks=new Map()
 // Move binary expansion and instance preparation off the animation thread.
 const workerCode=unpack.toString()+';'+decode.toString()+';('+function(){
  onmessage=async({data:{k,raw}})=>{
   try{
    const data=await decode(new Response(raw),k),buffers=new Set()
    for(const a of data)for(const b of [a.u,a.rays,a.fx,a.lamps,a.rocks,...a.groups.flat()])buffers.add(b.buffer)
    postMessage({k,data},[...buffers])
   }catch(err){postMessage({k,error:err.message})}
  }
 }.toString()+')()'
 const url=URL.createObjectURL(new Blob([workerCode],{type:'text/javascript'}))
 const worker=new Worker(url)
 URL.revokeObjectURL(url)
 const pending=new Map()
 abort.addEventListener('abort',()=>{worker.terminate();for(const job of pending.values())job.reject(abort.reason);pending.clear()},{once:true})
 worker.onerror=e=>{for(const job of pending.values())job.reject(Error(e.message||'Animation unpack failed'));pending.clear()}
 worker.onmessage=({data:{k,data,error}})=>{
  const job=pending.get(k);pending.delete(k)
  if(error)job.reject(Error(error));else job.resolve(data)
 }
 function expand(k,r){
  return r.arrayBuffer().then(raw=>new Promise((resolve,reject)=>{
   abort.throwIfAborted();pending.set(k,{resolve,reject});worker.postMessage({k,raw},[raw])
  }))
 }
 function chunk(i){return 528+Math.floor((i-528)/96)*96}
 function prepare(i){
  if(i<528||i>=5280)return Promise.resolve()
  const k=chunk(i)
  if(!chunks.has(k)){
   const c={};chunks.set(k,c)
   c.job=get(k+'.gz').then(r=>expand(k,r)).then(data=>{c.data=data}).catch(e=>{chunks.delete(k);throw e})
  }
  return chunks.get(k).job
 }
 function sample(i){return chunks.get(chunk(i)).data[i-chunk(i)]}
 function ready(i){
  const k=chunk(i)
  for(const j of chunks.keys())if(j<k-96||j>k+96)chunks.delete(j)
  if(i>=432&&i<5280&&!chunks.has(k+96)&&k+96<5280)prepare(k+96).catch(console.warn)
  return i<528||i>=5280||!!chunks.get(k)?.data
 }
 const extra=buffer(4096*48,B.VERTEX)
 const threads=init(Float32Array.from({length:136},(_,i)=>i%2?((i>>1)&1?1:-1):(i>>2)/33),B.VERTEX)
 const overlay={primitive:{topology:'triangle-strip'},depthStencil:{...depthStencil,depthWriteEnabled:false}}
 const [lv,lf,dv,df,oceanF,cellV,cellF,gemF,flyF]=await Promise.all(['linkVert','link','dustVert','dust','ocean','cellVert','cell','relic8','fly'].map(shader))
 const rgba={operation:'add',srcFactor:'one',dstFactor:'one-minus-src-alpha'}
 const hold={operation:'add',srcFactor:'zero',dstFactor:'one'}
 const [link,dust]=await Promise.all([
 stage({module:lv,buffers:[{...inst,arrayStride:48,attributes:[0,1,2].map(j=>attr(4,j,j*16))},{arrayStride:8,attributes:[attr(2,3)]}]},lf,{format:fmt,blend:{color:plus,alpha:hold}},overlay),
 stage({module:dv,buffers:[{...inst,arrayStride:32,attributes:[attr(4,0),attr(4,1,16)]}]},df,{format:fmt,blend:{color:rgba,alpha:hold}},overlay)])
 const links=bind(link,[ub]),puffs=bind(dust,[ub,repeat,await image('dust'),tex[2]])
 const [cv,cf,mv,mf,fieldData]=await Promise.all([
  ...['contactVert','contact','marineVert','marine'].map(shader),
  get('marine.bin').then(r=>r.arrayBuffer()).then(b=>new Float32Array(b))])
 const field=init(fieldData,B.VERTEX)
 const waterLayer=(module,frag,count)=>stage({module,buffers:[{stepMode:'instance',arrayStride:16*count,
  attributes:Array.from({length:count},(_,j)=>attr(4,j,j*16))}]},frag,{format:fmt,blend:{color:rgba,alpha:hold}},overlay)
 const [contact,marine]=await Promise.all([waterLayer(cv,cf,2),waterLayer(mv,mf,1)])
 const contactGroup=bind(contact,[ub,repeat,tex[2]]),marineGroup=bind(marine,[ub])
 const entry=new Float32Array(await (await get('entry.bin')).arrayBuffer())
 const uniform=new Float32Array(304);uniform.set(entry.subarray(0,272))
 const eu=buffer(1216),eg={buffer:eu},swarm=buffer(16774*24,B.VERTEX)
 const flat=(module,v=vertex,blend)=>d.createRenderPipelineAsync({layout:'auto',vertex:v,fragment:{module,targets:[{format:fmt,blend}]},primitive:{topology:v===vertex?'triangle-list':'triangle-strip'}})
 const [ocean,cell,gem,fly]=await Promise.all([flat(oceanF),flat(cellF,{module:cellV,buffers:[{arrayStride:24,stepMode:'instance',attributes:[attr(4,0),attr(2,1,16)]}]},{color:{...rgba,srcFactor:'src-alpha'},alpha:hold}),flat(gemF),flat(flyF)])
 // The three fog channels must tile continuously across both UV axes.
 const noise=d.createTexture({size:[768,768],format:'rgba8unorm',usage:T.COPY_DST|T.TEXTURE_BINDING})
 const fog=noise.createView()
 d.queue.writeTexture({texture:noise},await (await get('fog.bin')).arrayBuffer(),{bytesPerRow:3072},[768,768])
 const particles=new Float32Array(await (await get('plankton.bin')).arrayBuffer())
 const points=new Float32Array(particles.length+74*6)
 const glyph=await image('glyph'),env=[eg,repeat,fog,glyph],oceanGroup=bind(ocean,env)
 const land=await image('land'),cities=await image('cities'),arms=await image('arms')
 const finale=await receiver({d,draw,bind,buffer,init,shader,attr,fmt,repeat,vertex,tex,get,image,eu,eg,mod,put,unpack})
 let mid,water,crystal,cosmos,width
 const blit=await flat(mod('@group(0) @binding(0) var src:texture_2d<f32>; @fragment fn main(@builtin(position) p:vec4f)->@location(0) vec4f{return textureLoad(src,vec2i(p.xy),0);}'))
 let copy
 function resize(w,h){
  if(width===w)return
  width=w;mid?.destroy();mid=target(fmt,w,h)
  const v=mid.createView()
  previous?.tex.destroy();previous=texture(w,h,fmt,6)
  groups.forEach(g=>g.inside(previous.tex.createView()))
  mixGroup=bind(dissolve,[previous.base,v,{buffer:factor}])
  copy=bind(blit,[v])
  water=bind(cell,[eg,repeat,fog,v,tex[2],hall.view])
  crystal=bind(gem,[...env,v,reflected])
  cosmos=bind(fly,[eg,repeat,v,land,cities,tex[6],arms,tex[5]])
 }
 const hall=await hallPass({d,attr,init,bind,buffer,tex,get,shader,fmt,repeat,put})
 const [colony,brain]=await Promise.all([707,2585].map(k=>get(k+'.gz').then(r=>expand(k,r))))
 const factor=buffer(16)
 const dissolve=await flat(mod('@group(0) @binding(0) var old:texture_2d<f32>; @group(0) @binding(1) var fresh:texture_2d<f32>;@group(0) @binding(2) var<uniform> factor:vec4f; @fragment fn main(@builtin(position) p:vec4f)->@location(0) vec4f{let uv=vec2i(p.xy);return mix(textureLoad(old,uv,0),textureLoad(fresh,uv,0),factor.x);}'))
 let previous,usingEye=false,mixGroup
 const scene=(enc,view,i,w,h,rig)=>{
  camera=rig
  resize(w,h)
  usingEye=false
  const overlap=i>=707&&i<744,eye=i>=2585&&i<2623
  if(overlap||eye){
   const e=d.createCommandEncoder()
   world(e,previous.base,i,w,h,overlap?colony[i-707]:brain[i-2585])
   if(eye)previous.mip(e)
   d.queue.submit([e.finish()])
   if(overlap){
    const f=world(enc,mid.createView(),i,w,h),k=Math.min(1,(i/24-29.42)/1.58)
    put(factor,new Float32Array([k*k*(3-2*k),0,0,0]))
    draw(enc,view,dissolve,mixGroup)
    return f
   }
   usingEye=true
  }
  if(i>=5280){
   const t=i-5280
   finale(enc,t>=312?mid.createView():view,t,w,h)
   if(t>=312)draw(enc,view,fly,cosmos)
   return -1
  }
  if(i<528){
   const at=272+2600*6+i*461,row=camera?entry.slice(at,at+461):entry.subarray(at,at+461)
   if(camera){
    for(let j=0;j<3;j++)row[j]+=(j===2?-1:1)*camera.p[j]*1.2
    camera.local(row,0,0)
    for(let j=4;j<13;j+=3)camera.local(row,j,0)
    for(let j=17;j<row.length;j+=6)camera.local(row,j,0)
   }
   uniform.set(row.subarray(0,4),272)
   for(let k=0;k<3;k++){uniform.set(row.subarray(4+3*k,7+3*k),276+4*k);uniform[279+4*k]=row[13+k]}
   uniform.set([row[16],w,h],288);put(eu,uniform)
   // Merge the two depth-ordered streams. Discard particles behind the lens.
   let motes=particles
   if(camera){
    const temp=particles.slice(),ids=[]
    for(let j=0;j<temp.length;j+=6){camera.local(temp,j,0);ids.push(j)}
    ids.sort((a,b)=>temp[a+2]-temp[b+2])
    motes=new Float32Array(temp.length)
    for(let i=0;i<ids.length;i++)motes.set(temp.subarray(ids[i],ids[i]+6),i*6)
   }
   const cells=Array.from({length:74},(_,j)=>17+j*6).sort((a,b)=>row[a+2]-row[b+2])
   let from=0,size=0
   for(const id of [...cells,-1]){
    const z=Math.min(row[2]-.08,id<0?Infinity:row[id+2])
    let end=from
    while(end<motes.length&&motes[end+2]<z)end+=6
    points.set(motes.subarray(from,end),size);size+=end-from;from=end
    if(id<0||row[id+2]>=row[2]-.08)break
    points.set(row.subarray(id,id+6),size);size+=6
   }
   put(swarm,points.subarray(0,size))
   hall.draw(enc,row)
   draw(enc,mid.createView(),ocean,oceanGroup)
   draw(enc,view,blit,copy)
   const pass=enc.beginRenderPass({colorAttachments:[{view,loadOp:'load',storeOp:'store'}]})
   pass.setPipeline(cell);pass.setBindGroup(0,water);pass.setVertexBuffer(0,swarm);pass.draw(4,size/6);pass.end()
   return -1
  }
  const a=pose(sample(i)).u
  if(a[7]===9||a[7]===10){
   const focus=world(enc,mid.createView(),i,w,h),close=a[7]===10
   uniform.set([(a[4]-(close?0:1.4))/.329,(a[5]-.235)/.329,(a[6]-(close?0:1.9))/.329,a[0]],272)
   uniform.set([.99604,.08888,0,a[64],-.08517,.95445,-.28595,close?0:a[65],-.0254,.28482,.95824,a[64],a[135],w,h],276)
   uniform.set(a.subarray(8,20),292);uniform[295]=.329;uniform[299]=a[1];uniform[303]=close?Math.max(0,Math.min(1,(a[2]-.26)/.27)):0
   put(eu,uniform);draw(enc,view,gem,crystal)
   return focus
  }
  return world(enc,view,i,w,h)
 }
 return Object.assign(scene,{ready,prepare,movable:i=>i<5280})
}
async function receiver({d,draw,bind,buffer,init,shader,attr,fmt,repeat,vertex,tex,get,image,eu,eg,mod,put,unpack}){
 const [lake,alloy,pylon,geometry,env]=await Promise.all([shader('lake'),image('shell'),image('pylon'),get('tower.gz').then(unpack),get('echo.bin').then(r=>r.arrayBuffer())])
 const geo=init(new Float32Array(geometry),GPUBufferUsage.VERTEX),audio=new Float32Array(env)
 const bg=await d.createRenderPipelineAsync({layout:'auto',vertex,fragment:{module:lake,entryPoint:'lake',targets:[{format:fmt}]}})
 const tower=await d.createRenderPipelineAsync({layout:'auto',vertex:{module:lake,entryPoint:'vs',buffers:[{arrayStride:32,attributes:[attr(3,0),attr(3,1,12),attr(1,2,24)]}]},depthStencil:{format:'depth24plus',depthWriteEnabled:true,depthCompare:'less'},fragment:{module:lake,entryPoint:'tower',targets:[{format:fmt}]}})
 const b=bind(bg,[eg,repeat,await image("vault"),tex[3],null,null,tex[4],tex[5]]),g=bind(tower,[eg,repeat,null,tex[3],alloy,pylon])
 let z
 return (enc,view,i,w,h)=>{
  put(eu,audio.subarray(i*16,i*16+16))
  if(i>=360)return
  if(z?.width!==w){z?.destroy();z=d.createTexture({format:'depth24plus',size:[w,h],usage:GPUTextureUsage.RENDER_ATTACHMENT})}
  draw(enc,view,bg,b)
  const pass=enc.beginRenderPass({colorAttachments:[{view,loadOp:'load',storeOp:'store'}],depthStencilAttachment:{view:z.createView(),depthLoadOp:'clear',depthClearValue:1,depthStoreOp:'discard'}})
  pass.setPipeline(tower);pass.setBindGroup(0,g);pass.setVertexBuffer(0,geo);pass.draw(geometry.byteLength/32,2);pass.end()
 }
}

async function hallPass({d,attr,init,bind,buffer,tex,get,shader,fmt,repeat,put}){
 const [vs,fs,data]=await Promise.all([shader('hallVert'),shader('hall'),get('hall.bin').then(r=>r.arrayBuffer())])
 const pipe=await d.createRenderPipelineAsync({layout:'auto',
  vertex:{module:vs,buffers:[{arrayStride:8,attributes:[attr(2,0)]},{arrayStride:48,stepMode:'instance',attributes:[attr(4,1),attr(4,2,16),attr(4,3,32)]}]},
  fragment:{module:fs,targets:[{format:fmt,blend:{color:{srcFactor:'one',dstFactor:'one-minus-src-alpha'},alpha:{srcFactor:'one',dstFactor:'one-minus-src-alpha'}}}]},
  depthStencil:{format:'depth24plus',depthWriteEnabled:true,depthCompare:'less'}})
 const params=buffer(32),group=bind(pipe,[{buffer:params},repeat,tex[2]])
 const a=new Float32Array(data),objects=[]
 let k=0
 while(k<a.length){
  const x=a[k++],y=a[k++],n=a[k++],grid=[],ids=[]
  for(let j=0;j<=y;j++)for(let i=0;i<=x;i++){
   const ix=grid.length/2
   grid.push(i/x,j/y)
   if(i<x&&j<y)ids.push(ix,ix+1,ix+x+1,ix+1,ix+x+2,ix+x+1)
  }
  objects.push([init(new Float32Array(grid),GPUBufferUsage.VERTEX),init(a.subarray(k,k+n*12),GPUBufferUsage.VERTEX),init(new Uint16Array(ids),GPUBufferUsage.INDEX),n,ids.length])
  k+=n*12
 }
 const z=d.createTexture({size:[768,432],format:'depth24plus',usage:GPUTextureUsage.RENDER_ATTACHMENT})
 const color=d.createTexture({size:[768,432],format:fmt,usage:GPUTextureUsage.RENDER_ATTACHMENT|GPUTextureUsage.TEXTURE_BINDING})
 const view=color.createView()
 function smooth(x){x=Math.max(0,Math.min(x,1));return x*x*(3-2*x)}
 return {view,draw(enc,row){
  const t=row[3],clock=6385/24+t
  const mag=.062*Math.exp(-1.9-3.94*smooth((clock-247)/20))*.228/(row[2]-row[19])
  put(params,new Float32Array([clock,mag,row[13],0,-1600*smooth((clock-254)/14),-490*smooth((clock-255)/13),0,0]))
  const pass=enc.beginRenderPass({colorAttachments:[{view,loadOp:'clear',storeOp:'store'}],depthStencilAttachment:{view:z.createView(),depthLoadOp:'clear',depthClearValue:1,depthStoreOp:'discard'}})
  if(t<=4){
   pass.setPipeline(pipe);pass.setBindGroup(0,group)
   for(const [uv,v,id,n,count] of objects){pass.setVertexBuffer(0,uv);pass.setVertexBuffer(1,v);pass.setIndexBuffer(id,'uint16');pass.drawIndexed(count,n)}
  }
  pass.end()
 }}
}
