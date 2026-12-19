#version 430
in vec2 st;
in float energy;
flat in float phase,idx,lead;
uniform float beat;
out vec4 frag;
float glow(float v){return exp(-v*v);}
void main(){
 float x=st.x,y=st.y;
 float aa=max(.13,fwidth(y)*.52);
 float theta=.577*x+phase;
 float hot=beat*glow((x-lead)*.58);
 float lum=energy*(1.-smoothstep(lead-.45,lead+.6,x))*(.76+.24*sin(idx*5.));
 if(lum<.001)discard;
 vec3 col=vec3(0.);
 float rung=abs(fract(x)-.5);
 float h=2.6*sin(theta);
 for(int j=0;j<2;j++){
  float q=j==0?1.:-1.;
  float d=y-q*h;
  float depth=.62+.38*q*cos(theta);
  vec3 tone=j==0?vec3(.039,.65,1.):mix(vec3(1.,.42,.061),vec3(.16,.79,.84),.43+.4*sin(idx));
  float v=.35*glow(d/(.18+aa))+.19*glow(d/.82);
  v+=glow(length(vec2(rung,d))/(.21+aa))*.81;
  col+=tone*v*depth;
 }
 col+=vec3(.27,.43,.48)*glow(rung/(.05+aa*.45))*(1.-smoothstep(abs(h),abs(h)+.23,abs(y)))*.33;
 col+=vec3(1.,.46,.13)*hot*.55*glow(y*.41);
 frag=vec4(col*lum*2.75,0.);
}
