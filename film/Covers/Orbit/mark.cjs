const fs=require('fs'), {chromium}=require('playwright-core')
;(async()=>{
const browser=await chromium.launch({channel:'chrome',headless:true})
try{
const p=await browser.newPage()
const url=await p.evaluate(async()=>{
 const face=new FontFace('Artist','local("Iosevka Heavy"),local("Iosevka-Heavy")')
 document.fonts.add(await face.load())
 const canvas=document.createElement('canvas');canvas.width=4800;canvas.height=1000
 const c=canvas.getContext('2d');c.scale(2,2); c.translate(1200,250)
 c.fillStyle=c.strokeStyle='#ffecc0'
 c.shadowColor='rgba(10,5,3,.9)';c.shadowBlur=30;c.shadowOffsetY=5
 const theta=-35*Math.PI/180
 c.save();c.translate(-443,0);c.scale(7.2,7.2);c.lineWidth=1.45
 c.beginPath();c.arc(0,0,17,0,2*Math.PI);c.stroke()
 c.beginPath();c.ellipse(0,0,26,7.8,theta,0,2*Math.PI);c.stroke()
 c.globalAlpha=.55;c.beginPath();c.moveTo(0,-25);c.lineTo(0,25);c.stroke()
 c.globalAlpha=1;c.beginPath();c.arc(0,0,3,0,2*Math.PI);c.fill();c.restore()
 c.font='268px Artist';c.textAlign='center'
 const m=c.measureText('H')
 c.fillText('HITOSU',205,(m.actualBoundingBoxAscent-m.actualBoundingBoxDescent)/2)
 return canvas.toDataURL()
})
fs.writeFileSync('mark.png',Buffer.from(url.split(',')[1],'base64'))
}finally{await browser.close()}
})()

