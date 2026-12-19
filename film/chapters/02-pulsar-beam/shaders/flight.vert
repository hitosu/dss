in vec3 pos,origin,spin;in vec4 info;
#ifdef CAST
uniform int kind;
#else
in vec3 norm;
out vec3 W,N,V;flat out vec3 anchor;
out vec4 tag;
#endif
vec3 motion(vec3 p){
 float a=length(spin)*dt;
 vec3 b=spin/max(length(spin),.0001);
 return p*cos(a)+cross(b,p)*sin(a)+b*dot(b,p)*(1.-cos(a));
}
void main(){
 vec3 centre=origin;
 if(info.w< -100.)centre.z+=(info.w+100.)*dt;
 vec3 P=centre+motion(pos);
#ifdef CAST
 gl_Position=vec4(2.*proj(P,kind==1)-1.,1.);
#else
 W=P;anchor=centre;N=motion(norm);V=pos;tag=info;
 if(info.w< -100.)tag.w=.13;
 vec3 q=view*(W-eye);
 if(shot==43 && t>288.48){
    float s=t<289.22?1.-smoothstep(288.48,289.22,t):smoothstep(289.22,290.11,t);
    vec2 target=vec2(-.19,.015)*q.z/1.47;
    if(t<289.22)q.xy=target+(q.xy-target)/max(.001,s);
    else q.xy=target+(q.xy-target)*s;
 }
 gl_Position=vec4(q.xy*vec2(1.47,2.61333),q.z*1.001-.16,q.z);
#endif
}
