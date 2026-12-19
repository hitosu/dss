#version 430
in vec3 loc;
in float weight,trail;
uniform float clock,pixels;
uniform vec4 drums,s0,s1,s2;
out vec3 tint;
float ease6(float a,float b){return smoothstep(a,b,clock);}
mat2 tw(float a){return mat2(cos(a),sin(a),-sin(a),cos(a));}
void main(){
 vec3 pos=loc;
 float d=clock-335.85;
 float front=ease6(0.+340.,355.);
 float glass=ease6(382.65,384.65);
 float away=ease6(335.85,378.);
 float towards=ease6(377.,404.);
 float camera=1.25+3.74*away-4.68*towards;
 pos.xz=tw(.024*d+.11)*pos.xz;
 pos.yz=tw(.23*sin(.055*d))*pos.yz;
 // Node 404 in network.fibres(), fixed seed 618.
 vec3 goal=vec3(3.2039297,.90653336,.3334082);
 float nearGoal=length(loc-goal);
 goal.xz=tw(.024*d+.11)*goal.xz;
 goal.yz=tw(.23*sin(.055*d))*goal.yz;
 float lock12=ease6(377.,381.36);
 float span=span12(clock-377.);
 float zoom12=pow(max(1.,span/.01171),.59)*lock12+1.-lock12;
 float distance12=nodeScale12*zoom12/span;
 camera=mix(camera,goal.z+distance12,lock12);
 pos.xy-=goal.xy*lock12;
 float z=camera-pos.z;
 float near12=mix(.4,.19*distance12,lock12);
 vec2 p=pos.xy*1.42*zoom12/max(.001,z);
 gl_Position=vec4(p/vec2(1.,.5625),0.,1.);
 bool node=weight>1.;
 float level=fract(weight);
 float fade=front*(1.-glass)*smoothstep(near12,near12*3.2,z)*(1.-smoothstep(5.,8.8,z));
 fade*=smoothstep(.05,1.14,length(loc));
 float r=length(loc);
 float fl=sin(3.*r+4.*pos.y-1.2*d);
 int idx=int(mod(floor(4.*r),12.));
 float tone=idx<4?s0[idx]:idx<8?s1[idx-4]:s2[idx-8];
 float hot=node?(.42+.61*level+.44*tone):(.06+.18*level*level+.05*fl+.077*tone);
 float blur=1.6*smoothstep(1.,4.,abs(z-camera))+.62;
 float size=(node?21.+32.*level:4.2+3.1*level)*clamp(3./max(.1,z),.56,2.4);
 gl_PointSize=clamp(pixels*(size+blur)*pow(zoom12,.61),1.,150.);
 vec3 hue=mix(vec3(.29,.58,1.),vec3(1.,.52,.21),smoothstep(-.69,.69,loc.x+.6*loc.z+.34*fl));
 float track=ease6(377.,380.8)*exp(-nearGoal*nearGoal*36.);
 hue=mix(hue,vec3(1.,.64,.125),track);
 hot*=1.+track*(1.45+drums.x);
 float clear12=ease6(381.63,382.63);
 float outside=smoothstep(.12,.91,length(p)/span);
 fade*=mix(1.,outside,clear12);
 tint=hue*hot*fade*size/(size+blur)/pow(zoom12,.44)*(.71+.21*drums.x+.19*drums.w);
 if(!node)tint*=4.8+3.5*abs(2.*trail-1.);
 if(z<near12||fade<.001)gl_Position.x=5.;
}
