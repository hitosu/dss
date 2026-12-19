uniform mat3 view,solar;
uniform vec3 eye,anchor,sun;
uniform float lens,t,night,shadowSpan,age;
uniform int shot;
uniform float hit19;
uniform sampler2D irisMap,nacre,shell,sky,wall,fiber,salt,moon,neb,cloud,rock;
uniform sampler2DShadow shadows;
uniform float notes[14];
const float pi=3.14159265;
float sat(float x){return clamp(x,0.,1.);}
float g(float x){return exp(-x*x);}
float hash(vec2 p){vec3 d=fract(vec3(p.xyx)*.1031);d+=dot(d,d.yzx+33.33);return fract((d.x+d.y)*d.z);}
vec3 flame=vec3(1.,.315,.054),ice=vec3(.042,.71,1.);
vec3 hue(float a){return mix(flame,ice,clamp(a,0.,1.));}
vec3 haze(){return mix(vec3(.99,.5,.26),vec3(.074,.065,.18),night);}
uniform vec3 dayStar, mainMoon, secondMoon;
uniform mat3 lunarFrame;
uniform float lunar;
uniform sampler2DShadow moonShadows;
float occlusion20(sampler2DShadow map,mat3 basis,vec3 P){
 vec3 c=basis*(P-anchor);
 vec2 u=c.xy*(.5/shadowSpan)+.5;
 float edge=max(abs(u.x-.5),abs(u.y-.5));
 if(edge>.499)return 1.;
 float vis=texture(map,vec3(u,.4995-.0105*c.z));
 return mix(vis,1.,smoothstep(.435,.499,edge));
}
float shade8(vec3 P){
 float day=lunar<1.?occlusion20(shadows,solar,P):1.;
 float byMoon=lunar>0.?occlusion20(moonShadows,lunarFrame,P):1.;
 return mix(day,byMoon,lunar);
}
vec2 globe(vec3 n){return vec2(.5+atan(n.z,n.x)/(2.*pi),.5+asin(clamp(n.y,-1.,1.))/pi);}
vec2 tile(vec2 p){return .01+.98*abs(2.*fract(.5*p)-1.);}
// Integrate windblown sand up to the first visible surface.
vec3 light17(vec3 pt,vec3 N,vec3 V,float gloss);
vec3 wind18(vec3 col,vec3 D,float dist){
 if(shot<8||shot>14)return col;
 bool lowView=shot==9||shot==10;
 // The camera can be inside the drifting layer. Keep the rising
 // half-rays too, up to the same density falloff as descending rays.
 float ceiling=lowView?2.57:1.76;
 if(min(eye.y,eye.y+D.y*dist)>=ceiling)return col;
 // Clip the sightline against the whole drifting layer, including uphill
 // views from the crystal. A soft top prevents a seam at the horizon.
 float lo=0.,far=min(dist,lowView?46.:56.);
 if(D.y<-.00001)lo=max(0.,(eye.y-ceiling)/(-D.y));
 if(D.y>.00001)far=min(far,(ceiling-eye.y)/D.y);

 if(far<=lo)return col;
 float dust=0.,moment=0.,visibility28=0.;
 int steps=shot==10?14:shot==9?8:6;
 for(int i=0;i<steps;i++){
  float u=(float(i)+.5)/float(steps);
  vec3 w=eye+D*mix(lo,far,u);
  vec2 v=w.xz-vec2(2.72,.51)*t-vec2(.72,.14)*w.y;
  vec2 q=vec2(.96*v.x+.19*v.y,v.y-.19*v.x);
  float billow=textureLod(cloud,tile(q*vec2(.025,.067)+.24),2.4).r;
  q.y+=.12*sin(q.x*1.3+.43*t)+.37*w.y;
  float lace=textureLod(cloud,tile(q*vec2(.109,.36)+.073*t),2.8).r;
  float top=.14+.7*billow+.24*lace;
  float gradient=1.-smoothstep(lowView?1.24:.83,lowView?2.56:ceiling,w.y);
  float mass=gradient*6./float(steps)*g(w.y/top)*(.24+lace*1.5)*smoothstep(.058,.62,billow+.17*lace);
  dust+=mass;moment+=mass*u;
  visibility28+=mass*shade8(w);
 }
 vec3 ochre=mix(vec3(1.28,.64,.349),vec3(.182,.117,.245),night);
 // Sample the same incident light as the ground at the plume's centroid.
 if(shot>=13&&dust>.00001){
  vec3 center=eye+D*mix(lo,far,moment/dust);
  vec3 spill=light17(center,vec3(0,1,0),-D,0.);
  ochre+=.91*spill/(1.+.42*spill);
 }
 // Only distant suspended dust here. Moving low gusts have their own depth.
 ochre*=.38+.62*visibility28/max(.0001,dust);
 return mix(col,ochre,1.-exp(-dust*(lowView?.049:.026)*min(far-lo,8.)));
}
vec3 foggy(vec3 col,float z){
 float f=1.-exp(-max(0.,z-6.)*.017);
 return mix(col,haze(),f);
}
