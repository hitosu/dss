#version 430
in vec2 uv;
uniform float t,focus;
uniform int shot;
uniform sampler2D full,first19;
uniform float blend19;
out vec4 frag;
void main(){
 vec4 a=textureLod(full,uv,0.);
 float depth=a.a;
 float lod=shot>=15?0.:min(2.5,abs(depth-focus)*.13);
 if(shot>=5&&shot<=7)lod=min(3.25,max(0.,depth-focus-.58)*.53);
 vec3 c=mix(a.rgb,textureLod(full,uv,lod).rgb,.64);
 vec3 glow=vec3(0);
 for(int j=2;j<=7;j++){
 vec3 b=textureLod(full,uv,float(j)).rgb;
 glow+=max(b-.52,vec3(0))*.182;
 }
 c+=glow;
 if(shot==4||shot==5){
   vec2 v=(uv-.5)*vec2(1.778,1.);
   float r=length(v),a=atan(v.y,v.x);
   float near8=1.-smoothstep(.04,.43,abs(t-74.29));
   float tube=smoothstep(.14,.6,r)*(.54+.27*sin(26.*a+r*4.)+.13*cos(75.*a-r*9.));
   c=mix(c,vec3(2.4,1.01,.32)*(.84+tube),near8);
 }
 c*=1.-.265*dot(uv-.5,uv-.5);
 c=min(c,.68)+.32*(1.-exp(-max(c-.68,vec3(0))/.32));
 vec3 resolved=pow(max(c,vec3(.0001)),vec3(.84));
 if(blend19>=0.)resolved=mix(textureLod(first19,uv,0.).rgb,resolved,blend19);
 frag=vec4(resolved,1.);
}
