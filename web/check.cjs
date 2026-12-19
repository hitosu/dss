// Run from the repository root. Requires Chrome and playwright-core.
const {chromium} = require(require.resolve('playwright-core',{paths:[__dirname+'/exporters']}))
const {spawn} = require('node:child_process')
const server = spawn('python',['-m','http.server','8743','--protocol','HTTP/1.1','--bind','127.0.0.1','--directory','docs'],{stdio:'ignore'})
async function test() {
 const browser = await chromium.launch({channel:'chrome',args:['--enable-gpu']})
 try {
  for(const id of (process.argv.length>2 ? process.argv.slice(2).map(Number) : [1,2,3,4,5,6,7,8])){
   const p=await browser.newPage({viewport:{width:960,height:540}})
   p.setDefaultTimeout(90000)
   const errors=[]
   p.on('pageerror',e=>errors.push(e.message))
   p.on('response',r=>{if(r.status()>=400)errors.push(r.url())})
   try{
    await p.goto('http://127.0.0.1:8743/')
    await p.click('#browse')
    await p.click('#choices button:nth-child('+id+')')
    await p.waitForFunction(()=>!document.querySelector('#start').disabled,null,{timeout:90000})
    await p.click('#start')
    await p.waitForFunction(n=>+document.querySelector('#number').textContent===n && +document.querySelector('#seek').value>5,id,{timeout:30000})
    if(errors.length)throw Error(errors.join(' '))
    console.log(id,await p.innerText('#caption'),'OK')
   }catch(e){
    console.error(id,errors,(await p.innerText('#progress')).slice(0,500),e.message)
    process.exitCode=1
   }finally{await p.close()}
  }
 }finally{await browser.close()}
}
test().finally(()=>server.kill())


