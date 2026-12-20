import {diagnostics} from './diagnostics.js'
import {previews} from './previews.js'

import {init} from './gpu.js'
import {clips} from './chapters.js'
const $=id=>document.getElementById(id)
let canvas=$('view')
const seek=$('seek'),play=$('toggle')
const detected=/Android|iPhone|iPad|iPod/i.test(navigator.userAgent)||navigator.userAgentData?.mobile||(navigator.maxTouchPoints>1&&matchMedia('(pointer:coarse)').matches)
const gate=$('gate'),startButton=$('start')
let active,pending,failed=false
const audio=new AudioContext(),volume=audio.createGain()
volume.connect(audio.destination)
const clock=t=>[Math.floor(t/60),Math.floor(t%60)].map(x=>String(x).padStart(2,'0')).join(':')
let gpu,index=0,current,pos=0,node=null,playing=false,offset=0,version=0,dirty=true,amb=1,busy=0,hiddenTimer,drag=false,last=-1,stats=[],fast=0
const count=()=>clips[index].frames
const panel=$('graphicsPanel'),storageKey='dss.graphics.v1'
const levels={size:[960,1280,1600,1920,2560,3840],shadows:['low','high'],focus:['low','high'],light:['low','high'],terrain:['low','high']}
const ambientControl=$('ambient'),ambientModes=['off','soft','strong']
const ambientDefault=detected?2:1
ambientControl.options[0].textContent='Auto · '+(detected?'Strong':'Soft')
const startAuto={size:3,shadows:1,focus:1,light:1,terrain:1}
const maxAuto={...startAuto,size:levels.size.length-1}
const retryAfter=new Map()
let trial=null
const automatic={...startAuto},graphics={invalidate:()=>{dirty=true}},keys=Object.keys(levels)
const profile=()=>graphics.size+':'+keys.slice(1).map(k=>graphics[k][0]).join('/')
const log=diagnostics(()=>({i:index,n:pos,info:[
 (typeof archive!=='undefined'&&archive?'ZIP':location.protocol==='file:'?'files':'local')+' '+(navigator.userAgent.match(/Android [\d.]+|Windows NT [\d.]+|Linux|Mac OS X/)?.[0]||'other')+' '+(navigator.userAgent.match(/Chrome\/\d+/)?.[0]||'browser')+' '+[gpu?.adapter?.vendor,gpu?.adapter?.architecture].join(' '),
 innerWidth+'x'+innerHeight+' DPR '+devicePixelRatio.toFixed(2)+' canvas '+canvas.width+'x'+canvas.height+' fullscreen '+!!document.fullscreenElement+' '+(playing?'playing':'stopped')+' '+$('fps').textContent,
 keys.map(k=>k+'='+$(k).value).join(' ')+' actual '+profile()+' ambient '+ambientControl.value+'/'+ambientModes[amb],
 'wake '+awake.value+' '+lockStatus.textContent+' visible '+!document.hidden+' audio '+audio.state+' '+audio.sampleRate+'Hz latency '+Math.round((audio.outputLatency||0)*1000)+'ms'
].join('\n')}))
const note=msg=>log.event(index,pos,msg)
graphics.trace=(k,stage,duration)=>{
 if(index===1){
  log.setPhase(stage.startsWith('ready')?'':'take'+k+' '+stage)
  note('take'+k+' '+stage+(duration==null?'':' '+Math.round(duration)+'ms'))
 }
}
window.addEventListener('error',e=>log.error(index,pos,e.error||e.message))
window.addEventListener('unhandledrejection',e=>log.error(index,pos,e.reason))
document.addEventListener('visibilitychange',()=>note(document.visibilityState))
document.addEventListener('fullscreenchange',()=>note('fullscreen '+!!document.fullscreenElement))
let hold=0,slow=0
function refresh(){
 amb=ambientControl.value==='auto'?ambientDefault:ambientModes.indexOf(ambientControl.value)
 for(const k of keys){
  const control=$(k),val=levels[k][automatic[k]]
  graphics[k+'Auto']=control.value==='auto'
  graphics[k]=control.value==='auto'?val:k==='size'?Number(control.value):control.value
  control.options[0].textContent='Auto · '+(k==='size'?val*9/16+'p':val==='high'?'High':'Low')
 }
 $('quickGraphics').textContent=($('size').value==='auto'?'A · ':'')+graphics.size*9/16+'p'
 $('quickGraphics').title='Graphics · '+graphics.size*9/16+'p'
 $('qualityInfo').textContent='24 FPS target'
 stats=[];fast=slow=0;dirty=true;hold=24
}
function saveGraphics(){
 retryAfter.clear();trial=null
 try{localStorage.setItem(storageKey,JSON.stringify(Object.fromEntries([...keys,"ambient"].map(k=>[k,$(k).value]))))}catch{}
 refresh()
}
let stored={}
try{stored=JSON.parse(localStorage.getItem(storageKey))||{}}catch{}
for(const k of keys){
 if(levels[k].some(v=>String(v)===stored[k]))$(k).value=stored[k]
 $(k).onchange=saveGraphics
}
if(ambientModes.includes(stored.ambient))ambientControl.value=stored.ambient
ambientControl.onchange=saveGraphics
$('graphics').onclick=$('quickGraphics').onclick=()=>{panel.showModal();wake()}
$('closeGraphics').onclick=()=>panel.close()
panel.onclose=wake
panel.onclick=e=>{const r=panel.getBoundingClientRect();if(e.target===panel&&(e.clientX<r.left||e.clientX>r.right||e.clientY<r.top||e.clientY>r.bottom))panel.close()}
$('resetGraphics').onclick=()=>{ambientControl.value='auto';for(const k of keys)$(k).value='auto';Object.assign(automatic,startAuto);retryAfter.clear();trial=null;saveGraphics();awake.value='auto';awake.onchange()}
refresh()
// One step at a time. Require sustained headroom before restoring detail.
function tune(avg,frame){
 if(panel.open)$('qualityInfo').textContent=avg.toFixed(1)+' ms / 41.7 ms'
 if(hold>0){hold--;return}
 if(stats.length<24)return
 slow=avg>37?slow+1:0
 const now=performance.now()
 // Budget for the next pixel count, allowing a fixed CPU/presentation cost.
 const ratio=(levels.size[automatic.size+1]||graphics.size)/graphics.size
 const stepBudget=Math.min(26,6+30/(ratio*ratio))
 fast=avg<26?fast+1:Math.max(0,fast-6)
 if(slow<6&&fast<120)return
 const drop=slow>=6
 const terrainShot=index===1&&[[2765,3036],[3713,3984],[5609,5745]].some(([a,b])=>frame>=a&&frame<b)
 const order=[...(terrainShot?['terrain']:[]),'shadows','focus','light','size']
 if(!drop){if(!terrainShot)order.unshift('terrain');order.reverse()}
 if(drop&&trial&&now<trial.until)order.unshift(trial.key)
 const k=order.find(k=>$(k).value==='auto'&&(drop?automatic[k]>0:
  automatic[k]<maxAuto[k] && (retryAfter.get(k+automatic[k])||0)<=now &&
  avg<(k==='size'?stepBudget:23)))
 if(!k)return
 automatic[k]+=drop?-1:1
 if(drop){
  retryAfter.set(k+automatic[k],now+(trial?.key===k&&now<trial.until?45000:12000))
  trial=null
 }else trial={key:k,until:now+7500}
 note('auto '+k+' '+levels[k][automatic[k]]+' at '+avg.toFixed(1)+'ms')
 refresh()
 hold=drop?10:24
}
const held=new Set()
let flight=null
const motionKeys=['KeyW','KeyA','KeyS','KeyD']
function releaseView(){
 held.clear()
 if(!flight)return
 flight=null;dirty=true
 if(document.pointerLockElement===canvas)document.exitPointerLock()
}
function beginView(code){
 if(!flight){
  const rig={yaw:0,pitch:0,p:[0,0,0],last:performance.now(),speed:[6,15,2,10,1,1,.65,2][index]}
  flight=rig
  rig.axes=()=>{
   const s=Math.sin(rig.yaw),c=Math.cos(rig.yaw),v=Math.sin(rig.pitch),u=Math.cos(rig.pitch)
   return [[c,0,-s],[-s*v,u,-c*v],[s*u,v,c*u]]
  }
  // Camera offsets use the original right, up and forward basis.
  rig.transform=(v,eye,indices,sign=1,speed=rig.speed)=>{
   const axes=rig.axes()
   for(let j=0;j<3;j++){
    const [x,y,z]=indices.map(row=>row[j])
    const a=v[x],b=v[y],c=v[z]*sign
    if(eye!=null)v[eye+j]+=speed*(a*rig.p[0]+b*rig.p[1]+c*rig.p[2])
    const dot=r=>a*r[0]+b*r[1]+c*r[2]
    v[x]=dot(axes[0]);v[y]=dot(axes[1]);v[z]=dot(axes[2])*sign
   }
  }
  rig.matrix=(v,eye,m,sign=1,speed)=>{
   if(m==null)return
   rig.transform(v,eye,[[m,m+4,m+8],[m+1,m+5,m+9],[m+2,m+6,m+10]],sign,speed)
  }
  rig.local=(v,at,scale=rig.speed)=>{
   const x=v[at]-scale*rig.p[0],y=v[at+1]-scale*rig.p[1],z=-v[at+2]-scale*rig.p[2]
   const [r,u,f]=rig.basis
   const dot=a=>x*a[0]+y*a[1]+z*a[2]
   v[at]=dot(r);v[at+1]=dot(u);v[at+2]=-dot(f)
  }
  document.body.classList.add('idle')
  const target=canvas
  try{target.requestPointerLock?.()?.then(()=>{if(flight!==rig&&document.pointerLockElement===target)document.exitPointerLock()}).catch(()=>{})}catch{}
 }
 held.add(code);dirty=true
}
function moveView(){
 const c=flight
 if(!c)return
 const now=performance.now(),dt=Math.min(.08,(now-c.last)/1000);c.last=now
 c.basis=c.axes()
 if(panel.open||!gate.hidden||playing||drag||buffering)return
 const x=+held.has('KeyD')-held.has('KeyA'),z=+held.has('KeyW')-held.has('KeyS')
 const y=+held.has('KeyE')-held.has('KeyQ')
 if(!x&&!y&&!z)return
 const distance=dt*(held.has('ShiftLeft')||held.has('ShiftRight')?3:1)/Math.hypot(x,y,z)
 for(let j=0;j<3;j++)c.p[j]+=distance*(x*c.basis[0][j]+(j===1?y:0)+z*c.basis[2][j])
 dirty=true
}
window.addEventListener('keyup',e=>held.delete(e.code))
window.addEventListener('blur',()=>held.clear())
document.addEventListener('pointerlockchange',()=>{
 if(flight&&document.pointerLockElement!==canvas){releaseView();wake()}
})
document.addEventListener('mousemove',e=>{
 if(!flight||panel.open||!gate.hidden||drag)return
 flight.yaw+=e.movementX*.0022
 flight.pitch=Math.max(-1.55,Math.min(1.55,flight.pitch-e.movementY*.0022))
 dirty=true
})

function wake(){
 document.body.classList.remove('idle')
 clearTimeout(hiddenTimer)
 if(playing&&!drag&&!panel.open)hiddenTimer=setTimeout(()=>document.body.classList.add('idle'),2100)
}
function status(s){$('wait').hidden=!s;$('wait').textContent=s}
function fail(e){log.error(index,pos,e);console.error(e);stop();status(e.message||String(e))}
function resize(target=canvas){
 if(!(target instanceof HTMLCanvasElement))target=canvas
 // Rotate the entire player only while the fullscreen viewport stays portrait.
 const sideways=detected && !!document.fullscreenElement && innerHeight>innerWidth
 document.body.classList.toggle('sideways',sideways)
 const [w,h]=sideways?[innerHeight,innerWidth]:[innerWidth,innerHeight]
 let r=Math.min(devicePixelRatio,3840/w,2160/h)

 if(target.width!==Math.round(w*r)||target.height!==Math.round(h*r)){target.width=Math.round(w*r);target.height=Math.round(h*r)}dirty=true
}
// Each chapter owns its GPU device. Abort tears down in-flight requests and GPU allocations.
async function prepare(job,progress){
 const {i,controller}=job, {signal}=controller,clip=clips[i],dir='./'+clip.id+'/'
 const files=Object.entries(clip.files)
 const streamed=k=>(clip.id==='08'&&/^\d+\.gz$/.test(k)&&k!=='707.gz'&&k!=='2585.gz')||/^take[1-9]/.test(k)||(clip.id==='03'&&/^(planet[1-9]|ringMap|dustMap|jove|valles)/.test(k))
 const total=files.filter(([k])=>!streamed(k)).reduce((n,[k,f])=>n+f[1],0)
 let received=0
 const cache=new Map()
 async function get(key){
  signal.throwIfAborted()
  const [path,size,hash]=clip.files[key]
  if(!cache.has(key))cache.set(key,(async()=>{
   const readStart=performance.now()
   const res=await fetch(dir+path+'?v='+hash,{signal})
   if(!res.ok)throw Error(key+' HTTP '+res.status)
   const reader=res.body.getReader(),bytes=new Uint8Array(size)
   let at=0
   while(true){
    const {value,done}=await reader.read()
    if(done)break
    bytes.set(value,at);at+=value.length;if(!streamed(key)){received+=value.length;progress(.92*received/total)}
   }
   if(at!==size)throw Error('Incomplete download '+key)
   if(performance.now()-readStart>100)note('read '+clip.id+'/'+key+' '+Math.round(performance.now()-readStart)+'ms')
   return bytes
  })())
  const bytes=await cache.get(key)
  cache.delete(key)
  return new Response(bytes,{headers:{'Content-Type':key.endsWith('.png')?'image/png':key.endsWith('.jpg')?'image/jpeg':'application/octet-stream'}})
 }
 const audioData=async()=>get(clip.id+'.m4a').then(r=>r.arrayBuffer()).then(b=>{signal.throwIfAborted();return audio.decodeAudioData(b)})
 const scenePromise=import(dir+'signal.js').then(async module=>{
  signal.throwIfAborted()
  const gpu=await init(job.canvas,e=>{if(!signal.aborted){job.error=e;if(job===active)showError(e)}},graphics,get,module,signal,clip.id)
  job.gpu=gpu
  gpu.device.pushErrorScope('validation')
  return gpu.load()
 })
 const [scene,sound]=await Promise.all([scenePromise,audioData()])
 signal.throwIfAborted()
 if(Math.abs(sound.duration-clip.frames/24)>.05)throw Error('Audio duration mismatch')
 progress(.96)
 const g=job.gpu
 resize(job.canvas)
 if(!scene.ready(job.pos))await scene.prepare(job.pos)
 if(!g.frame(scene,job.pos,graphics.size,amb))throw Error('First frame unavailable')
 const err=await g.device.popErrorScope()
 if(err||job.error)throw err||job.error
 await g.device.queue.onSubmittedWorkDone()
 signal.throwIfAborted()
 if(job.error)throw job.error
 job.resources=[scene,sound]
 progress(1)
 return job
}
function makeJob(i,pos){
 const target=canvas.cloneNode(false)
 return {controller:new AbortController(),i,pos,canvas:target}
}
function prefetch(){
 if(pending||index+1>=clips.length)return
 const job=makeJob(index+1,0)
 pending=job
 job.promise=prepare(job,()=>{}).catch(e=>{
  job.controller.abort()
  if(pending===job){pending=null;console.warn(e)}
  return null
 })
}
function install(job){
 const prev=active
 if(job!==active)prev?.controller.abort()
 presentedAt=performance.now();resumeClock()
 retryAfter.clear();trial=null
 active=job;index=job.i;gpu=job.gpu;current=job.resources;pos=job.pos
 canvas.replaceWith(job.canvas);canvas=job.canvas;resize()
 $('gpu').textContent=[gpu.adapter?.vendor,gpu.adapter?.architecture].filter(Boolean).join(' ')
 $('caption').textContent=clips[index].id+' / '+clips[index].title
 $('number').textContent=clips[index].id;$('title').textContent=clips[index].title
 $('duration').textContent=clock(count()/24);seek.max=count()-1
 last=-1;stats=[];fast=slow=0;hold=24;resetMeter();ui();dirty=true
}
function showError(e){log.error(index,pos,e);log.offerError(e)
 stop();current=null;active?.controller.abort();pending?.controller.abort();pending=null
 console.error(e);failed=true;status('');gate.hidden=false;selectPreview?.(index);document.body.classList.add('loading');$('menu').disabled=true
 $('progress').textContent=e.message||String(e);startButton.textContent='Retry';startButton.disabled=false
}
async function reload(i=index,frame=pos){
 log.clearError()
 ++version;stop();pos=frame;index=i;current=null;failed=false;buffering=false;afterLoad=false;drag=false
 active?.controller.abort();pending?.controller.abort();pending=null
 const job=active=makeJob(i,frame)
 status('');document.body.classList.add('loading');$('menu').disabled=true;gate.hidden=false
 startButton.disabled=true;startButton.textContent=frame?'Resume':'Play'
 $('caption').textContent=clips[i].id+' / '+clips[i].title
 const mode='WebGPU'
 function update(x){
  if(active!==job||job.controller.signal.aborted)return
  $('meter').value=x
  $('progress').textContent=mode+' / '+(x===1?'Ready / 24 FPS':x>=.92?'Preparing scene':Math.floor(100*x)+'%')
 }
 update(0)
 try{
  if(!navigator.gpu)throw Error('WebGPU unavailable. Use HTTPS or localhost in Chrome.')
  await prepare(job,update)
  if(job!==active||job.controller.signal.aborted)return
  install(job);startButton.disabled=false
 }catch(e){if(job===active&&!job.controller.signal.aborted)showError(e)}
}
let queued
function queueAudio(){
 if(queued||!pending?.resources||pending.error)return
 const when=offset+count()/24
 if(when<audio.currentTime)return
 const source=audio.createBufferSource()
 source.buffer=pending.resources[1];source.connect(volume)
 source.start(when);source.stop(when+clips[pending.i].frames/24)
 queued={source,when}
}
async function advance(){
 const next=pending,id=++version
 if(queued&&next&&!next.error){
  node.disconnect();node=queued.source;offset=queued.when;queued=null;pending=null
  install(next);void syncScreen();return
 }
 stop();current=null;status('Preparing next chapter')
 const job=await next?.promise
 if(id!==version)return
 pending=null
 if(!job){await reload(index+1,0);return}
 install(job);status('')
 if(!document.hidden)run()
}
function ui(){
 $('clock').textContent=clock(pos/24);seek.value=pos;seek.style.setProperty('--pos',pos/count()*100+'%')
 play.setAttribute('aria-label',playing?'Pause':'Play')
 play.querySelector('path').setAttribute('d',playing?'M5 4h5v16H5zM14 4h5v16h-5z':'M6 3L21 12 6 21Z')
}
// Offline Android fallback. Tiny clock stream follows the player lifecycle.
const cinema=$('cinema'),awake=$('awake'),lockStatus=$('lockStatus')
let screenLock=null,requestingLock=false,lockRetry,mediaSource=null,mediaFailed=false,denied=false
const android=/Android/i.test(navigator.userAgent)
const mediaSupported=!/^Win/i.test(navigator.platform)&&!!window.MediaStreamTrackGenerator&&!!window.VideoFrame
awake.querySelector('[value="media"]').disabled=!mediaSupported
try{const mode=localStorage.getItem('dss.awake');if(['auto','direct','media','off'].includes(mode)&&(mode!=="media"||mediaSupported))awake.value=mode}catch{}
function needsScreen(){return playing&&gate.hidden&&!document.hidden&&awake.value!=='off'}
function updateLock(){
 const before=lockStatus.textContent
 const methods=[]
 if(screenLock&&!screenLock.released)methods.push('Wake Lock')
 if(mediaSource&&!cinema.paused&&cinema.readyState>=2)methods.push('Media')
 lockStatus.textContent=awake.value==='off'?'Off':!needsScreen()?'Paused':methods.join(' + ')||
  (requestingLock||mediaSource||mediaDelay?'Starting…':'Unavailable')
 if(before!==lockStatus.textContent)note('wake '+lockStatus.textContent)
}
let clockTimer,mediaDelay
function releaseMedia(){
 clearInterval(clockTimer)
 const old=mediaSource
 mediaSource=null;cinema.pause();cinema.srcObject=null
 old?.writer.close().catch(()=>{})
 if(old){old.track.onended=null;old.track.stop()}
}
function useMedia(enable){
 if(!mediaSupported)return
 if(!enable){clearTimeout(mediaDelay);mediaDelay=null;if(mediaSource)releaseMedia();return}
 if(!mediaDelay&&!mediaSource&&!mediaFailed)mediaDelay=setTimeout(()=>{mediaDelay=null;if(needsScreen()){startMedia();updateLock()}},1300)
}
function startMedia(){
 if(mediaFailed||mediaSource)return
 try{
  const track=new MediaStreamTrackGenerator({kind:'video'})
  const writer=track.writable.getWriter()
  const session=mediaSource={track,writer}
  const fail=e=>{if(mediaSource===session){console.warn("Media wake unavailable",e?.name);mediaFailed=true;releaseMedia();updateLock()}}
  cinema.muted=true;cinema.srcObject=new MediaStream([track])
  track.onended=fail
  const pixels=new Uint8Array(16*16*4)
  function tick(){
   if(writer.desiredSize<=0)return
   const frame=new VideoFrame(pixels,{format:'RGBX',codedWidth:16,codedHeight:16,timestamp:Math.round(performance.now()*1000)})
   writer.write(frame).catch(fail).finally(()=>frame.close())
  }
  tick();clockTimer=setInterval(tick,500)
  cinema.play().catch(fail)
 }catch(e){console.warn("Media wake unavailable",e.name);mediaFailed=true;releaseMedia()}
}
cinema.onplaying=updateLock
async function syncScreen(){
 clearTimeout(lockRetry)
 const auto=awake.value==='auto'
 useMedia(needsScreen()&&(awake.value==='media'||(auto&&(android||denied||!navigator.wakeLock))))
 if(!needsScreen()||awake.value==='media'){
  const old=screenLock
  screenLock=null
  if(old)await old.release().catch(()=>{})
  updateLock();return
 }
 if(screenLock||requestingLock||!navigator.wakeLock){updateLock();return}
 requestingLock=true
 updateLock()
 try{
  const lock=await navigator.wakeLock.request('screen')
  screenLock=lock;denied=false
  lock.addEventListener('release',()=>{
   if(screenLock!==lock)return
   screenLock=null
   if(needsScreen()){
    if(awake.value==='auto')useMedia(true)
    lockRetry=setTimeout(syncScreen,3000)
   }
   updateLock()
  },{once:true})
 }catch(e){
  denied=true
  if(needsScreen()&&awake.value==='auto')useMedia(true)
  console.warn('Screen wake lock unavailable',e.name)
 }finally{requestingLock=false;updateLock()}
 if((!needsScreen()||awake.value==='media')&&screenLock)void syncScreen()
}
awake.onchange=()=>{
 try{localStorage.setItem('dss.awake',awake.value)}catch{}
 mediaFailed=false;denied=false;void syncScreen()
}
updateLock()
function stop(showControls=true){
 releaseView()
 if(playing)note("stop")
 if(queued){queued.source.stop();queued.source.disconnect();queued=null}
 if(node){node.stop();node.disconnect();node=null}
 playing=false;presentedAt=0;resumeClock();queueMicrotask(syncScreen);if(showControls)wake();ui()
}
// Count distinct completed animation frames, excluding redraws during seek or resize.
let sampleId=0,completed=[],previous=-1
function resetMeter(){
 sampleId++;completed=[];previous=-1;$('fps').textContent='— FPS'
}
function completedFrame(frame){
 if(frame===previous)return
 previous=frame
 const t=performance.now()
 completed.push(t)
 if(completed.length>49)completed.shift()
 const span=t-completed[0]
 if(span>=500)$('fps').textContent=Math.round(1000*(completed.length-1)/span)+' FPS'
}
function run(showControls=true){
 if(!current||buffering)return
 if(pos>=count()-1)pos=0
 stop(false)
 resetMeter()
 node=audio.createBufferSource();node.buffer=current[1]
 const gain=audio.createGain(),now=audio.currentTime+.035,end=now+(count()-pos)/24
 gain.gain.setValueAtTime(0,now);gain.gain.linearRampToValueAtTime(1,now+.012)
 if(index+1===clips.length){gain.gain.setValueAtTime(1,Math.max(end-.10,now+.012));gain.gain.linearRampToValueAtTime(0,end)}
 node.connect(gain);gain.connect(volume);offset=now-pos/24;node.start(now,pos/24);node.stop(end)
 presentedAt=performance.now();note("play");playing=true;mediaFailed=false;void syncScreen();if(showControls)wake();ui()
}
let buffering=false,afterLoad=false
// Keep the audio clock from running away if GPU presentation stops.
let presentedAt=0,stalled=false,stallFrame=0
function resumeClock(){
 if(!stalled)return
 stalled=false
 status('')
 if(!document.hidden){
  audio.resume().catch(fail)
  if(playing&&(audio.currentTime-offset)*24>stallFrame+24){
   pos=stallFrame;note('restore audio clock');run(false)
  }
 }
}
setInterval(()=>{
 if(!playing||stalled||document.hidden||!presentedAt||!busy||audio.state!=='running')return
 if(performance.now()-presentedAt<720)return
 stallFrame=pos;stalled=true;note('GPU wait');status('Waiting for GPU…')
 audio.suspend().catch(resumeClock)
},150)
function loop(){
 requestAnimationFrame(loop)
 if(flight)moveView()
 if(stalled&&!busy)resumeClock()
 if(!current||buffering||document.hidden||stalled)return
 if(playing){
  // Limit concurrent chapter residency on memory-constrained devices.
  if(index===0||count()-pos<24*65)prefetch()
  queueAudio()
  const ts=audio.getOutputTimestamp()
  let time=ts.contextTime>0?ts.contextTime+Math.max(0,performance.now()-ts.performanceTime)/1000:audio.currentTime
  // Output timestamps can still describe the pre-suspension callback.
  const n=Math.floor((Math.min(time,audio.currentTime)-offset)*24)
  if(n-pos>30&&performance.now()-presentedAt>1100){
   note('resume after blocked frame '+(n-pos));run(false);return
  }
  if(n>=count()){
   if(index+1<clips.length)advance().catch(showError)
   else{stop();pos=count()-1;ui();dirty=true}
   return
  }
  pos=Math.max(pos,n)
 }
 if((!dirty&&last===pos)||busy>1)return
 const width=graphics.size
 const now=performance.now(),generation=version,meter=sampleId,submitted=pos
 last=pos;dirty=false
 try{if(!gpu.frame(current[0],pos,width,amb,flight)){
   dirty=true
   if(!buffering){
    note("buffering");afterLoad=playing
    stop(false);buffering=true;status('Loading scene…')
    current[0].prepare(pos).then(()=>{if(generation!==version)return;buffering=false;status('');dirty=true;if(afterLoad&&!drag&&!document.hidden&&gate.hidden)run(false)}).catch(e=>{if(generation===version)showError(e)})
   }
   return
  }}catch(e){showError(e);return}
 const cpuMs=performance.now()-now,quality=profile()
 ui();busy++
 gpu.device.queue.onSubmittedWorkDone().then(()=>{
  busy--;if(version!==generation||!playing||meter!==sampleId)return
  const delayed=performance.now()-presentedAt>1100
  if(delayed&&!stalled&&(audio.currentTime-offset)*24>submitted+24){
   pos=submitted;note('restore blocked frame');run();return
  }
  presentedAt=performance.now();resumeClock()
  if(meter!==sampleId)return
  if(previous!==submitted)log.frame(index,submitted,meter,now,cpuMs,quality)
  completedFrame(submitted)
  stats.push(performance.now()-now)
  if(stats.length>36)stats.shift()
  const avg=stats.reduce((s,x)=>s+x,0)/stats.length
  tune(avg,submitted)
  $('perf').textContent=width+' × '+width*9/16+'   /   '+avg.toFixed(1)+' ms   /   '+clock(clips[index].start+pos/24)+'   /   '+pos
 })
}
function toggle(){
 if(!gate.hidden||!current)return
 if(buffering){afterLoad=!afterLoad;return}
 audio.resume().catch(fail)
 if(playing)stop()
 else run()
}
play.onclick=toggle
document.addEventListener('click',e=>{
 if(flight||!gate.hidden||e.target.closest('dialog,button,select,input,option,a,label,#wait,.toolbar,nav'))return
 if(document.body.classList.contains('idle'))wake()
 else{clearTimeout(hiddenTimer);document.body.classList.add('idle')}
})

let resume=false
seek.onpointerdown=()=>{drag=true;resume=playing;stop()}
seek.oninput=()=>{const was=playing,target=+seek.value;stop();pos=target;dirty=true;ui();if(was)run()}
function endDrag(){
 if(!drag)return
 drag=false
 if(resume&&buffering)afterLoad=true
 else if(resume)run()
}
window.addEventListener('pointerup',endDrag)
window.addEventListener('pointercancel',endDrag)

let orientationRequested=false
const fsButtons=[$('expand')]
for(const [id,before] of [['menuExpand','graphics']]){
 const btn=$('expand').cloneNode(true)
 btn.id=id;$(before).before(btn);fsButtons.push(btn)
}
const expandIcon=$('expand').querySelector('path').getAttribute('d')
function updateFullscreen(){
 const full=!!document.fullscreenElement
 for(const btn of fsButtons){
  btn.setAttribute('aria-pressed',String(full))
  btn.title=full?'Exit fullscreen':'Fullscreen'
  btn.setAttribute('aria-label',btn.title)
  btn.querySelector('path').setAttribute('d',full?'M9 3v6H3m18 0h-6V3M3 15h6v6m6 0v-6h6':expandIcon)
 }
}
updateFullscreen()
document.addEventListener('fullscreenchange',()=>{
 const active=!!document.fullscreenElement
 updateFullscreen()
 if(playing)void syncScreen()
 if(!active && orientationRequested){
  orientationRequested=false
  try{screen.orientation.unlock()}catch{}
 }
 resize()
})
async function changeFullscreen(enterOnly=false){
 try{
  if(document.fullscreenElement){if(!enterOnly)await document.exitFullscreen();return}
  await document.documentElement.requestFullscreen()
 }catch(error){console.warn('Fullscreen unavailable',error);return}
 if(!detected || !document.fullscreenElement)return
 resize()
 if(screen.orientation?.lock){
  orientationRequested=true
  try{await screen.orientation.lock('landscape')}catch{/* Portrait viewport uses the CSS fallback. */}
 }
}
for(const btn of fsButtons)btn.onclick=()=>changeFullscreen()
$('mute').onclick=()=>{volume.gain.value=+!volume.gain.value;$('wave').setAttribute('d',volume.gain.value?'M15 8q4 4 0 8m3-11q7 7 0 14':'M16 9l6 6m0-6l-6 6')}
window.addEventListener('resize',resize)
window.addEventListener('pointermove',e=>{
 if(!flight&&e.pointerType==='mouse'&&gate.hidden&&!panel.open)wake()
})
window.addEventListener('pagehide',()=>{stop();void syncScreen()})
document.addEventListener('visibilitychange',()=>{
 if(document.hidden){afterLoad=false;resume=false;stop()}
 else{dirty=true;void syncScreen()}
})
window.addEventListener('keydown',e=>{
 if(panel.open||!gate.hidden||!current||e.target.tagName==='SELECT'||e.altKey||e.ctrlKey||e.metaKey)return
 if(!playing&&!drag&&!buffering&&motionKeys.includes(e.code)){
  e.preventDefault()
  if(!e.repeat&&current[0].movable?.(pos)!==false)beginView(e.code)
  return
 }
 if(flight&&(e.code==='KeyQ'||e.code==='KeyE'||e.code.startsWith('Shift'))){
  e.preventDefault();held.add(e.code);return
 }
 const k=e.key.toLowerCase()
 if(k!=='arrowleft'&&k!=='arrowright'&&k!=='shift')wake()

 if(k===' '||e.code==='Space'){
  e.preventDefault()
  if(!e.repeat&&!drag)toggle()
  return
 }
 if(k==='f')$('expand').click()
 if(k==='m')$('mute').click()
 if(k==='a'&&!e.repeat){ambientControl.value=ambientModes[(amb+1)%3];saveGraphics()}
 if(k==='i')$('perf').hidden=!$('perf').hidden
 if(k==='arrowright'||k==='arrowleft'){
  e.preventDefault()
  if(drag)return
  const step=(e.shiftKey?1:10)*24
  const target=Math.max(0,Math.min(count()-1,pos+(k==='arrowleft'?-step:step)))
  if(target===pos)return
  const resumeAfter=playing||(buffering&&afterLoad)
  stop(false);pos=target;ui();dirty=true
  // run() at the last frame would replay the chapter from the beginning.
  afterLoad=resumeAfter&&pos<count()-1
  if(afterLoad&&!buffering)run(false)
 }
})

startButton.onclick=async()=>{
 if(failed){reload();return}
 if(!current||startButton.disabled)return
 const id=version
 startButton.disabled=true
 try{
  const resumed=audio.resume()
  void changeFullscreen(true)
  await resumed
  if(id!==version)return
  gate.hidden=true;$('menu').disabled=false;document.body.classList.remove('loading');run()
 }catch(e){if(id===version)showError(e)}
}
$('menu').onclick=$('titleMenu').onclick=()=>{
 stop();afterLoad=false;wake();gate.hidden=false;selectPreview(index);document.body.classList.add('loading');$('menu').disabled=true
 startButton.textContent=pos?'Resume':'Play';startButton.disabled=false
}
let selectPreview
async function boot(){
 $('browse').disabled=true
 $('progress').textContent='Loading menu'
 selectPreview=await previews(clips,(i,title)=>{
  if(!clips[i]){
   ++version;stop();active?.controller.abort();pending?.controller.abort();pending=null
   current=null;failed=false;buffering=false
   $('caption').textContent='0'+(i+1)+' / '+title
   startButton.disabled=true;startButton.textContent='Coming soon'
   $('progress').textContent='Preview only';$('meter').value=0;status('')
   return
  }
  if(i===index&&current&&!buffering){
   pos=0;ui();dirty=true;startButton.disabled=false;startButton.textContent='Play'
  }else reload(i,0)
 })
 $('browse').disabled=false
 resize();loop();reload()
}
boot().catch(e=>{log.offerError(e);$('progress').textContent='Menu unavailable / tap to retry';startButton.disabled=false;startButton.textContent='Retry';startButton.onclick=()=>location.reload();console.error(e)})
