#version 430
uniform mat3 view;
uniform vec3 eye;
uniform float t,lens;
uniform bool grains28;
in vec4 A,B;
out vec3 point28;
out vec2 uv;
flat out vec4 card;
float rand28(float h){return fract(sin(h)*428.435);}
void main(){
 vec2 p=vec2(gl_VertexID&1,gl_VertexID>>1);
 bool wind=B.w>1.5;
 bool kick=B.w< -1.5;
 float seed=(kick?floor(-B.w):B.w)+B.z*3.1;
 float opacity=A.w;
 vec3 center=A.xyz;
 vec3 axis=vec3(.983,0.,.184);
 vec3 right=transpose(view)[0];
 vec3 up=transpose(view)[1];
 float shore=dot(axis,right);
 // The long axis follows wind in world space. A transverse component
 // keeps a curl visible when the camera looks along the flow.
 vec3 tangent=wind?axis+.34*(1.-abs(shore))*right: right;
 float base=B.z<4.?.245:B.z<8.?(B.z<6.?.211:.28):.185;
 if(grains28){
  float id=seed*41.+float(gl_InstanceID%18);
  float r=rand28(id*7.81),k=rand28(id*13.72);
  float a=fract(t*(1.66+1.7*k)+rand28(id+.82));
  float hop=4.*a*(1.-a);
  center+=axis*((r-.5)*B.x*.73+.38*(a-.5))+
          vec3(.0,.009+hop*B.y*(.035+.21*k*k),.61*(rand28(id+3.)-.5));
  if(kick){
   float age=fract(-B.w);
   float life=.21+.34*k;
   float u=clamp(age/life,0.,1.);
   float phi=rand28(id+3.)*6.283185;
   float spread=age*(.28+.96*r);
   center=A.xyz+vec3(cos(phi)*spread, .009+4.3*age*max(life-age,0.),sin(phi)*spread);
   hop=1.-smoothstep(.69,1.,u);
  }
  float w=.0029+.0034*rand28(id+4.);
  vec3 shape=kick?right*w*2.7:(.032*axis+.005*right);
  point28=center+(p.x-.5)*shape+(p.y-.5)*2.*w*up;
  opacity*=1.55*hop*(1.-smoothstep(6.,13.,length(center-eye)));
 }else{
  float v=p.y-base;
  float lean=.13*sin(seed+t*.77);
  // Follow the plane of a low plume as it flattens under the crane.
  vec3 vertical=vec3(.0,1.,.0)+up*smoothstep(.16,.83,abs(view[1].z))*.8;
  point28=center+tangent*((p.x-.5)*B.x+v*B.y*lean)+vertical*v*B.y;
 }
 vec3 s=view*(point28-eye);
 opacity*=kick?smoothstep(.45,1.32,length(A.xyz-eye)):smoothstep(.87,2.5,length(A.xyz-eye));
 card=vec4(opacity,B.z,B.w,base);
 uv=p;
 gl_Position=vec4(s.xy*lens*vec2(1.125,2.),s.z*1.0001-.042,s.z);
}
