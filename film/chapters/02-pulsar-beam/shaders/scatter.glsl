// A shadowed dust volume shared by the title shot and all belt fly-throughs.
// Accumulate radiance in four depth intervals. The final pass only takes
// the part between the eye and the visible solid (including the ice surface).
in vec2 uv;
out vec4 radiance;
uniform vec3 lightPos,origin;
uniform mat3 lightFrame;
uniform sampler2DShadow blockers;
uniform sampler3D dust;
uniform float focal,stage;
float visibility(vec3 point){
 vec3 q=lightFrame*point;
 vec2 st=.5+q.xy/136.;
 if(any(greaterThan(abs(st-.5),vec2(.495))))return 1.;
 return textureLod(blockers,vec3(st,.5+(q.z-.06)/312.),0.);
}
void main(){
 vec2 p=(uv-.5)*vec2(2.,1.125);
 vec3 ray=vec3(p/focal,1.);
 if(beamPower<.00001){radiance=vec4(0);return;}
 vec4 bins=vec4(0.);
 for(int k=0;k<64;k++){
    vec3 point=ray*(float(k)+.5);
    vec3 loc=point+origin;
    vec3 st=vec3(loc.x,.84*loc.y-.23*loc.x,.81*loc.z+.21*loc.x)/27.;
    vec2 filaments=textureLod(dust,st,0.).rg;
    float h=loc.y-.19*loc.x+.068*loc.z+1.5*sin(.36*loc.x+.19*loc.z);
    float plane=sin(.47*h+.41*filaments.x);
    float stream=ga(plane*3.2);
    float billow=smoothstep(.24,.81,filaments.r+.15*filaments.g);
    float rho=.12+(.37+1.12*stream)*billow+.58*filaments.y*filaments.y;
    float brightness=beamPower*rho*(.035+.965*visibility(point))*.47;
    bins[k<8?0:(k<16?1:(k<32?2:3))]+=brightness;
 }
 radiance=bins/18.;
}
