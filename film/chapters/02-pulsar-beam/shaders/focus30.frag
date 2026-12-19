#version 330
in vec2 uv;
uniform sampler2D colour,distanceMap;
uniform vec4 settings;
uniform int encoding;
uniform float strength;

out vec4 frag;
float depthAt(vec2 p){
 float a=textureLod(distanceMap,p,0.).a;
 if(encoding==0)return a;
 if(abs(a)<.0001)return 110.;
 return encoding==1?.15/abs(a):7./abs(a);
}

void main(){
 vec4 src=textureLod(colour,uv,0.);
 frag=src;
 float z=depthAt(uv);
 if(z<=settings.z || strength<=0.)return;
 vec2 px=1./vec2(textureSize(colour,0));
 // A separate sky plane receives only the soft edge of nearby background silhouettes.
 bool sky=z>=109.;
 float ramp=smoothstep(settings.z,settings.w,z);
 float radius=mix(1.4,settings.x,ramp*ramp);
 vec3 sum=src.rgb;
 float weight=1.;
 float coverage=0.;
 for(int i=0;i<28;i++){
    float t=float(i)*2.39996323;
    float r2=(float(i)+.5)/28.;
    vec2 q=uv+px*vec2(cos(t),sin(t))*(radius*sqrt(r2));
    float d=depthAt(q);
    float w=(1.-.60*r2)*smoothstep(settings.z-2.,settings.z+3.,d);
    if(sky)w*=smoothstep(settings.z,settings.w,d)*(1.-smoothstep(95.,109.,d));
    if(w>.001){
      sum+=w*textureLod(colour,q,0.).rgb;
      weight+=w;
      coverage+=w;
    }
 }
 float mixAmount=sky?min(coverage/20.6,.72):ramp*(1.-smoothstep(95.,109.,z));
 frag.rgb=mix(src.rgb,sum/weight,strength*mixAmount);
}
