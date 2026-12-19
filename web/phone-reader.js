// Local classic scripts work under file: without fetch. If the Android file
// provider grants access to only Open.html, read the same data from the ZIP.
let archive,selecting
const picker=document.querySelector('#archive'),pick=document.querySelector('#pick')
function selectZip(){
 if(selecting)return selecting
 selecting=new Promise(ok=>{
  picker.showModal()
  pick.onchange=async()=>{
   const f=pick.files[0];if(!f)return
   try{
    const mark=await f.slice(markerOffset,markerOffset+buildId.length).text()
    if(mark!==buildId)throw Error('Choose the original ZIP for this version.')
    archive=f;picker.close();ok()
   }catch(e){document.querySelector('#pickHint').textContent=e.message;pick.value=''}
  }
 })
 return selecting
}
function localScript(name){
 return new Promise((resolve,reject)=>{
  const tag=document.createElement('script')
  tag.src=name
  tag.onload=()=>{const value=tag.chunk;tag.remove();value?resolve(value):reject(Error(name))}
  tag.onerror=()=>{tag.remove();reject(Error(name))}
  document.head.appendChild(tag)
 })
}
function from64(s){
 if(Uint8Array.fromBase64)return Uint8Array.fromBase64(s)
 const raw=atob(s),a=new Uint8Array(raw.length)
 for(let i=0;i<a.length;i++)a[i]=raw.charCodeAt(i)
 return a
}
let running=0
const waiting=[]
async function part(id){
 if(running>=3)await new Promise(resolve=>waiting.push(resolve))
 running++
 try{
  const [start,len]=offsets[id]
  if(!selecting){
   try{return from64(await localScript('Data/'+id+'.js'))}catch{}
  }
  await selectZip()
  const stream=archive.slice(start,start+len).stream().pipeThrough(new DecompressionStream('deflate-raw'))
  const js=await new Response(stream).text()
  return from64(js.slice('document.currentScript.chunk="'.length,-2))
 }finally{running--;waiting.shift()?.()}
}
async function embedded(name,signal){
 const [first,n]=entries[name]
 let id=first
 const raw=new ReadableStream({async pull(c){
  signal.throwIfAborted()
  const chunk=await part(id++)
  signal.throwIfAborted()
  c.enqueue(chunk)
  if(id===first+n)c.close()
 }})
 return new Response(raw.pipeThrough(new DecompressionStream('gzip')))
}
