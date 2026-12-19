import {diorama} from './menu3d.js'
const titles=['Deep Space Probe','Pulsar Beam','Voyager','Relic Radio Waves','Gravitational Surge','Dark Matter','Synthesis','Unidentified Signals']
export async function previews(clips,launch){
 const $=id=>document.getElementById(id)
 const dialog=$('scenes'),gate=$('gate')
 const files={},buttons=[]
 let selected=0,last=0
 const promises=[]
 for(const name of ['contact','wordmark',...titles.flatMap((_,i)=>(i?['a','b','z','f']:['a','b','z']).map(s=>'m'+(i+1)+s)),...titles.map((_,i)=>'c0'+(i+1))]){
  const img=new Image()
  img.src=name==='wordmark'?'./wordmark.svg':name==='contact'?'./contact.webp':'./stills/'+name+'.webp'
  files[name]=img
  promises.push(img.decode())
 }
 await Promise.all(promises)
 function select(i){
  selected=i
  buttons.forEach((b,k)=>b.setAttribute('aria-pressed',k===i))
  gate.classList.toggle('alternate',i!==0)
  $('teaser').hidden=false
  restart()
 }
 let draw
 function paint(t){
  if(!draw)draw=diorama($('teaser'),files)
  draw(selected+1,t)
 }
 let frameId
 function loop(t){
  if(gate.hidden||dialog.open)return
  if(t-last>=1000/24){paint(t);last=t-(t-last)%(1000/24)}
  frameId=requestAnimationFrame(loop)
 }
 function restart(){
  cancelAnimationFrame(frameId)
  if(!gate.hidden&&!dialog.open){paint(performance.now());frameId=requestAnimationFrame(loop)}
 }
 new MutationObserver(restart).observe(gate,{attributes:true,attributeFilter:['hidden']})
 dialog.onclose=restart
 dialog.addEventListener('click',e=>{
  if(e.target!==dialog)return
  const r=dialog.getBoundingClientRect()
  if(e.clientX<r.left||e.clientX>=r.right||e.clientY<r.top||e.clientY>=r.bottom)dialog.close()
 })
 titles.forEach((title,k)=>{
  const b=document.createElement('button');b.title=title;b.setAttribute('aria-label',title)
  b.append(files['c0'+(k+1)])
  b.onclick=()=>{dialog.close();select(k);launch(k,title)}
  buttons.push(b);$('choices').append(b)
 })
 $('browse').onclick=()=>dialog.showModal()
 $('back').onclick=()=>dialog.close()
 select(0)
 return select
}
