const fs = require('node:fs')
const path = require('node:path')
const {pathToFileURL} = require('node:url')
const repo = path.resolve(__dirname, '../../..')
const {chromium} = require(require.resolve('playwright-core', {paths:[path.join(repo,'web/exporters')]}))
const out = path.join(repo, 'build', 'YouTube')
const root = process.argv[2]
const url = p => pathToFileURL(p).href
const photo = url(root ? path.resolve(root,'Covers/Tracks/Work/art1_19.png')
                       : path.join(repo,'docs/stills/a1.webp'))
const artwork = (name,x,y,w,h) => {
  const file = name === 'mark' ? '../Orbit/mark.png' : name+'.svg'
  // The orbital mark includes transparent margins in the album master.
  if(name==='mark'){w*=1.94;h=w/4.8;x-=w*.24;y-=h*.108}
  return '<img src="'+url(path.join(__dirname,file))+'" style="left:'+x+'px;top:'+y+'px;width:'+w+'px;height:'+h+'px">'
}
function title(x,y,w) {
  const h = w*.072
  return artwork('deep-space',x,y,w*.81,h)+artwork('surveillance',x,y+h*1.12,w,h)
}
const name = 'HITOSU-DSS-YouTube' + (root ? '' : '-draft')
const shade = 'linear-gradient(140deg,rgba(1,5,16,.82),transparent 53%)'
const layout = artwork('mark',59,40,196,41)+artwork('dss',57,136,395,100)+title(58,255,534)
async function render(){
  fs.mkdirSync(out,{recursive:true})
  const browser = await chromium.launch({channel:'chrome'})
  try {
    const page = await browser.newPage({viewport:{width:1280,height:720},deviceScaleFactor:root?3:1})
    const html = '<!doctype html><style>body{margin:0;background:#060818}img{position:absolute;filter:drop-shadow(0 2px 7px #05051899)}.photo,div{position:absolute;inset:0;width:100%;height:100%;object-fit:cover;filter:none}</style><img class="photo" src="'+photo+'"><div style="background:'+shade+'"></div>'+layout
    const file = path.join(out,name+'.html')
    fs.writeFileSync(file,html)
    await page.goto(url(file))
    await page.evaluate(()=>Promise.all(Array.from(document.images,i=>i.decode())))
    const target=path.join(out,name+'.jpg')
    await page.screenshot({path:target,quality:96})
    console.log(target)
  } finally {await browser.close()}
}
render().catch(error=>{console.error(error);process.exitCode=1})
