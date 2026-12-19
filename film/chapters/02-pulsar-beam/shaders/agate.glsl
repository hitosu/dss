// Solid-angle illumination from both exposed strata, tested against the
// walls and suspended stones. All positions are local to the cleft.
uniform mat3 rotation;
uniform vec4 vents[18];
uniform sampler2DShadow ventDepth;
uniform int shot;
float ventVisibility(vec3 delta,float z,int i){
 vec2 uv=.5+.1325*delta.xz/z;
 if(any(greaterThan(abs(uv-.5),vec2(.496))))return 0.;
 vec2 cell=vec2(i%6,i/6);
 vec2 size=vec2(6.,3.);
 float ref=1.-.006/max(.006,z-.0035);
 float sum=0.;
 for(int k=0;k<4;k++){
    float a=float(k)*1.570796+.44;
    sum+=texture(ventDepth,vec3((cell+uv+.0018*vec2(cos(a),sin(a)))/size,ref));
 }
 return sum*.25;
}
vec3 ventLight(vec3 normal,float pat){
 vec3 localN=normal*rotation;
 vec3 view=-normalize(P)*rotation;
 vec3 sum=vec3(0.);
 for(int i=0;i<18;i++){
   vec4 l=vents[i];
   vec3 delta=v-l.xyz;
   float depth=-delta.y*l.w;
   if(depth<.015)continue;
   float d2=dot(delta,delta);
   vec3 L=-delta*inversesqrt(d2);
   float nd=max(0.,dot(localN,L));
   if(nd<=.001)continue;
   float vis=ventVisibility(delta,depth,i);
   if(vis<.001)continue;
   float facing=depth*inversesqrt(d2);
   float halfL=max(0.,dot(localN,normalize(view+L)));
   float spec=pow(halfL,29.)*(.31+.64*pat);
   float falloff=facing/(.026+d2);
   bool core=i%9==8;
   float pulse=core ? .60+.52*snare+.23*residue : .67+.56*kick+.28*residue;
   vec3 hue=core ? vec3(.105,.72,1.26)*.104 : vec3(1.28,.425,.103)*.031;
   sum+=hue*pulse*vis*falloff*(nd*(.49+.8*pat)+spec);
 }
 return sum;
}
