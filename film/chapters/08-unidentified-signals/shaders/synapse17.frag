#version 430
uniform float t,clock20;
in vec2 st;
flat in vec4 data;
out vec4 frag;
float g(float x){return exp(-x*x);}
void main(){
 float u=st.x,v=st.y;
 float ph=abs(data.z)-(data.z>99.?100.:0.);
 float x=u*data.w;
 float swing=sin(u*3.14159);
 float flow=ph+4.8*x-2.35*clock20;
 float a=.25*swing*sin(flow);
 float b=.23*swing*cos(1.27*flow+.9);
 float pix=max(.001,fwidth(v));
 float focus=1./sqrt(1.+pow(pix*5.,2.));
 float strands=(g((v-a)*17.*focus)+.66*g((v-b)*22.*focus)+.41*g((v+.68*a)*23.*focus))*focus;
 vec3 col=data.x>1.?vec3(1.,.047,.26):mix(vec3(1.,.33,.045),vec3(.054,.68,1.),clamp(data.x,0.,1.));
 float halo=g(v*2.6);
 float primary=step(0.,data.z);
 float gain=mix(.22,.71,primary)*(.33+data.y)*(.62+.38*sin(2.*flow));
 vec3 c=(.24*halo*col+strands*(.67*col+.16))*gain;
 if(data.z<0.&&t>100.025){
   // Distance-delayed packets use the accelerated clock of the 3D relays.
   float seed=fract(sin(ph*31.21)*4637.);
   float start=smoothstep(.11,.66,t-100.025-.0016*ph-.34*seed);
   float run=(clock20-100.025)/1.645+seed;
   float lane=seed>.5?u:1.-u;
   float front=fract(run)*1.55-.24;
   float diff=front-lane;
   float packet=g(diff*(diff<0.?27.:8.));
   c+=start*packet*(.37*halo+(.77+strands)*g((v-a)*4.8))*(col+.20)*1.97;
 }
 if(data.z>99.){
   float d=(data.y-u)*data.w;
   float signal=g(d*(d>0.?3.7:16.));
   c=signal*(.84*halo*col+(.58+strands)*(.57*col+.23)*g((v-a)*5.))*2.1;
 }
 float quiet=smoothstep(102.93,103.24,t)*(1.-smoothstep(107.68,108.04,t));
 float response=step(103.66666,t)*(1.-smoothstep(105.86,106.22,t));
 float allVoices=step(106.66666,t)*(1.-smoothstep(107.61,107.97,t));
 float gain2=1.-.79*quiet+1.1*response+1.48*allVoices;
 if(data.z>199.)c*=1.65;
 else c*=mix(gain2,1.,.22*primary);
 frag=vec4(c,0.);
}
