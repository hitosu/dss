const fs=require('fs'), {chromium}=require('playwright-core')
;(async()=>{
const browser=await chromium.launch({channel:'chrome',headless:true})
try{
const p=await browser.newPage()
const flat=process.argv.includes("--flat")
const url=await p.evaluate(async flat=>{
 const face=new FontFace('Artist','local("Iosevka ExtraLight"),local("Iosevka-ExtraLight")')
 document.fonts.add(await face.load())
 const canvas=document.createElement('canvas');canvas.width=flat?1240:4800;canvas.height=flat?384:1000
 const c=canvas.getContext('2d');c.translate(canvas.width/2,canvas.height/2);if(!flat)c.scale(2,2)
 c.fillStyle=c.strokeStyle='#ffecc0'
 if(!flat){c.shadowColor='rgba(10,5,3,.9)';c.shadowBlur=30;c.shadowOffsetY=5}
 const theta=-35*Math.PI/180
 c.save();c.translate(-443,0);c.scale(7.2,7.2);c.lineWidth=1.45
 c.beginPath();c.arc(0,0,17,0,2*Math.PI);c.stroke()
 c.beginPath();c.ellipse(0,0,26,7.8,theta,0,2*Math.PI);c.stroke()
 c.globalAlpha=flat?1:.55;c.beginPath();c.moveTo(0,-25);c.lineTo(0,25);c.stroke()
 c.globalAlpha=1;c.beginPath();c.arc(0,0,3,0,2*Math.PI);c.fill();c.restore()
 c.font='264px Artist';c.textAlign='center'
 const m=c.measureText('H')
 c.fillText('HITOSU',199,(m.actualBoundingBoxAscent-m.actualBoundingBoxDescent)/2)
 return canvas.toDataURL()
},flat)
fs.writeFileSync(flat?'flat.png':__dirname+'/mark.png',Buffer.from(url.split(',')[1],'base64'))
}finally{await browser.close()}
})()

