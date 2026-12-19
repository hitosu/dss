// Pulsar Beam. Input is the original mesh stream, camera and light uniforms at 24 Hz.
function unpack(bytes,[cols,q,start,size],compact){
 const stride=cols*4,n=size/stride,arr=new Uint8Array(size)
 for(let b=0;b<stride;b++)for(let j=b,end=start+n;start<end;j+=stride)arr[j]=bytes[start++]
 if(Array.isArray(q)){
  // Reconstruct normals from the original two-dimensional terrain lattice.
  const [h,w,smooth]=q,v=new Float32Array(arr.buffer),step=(w+1)*16
  function normal(out,p,a,b,c,d,t){
   const ax=v[a]-v[b],ay=v[a+1]-v[b+1],az=v[a+2]-v[b+2],bx=v[c]-v[d],by=v[c+1]-v[d+1],bz=v[c+2]-v[d+2]
   let x=ay*bz-az*by,y=az*bx-ax*bz,z=ax*by-ay*bx
   const inv=1/Math.sqrt(x*x+y*y+z*z)
   x*=inv;y*=inv;z*=inv
   for(let j=0;j<t;j++,p+=16){
    let r=x,l=y,m=z
    if(t===3){
     r=r*(1-smooth)+out[p+3]*smooth;l=l*(1-smooth)+out[p+4]*smooth;m=m*(1-smooth)+out[p+5]*smooth
     const f=1/Math.sqrt(r*r+l*l+m*m);r*=f;l*=f;m*=f
    }
    out[p+3]=r;out[p+4]=l;out[p+5]=m
   }
  }
  for(let i=0;i<n;i++){
   const a=i*16,x=i%(w+1),y=Math.floor(i/(w+1))%(h+1)
   normal(v,a,y<h?a+step:a,y?a-step:a,x<w?a+16:a,x?a-16:a,1)
  }
  if(compact)return [arr,q]
  const out=new Float32Array(n/(h+1)/(w+1)*h*w*96)
  let p=0
  for(let i=0;i<n;i++){
   if(i%(w+1)===w||Math.floor(i/(w+1))%(h+1)===h)continue
   const a=i*16,b=a+step,c=a+16,d=b+16
   for(let j of [a,b,c,c,b,d]){out.set(v.subarray(j,j+16),p);p+=16}
   normal(out,p-96,b,a,c,a,3);normal(out,p-48,b,c,d,c,3)
  }
  return [new Uint8Array(out.buffer),false]
 }
 if(q!=='lathe')return [arr,q]
 const src=new Float32Array(arr.buffer),dst=new Float32Array(src.length/3*40),row=69*16
 for(let i=0;i<40;i++){
  const c=Math.cos(i*Math.PI/20),s=Math.sin(i*Math.PI/20)
  for(let a=0;a<src.length;a+=3*row){
   let j=a/3*40+i*row
   for(let m=a;m<a+row;m++,j++){
    if((m&15)>5){dst[j]=src[m];continue}
    let mid=.5*(src[m]+src[m+2*row])
    dst[j]=mid+c*(src[m]-mid)+s*(src[m+row]-mid)
   }
  }
 }
 return [new Uint8Array(dst.buffer),q]
}
async function decode(e){
 try{
 const buf=await new Response(new Blob([e.data.bytes]).stream().pipeThrough(new DecompressionStream('gzip'))).arrayBuffer()
 const size=new DataView(buf).getUint32(0,true),h=JSON.parse(new TextDecoder().decode(new Uint8Array(buf,4,size)))
 const bytes=new Uint8Array(buf,4+size),transfer=[]
 // Build the large, reusable index grids on the decoding thread.
 const grids=h.indices={}
 function grid(key,h,w,banks,stride){
  const count=banks*h*w*6/(stride*stride)
  if(e.data.cached[key]>=count*4)return
  const a=grids[key]=new Uint32Array(count)
  transfer.push(a.buffer)
  let j=0
  for(let bank=0;bank<banks;bank++)for(let y=0;y<h;y+=stride)for(let x=0;x<w;x+=stride){
   const i=(bank*(h+1)+y)*(w+1)+x,b=i+stride*(w+1)
   a[j++]=i;a[j++]=b;a[j++]=i+stride;a[j++]=i+stride;a[j++]=b;a[j++]=b+stride
  }
 }
 for(let [name,desc] of Object.entries(h.geom))if(desc){
  const [v,q]=unpack(bytes,desc,e.data.compact);transfer.push(v.buffer);h.geom[name]=[v,q,desc[0]]
  if(Array.isArray(q)){
   const [h,w]=q,banks=v.byteLength/(64*(h+1)*(w+1))
   grid(String(q),h,w,banks,1)
   if(h===240)grid('canyon',h,w,banks,2)
  }
 }
 let offset=Math.min(bytes.length,...Object.values(h.tex).map(x=>x[0]))
 for(const [cmd,mesh] of h.frames)for(const [,a] of [...cmd,...mesh.filter(x=>x[1]).map(([n,d])=>[n,d[2]])])offset=Math.min(offset,a)
 const data=bytes.slice(offset)
 postMessage({h,data,offset},[data.buffer,...transfer])
 }catch(err){postMessage({error:String(err)})}
}
export async function signal({graphics,d,abort,vertex,image,bind,buffer,mod,linear,repeat,get,draw,texture}){
 const B=GPUBufferUsage,T=GPUTextureUsage,F='rgba16float',D='depth24plus'
 const dyn=[],idx={}
 // Preserve the full lattice on integrated GPUs, but share its vertices and
 // use the half-step shadow mesh before the frame-time controller can react.
 const integrated=/gen-12lp|gen-11|gen-9|mali|adreno/i.test(d.adapterInfo?.architecture||'')||/arm|qualcomm/i.test(d.adapterInfo?.vendor||'')
 const canyon=k=>k===19||k===27
 const compactMesh=k=>graphics.terrain==='low'||([19,20,26,27,40].includes(k)&&integrated&&graphics.terrainAuto)
 const lightShadows=()=>graphics.shadows==='low'||(integrated&&graphics.shadowsAuto)
 const assets={},programs={},uniforms=[],bank=new Map()
 const cmp=d.createSampler({compare:'less-equal',minFilter:'linear',magFilter:'linear'})
 const volume=d.createSampler({minFilter:'linear',magFilter:'linear',addressModeU:'repeat',addressModeV:'repeat',addressModeW:'repeat'})
 const url=URL.createObjectURL(new Blob([unpack.toString(),'\nonmessage=',decode.toString()],{type:'text/javascript'}))
 abort.addEventListener('abort',()=>URL.revokeObjectURL(url),{once:true})
 const resolve=d.createRenderPipeline({layout:'auto',vertex,fragment:{module:mod('@group(0) @binding(0) var src:texture_2d<f32>; @fragment fn fs(@builtin(position) p:vec4f)->@location(0) vec4f{let c=textureLoad(src,vec2i(i32(p.x),i32(p.y)),0); let sat=vec3f(.83*c.r+.17*c.g,1.32*c.g-.19*c.r-.13*c.b,.03*c.r+.06*c.g+.91*c.b);return vec4f(sat,c.a);}'),targets:[{format:'rgba8unorm'}]}})
 const {bounds,programs:src}=await (await get('beam.json')).json()
 async function compile(n,o,add=false,compact=false){
  let stride=0
  const offsets={point:0,normal:3,home:6,form:9,grainUV:13,pos:0,norm:3,origin:6,spin:9,info:12}
  const attributes=o.attrs.map(([key,count],shaderLocation)=>{
    let offset=(offsets[key]??stride)*4;stride+=count
    return {offset,shaderLocation,format:'float32'+(count>1?'x'+count:'')}
  })
  const entries=[{binding:0,buffer:{}},...[1,2,3].map(binding=>({binding,sampler:{}})),{binding:20,sampler:{type:'comparison'}},
    ...Object.values(o.textures).map((type,i)=>({binding:4+i,texture:{viewDimension:type==='3D'?'3d':'2d',sampleType:type==='depth'?'depth':'float'}}))]
  const layout=d.createBindGroupLayout({entries:entries.map(x=>({...x,visibility:3}))})
  const spec={label:n,layout:d.createPipelineLayout({bindGroupLayouts:[layout]}),vertex:{module:mod(o.Vertex),buffers:stride?[{arrayStride:stride*4,attributes}]:[]}}
  if(stride)spec.depthStencil={format:D,depthWriteEnabled:!add,depthCompare:'less'}
  if(!o.shadow){
   let code=o.Fragment
   if(compact&&n==='geo')code=code.replace(/fn rockShadow\b[\s\S]*?\n}/,body=>body.replace('<= 8i','<= 4i').replace('/ 9f','/ 5f'))
   if(compact&&n==='focus')code=code.replace('< 28i','< 12i').replace('/ 28f','/ 12f').replace('/ 20.6f','/ 8.83f')
   const c={srcFactor:'one',dstFactor:'one'}
   spec.fragment={module:mod(code),targets:[{format:F,blend:add?{color:c,alpha:c}:undefined}]}
  }
  try{programs[n+(add?'Plus':'')+(compact?'Low':'')]={...o,p:await d.createRenderPipelineAsync(spec)}}
  catch(e){for(let x of [spec.vertex,spec.fragment])if(x)for(let m of (await x.module.getCompilationInfo()).messages)if(m.type==='error')console.error(n,m.lineNum,m.message);throw Error(n+' '+e.message)}
 }
 function texData(size,format,v,bpp){
  const tex=d.createTexture({size,format,dimension:size.length===3?'3d':'2d',usage:T.TEXTURE_BINDING|T.COPY_DST})
  d.queue.writeTexture({texture:tex},v,{bytesPerRow:size[0]*bpp,rowsPerImage:size[1]},size)
  return tex
 }
 const unzip=async key=>new Response((await get(key+'.bin')).body.pipeThrough(new DecompressionStream('gzip'))).arrayBuffer()
 function vb(data,q,cols,old){
  const buf=old&&old.size>=data.length?old:buffer(data.length,B.VERTEX)
  if(old&&buf!==old)old.destroy()
  d.queue.writeBuffer(buf,0,data)
  return {buf,q,n:data.length/4/cols}
 }
 async function load(k,item){
  const started=performance.now()
  graphics.trace?.(k,"read")
  const bytes=item.source??await (await get('take'+k+'.bin')).arrayBuffer()
  const compact=compactMesh(k)
  if([19,20,26,27,40].includes(k))item.source=bytes
  abort.throwIfAborted()
  const decoding=performance.now();graphics.trace?.(k,"decode")
  const {h,data,offset}=await new Promise((ok,bad)=>{
   const worker=new Worker(url)
   function cancel(){worker.terminate();bad(abort.reason)}
   abort.addEventListener('abort',cancel,{once:true})
   worker.onmessage=e=>{abort.removeEventListener('abort',cancel);worker.terminate();e.data.error?bad(Error(e.data.error)):ok(e.data)}
   worker.onerror=e=>{worker.terminate();bad(Error(e.message))}
   worker.postMessage({bytes,compact,cached:Object.fromEntries(Object.entries(idx).map(([k,v])=>[k,v.size]))},item.source?[]:[bytes])
  })
  if(!bank.has(k)||bank.get(k)!==item)return
  const uploading=performance.now();graphics.trace?.(k,"upload")
  const geom={},maps={},own=[]
  // Keep terrain uploads off the critical path. Bound staging memory and
  // yield to the playing shot between batches, including on slow devices.
  const stale=()=>abort.aborted||bank.get(k)!==item
  try{
   for(const [key,a] of Object.entries(h.indices)){
    if(idx[key]?.size>=a.byteLength)continue
    const ib=buffer(a.byteLength,B.INDEX)
    own.push(ib)
    for(let at=0;at<a.length;at+=524288){
     d.queue.writeBuffer(ib,at*4,a,at,Math.min(524288,a.length-at))
     d.queue.submit([])
     await d.queue.onSubmittedWorkDone()
     if(stale()){own.forEach(t=>t.destroy());return}
    }
    own.pop()
    if(idx[key]?.size>=ib.size)ib.destroy()
    else{idx[key]?.destroy();idx[key]=ib}
   }
   for(const [name,g] of Object.entries(h.geom))if(g){
    const [v,q,cols]=g,buf=buffer(v.byteLength,B.VERTEX)
    own.push(buf)
    const step=2*1024*1024
    for(let at=0;at<v.byteLength;at+=step){
     d.queue.writeBuffer(buf,at,v,at,Math.min(step,v.byteLength-at))
     if(at+step<v.byteLength){
      d.queue.submit([])
      await d.queue.onSubmittedWorkDone()
      if(stale()){own.forEach(t=>t.destroy());return}
     }
    }
    geom[name]={buf,q,n:v.byteLength/4/cols}
    if(Array.isArray(q)){
     indexed(null,geom[name],false)
     if(q[0]===240)indexed(null,geom[name],true)
    }
   }
  }catch(e){own.forEach(t=>t.destroy());throw e}
  for(let [n,[off,len]] of Object.entries(h.tex)){
   const [w,y,c]=({ground:[500,382,1],canyon:[881,482,2],curtains:[347,6,4]})[n]
   const values=new Float32Array(data.buffer,off-offset,len/4),a=new Float16Array(w*y*c)
   if(c===4){for(let i=0;i<values.length;i++)a[i+(i/3|0)]=values[i]}else a.set(values)
   const tex=texData([w,y],['','r16float','rg16float','','rgba16float'][c],a,c*2)
   maps[n==='ground'?'groundMap':n]=tex.createView();own.push(tex)
  }
  item.own?.forEach(t=>t.destroy())
  graphics.trace?.(k,"ready read/decode/upload "+[decoding-started,uploading-decoding,performance.now()-uploading].map(Math.round).join("/"),performance.now()-started)
  Object.assign(item,{compact,geom,maps,own,layouts:h.layouts,frames:h.frames,data,offset})
 }
 const key=i=>bounds.findIndex(x=>x>i)-1
 function ensure(k){
  if(k<0||k>=bounds.length-1)return
  if(!bank.has(k)){
   const item={};bank.set(k,item);item.promise=load(k,item);item.promise.catch(()=>{})
  }
  return bank.get(k).promise
 }
 function retain(k){
  for(let [n,it] of bank)if(n<k||n>k+1&&!(n===k+2&&canyon(n))){it.own?.forEach(x=>x.destroy());bank.delete(n)}
 }
 await Promise.all([ensure(0),...Object.entries(src).map(([n,o])=>compile(n,o,['arc','strike'].includes(n))),compile('geo',src.geo,true),
  compile('geo',src.geo,false,true),compile('geo',src.geo,true,true),compile('focus',src.focus,false,true),
  ...'mineral veil silk atlas glyph letters clouds moon'.split(' ').map(async n=>assets[n]=await image(n)),
  unzip('cloud').then(a=>assets.dust=texData([96,96,96],'rg8unorm',a,2).createView()),
  unzip('terrain').then(a=>{let t=texture(1536,1536,F,11),v=new Uint16Array(a),dst=new Uint16Array(v.length*4);for(let i=0;i<v.length;i++)dst[4*i]=v[i];d.queue.writeTexture({texture:t.tex},dst,{bytesPerRow:1536*8},[1536,1536]);let e=d.createCommandEncoder();t.mip(e);d.queue.submit([e.finish()]);assets.heights=t.tex.createView()})
 ])
 Object.assign(assets,{sea:assets.mineral,skyVeil:assets.veil,fracture:assets.mineral,dustField:assets.dust,scriptDSS:assets.glyph,moonMap:assets.moon,inclusions:assets.atlas})

 let width,raw,tmp,mist,halo,mirror,plate,final,depth,views,targets=[],phase,ventDone
 function indexed(pass,g,shadow){
  // At low shadow quality the canyon shadow maps use a coarser lattice.
  const autoLOD=graphics.terrainAuto&&/gen-12lp|gen-11|gen-9/i.test(d.adapterInfo?.architecture||'')
  if(g.q?.[0]===240&&(shadow?lightShadows():autoLOD)){
   const count=2*120*440*6
   if(!pass)return
   pass.setIndexBuffer(idx.canyon,'uint32');pass.drawIndexed(count);return
  }
  if(!g.q){pass.draw(g.n);return}
  const lathe=g.q==='lathe',grid=Array.isArray(g.q),num=grid?g.n/(g.q[0]+1)/(g.q[1]+1)*g.q[0]*g.q[1]:lathe?g.n/69*68:g.n/4
  if(!idx[g.q]||idx[g.q].size<num*24){
   idx[g.q]?.destroy()
   const a=new Uint32Array(num*6)
   for(let j=0;j<num;j++){
    let l=lathe?Math.floor(j/68):0,i=lathe?l*69+j%68:j*4,b=lathe?i+(l%40===39?-39:1)*69:i+1,c=lathe?1:2
    if(grid){
     let [h,w]=g.q,r=Math.floor(j/w)
     i=(r+Math.floor(r/h))*(w+1)+j%w;b=i+w+1;c=1
    }
    const t=6*j;a[t]=i;a[t+1]=b;a[t+2]=i+c;a[t+3]=i+c;a[t+4]=b;a[t+5]=b+c
   }
   idx[g.q]=buffer(a.byteLength,B.INDEX);d.queue.writeBuffer(idx[g.q],0,a)
  }
  if(!pass)return
  pass.setIndexBuffer(idx[g.q],'uint32');pass.drawIndexed(num*6)
 }
 function resize(w,h,k){
  const mode=k===5?1:k<6?0:2,stamp=[mode,mode===2?lightShadows():graphics.shadows,graphics.light].join('/')
  if(w===width&&phase===stamp)return
  width=w;phase=stamp;ventDone=false
  targets.forEach(t=>t.destroy());targets=[];views={...assets}
  function color(x=w,y=h,l=1,usage=0){
   let t=texture(Math.ceil(x),Math.ceil(y),F,l,usage);targets.push(t.tex);t.view=t.tex.createView();return t
  }
  function shadow(x,y=x){
   const t=d.createTexture({size:[x,y],format:D,usage:T.RENDER_ATTACHMENT|T.TEXTURE_BINDING});targets.push(t);return t.createView()
  }
  raw=color(w,h,1,T.COPY_SRC);tmp=color();final=color();halo=color(w/(graphics.light==='low'?6:4),h/(graphics.light==='low'?6:4),7);depth=shadow(w,h)
  views.haloMap=views.halo=halo.view;views.distanceMap=views.material=raw.view
  const z=(mode===2?lightShadows():graphics.shadows==='low')?1024:2048
  if(mode<2){
   mist=color(w/(graphics.light==='low'?4:2),h/(graphics.light==='low'?4:2))
   views.mist=mist.view;views.blockers=views.shades=shadow(z)
   views.rimDepth=mode?shadow(z):views.shades
   views.ventDepth=mode?shadow(z,z/2):views.shades
  }else{
   mirror=color(w,h,5);plate=color()
   views.plate=plate.view;views.skyMirror=mirror.view
   views.keyMap=shadow(z);views.sunMap=shadow(z);views.glassMap=shadow(z/2)
  }
 }
 function render(e,target,i,w,h,rig){
  const k=key(i),take=bank.get(k),{data,offset,frames,geom,layouts,maps}=take
  retain(k)
  // Start both rift shots two cuts ahead. Stagger the next heavy upload
  // so it cannot compete with the first frames of the fly-through.
  if(!canyon(k)||i-bounds[k]>=24)ensure(k+1)
  if(canyon(k+2)&&bank.get(k+1)?.frames)ensure(k+2)
  resize(w,h,k)
  if(take.error)throw take.error
  if(take.source&&!take.switching&&take.compact!==compactMesh(k)){
   take.switching=true
   load(k,take).catch(err=>{take.error=err}).finally(()=>{
    take.switching=false
    if(!abort.aborted&&bank.get(k)===take)graphics.invalidate?.()
   })
  }
  let [cmd,mesh]=frames[i-bounds[k]],objs={...geom},arcs=[],ix=0
  for(const [n,g] of mesh)if(g){
   const [v,q]=unpack(data,[g[0],g[1],g[2]-offset,g[3]],graphics.terrain==='low')
   const item=vb(v,q,g[0],dyn[ix]);dyn[ix++]=item.buf
   if(n==='arc')arcs.push(item);else objs[n]=item
  }
  const a=objs.a?'a':null,b=objs.g?'g':null
  const casting=[a,a,b,k===22?'trans':null].filter(Boolean),solids=[a,b,k===22?'trans':null,objs.w?'w':null,k===23&&objs.trans?'trans':null].filter(Boolean)
  const tex={...views,...maps,film:k===0?tmp.view:raw.view,colour:k===0?raw.view:tmp.view}
  const cleared=new Set()
  function dep(view){
   let depthLoadOp=cleared.has(view)?'load':'clear';cleared.add(view)
   return {view,depthLoadOp,depthStoreOp:'store',depthClearValue:1}
  }
  function copy(t){e.copyTextureToTexture({texture:raw.tex},{texture:t.tex},[w,h])}
  if(k>=6)for(const v of [tex.keyMap,tex.sunMap,tex.glassMap])e.beginRenderPass({colorAttachments:[],depthStencilAttachment:dep(v)}).end()
  let u=0
  function pass(n,params,to,geometry,add=false,tile=-1){
   const reduced=(n==='geo'&&(canyon(k)?lightShadows():graphics.shadows==='low'))||(n==='focus'&&graphics.focus==='low')
   const o=programs[n+(add?'Plus':'')+(reduced?'Low':'')],p=o.p
   let floats=new Float32Array(o.slot*4),ints=new Int32Array(floats.buffer)
   floats[0]=3840/w;floats[1]=2160/h
   for(const [key,v] of Object.entries(params)){
    if(!o.fields[key])continue
    const [off,type,num]=o.fields[key]
    if(type==='int'||type==='bool')ints[off]=v[0]
    else if(type==='mat3'||(num>1&&type==='vec3'))for(let j=0;j<v.length;j+=3)floats.set(v.subarray(j,j+3),off+j/3*4)
    else floats.set(v,off)
   }
   if(rig&&o.fields.eye){
    const eye=o.fields.eye[0]
    if(o.fields.view)rig.matrix(floats,eye,o.fields.view[0])
    else for(let j=0;j<3;j++)floats[eye+j]+=rig.p[j]*rig.speed
   }
   const ub=uniforms[u]??=buffer(4096);u++;d.queue.writeBuffer(ub,0,floats)
   const res=[{buffer:ub},linear,repeat,volume,...Object.keys(o.textures).map(key=>tex[key]===to?tex.glassMap:tex[key]===to?.view||!tex[key]?assets.veil:tex[key])]
   res[20]=cmp
   const group=bind(p,res)
   let attachments=o.shadow?[]:[{view:to.base,loadOp:geometry?'load':'clear',storeOp:'store'}]
   const r=e.beginRenderPass({label:n,colorAttachments:attachments,depthStencilAttachment:geometry?dep(o.shadow?to:depth):undefined})
   r.setPipeline(p);r.setBindGroup(0,group)
   if(tile>=0){let width=(graphics.shadows==='low'?1024:2048)/6;r.setViewport(tile%6*width,Math.floor(tile/6)*width,width,width,0,1)}
   if(geometry){r.setVertexBuffer(0,geometry.buf);indexed(r,geometry,o.shadow)}else r.draw(3)
   r.end()
  }
  for(let [l,start,len] of cmd){
   const [n,layout]=layouts[l],params={}
   let at=start-offset
   for(let [field,count] of layout){params[field]=new Float32Array(data.buffer,at,count);at+=count*4}
   switch(n){
   case 'cast':{
    const id=casting.shift()
    pass(n,params,id==='a'?(params.kind[0]?tex.sunMap:tex.keyMap):tex.glassMap,objs[id]);break}
   case 'stoneShadow':case 'beltShadow':pass(n,params,tex.shades,objs.a);break
   case 'rim':pass(n,params,tex.rimDepth,objs.rim);break
   case 'mist':pass(n,params,mist);break
   case 'sky':case 'titleSky':case 'beltSky':
    pass(n,params,raw)
    if([1,3,5,7,17,22,33,35].includes(k-6)){copy(mirror);mirror.mip(e)}
    break
   case 'belt':case 'stone':
    if(k===5&&!ventDone){
     for(let j=0;j<18;j++)pass('vent',{lamp:params.vents.subarray(4*j,4*j+4)},tex.ventDepth,objs.rim,false,j)
     ventDone=true
    }
    pass(n,params,raw,objs.a);break
   case 'geo':{
    let id=solids.shift()
    if(id==='g'||(id==='trans'&&k===22))copy(plate)
    pass(n,params,raw,objs[id],id==='w'||(id==='trans'&&k===23));break}
   case 'arc':case 'strike':pass(n,params,raw,n==='arc'?arcs.shift():objs.strike,true);break
   case 'bloom':case 'glow':pass(n,params,halo);halo.mip(e);break
   case 'prism':case 'post':pass(n,params,tmp);break
   case 'focus':pass(n,params,k===0?tmp:final);break
   case 'title':pass(n,params,final);break
   default:throw Error(n)
   }
  }
  draw(e,target,resolve,bind(resolve,[final.view]))
  return -1
 }
 render.movable=i=>key(i)>=5
 render.ready=i=>!!bank.get(key(i))?.frames
 render.prepare=i=>{let k=key(i);retain(k);return ensure(k)}
 return render
}
