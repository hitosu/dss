@group(0) @binding(0) var<uniform> u:array<vec4f,76>;
@group(0) @binding(1) var samp:sampler;
@group(0) @binding(2) var night:texture_2d<f32>;
@group(0) @binding(3) var waves:texture_2d<f32>;
@group(0) @binding(4) var metal:texture_2d<f32>;
@group(0) @binding(5) var enamel:texture_2d<f32>;
const tip=vec3f(0,17.728,10.63);
const mint=vec3f(.14,1,.92);
const gold=vec3f(1,.34,.085);
fn eye()->vec3f{
 let a=-.72+.14*u[0].z;
 return vec3f(sin(a)*u[0].w,u[0].y,cos(a)*u[0].w);
}
fn basis()->mat3x3f{
 let f=normalize(vec3f(1.,11.5-8.7*u[0].z,1.)-eye());
 let r=normalize(cross(f,vec3f(0,1,0)));
 return mat3x3f(r,cross(r,f),f);
}
fn project(p:vec3f)->vec4f{
 let v=transpose(basis())*(p-eye());
 let f=1.45-.48*u[0].z*u[0].z;
 return vec4f(v.xy*vec2f(f,-1.77778*f),v.z-.04,v.z);
}
fn g(v:f32)->f32{return exp(-v*v);}
fn voice()->vec3f{return u[3].x*gold+u[3].y*mint+u[3].z*vec3f(1,.62,.24);}
@group(0) @binding(6) var moon:texture_2d<f32>;
@group(0) @binding(7) var gas:texture_2d<f32>;
fn vault(v:vec3f,t:f32)->vec3f{
 let h=v.y;
 let a=atan2(v.x,-v.z);
 let uv=vec2f(.5+.38*sin(a*.71)*(1.-smoothstep(2.30,3.141593,abs(a)))+.06*cos(a),clamp(h*1.87,.003,.996));
 var c=mix(textureSampleLevel(night,samp,uv,0.).rgb,vec3f(.052,.123,.21),smoothstep(.51,.91,h))*vec3f(.24,.25,.486)+vec3f(.012,.010,.057);
 let grid=vec2f(a,asin(min(h,.999)))*233.;
 let seed=fract(sin(dot(floor(grid),vec2f(43.51,11.52)))*18001.);
 c+=vec3f(.64,.88,1.)*smoothstep(.953,1.,seed)*g(length(fract(grid)-.5)*8.)*.68;
 let m=normalize(vec3f(.255,.247,-1.));
 if(dot(m,v)>.94){
  let rt=normalize(cross(m,vec3f(0,1,0)));
  let q=vec2f(dot(v,rt),dot(v,cross(rt,m)))/.154;
  let r=length(q);
  let n=vec3f(q,sqrt(max(0.,1.-dot(q,q))));
  let rock=textureSampleLevel(moon,samp,vec2f(.5+atan2(n.x,n.z)/6.283,.5+asin(clamp(n.y,-1.,1.))/3.14159),1.).rgb;
  let phase=max(dot(n,normalize(vec3f(-.84,.41,.08))),0.);
  c=mix(c,vec3f(.08,.105,.17)+rock*(.27+1.54*phase)*vec3f(.87,.71,.54),.9*(1.-smoothstep(.995,1.004,r)));
  c+=vec3f(.93,.74,.48)*g((r-.997)*62.)*(.08+.65*phase);
 }
 let neb=textureSampleLevel(gas,samp,vec2f(.5+.45*sin(a),.16+.7*h),1.).rgb;
 c+=neb*neb*.16*smoothstep(.04,.26,h);
 let x=a+.03*t;
 let lane=h-.24-.14*sin(3.*x)-.071*sin(7.*x+.4);
 let curtain=textureSampleLevel(waves,samp,vec2f(x*.68,lane*.026+t*.001),1.).r;
 c+=mix(mint,vec3f(.82,.37,1.),.5+.5*sin(4.*x))*.46*(1.-smoothstep(152.,165.,t))*(.09+.45*curtain*curtain)*g(lane*6.);
 if(h<.13){
  for(var i=0;i<3;i++){
   let j=f32(i);
   let b=sin(a)*.4+.23*cos(a*2.)+.28*j;
   var ridge=.0;
   var f=.18;
   var amp=.034;
   for(var k=0;k<5;k++){
    ridge+=amp*textureSampleLevel(waves,samp,vec2f(b*f,.15*j+.14),.0).r;
    amp*=.55;f*=2.6;
   }
   let rim=(.48+.92*abs(sin(3.*a+j)))*ridge-j*.009;
   c=mix(vec3f(.060,.055,.137)-.011*j,c,smoothstep(rim-.001,rim+.001,h));
  }
 }
 return c+vec3f(.045,.067,.12)*g(h*43.);
}
@fragment fn lake(@location(0) uv:vec2f)->@location(0) vec4f{
 let q=(uv-.5)*vec2f(1.77778,1.);
 let t=u[0].x;
 let ray=basis()*normalize(vec3f(q*1.125,1.45-.48*u[0].z*u[0].z));
 let st=eye().xz+ray.xz*(eye().y/max(.0001,-ray.y));
 let swell=textureSampleLevel(waves,samp,st*.024+vec2f(.004*t,0),1.).rgb;
 let water=smoothstep(.0,.018,-ray.y);
 let bend=(swell.rg-.5)*vec2f(.006,.013)*water;
 let sky=vault(normalize(vec3f(ray.x+bend.x,abs(ray.y-bend.y),ray.z)),t+165.);
 let r=length(st);
 var c=mix(sky,sky*vec3f(.80,.86,.90)+vec3f(.023,.029,.046)*(.38+swell.b),water);
 let wetRay=normalize(vec3f(ray.x+bend.x,abs(ray.y-bend.y),ray.z));
 let moonMask=smoothstep(.982,.993,dot(wetRay,normalize(vec3f(.255,.247,-1.))));
 c+=water*moonMask*vec3f(.024,.000,.014)*(.31+swell.g);
 let p=project(tip);
 let d=q-p.xy/p.w*vec2f(.88889,-.5);
 c+=voice()*(2.3*g(length(d)*87.)+.47*g(length(d)*20.)+.71*g(d.y*500.)*g(d.x*8.));
 for(var i=0;i<8;i++){
  let j=f32(i);
  let tone=u[1+i/4][i%4];
  let k=j/7.;
  let color=mix(vec3f(1.,.58,.22),vec3f(.14,.86,1.),smoothstep(0.,.72,k));
  let h=d.y;
  let x=d.x-h*(-.87+1.95*k+.19*sin(6.*h-.31*(t+165.)+2.*k))-.43*h*h;
  let dist=x/max(.003,.004+.014*h);
  let band=g(dist)+.21*g(.23*dist);
  let fine=.52+.48*textureSampleLevel(waves,samp,vec2f(h*16.+t*17.,k*18.)*.03,1.).r;
  c+=color*tone*2.91*band*fine*smoothstep(-.018,.06,h)*(1.-smoothstep(.44,.99,h));
  c+=color*water*tone*.07*g((r-10.-j*2.6-sin(atan2(st.x,st.y)*4.+j+t))*.86);
 }
 // Preserve the grazing horizon and let foreground ripples catch the moving sky.
 let low=smoothstep(.012,.13,-ray.y);
 let lift=smoothstep(.38,.90,u[0].z);
 c*=mix(vec3f(1.),mix(vec3f(.76,.64,.75),vec3f(.94,.80,.86),lift),low);
 c+=low*lift*vec3f(.093,.069,.098)*swell.r;
 c*=1.-.093*(1.-lift)*smoothstep(.035,.15,ray.y);
 return vec4f(c,1.);
}
struct V{@builtin(position) pos:vec4f,@location(0) P:vec3f,@location(1) N:vec3f,@location(2) m:f32,@location(3) mirror:f32}
@vertex fn vs(@location(0) p:vec3f,@location(1) n:vec3f,@location(2) m:f32,@builtin(instance_index) id:u32)->V{
 var q=p;
 if(id==1u){
  q.y=-p.y;
  q.x+=.047*sin(p.y*37.+u[0].x*1.3+p.x*.7);
 }
 return V(project(q),p,n,m,f32(id));
}
@fragment fn tower(in:V)->@location(0) vec4f{
 let n=normalize(in.N);
 let p=in.P;
 let v=normalize(eye()-p);
 let pos=p.xz*.14+p.y*vec2f(.056,.103);
 let a=textureSample(metal,samp,pos).rgb;
 let b=textureSample(enamel,samp,pos*.6).rgb;
 let lamp=tip-p;
 let key=normalize(vec3f(-.71,.32,-.7));
 var c=mix(a,b,.62)*vec3f(.30,.36,.61)*(.16+.72*abs(dot(n,key)));
 c+=vec3f(.49,.68,1.)*pow(abs(dot(n,normalize(key+v))),35.)*.4;
 c+=voice()*(.2+.8*abs(dot(n,normalize(lamp))))*30./(4.+dot(lamp,lamp));
 if(in.m>2.5&&in.m<4.5){c+=mint*.33+voice()*2.;}
 if(in.m>7.5){c*=.36;}
 // Reconstruct dish space using the same pivot and elevation as lake8.py.
 let delta=p-vec3f(0,11.5,0);
 let radial=length(vec2f(p.x,dot(delta.yz,vec2f(-cos(.53),sin(.53)))));
 let inside=abs(dot(delta.yz,vec2f(sin(.53),cos(.53)))-1.07-.036*radial*radial)<.29;
 if(inside && radial<10.13){
  c*=vec3f(.22,.26,.34);
  c+=vec3f(.022,.026,.04)*(.4+.6*g(sin(radial*3.1)*6.));
  for(var k=0;k<8;k++){
   let intensity=u[1+k/4][k%4];
   let tint=mix(vec3f(1.,.79,.41),vec3f(.07,.92,1.),smoothstep(0.,4.,f32(k)));
   let distance=radial-2.1- .73*f32(k);
   c+=tint*intensity*(1.85*g(distance*5.8)+.22*g(distance*2.));
  }
  c+=voice()*.035;
 }
 if(in.m>9.5 && in.m<18.){
  let k=clamp(i32(round(in.m))-10,0,7);
  c+=mix(vec3f(1.,.52,.17),mint,f32(k)/7.)*u[1+k/4][k%4]*2.5;
 }
 c+=voice()*(3.9*g(length(lamp)*2.)+.38*g(length(lamp)*.43));
 if(in.m>19.5){
  let leaf=select(vec3f(.026,.012,.023),vec3f(.15,.22,.10),in.m>20.5);
  c=leaf*(.45+.85*abs(dot(n,key)))*(.55+b.g)+.009*voice();
 }
 if(in.mirror>.5){
  let rip=textureSampleLevel(waves,samp,in.pos.xy*vec2f(.002,.023)+u[0].x*.004,1.).g;
  c=c*vec3f(.70,.66,.89)*(.65+.61*rip)+vec3f(.044,.044,.084);
 }
 return vec4f(c,1.);
}
