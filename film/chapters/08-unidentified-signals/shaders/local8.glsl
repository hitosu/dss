uniform vec3 low8,shapeGrid;
struct Glow8{vec4 sphere;vec4 dye;};
layout(std430,binding=6) readonly buffer Emitters{ Glow8 lamps[]; };
layout(std430,binding=7) readonly buffer Nearest{ int indices[]; };
vec3 local27(vec3 point,vec3 normal,vec3 viewRay,float softness,float rough,float metal){
 ivec3 q=ivec3(floor((point-low8)/(shot==0?.22:.39)));
 if(any(lessThan(q,ivec3(0)))||any(greaterThanEqual(q,ivec3(shapeGrid))))return vec3(0.);
 int idx=(q.z+int(shapeGrid.z)*(q.y+int(shapeGrid.y)*q.x))*12;
 vec3 result=vec3(0.);
 for(int l=0;l<12;l++){
   Glow8 src=lamps[indices[idx+l]];
   vec3 delta=src.sphere.xyz-point;
   float rr=src.sphere.w*src.sphere.w;
   float d=dot(delta,delta);
   if(d>rr*80.)continue;
   float x=d/rr;
   vec3 L=delta*inversesqrt(max(.00001,d));
   float light=max(0.,dot(normal,L));
   float wrap=softness*pow(max(0.,.5-.5*dot(viewRay,L)),2.);
   float gloss=pow(max(0.,dot(reflect(-L,normal),viewRay)),mix(106.,10.,rough));
   vec3 tint=src.dye.x>1.?vec3(1.,.09,.27):hue(src.dye.x);
   result+=tint*((light+.065+wrap)*(1.-.76*metal)+(.46+2.44*metal)*gloss)*src.dye.y*(1.-smoothstep(19.,80.,x))/(1.+x);
 }
 return result;
}

vec3 direct8(vec3 point,vec3 normal,vec3 viewRay,float softness){
 return local27(point,normal,viewRay,softness,.9375,0.);
}
