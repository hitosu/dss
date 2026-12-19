// Bounded, in-memory playback telemetry. No paths, network calls or persistent logs.
export function diagnostics(snapshot){
 const entries=[],worst=[],summary=new Map(),recent=[]
 let last,phase='',lastConfig='',resetLabel
 const ms=Math.round
 const stamp=(i,n)=>String(i+1).padStart(2,'0')+'@'+Math.floor(n/1440)+':'+String(Math.floor(n/24)%60).padStart(2,'0')+'+'+String(n%24).padStart(2,'0')
 function at(i,n){return (performance.now()/1000).toFixed(1)+'s '+stamp(i,n)}
 function event(i,n,msg){
  entries.push(at(i,n)+' '+msg)
  if(entries.length>30)entries.shift()
 }
 function error(i,n,e){
  const type=String(e?.message||e).match(/device lost|GPU disconnected|out of memory|allocation|validation|shader|pipeline|decode|audio|incomplete download|network|timeout|texture|buffer|abort/i)
  event(i,n,'error '+(type?.[0]||'other')+' '+String(e?.name||'Error').replace(/[^a-zA-Z]/g,'').slice(0,32))
 }
 function frame(i,n,run,start,cpu,config){
  const time=performance.now()
  if(config!==lastConfig){lastConfig=config;event(i,n,config)}
  const prev=last;last={i,n,run,time}
  if(!prev||prev.i!==i||prev.run!==run||n<=prev.n)return
  const gap=time-prev.time,skip=n-prev.n-1
  let x=summary.get(i)
  if(!x){x={frames:0,skip:0,sum:0,max:0,slow:0};summary.set(i,x)}
  x.frames++;x.skip+=skip;x.sum+=gap;x.max=Math.max(x.max,gap)
  if(gap>=85)x.slow++
  if(gap<85&&!skip)return
  const t={time,gap,line:at(i,n)+' '+ms(gap)+'/'+skip+'/'+ms(cpu)+'/'+ms(time-start)+' '+config+' '+(i===1?phase:'')}
  if(!recent.length||time-recent.at(-1).time>700){
   recent.push(t);if(recent.length>6)recent.shift()
  }else if(gap>recent.at(-1).gap)recent[recent.length-1]=t
  if(worst.length<8||gap>worst.at(-1).gap){
   const j=worst.findIndex(v=>time-v.time<800)
   if(j<0||gap>worst[j].gap){
    if(j>=0)worst.splice(j,1)
    worst.push(t);worst.sort((a,b)=>b.gap-a.gap);worst.length=Math.min(worst.length,8)
   }
  }
 }
 function report(){
  const {i,n,info}=snapshot()
  return ['DSS R9.1 · 24fps · '+at(i,n),info,
   'chapter: effective fps, skipped, gaps>=85ms, max ms',
   ...Array.from(summary,([k,x])=>(k+1)+': '+(1000*x.frames/x.sum).toFixed(1)+', '+x.skip+', '+x.slow+', '+ms(x.max)),
   'Worst then recent · chapter@mm:ss+frame gapMs/skipped/jsMs/submitToDoneMs width:shadows/focus/light/terrain',
   ...Array.from(new Set([...worst,...recent])).map(v=>v.line),
   'Events (session seconds, chapter time)',...entries].join('\n')
 }
 const btn=document.getElementById('reportBtn'),box=document.getElementById('reportText')
 btn.onclick=async()=>{
  clearTimeout(resetLabel)
  const text=report()
  let ok=false
  try{await navigator.clipboard.writeText(text);ok=true}catch{
   box.hidden=false;box.value=text;box.focus();box.select();box.setSelectionRange(0,text.length)
   try{ok=document.execCommand('copy')}catch{}
   if(!ok)box.scrollIntoView({block:'nearest'})
  }
  box.hidden=ok
  btn.textContent=ok?'Copied ✓':'Copy manually'
  resetLabel=setTimeout(()=>btn.textContent='Copy diagnostics',2600)
 }
 document.getElementById('graphicsPanel').addEventListener('close',()=>{box.hidden=true;box.value=''})
 const copy=document.getElementById('copyError'),area=document.getElementById('errorText')
 let message='',revision=0
 function clearError(){
  revision++;copy.hidden=true;area.hidden=true;area.value='';message=''
 }
 function offerError(e){
  clearError()
  const {i,n,info}=snapshot()
  message=['DSS WebGPU '+stamp(i,n),document.getElementById('caption').textContent,String(e?.message||e),info].join('\n')
  copy.textContent='Copy error';copy.hidden=false
 }
 copy.onclick=async()=>{
  const rev=++revision
  let ok=false
  try{await navigator.clipboard.writeText(message);ok=true}catch{
   if(rev!==revision)return
   area.value=message;area.hidden=false;area.focus();area.select();area.setSelectionRange(0,message.length)
   try{ok=document.execCommand('copy')}catch{}
  }
  if(rev!==revision)return
  area.hidden=ok;copy.textContent=ok?'Copied ✓':'Copy manually'
  setTimeout(()=>{if(rev===revision)copy.textContent='Copy error'},2600)
 }
 return {offerError,clearError,event,error,frame,setPhase(s){phase=s}}
}
