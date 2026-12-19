uniform sampler2D veil,clouds,atlas,sea,film,plate,halo,moonMap;
uniform sampler2DShadow keyMap,sunMap;
uniform vec3 hot,cold,hue,eye,starDir;
uniform vec2 source;
uniform mat3 view,keyF,sunF;
uniform float u,t,dt;
uniform vec4 beat,moon;
uniform float slope,transit;
uniform int shot;
const float pi=3.14159265;
const vec3 ice=vec3(.24,.72,1.);
const vec2 res=vec2(3840,2160);
const vec2 screen=vec2(2.,1.125);
float ga(float a){return exp(-a*a);}
float sat(float a){return clamp(a,0.,1.);}
float h(vec2 p){vec3 q=fract(p.xyx*vec3(.1031,.11369,.13787));q+=dot(q,q.yzx+19.19);return fract((q.x+q.y)*q.z);}
mat2 turn(float a){float c=cos(a),s=sin(a);return mat2(c,s,-s,c);}
uniform float pulseScale,beamPower;
float pulse(){return beamPower*pulseScale*transit;}
vec3 proj(vec3 P,bool mainStar){
 vec3 q=mainStar?sunF*(P-eye-vec3(0.,0.,24.)):keyF*(P-vec3(0,0,52));
 return mainStar?vec3(.5+q.xy/128.,.5-q.z/292.):vec3(.5+q.xy/136.,.5-q.z/126.);
}
vec2 holeCentre(){return vec2(.23-.46*u,.04);}
float horizon(){return .168+.066*u;}
float discAngle(){return .29-.24*u;}
float discPower(){return .8+.30*beat.x+.12*beat.w;}
vec3 ink(vec2 uv){
 vec4 c=textureLod(film,uv,0.);
 vec3 raw=c.rgb;
 float dz=0.;vec2 facing=vec2(0.);
 for(int i=0;i<4;i++){
    vec2 d=vec2(i==0?1:i==1?-1:0,i==2?1:i==3?-1:0);
    float z=textureLod(film,uv+1.4*d/res,0.).a;
    dz=max(dz,z-c.a);
    if(shot==36)facing+=d*smoothstep(.08,.34,(z-c.a)/max(.1,c.a));
 }
 float border=smoothstep(.012,.065,dz/max(.1,c.a));
 raw=mix(raw,vec3(.012,.009,.036),border*.86*(1.-smoothstep(.45,1.45,max(raw.x,max(raw.y,raw.z)))));
 if(shot==36&&c.a<109.){
    vec2 offset=((uv-.5)*screen-holeCentre())/horizon();
    vec2 dir=turn(discAngle())*vec2(-1.85,.33)-offset;
    float lit=sat(dot(facing,dir)/max(.12,length(dir)));
    float strength=.54/(1.+.22*dot(offset,offset));
    raw+=vec3(1.,.41,.125)*discPower()*lit*strength;
 }
 vec3 g=textureLod(halo,uv,1.4).rgb*.24+textureLod(halo,uv,3.1).rgb*.32+textureLod(halo,uv,4.6).rgb*.35+textureLod(halo,uv,5.9).rgb*.46;
 vec3 col=raw+g;

 col=min(col,.64)+.36*(1.-exp(-max(vec3(0.),col-.64)/.42));
 return clamp(col,0.,1.);
}

