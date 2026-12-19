uniform float beamPower,retained;
float ga(float s){return exp(-s*s);}
vec2 sheet(){return (gl_FragCoord.xy-vec2(1920.,1080.))/1920.;}
float hash(vec2 q){
 vec3 p=fract(q.xyx*vec3(.137,.1031,.0973));
 p+=dot(p,p.yzx+33.33);
 return fract((p.x+p.y)*p.z);
}
// Projected phase of the two distant jets. Material intensity is supplied by pulsar.py.
const float D=1.08603676;
uniform float spinPhase;
vec2 beacon(){return vec2(.54,.316);}
#ifdef BELT
float azimuth(){return spinPhase-atan(beacon().x/1.55);}
#else
float azimuth(){return spinPhase-atan(beacon().x/D);}
#endif
uniform sampler2D mist,haloMap;
vec3 mineralHalo(vec2 uv){
 vec3 halo=vec3(0.);
 for(int i=0;i<12;i++){
    float a=2.39996*float(i);
    vec2 offset=vec2(cos(a),sin(a))*vec2(.00125,.00222)*(float(i)+.5);
    halo+=textureLod(haloMap,uv+offset,0.).rgb;
 }
 return halo*.051+textureLod(haloMap,uv,0.).rgb*.19;
}
vec3 dustLight(vec2 p,float depth){
 vec4 bins=textureLod(mist,clamp(.5+p*vec2(.5,.88888889),.001,.999),0.);
 vec4 part=clamp((depth-vec4(0.,8.,16.,32.))/vec4(8.,8.,16.,32.),0.,1.);
 float light=dot(bins,part);
 vec3 colour=mix(vec3(.18,.46,.92),vec3(.51,.92,1.),smoothstep(.0,1.1,light));
 return colour*(1.-exp(-1.5*light))*(.84+.09*hit+.07*treble);
}
