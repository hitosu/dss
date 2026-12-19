import fs from 'node:fs'
import {initSync,GlslFrontend,ShaderStage} from 'web-naga'
initSync({module:fs.readFileSync('node_modules/web-naga/web_naga_bg.wasm')})
for(const name of process.argv.slice(2))for(const mobile of (['mesh','sky'].includes(name)?[false,true]:[false])){
 let src=fs.readFileSync('tmp/'+name+'.glsl','utf8')
 if(mobile){
  const patch=(a,b)=>{if(!src.includes(a))throw Error('Mobile variant missing '+a);src=src.replace(a,b)}
  if(name==='mesh')patch('l<8;l++','l<4;l++')
  else{
   patch('shot==10?14:shot==9?8:6','shot==10?9:shot==9?6:4')
   patch('step8=(hi-lo)/40.','step8=(hi-lo)/28.')
   patch('k<40;k++','k<28;k++')
  }
 }
 try{
 const f=GlslFrontend.new(), m=f.parse(src,ShaderStage[name==='lights'?'Compute':name.endsWith('Vert')?'Vertex':'Fragment'])
 const code=m.to_wgsl()
 fs.writeFileSync('first/assets/'+name+(mobile?'.mobile':'')+'.wgsl','diagnostic(off, derivative_uniformity);\n'+code)
 console.log(name,code.length)
 }catch(e){console.error(name,String(e).slice(0,650));let pos=Number(String(e).match(/start: (\d+)/)?.[1]);if(pos)console.log(src.slice(pos-100,pos+110));process.exitCode=1}
}



