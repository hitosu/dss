@group(0) @binding(0) var<uniform> tick:vec4f;
@group(0) @binding(1) var sm:sampler;
@group(0) @binding(2) var oldSky:texture_2d<f32>;
@group(0) @binding(3) var newSky:texture_2d<f32>;
const wh=vec2f(3840.,2160.);
const destination=vec2f(2956.,473.);
fn anchor(t:f32)->vec2f{return vec2f(2632.,1099.)-vec2f(.39,.44)*44.*(1.-t);}
fn progress(t:f32)->f32{return smoothstep(.02,.91,t);}
fn velocity(t:f32)->f32{return smoothstep(.23,.79,t)*(1.-smoothstep(.78,1.,t));}
@fragment fn jump(@location(0) uv:vec2f)->@location(0) vec4f{
 let t=tick.x;let m=progress(t);let a=.219*m;
 let rot=mat2x2f(cos(a),-sin(a),sin(a),cos(a));
 let star=anchor(t);let aim=mix(star,destination,m);
 let d=vec2f(uv.x,1.-uv.y)*wh-aim;
 let z=1.+.67*m+3.1*pow(t,4.);
 let speed=velocity(t);
 var c=vec3f(0);
 for(var k=0;k<19;k++){
  let p=(star+rot*d/(z*(1.+.31*speed*(f32(k)/18.-.5))))/wh;
  c+=textureSampleLevel(oldSky,sm,vec2f(p.x,1.-p.y),0.).rgb/19.;
 }
 let r=length(d)/2160.;
 let blend=smoothstep(.68,1.012,t+.05*min(1.,r*1.4));
 let p=(destination+d/(1.+.52*(1.-smoothstep(.67,1.,t))))/wh;
 c=mix(c,textureSampleLevel(newSky,sm,p,0.).rgb,blend);
 return vec4f(c+vec3f(.44,.61,.82)*speed*(.52*exp(-7.*r)+.48*exp(-23.*r)),1);
}
struct Trail{@builtin(position) pos:vec4f,@location(0) power:f32,@location(1) side:f32}
fn hash(x:f32)->f32{return fract(sin(x)*4124.72);}
@vertex fn streak(@builtin(vertex_index) k:u32,@builtin(instance_index) index:u32)->Trail{
 let t=tick.x;let id=f32(index)+11.;let aim=mix(anchor(t),destination,progress(t));
 let a=6.2831853*hash(id*7.);let dir=vec2f(cos(a),sin(a));
 let speed=velocity(t);let edge=f32(k%2);let side=2.*f32(k/2)-1.;
 let z=1.1+5.2*hash(id*11.)-5.4*t*t+edge*(.015+.49*speed);
 let rad=(.1+1.8*hash(id*3.))/max(.04,z);
 let p=aim+dir*(1180.*rad)+vec2f(-dir.y,dir.x)*side*(1.+2.6*rad);
 let power=speed*(1.-.91*edge)*(.18+.72*hash(id*14.))*smoothstep(.04,.22,rad)*smoothstep(.05,.19,z);
 return Trail(vec4f(p*2./wh-1.,0,1),power,side);
}
@fragment fn trail(i:Trail)->@location(0) vec4f{return vec4f(vec3f(.94,.92,.89)*i.power*exp(-4.*i.side*i.side),0);}

