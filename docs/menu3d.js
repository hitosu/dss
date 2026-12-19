import {shards} from './shards.js'
import {nozzle} from './jet.js'

// Keep the lateral baseline small to avoid exposing the back of a baked surface.
// Red holds inverse camera depth, green the support of the foreground pass.
export function diorama(canvas,files){
 const gl=canvas.getContext('webgl2',{alpha:false,antialias:true})
 if(!gl)throw Error('WebGL 2 unavailable')
 const program=gl.createProgram()
 function shader(kind,src){
  const s=gl.createShader(kind)
  gl.shaderSource(s,'#version 300 es\nprecision highp float;precision highp int;\n'+src)
  gl.compileShader(s)
  if(!gl.getShaderParameter(s,gl.COMPILE_STATUS))throw Error(gl.getShaderInfoLog(s))
  gl.attachShader(program,s);gl.deleteShader(s)
 }
 shader(gl.VERTEX_SHADER,`
 layout(location=0) in vec3 center;
 layout(location=1) in vec3 point;
 layout(location=2) in float id;
 uniform vec4 frame;
 uniform vec2 pan;
 uniform float clock;
 uniform int layer;
 uniform sampler2D relief;
 out vec2 uv;
 out float vId,depth;
 void main(){
  vId=id;
  vec2 p;
  float z=0.;
  if(layer==0){
   p=vec2((gl_VertexID<<1)&2,gl_VertexID&2);uv=p;
  }else if(layer==1){
   p=vec2(gl_VertexID%201,gl_VertexID/201)/vec2(200.,113.);
   uv=p;
   z=textureLod(relief,p,0.).r;
  }else if(layer==2){
   vec3 q=point;
   vec3 orig=center+point;
   uv=.5+vec2(.825,-.825)*orig.xy/-orig.z;
   float phase=.83*clock+.61*id;
   float a=.025*sin(phase+.35);
   q.xy=mat2(cos(a),sin(a),-sin(a),cos(a))*q.xy;
   q+=vec3(.08*cos(phase*.76),.22*sin(phase),.16*cos(phase));
   vec3 pos=center+q;
   p=.5+vec2(.825,-.825)*pos.xy/-pos.z;
   z=16./-pos.z;
  }else{
   p=center.xy;uv=point.xy;
   z=16./center.z;
  }
  depth=z;
  vec2 q=(p-.5)*frame.xy+frame.zw-.5;
  q+=pan*(.19+z);
  gl_Position=vec4(q*vec2(2.,-2.),.9-z,1.);
  if(layer==3)gl_Position*=center.z;
 }`)
 shader(gl.FRAGMENT_SHADER,`
 in vec2 uv;
 in float vId,depth;
 uniform sampler2D bg,face,relief,lights,ruby;
 uniform int layer,chapter,pick;
 uniform float clock,hit,drive,flash[13];
 uniform vec3 cycle,touch;
 float crest(float lag){
  float a=touch.z-lag;
  return smoothstep(0.,.095,a)*exp(-3.45*max(0.,a-.14));
 }
 out vec4 color;
 vec3 sampleLight(float i){
  vec2 grid=cycle.yz;
  vec2 guard=.5*grid/vec2(textureSize(lights,0));
  vec2 pos=vec2(mod(i,grid.x),floor(i/grid.x))+clamp(uv,guard,1.-guard);
  return texture(lights,pos/grid).rgb;
 }
 void main(){
  if(layer==0){
   vec2 d=max(-uv,uv-1.);
   vec2 q=1.-abs(1.-abs(uv));
   vec3 c=texture(bg,q).rgb;
   color=vec4(c*(1.-smoothstep(.0,.35,max(d.x,d.y))),1.);
  }else if(layer==1){
   float opacity=texture(relief,uv).g;
   if(opacity<.002)discard;
   vec3 c=texture(face,uv).rgb;
   if(chapter!=1){
    float a=floor(cycle.x),b=min(a+1.,cycle.y*cycle.z-1.);
    vec3 response=mix(sampleLight(a),sampleLight(b),smoothstep(0.,1.,fract(cycle.x)));
    if(chapter==2)c+=response*drive;
    else c+=(response-128./255.)*2.*drive;
   }
   if(chapter==2||(chapter==8&&uv.y<.49)||(chapter==4&&uv.y<.48)){
    vec3 lit=max(c- texture(bg,uv).rgb,0.);
    c+=lit*hit*(chapter==8?.36:.22)*(chapter==2?1.:1.-smoothstep(.34,.48,uv.y));
   }
   // The click travels over the extracted foreground, following its light and depth.
   if(chapter>1 && touch.z<2.6){
    vec2 here=clamp(touch.xy,vec2(.19,.24),vec2(.81,.76));
    float distanceAlong=length((uv-here)*vec2(1.,.56));
    float roll=crest(distanceAlong*1.32);
    vec3 base=texture(face,uv).rgb;
    vec3 delta=max(c-base,vec3(0.));
    if(chapter==2){
     c+=roll*(.58*base+1.3*delta)+.56*crest(.55)*sampleLight(6.);
    }else if(chapter==3){
     // Antenna, gold feed and hot end caps respond in sequence.
     float metal=smoothstep(.14,.64,base.r);
     float amber=smoothstep(.06,.35,base.r-base.b);
     c+=base*(.32*hit+.82*roll)*(.52+metal)+vec3(1.,.64,.22)*amber*(.34*roll+.62*crest(.48));
    }else if(chapter==4||chapter==8){
     float delay=chapter==4?(.96-uv.y):uv.y;
     float wave=crest(.91*(1.-delay)+.32*abs(here.x-uv.x));
     c+=wave*(.47*base+1.24*delta+.34*max(sampleLight(chapter==4?3.:2.)-128./255.,0.));
     c+=roll*base*.31;
    }else if(chapter==5||chapter==6){
     vec2 leftCore=chapter==5?vec2(.375,.64):vec2(.456,.55);
     vec2 rightCore=chapter==5?vec2(.622,.443):vec2(.577,.433);
     vec2 metric=vec2(1.,.5625);
     float dl=length((uv-leftCore)*metric),dr=length((uv-rightCore)*metric);
     float side=smoothstep(-.115,.115,length((here-leftCore)*metric)-length((here-rightCore)*metric));
     float leftPulse=crest(.31*side+.52*dl);
     float rightPulse=crest(.31*(1.-side)+.52*dr);
     float energy=mix(leftPulse,rightPulse,smoothstep(-.15,.15,dl-dr));
     c+=base*(.62*energy+.32*roll)*smoothstep(.07,.42,max(base.r,base.b))*(1.-.65*base);
    }else{
     float wave=crest(abs(uv.x-here.x)*1.46);
     c+=base*wave*1.04+delta*.45*roll;
    }
   }
   color=vec4(c,opacity);
  }else if(layer==2){
   int n=int(vId+.5);
   if(pick==1){color=vec4((vId+1.)/255.,0.,0.,1.);return;}
   vec3 c=texture(ruby,uv).rgb;
   float a=flash[n];
   c*=1.+.09*sin(clock*.83+vId*.61+uv.y*43.)+a*1.9;
   c+=vec3(.48,.044,.14)*a*(.47+c.r);
   color=vec4(c,1.);
  }else{
   // Original FirstContact/jet.py sampling and Track01_R5/print.glsl pulse.
   float n=vId,h=.04+.00128*(n+.5)*(n+.5);
   float sustain=.60+.13*sin(5.*clock-.7*h)+.09*sin(9.*clock-h)+.69*hit;
   vec2 delta=(uv-.5)*6.;
   float radial=length(delta)/(.88+.71*sustain);
   float mass=(.15+1.12*sustain)*exp(-h/(1.45+7.25*sustain));
   float streak=.80+.20*sin(11.*atan(delta.y,delta.x)+h*.71-clock*3.);
   float density=mass*(.044+.00295*n)*pow(max(0.,1.-h*h/97.0225),2.8);
   float total=density*(exp(-radial*radial)*streak+.108*exp(-.3136*radial*radial));
   float hot=density*exp(-2.7556*radial*radial);
   color=vec4((vec3(1.,.33,.035)*total+vec3(1.,.81,.41)*hot)*3.1,1.);
  }
 }`)
 gl.linkProgram(program)
 if(!gl.getProgramParameter(program,gl.LINK_STATUS))throw Error(gl.getProgramInfoLog(program))
 gl.useProgram(program)
 const u=Object.fromEntries(['layer','chapter','frame','clock','hit','drive','cycle','touch','pan','flash','pick'].map(key=>[key,gl.getUniformLocation(program,key)]))
 const textures=['bg','face','relief','lights','ruby'].map((name,i)=>{
  gl.uniform1i(gl.getUniformLocation(program,name),i)
  const tex=gl.createTexture()
  gl.activeTexture(gl.TEXTURE0+i);gl.bindTexture(gl.TEXTURE_2D,tex)
  gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE)
  gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE)
  gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR_MIPMAP_LINEAR)
  return tex
 })
 function upload(i,img){
  gl.activeTexture(gl.TEXTURE0+i);gl.bindTexture(gl.TEXTURE_2D,textures[i])
  gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,gl.RGBA,gl.UNSIGNED_BYTE,img)
  gl.generateMipmap(gl.TEXTURE_2D)
 }
 upload(4,files.contact)
 const ix=[]
 for(let y=0;y<113;y++)for(let x=0;x<200;x++){
  let i=201*y+x
  ix.push(i,i+1,i+201,i+201,i+1,i+202)
 }
 gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER,gl.createBuffer())
 gl.bufferData(gl.ELEMENT_ARRAY_BUFFER,new Uint16Array(ix),gl.STATIC_DRAW)
 const verts=[]
 shards.forEach(([center,points,tris],i)=>{for(const tri of tris)for(const k of tri)verts.push(...center,...points[k],i)})
 const gems=verts.length/7
 nozzle.forEach((quad,i)=>{
  for(const j of [0,1,2,0,2,3])verts.push(...quad[j],j===1||j===2?1:0,j>=2?1:0,0,i*4)
 })
 const vao=gl.createVertexArray()
 gl.bindVertexArray(vao)
 gl.bindBuffer(gl.ARRAY_BUFFER,gl.createBuffer())
 gl.bufferData(gl.ARRAY_BUFFER,new Float32Array(verts),gl.STATIC_DRAW)
 for(let i=0;i<3;i++){gl.enableVertexAttribArray(i);gl.vertexAttribPointer(i,i===2?1:3,gl.FLOAT,false,28,i*12)}
 gl.bindVertexArray(null)
 let tapX=.5,tapY=.5
 let scene=0,x=0,y=0,dx=0,dy=0,pressed=-100,boost=0,phase=0,prev=0
 const fired=new Float32Array(13).fill(-100)
 const flashes=new Float32Array(13)
 canvas.onpointermove=e=>{if(e.pointerType==='mouse'){x=e.clientX/innerWidth-.5;y=e.clientY/innerHeight-.5}}
 canvas.onpointerleave=()=>{x=y=0}
 function drawShards(){
  gl.bindVertexArray(vao);gl.uniform1i(u.layer,2);gl.enable(gl.DEPTH_TEST)
  gl.drawArrays(gl.TRIANGLES,0,gems)
 }
 canvas.onclick=e=>{
  const t=performance.now()/1000
  if(scene===1){
   const r=canvas.getBoundingClientRect()
   const px=Math.floor((e.clientX-r.x)*canvas.width/r.width),py=canvas.height-1-Math.floor((e.clientY-r.y)*canvas.height/r.height)
   const value=new Uint8Array(4)
   gl.enable(gl.SCISSOR_TEST);gl.scissor(px,py,1,1)
   gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT)
   gl.uniform1i(u.pick,1);drawShards()
   gl.readPixels(px,py,1,1,gl.RGBA,gl.UNSIGNED_BYTE,value)
   gl.disable(gl.SCISSOR_TEST);gl.uniform1i(u.pick,0);gl.bindVertexArray(null)
   if(value[0]>0&&value[0]<=13){fired[value[0]-1]=t;render(scene,t*1000);return}
  }
  const rect=canvas.getBoundingClientRect()
  tapX=(e.clientX-rect.x)/rect.width;tapY=(e.clientY-rect.y)/rect.height
  pressed=t
  render(scene,t*1000)
 }
 return render
 function render(k,ms){
  let w=canvas.clientWidth,h=canvas.clientHeight
  if(!w||!h)return
  const scale=Math.min(devicePixelRatio,1680/Math.max(w,h))
  if(canvas.width!==Math.round(w*scale)||canvas.height!==Math.round(h*scale)){
   canvas.width=Math.round(w*scale);canvas.height=Math.round(h*scale)
   gl.viewport(0,0,canvas.width,canvas.height)
  }
  if(scene!==k){
   scene=k;pressed=-100;boost=0;phase=0
   const p='m'+k
   ;['b','a','z','f'].forEach((suffix,i)=>upload(i,files[p+suffix]||files[p+'z']))
  }
  const t=ms*.001,dt=Math.min(.06,t-prev);prev=t
  const pulse=age=>age<0?0:Math.min(1,age*14)*Math.exp(-2.6*age)
  const hit=pulse((t-pressed)*(k===1?1:.62))
  boost+=dt*hit*3.4;phase+=dt
  dx+=(x-dx)*.115;dy+=(y-dy)*.115
  const aspect=w/h,art=k===1?1:16/9
  const sx=Math.min(art*1.78,Math.max(1.04,art/aspect)),sy=sx*aspect/art
  gl.uniform4f(u.frame,sx,sy,.5,k===1?(h<560?.43:.47):k===3?.465:.5)
  gl.uniform3f(u.touch,.5+(tapX-.5)/sx,.5+(tapY-(k===3?.465:.5))/sy,Math.max(0,t-pressed))
  gl.uniform2f(u.pan,(.027*dx+.0035*Math.sin(.57*t))*sx,(.022*dy+.0024*Math.cos(.49*t))*sy)
  gl.uniform1f(u.clock,t);gl.uniform1f(u.hit,hit);gl.uniform1i(u.chapter,k)
  const n=[0,0,13,1,6,1,1,1,5][k],cols=Math.max(1,Math.min(4,n))
  const span=Math.max(n-1,0)
  const rate=k===2?5.3:k===4?2.4:1.7
  const f=(phase+boost)*rate
  const pos=span?Math.min(span-.001,f%span):0
  gl.uniform3f(u.cycle,pos,cols,Math.max(1,Math.ceil(n/cols)))
  let intensity=(.16+.15*Math.sin(phase*2.55)+hit*1.4)*(k===3?2.6:k===6?1.42:1)
  if(span)intensity=(.79+.21*hit)*Math.min(1,2.4*Math.min(pos,span-pos))
  gl.uniform1f(u.drive,intensity)
  gl.disable(gl.DEPTH_TEST);gl.disable(gl.BLEND)
  gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT)
  gl.uniform1i(u.layer,0);gl.drawArrays(gl.TRIANGLES,0,3)
  gl.enable(gl.BLEND);gl.blendFunc(gl.SRC_ALPHA,gl.ONE_MINUS_SRC_ALPHA)
  gl.uniform1i(u.layer,1)
  gl.drawElements(gl.TRIANGLES,ix.length,gl.UNSIGNED_SHORT,0)
  gl.disable(gl.BLEND)
  if(k===1){
   for(let i=0;i<13;i++)flashes[i]=pulse(t-fired[i])
   gl.uniform1fv(u.flash,flashes)
   drawShards()
   gl.disable(gl.DEPTH_TEST);gl.enable(gl.BLEND);gl.blendFunc(gl.ONE,gl.ONE)
   gl.uniform1i(u.layer,3);gl.drawArrays(gl.TRIANGLES,gems,verts.length/7-gems)
   gl.bindVertexArray(null);gl.disable(gl.BLEND)
  }
 }
}
