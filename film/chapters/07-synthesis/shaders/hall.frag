#version 430
in vec3 pos,local;in float visibility;
flat in float type,seed;
uniform sampler2D paint;
uniform float clock,mag,beat;
out vec4 frag;
float dust(vec2 v){return dot(texture(paint,.01+.48*(1.-abs(2.*fract(.5*v)-1.))).rgb,vec3(.17,.68,.15));}
float sq(float x){return x*x;}
void main(){
 vec3 view=normalize(vec3(0,0,2.381/mag)-pos);
 vec3 n=normalize(cross(dFdx(pos),dFdy(pos)));
 if(dot(n,view)<0.)n=-n;
 vec3 light=normalize(vec3(.48,.74,.41));
 float t=clock-250.;
 vec2 st=local.xy+.24*local.z+seed;
 float grain=dust(st*1.7+.031*t);
 float wisps=dust(st*.66+.11*grain-.015*t);
 float rim=pow(1.-max(0.,dot(view,n)),2.);
 float glint=pow(max(dot(n,normalize(light+view)),0.),38.);
 float key=max(dot(n,light),0.);
 float shade=.12+.88*key;
 float alpha=1.;
 vec3 col=vec3(.032,.38,.48);
 vec3 shine=vec3(.17,.95,1.);
 float emission=.04;
 if(type==6.){
  float strand=local.x;
  float knot=pow(.5+.5*sin(strand*122.+3.*seed),6.);
  float wave=pow(.5+.5*cos(strand*12.-t*2.4+seed),12.);
  float amber=smoothstep(.83,.96,fract(seed*.94));
  col=mix(vec3(.029,.31,.41),vec3(.56,.135,.029),amber);
  shine=mix(vec3(.056,.61,.89),vec3(1.,.43,.086),amber);
  emission=(.04+.12*grain+.23*knot+.66*wave*(.6+beat))*(.28+.72*key);
  rim*=.62;
  alpha=.88;
 }else if(type==7.){
  float patch7=dust(st*1.8+wisps*.14);
  col=mix(vec3(.054,.029,.12),vec3(.84,.16,.039),patch7);
  shine=vec3(1.,.38,.073);
  emission=.12*grain+.73*patch7*wisps+.17*rim;
 }else if(type==8.){
  shine=vec3(1.,.51,.14);
  col=vec3(.59,.18,.05);
  emission=.4*wisps+.06;
  alpha=.83;
 }else{
  shine=mix(vec3(.11,.76,.95),vec3(1.,.58,.13),step(.62,fract(seed)));
  col=shine*.7;
  alpha=.32+.62*rim+.31*grain;
  emission=.49+1.13*grain;
 }
 float att=.19+.81*smoothstep(-2.4,.35,pos.z*mag);
 vec3 rgb=col*shade*(.65+.89*wisps+.29*grain)+shine*(emission+(.23+.47*wisps)*rim)+vec3(.77,1.,1.)*glint*.61;
 alpha=clamp(alpha,0.,1.)*visibility;
 if(alpha<.004)discard;
 frag=vec4(rgb*att*alpha,alpha);
}

