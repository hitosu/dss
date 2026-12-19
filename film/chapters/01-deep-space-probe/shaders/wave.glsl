// A clear moving lens in front of the *distant* scene. Nearer silhouettes
// are excluded at both ends of the sample and keep their drawn linework.
uniform sampler2D imageTex,zTex,layers;
uniform vec4 sourceWave;
uniform vec3 echoes;
uniform int mode,measure;
layout(std430,binding=1) buffer Stats{uint inside,visible,moved,delta;};
float depthAt(vec2 p){float id=textureLod(layers,p,0.).a;if(id>.005&&id<.927)return 0.;return .1/max(.0001,1.-textureLod(zTex,p,0.).r);}
vec3 ink(vec2 st){
 vec3 raw=textureLod(imageTex,st,0.).rgb;
 const vec2 screen=vec2(2.,1.125);
 vec2 diff=(st-.5)*screen-sourceWave.xy;
 float r=length(diff);
 vec2 n=diff/max(.000001,r);
 float bend=0.,roll=0.,glint=0.,shadow=0.;
 bool sampleFront=false;
 for(int k=0;k<3;k++){
    float age=echoes[k];
    if(age<0.||age>.77)continue;
    float radius=sourceWave.w*.68+.075*(1.-exp(-age*22.))+age*(mode>=11?.52:.39);
    float width=.019+.036*radius;
    float d=(r-radius)/width;
    if(abs(d)>3.45)continue;
    float attack=exp(-pow(abs(age-.0833333)*14.,2.));
    float strength=(1.-smoothstep(.13,.77,age))*(.61+.39*attack);
    float a=exp(-d*d)*strength;
    bend+=a*(.018+.011*attack+.008*d);
    roll+=a*.0125;
    shadow+=strength*exp(-pow(abs(d+.69)*2.,2.));
    glint+=strength*exp(-pow(abs(d-.21)*3.6,2.));
    sampleFront=sampleFront||(measure>0&&abs(age-.0833333)<.001&&abs(d)<.61);
 }
 if(sampleFront)atomicAdd(inside,1u);
 if((bend<.00002&&glint<.001)||depthAt(st)<sourceWave.z)return raw;
 if(sampleFront)atomicAdd(visible,1u);
 vec2 shift=(-n*min(.54*r,bend)+vec2(-n.y,n.x)*roll)/screen;
 vec2 pt=clamp(st+shift,.0002,.9998);
 float accept=step(sourceWave.z,depthAt(pt))*step(sourceWave.z,depthAt(mix(st,pt,.5)));
 vec3 glass=textureLod(imageTex,pt,0.).rgb;
 float lum=dot(glass,vec3(.2126,.7152,.0722));
 glass*=1.+.29*glint-.28*shadow;
 // A weak, neutral reflection from the local sky keeps a dark sky legible.
 glass+=glint*(.061+.047*lum)*mix(vec3(.73,.86,.94),raw,.31);
 vec3 answer=mix(raw,glass,accept);
 if(sampleFront){
   float distancePx=length(shift*vec2(3840.,2160.))*accept;
   if(distancePx>8.)atomicAdd(moved,1u);
   atomicAdd(delta,uint(255.*max(max(abs(raw.r-answer.r),abs(raw.g-answer.g)),abs(raw.b-answer.b))));
 }
 return min(answer,vec3(1.));
}
#ifndef PACK
in vec2 uv;out vec4 frag;
void main(){frag=vec4(ink(uv),1.);}
#endif
